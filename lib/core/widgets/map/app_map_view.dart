import 'dart:async';

import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

import '../../../const/regular_class.dart';
import '../../../const/app_design_tokens.dart';
import '../../config/app_config.dart';
import '../../error/app_exception.dart';
import '../../localization/l10n.dart';
import '../../utils/external_link.dart';
import '../app_error_view.dart';
import 'cluster_icon.dart';
import 'marker_clusterer.dart';

/// App 內所有地圖的共同底層：台灣通地圖 SDK（`taiwantong_maps`，WebView 載入
/// `{AppConfig.mapServerUrl}/sdk/v1/embed.html`）。
///
/// 負責 SDK 沒有、但每張地圖都需要的部分：
/// - 隨 App 主題切換淺色／深色地圖；
/// - 目前位置藍點：地圖頁不在 WebView 裡要權限，改由 [LocationProvider] 的座標呼叫
///   `setMyLocation`；
/// - 地圖頁載入失敗（離線、伺服器錯誤）時蓋上 [AppErrorView]，按重試重建 WebView；
/// - [clusteredMarkers] 以 [clusterMarkers] 聚合（取代 google_maps_flutter 的 ClusterManager），
///   並只送出可見範圍內的點；
/// - 地圖頁內的外部連結（OpenStreetMap 授權標示）改用外部瀏覽器開啟。
class AppMapView extends StatefulWidget {
  const AppMapView({
    super.key,
    required this.initialCameraPosition,
    this.markers = const <Marker>{},
    this.clusteredMarkers = const <Marker>{},
    this.polylines = const <Polyline>{},
    this.polygons = const <Polygon>{},
    this.circles = const <Circle>{},
    this.onMapCreated,
    this.onCameraMoveStarted,
    this.onCameraMove,
    this.onCameraIdle,
    this.onTap,
    this.showMyLocation = true,
    this.showAttribution = true,
    this.zoomControlsEnabled = false,
    this.trafficEnabled = false,
    this.minMaxZoomPreference = MinMaxZoomPreference.unbounded,
    this.gestureRecognizers = const <Factory<OneSequenceGestureRecognizer>>{
      Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
    },
  });

  final CameraPosition initialCameraPosition;
  final Set<Marker> markers;

  /// 需要聚合的 Marker（例如 YouBike 站點）；點聚合點會放大兩級。
  final Set<Marker> clusteredMarkers;
  final Set<Polyline> polylines;
  final Set<Polygon> polygons;
  final Set<Circle> circles;
  final ValueChanged<TaiwantongMapController>? onMapCreated;
  final VoidCallback? onCameraMoveStarted;
  final ValueChanged<CameraPosition>? onCameraMove;
  final VoidCallback? onCameraIdle;
  final ValueChanged<LatLng>? onTap;
  final bool showMyLocation;

  /// 右下角顯示 [MapAttribution]（OSM 授權標示，ODbL 要求必須看得到）。
  /// 地圖被底部面板蓋住的頁面（首頁）改為 false，自行把 [MapAttribution]
  /// 放在面板上方。
  final bool showAttribution;
  final bool zoomControlsEnabled;
  final bool trafficEnabled;
  final MinMaxZoomPreference minMaxZoomPreference;
  final Set<Factory<OneSequenceGestureRecognizer>> gestureRecognizers;

  @override
  State<AppMapView> createState() => _AppMapViewState();
}

class _AppMapViewState extends State<AppMapView> {
  TaiwantongMapController? _controller;
  int _attempt = 0;
  bool _loadFailed = false;
  late CameraPosition _camera = widget.initialCameraPosition;
  LatLngBounds? _visible;
  LatLng? _sentLocation;
  ClusterIconCache? _clusterIcons;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cs = Theme.of(context).colorScheme;
    if (_clusterIcons?.color != cs.primary) {
      _clusterIcons =
          ClusterIconCache(color: cs.primary, textColor: cs.onPrimary);
    }
  }

  @override
  void didUpdateWidget(AppMapView old) {
    super.didUpdateWidget(old);
    // 只有聚合用的點變了才需要重新查詢可見範圍（第一次載入時 _visible 還是 null）。
    if (!identical(old.clusteredMarkers, widget.clusteredMarkers) &&
        _visible == null) {
      unawaited(_refreshVisibleRegion());
    }
  }

  void _onCreated(TaiwantongMapController c) {
    _controller = c;
    _sentLocation = null;
    unawaited(_refreshVisibleRegion());
    _syncMyLocation();
    widget.onMapCreated?.call(c);
  }

  Future<void> _refreshVisibleRegion() async {
    final c = _controller;
    if (c == null || widget.clusteredMarkers.isEmpty) return;
    try {
      final bounds = await c.getVisibleRegion();
      if (!mounted) return;
      setState(() => _visible = bounds);
    } on Exception {
      // 地圖頁重新載入或關閉中：下一次 cameraIdle 會再查。
    }
  }

  void _onCameraMove(CameraPosition p) {
    _camera = p;
    widget.onCameraMove?.call(p);
  }

  void _onCameraIdle() {
    unawaited(_refreshVisibleRegion());
    widget.onCameraIdle?.call();
  }

  void _syncMyLocation([LatLng? position]) {
    final c = _controller;
    if (c == null || !widget.showMyLocation) return;
    final p = position ?? _locationFrom(context.read<LocationProvider>());
    if (p == null || p == _sentLocation) return;
    _sentLocation = p;
    unawaited(c.setMyLocation(p).catchError((Object _) {}));
  }

  static LatLng? _locationFrom(LocationProvider l) =>
      l.latitude == 0 && l.longitude == 0
          ? null
          : LatLng(l.latitude, l.longitude);

  void _onLoadError(String _) {
    if (!mounted || _loadFailed) return;
    setState(() => _loadFailed = true);
  }

  void _retry() {
    setState(() {
      _loadFailed = false;
      _controller = null;
      _visible = null;
      _attempt++;
    });
  }

  Set<Marker> _buildMarkers() {
    if (widget.clusteredMarkers.isEmpty) return widget.markers;
    final clusters = clusterMarkers(widget.clusteredMarkers,
        zoom: _camera.zoom, visible: _visible);
    final icons = _clusterIcons!;
    final labels = {
      for (final g in clusters)
        if (!g.isSingle) clusterLabel(g.members.length),
    };
    icons.ensure(labels, () {
      if (mounted) setState(() {});
    });
    return {
      ...widget.markers,
      for (final g in clusters)
        if (g.isSingle)
          g.members.single
        else
          Marker(
            markerId: MarkerId(g.id),
            position: g.center,
            zIndex: 10,
            icon: icons[clusterLabel(g.members.length)] ?? icons.placeholder,
            onTap: () {
              unawaited(
                  AnalyticsService.instance.logMapInteraction('cluster_tap'));
              unawaited(_controller
                  ?.animateCamera(
                      CameraUpdate.newLatLngZoom(g.center, _camera.zoom + 2))
                  .catchError((Object _) {}));
            },
          ),
    };
  }

  @override
  Widget build(BuildContext context) {
    // 只在座標改變時同步藍點，不因為 LocationProvider 其他欄位重建地圖。
    final here = widget.showMyLocation
        ? context.select<LocationProvider, LatLng?>(_locationFrom)
        : null;
    if (here != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncMyLocation(here);
      });
    }
    final map = TaiwantongMap(
      key: ValueKey(_attempt),
      serverUrl: AppConfig.mapServerUrl,
      initialCameraPosition: _camera,
      darkMode: Theme.of(context).brightness == Brightness.dark,
      markers: _buildMarkers(),
      polylines: widget.polylines,
      polygons: widget.polygons,
      circles: widget.circles,
      zoomControlsEnabled: widget.zoomControlsEnabled,
      trafficEnabled: widget.trafficEnabled,
      minMaxZoomPreference: widget.minMaxZoomPreference,
      gestureRecognizers: widget.gestureRecognizers,
      onMapCreated: _onCreated,
      onCameraMoveStarted: widget.onCameraMoveStarted,
      onCameraMove: _onCameraMove,
      onCameraIdle: _onCameraIdle,
      onTap: widget.onTap,
      onLoadError: _onLoadError,
      onExternalLink: (uri) => unawaited(openExternalLink(context, uri)),
    );
    if (!_loadFailed && !widget.showAttribution) return map;
    return Stack(
      fit: StackFit.expand,
      children: [
        map,
        // 蓋在地圖頁自己的 10px 小字標示上（同一個角落），改用設計系統字級與主題色。
        if (widget.showAttribution && !_loadFailed)
          const Positioned(right: 0, bottom: 0, child: MapAttribution()),
        if (_loadFailed)
          ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: Center(
              child: AppErrorView(
                error: const AppException(ErrorCode.network, feature: 'map'),
                onRetry: _retry,
              ),
            ),
          ),
      ],
    );
  }
}

/// OpenStreetMap 授權標示「© OpenStreetMap contributors」（ODbL）。
///
/// 地圖圖資來自 OSM，授權要求標示清楚可見且能連到版權頁；點擊以外部瀏覽器開啟
/// https://www.openstreetmap.org/copyright。
class MapAttribution extends StatefulWidget {
  const MapAttribution({super.key});

  static final Uri copyrightUri =
      Uri.https('www.openstreetmap.org', '/copyright');

  @override
  State<MapAttribution> createState() => _MapAttributionState();
}

/// 地圖常延伸到畫面底部（手勢列）或橫向的瀏海旁；標示是可點的連結，不能落在
/// 系統區域底下。依自己在畫面上的位置量出與系統區域重疊的部分並內縮——
/// 不能直接用 [SafeArea]：地圖若只是頁面中間的一張卡片，SafeArea 仍會把整個
/// 手勢列高度加上去，標示就浮在卡片中間。
class _MapAttributionState extends State<MapAttribution> {
  EdgeInsets _inset = EdgeInsets.zero;

  void _measure(Duration _) {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final view = View.of(context);
    final dpr = view.devicePixelRatio;
    final screen = view.physicalSize / dpr;
    final pad = EdgeInsets.fromViewPadding(view.viewPadding, dpr);
    // Positioned 固定住的那個角不會因內縮而移動，量到的重疊量會收斂。
    final r = box.localToGlobal(Offset.zero) & box.size;
    final next = EdgeInsets.only(
      left: (pad.left - r.left).clamp(0, pad.left).toDouble(),
      right:
          (r.right - (screen.width - pad.right)).clamp(0, pad.right).toDouble(),
      bottom: (r.bottom - (screen.height - pad.bottom))
          .clamp(0, pad.bottom)
          .toDouble(),
    );
    if (next != _inset) setState(() => _inset = next);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_measure);
    final cs = Theme.of(context).colorScheme;
    final label = context.l10n.mapOsmAttribution;
    return Padding(
      padding: _inset,
      child: Semantics(
        link: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: cs.surface.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: InkWell(
            onTap: () => unawaited(
                openExternalLink(context, MapAttribution.copyrightUri)),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
              child: Text(
                label,
                // labelSmall = 11（設計系統最小字級）。
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 相機操作多半是「順手移一下」：地圖頁重新載入、WebView 已關閉或逾時時不應變成
/// 未處理的非同步錯誤（Crashlytics 雜訊）。只攔 [MapBridgeException]／[TimeoutException]。
extension SafeMapCamera on TaiwantongMapController {
  Future<void> tryAnimateCamera(CameraUpdate update) async {
    try {
      await animateCamera(update);
    } on MapBridgeException {
      // 地圖已關閉或重新載入
    } on TimeoutException {
      // 地圖頁沒有回應
    }
  }

  /// 取得縮放層級；地圖不可用時回傳 [fallback]。
  Future<double> tryGetZoomLevel({double fallback = 15}) async {
    try {
      return await getZoomLevel();
    } on MapBridgeException {
      return fallback;
    } on TimeoutException {
      return fallback;
    }
  }
}

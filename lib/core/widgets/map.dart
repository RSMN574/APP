import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';
import '../../const/regular_class.dart';
import '../lifecycle/app_lifecycle_diagnostics.dart';
import '../lifecycle/lifecycle_coordinator.dart';
import '../location/location_models.dart';
import '../location/location_service.dart';
import 'map/app_map_view.dart';
import 'map_locate_button.dart';

class map extends StatefulWidget {
  final Set<Marker>? markers;
  final Set<Polyline>? polylines;

  /// 需要聚合顯示的 Marker（例如大量站點），見 [AppMapView.clusteredMarkers]。
  final Set<Marker> clusteredMarkers;
  final CameraPosition? initialCameraPosition;
  final Function(TaiwantongMapController)? onMapCreated;
  final Function(CameraPosition)? onCameraMove;
  final Function()? onCameraIdle;
  final bool myLocationEnabled;
  final bool zoomControlsEnabled;
  final bool trafficEnabled; // TDX 即時路況圖層

  /// 使用者按定位按鈕成功後通知頁面（例如重新載入附近站牌）。
  final Future<void> Function(LocationFix fix)? onLocated;

  /// 是否顯示右上角的定位按鈕。
  final bool showLocateButton;

  /// 地圖建立後是否自動把鏡頭移到使用者位置。頁面自己決定初始位置時
  /// （例如充電站頁切換到其他縣市）設為 false，避免定位完成後被拉回原地；
  /// 定位按鈕不受影響。
  final bool followUserOnStart;

  const map({
    Key? key,
    this.markers,
    this.polylines,
    this.clusteredMarkers = const <Marker>{},
    this.initialCameraPosition,
    this.onMapCreated,
    this.myLocationEnabled = true,
    this.zoomControlsEnabled = false,
    this.trafficEnabled = false,
    this.onCameraMove,
    this.onCameraIdle,
    this.onLocated,
    this.showLocateButton = true,
    this.followUserOnStart = true,
  }) : super(key: key);

  @override
  State<map> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<map>
    with AutomaticKeepAliveClientMixin
    implements LifecycleAware {
  @override
  bool get wantKeepAlive => true;

  TaiwantongMapController? _mapController;
  bool _isMapReady = false;

  static const LatLng _defaultPosition = LatLng(25.0330, 121.5654);
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: _defaultPosition,
    zoom: 15,
  );

  LatLng _currentPosition = _defaultPosition;
  late bool _hasAnimatedToCurrent = !widget.followUserOnStart;

  // 防抖用的 Timer
  Timer? _cameraMoveTimer;

  LifecycleCoordinator? _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = context.read<LifecycleCoordinator>()..register(this);
    _getCurrentLocation(requestPermission: true);
  }

  // 生命週期由 LifecycleCoordinator 統一派發。舊版在每次 resumed（包含下拉通知列）
  // 都重新定位且會「請求權限」，拒絕權限的使用者每次回到 App 都會再被詢問。
  @override
  void onAppBackground() {}

  @override
  void onAppForeground(Duration backgroundFor) {
    if (!mounted || backgroundFor < const Duration(seconds: 60)) return;
    _getCurrentLocation(requestPermission: false);
  }

  Future<void> _getCurrentLocation({bool requestPermission = false}) async {
    if (!widget.myLocationEnabled) return;
    final diagnostics = AppLifecycleDiagnostics.instance;
    diagnostics.setGpsState('refresh_started');
    final result = await context.read<LocationService>().current(
          requestPermission: requestPermission,
          allowLastKnown: const Duration(minutes: 2),
          timeout: const Duration(seconds: 5),
        );
    if (!mounted) return;
    diagnostics.setGpsState(result.status.name);
    final fix = result.fix;
    if (fix == null) return;
    _currentPosition = LatLng(fix.latitude, fix.longitude);
    context.read<LocationProvider>().setLocation(fix.latitude, fix.longitude);
    if (_mapController != null && !_hasAnimatedToCurrent && _isMapReady) {
      await _mapController!
          .tryAnimateCamera(CameraUpdate.newLatLngZoom(_currentPosition, 15));
      _hasAnimatedToCurrent = true;
    }
  }

  /// 定位按鈕：移動相機（保留使用者已放大的倍率）並通知頁面。
  Future<void> _onLocated(LocationFix fix) async {
    _currentPosition = LatLng(fix.latitude, fix.longitude);
    context.read<LocationProvider>().setLocation(fix.latitude, fix.longitude);
    final controller = _mapController;
    if (controller != null && _isMapReady) {
      final zoom = await controller.tryGetZoomLevel();
      await controller.tryAnimateCamera(
          CameraUpdate.newLatLngZoom(_currentPosition, zoom < 15 ? 16 : zoom));
    }
    await widget.onLocated?.call(fix);
  }

  /// 處理相機移動（加入防抖）
  void _onCameraMove(CameraPosition position) {
    // 防抖：避免頻繁觸發
    if (_cameraMoveTimer?.isActive ?? false) {
      _cameraMoveTimer?.cancel();
    }

    _cameraMoveTimer = Timer(const Duration(milliseconds: 16), () {
      if (mounted && widget.onCameraMove != null) {
        widget.onCameraMove!(position);
      }
    });
  }

  /// 處理相機閒置
  void _onCameraIdle() {
    _cameraMoveTimer?.cancel();
    if (mounted && widget.onCameraIdle != null) {
      widget.onCameraIdle!();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final markers = widget.markers ?? (context.watch<MarkerProvider>().markers);
    final polylines =
        widget.polylines ?? (context.watch<PolylineProvider>().polylines);

    final mapView = AppMapView(
      initialCameraPosition:
          widget.initialCameraPosition ?? _initialCameraPosition,
      markers: markers,
      clusteredMarkers: widget.clusteredMarkers,
      polylines: polylines,
      zoomControlsEnabled: widget.zoomControlsEnabled,
      trafficEnabled: widget.trafficEnabled,
      // 藍點由 LocationProvider 的座標決定（定位成功才會有值）。
      showMyLocation: widget.myLocationEnabled,
      onMapCreated: (controller) {
        _mapController = controller;
        final first = !_isMapReady;
        _isMapReady = true;
        // WebView 重新載入也會再呼叫一次；頁面只需要拿到最新的 controller。
        widget.onMapCreated?.call(controller);
        if (first && !_hasAnimatedToCurrent) _getCurrentLocation();
      },
      onCameraMove: _onCameraMove,
      onCameraIdle: _onCameraIdle,
    );
    if (!widget.showLocateButton || !widget.myLocationEnabled) return mapView;
    return Stack(
      children: [
        Positioned.fill(child: mapView),
        Positioned(
          top: 12,
          right: 12,
          child: SafeArea(
              child: MapLocateButton(heroTag: this, onLocated: _onLocated)),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _lifecycle?.unregister(this);
    _cameraMoveTimer?.cancel();
    super.dispose();
  }
}

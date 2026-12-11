// map.dart — TaiwantongMap：參數與 google_maps_flutter 的 GoogleMap 相同（initialCameraPosition、markers、polylines、polygons、circles、onMapCreated、onTap…）
// 內部用 WebView 載入台灣通伺服器的 /sdk/v1/embed.html，以 JSON 訊息同步標記、線、面與相機
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'bridge.dart';
import 'controller.dart';
import 'types.dart';

typedef MapCreatedCallback = void Function(TaiwantongMapController controller);

class TaiwantongMap extends StatefulWidget {
  const TaiwantongMap({
    super.key,
    required this.serverUrl,
    required this.initialCameraPosition,
    this.onMapCreated,
    this.gestureRecognizers = const <Factory<OneSequenceGestureRecognizer>>{},
    this.compassEnabled = true,
    this.mapToolbarEnabled = true,
    this.minMaxZoomPreference = MinMaxZoomPreference.unbounded,
    this.mapType = MapType.normal,
    this.rotateGesturesEnabled = true,
    this.scrollGesturesEnabled = true,
    this.zoomControlsEnabled = true,
    this.zoomGesturesEnabled = true,
    this.tiltGesturesEnabled = true,
    this.myLocationEnabled = false,
    this.myLocationButtonEnabled = true,
    this.trafficEnabled = false,
    this.darkMode = false,
    this.markers = const <Marker>{},
    this.polylines = const <Polyline>{},
    this.polygons = const <Polygon>{},
    this.circles = const <Circle>{},
    this.onCameraMoveStarted,
    this.onCameraMove,
    this.onCameraIdle,
    this.onTap,
    this.onLongPress,
    this.onLoadError,
    this.onExternalLink,
  });

  /// 台灣通伺服器網址，例如 https://maps.example.com 或掛在 server_2 底下的 https://example.com/bus-planner
  final String serverUrl;
  final CameraPosition initialCameraPosition;
  final MapCreatedCallback? onMapCreated;

  /// 放在可捲動的容器裡時，傳入 EagerGestureRecognizer 讓地圖拿到手勢（與 google_maps_flutter 相同）。
  final Set<Factory<OneSequenceGestureRecognizer>> gestureRecognizers;
  final bool compassEnabled,
      mapToolbarEnabled,
      rotateGesturesEnabled,
      scrollGesturesEnabled,
      zoomControlsEnabled,
      zoomGesturesEnabled,
      tiltGesturesEnabled;
  final MinMaxZoomPreference minMaxZoomPreference;
  final MapType mapType;

  /// 目前位置：台灣通地圖不在 WebView 裡要定位權限；請用 controller.setMyLocation 傳入 App 取得的位置。
  final bool myLocationEnabled, myLocationButtonEnabled;
  final bool trafficEnabled;
  final bool darkMode;
  final Set<Marker> markers;
  final Set<Polyline> polylines;
  final Set<Polygon> polygons;
  final Set<Circle> circles;
  final VoidCallback? onCameraMoveStarted;
  final CameraPositionCallback? onCameraMove;
  final VoidCallback? onCameraIdle;
  final ArgumentCallback<LatLng>? onTap;
  final ArgumentCallback<LatLng>? onLongPress;

  /// 地圖頁（embed.html）載入失敗，例如離線。WebView 會顯示系統錯誤頁，App 應蓋上自己的錯誤畫面並重建地圖重試。
  final ValueChanged<String>? onLoadError;

  /// 地圖頁內的外部連結（例如 OpenStreetMap 授權標示）。地圖本身不會離開 embed.html；
  /// 由 App 決定是否用外部瀏覽器開啟。
  final ValueChanged<Uri>? onExternalLink;

  @override
  State<TaiwantongMap> createState() => _TaiwantongMapState();
}

/// 把地圖頁的事件交給對應的回呼（純函式，方便測試）。
void dispatchMapEvent(TaiwantongMap w, String event, Map<String, Object?> d) {
  Marker? marker() {
    final id = d['markerId'];
    for (final m in w.markers) {
      if (m.markerId.value == id) return m;
    }
    return null;
  }

  switch (event) {
    case 'tap':
      final p = LatLng.fromJson(d['latLng']);
      if (p != null) w.onTap?.call(p);
    case 'longPress':
      final p = LatLng.fromJson(d['latLng']);
      if (p != null) w.onLongPress?.call(p);
    case 'cameraMoveStarted':
      w.onCameraMoveStarted?.call();
    case 'cameraMove':
      final c = CameraPosition.fromJson(d['position']);
      if (c != null) w.onCameraMove?.call(c);
    case 'cameraIdle':
      w.onCameraIdle?.call();
    case 'markerTap':
      marker()?.onTap?.call();
    case 'infoWindowTap':
      marker()?.infoWindow.onTap?.call();
    case 'markerDragEnd':
      final p = LatLng.fromJson(d['position']);
      final m = marker();
      if (p != null && m != null) m.onDragEnd?.call(p);
    case 'polylineTap':
      for (final x in w.polylines) {
        if (x.polylineId.value == d['polylineId']) x.onTap?.call();
      }
    case 'polygonTap':
      for (final x in w.polygons) {
        if (x.polygonId.value == d['polygonId']) x.onTap?.call();
      }
    case 'circleTap':
      for (final x in w.circles) {
        if (x.circleId.value == d['circleId']) x.onTap?.call();
      }
  }
}

/// 地圖頁的初始化參數（純函式，方便測試）。
Map<String, Object?> initArgs(TaiwantongMap w) => {
      'target': w.initialCameraPosition.target.toJson(),
      'zoom': w.initialCameraPosition.zoom,
      'theme': w.darkMode ? 'dark' : 'light',
      'zoomControls': w.zoomControlsEnabled,
      'gestures': w.scrollGesturesEnabled || w.zoomGesturesEnabled,
      'traffic': w.trafficEnabled,
      if (w.minMaxZoomPreference.minZoom != null)
        'minZoom': w.minMaxZoomPreference.minZoom,
      if (w.minMaxZoomPreference.maxZoom != null)
        'maxZoom': w.minMaxZoomPreference.maxZoom,
    };

int _nextMapId = 0;

class _TaiwantongMapState extends State<TaiwantongMap> {
  late final WebViewController _web;
  late final MapBridge _bridge;
  late final TaiwantongMapController _controller;
  late final Uri _embed;

  @override
  void initState() {
    super.initState();
    _bridge =
        MapBridge(runJs: (js) => _web.runJavaScript(js), onEvent: _onEvent);
    _controller = TaiwantongMapController.internal(_bridge, _nextMapId++);
    final base = widget.serverUrl.replaceAll(RegExp(r'/+$'), '');
    _embed = Uri.parse('$base/sdk/v1/embed.html');
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(
          widget.darkMode ? const Color(0xFF1B1E24) : const Color(0xFFF2EFE9))
      ..addJavaScriptChannel('TaiwantongChannel',
          onMessageReceived: (m) => _bridge.handleMessage(m.message))
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => _bridge.reset(),
        onNavigationRequest: (req) {
          final uri = Uri.tryParse(req.url);
          // 只允許地圖頁本身；其他連結交給 App（外部瀏覽器），避免地圖被導離。
          if (uri != null && uri.path == _embed.path && uri.host == _embed.host)
            return NavigationDecision.navigate;
          if (uri != null && req.isMainFrame) widget.onExternalLink?.call(uri);
          return req.isMainFrame
              ? NavigationDecision.prevent
              : NavigationDecision.navigate;
        },
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? true) widget.onLoadError?.call(e.description);
        },
        onHttpError: (e) {
          final code = e.response?.statusCode ?? 0;
          if (code >= 400 && e.request?.uri.path == _embed.path)
            widget.onLoadError?.call('HTTP $code');
        },
      ))
      ..loadRequest(_embed);
  }

  void _onEvent(String event, Map<String, Object?> d) {
    if (event == 'ready') {
      // 地圖頁準備好：先初始化，再送出目前的標記、線、面、圓（排在 init 之後）
      _sentMarkers = null;
      _sentPolylines = null;
      _sentPolygons = null;
      _sentCircles = null;
      unawaited(_bridge.invoke('init', initArgs(widget)).then((_) {
        if (!mounted) return;
        _pushAll();
        if (mounted) widget.onMapCreated?.call(_controller);
      }).catchError((Object e) {
        debugPrint('taiwantong_maps: 地圖初始化失敗：$e');
      }));
      return;
    }
    dispatchMapEvent(widget, event, d);
  }

  // 上次送給地圖頁的內容（快照）。不能拿舊 widget 的 Set 比較：呼叫端常就地修改同一個 Set
  // （例如 Provider 的 add/clear），新舊參照相同會被判定沒變而漏送。
  Set<Marker>? _sentMarkers;
  Set<Polyline>? _sentPolylines;
  Set<Polygon>? _sentPolygons;
  Set<Circle>? _sentCircles;

  void _pushAll({TaiwantongMap? old}) {
    final w = widget;
    if (_sentMarkers == null || !setEquals(_sentMarkers, w.markers)) {
      _sentMarkers = Set.of(w.markers);
      _bridge.notify(
          'setMarkers', {'markers': w.markers.map((m) => m.toJson()).toList()});
    }
    if (_sentPolylines == null || !setEquals(_sentPolylines, w.polylines)) {
      _sentPolylines = Set.of(w.polylines);
      _bridge.notify('setPolylines',
          {'polylines': w.polylines.map((p) => p.toJson()).toList()});
    }
    if (_sentPolygons == null || !setEquals(_sentPolygons, w.polygons)) {
      _sentPolygons = Set.of(w.polygons);
      _bridge.notify('setPolygons',
          {'polygons': w.polygons.map((p) => p.toJson()).toList()});
    }
    if (_sentCircles == null || !setEquals(_sentCircles, w.circles)) {
      _sentCircles = Set.of(w.circles);
      _bridge.notify(
          'setCircles', {'circles': w.circles.map((c) => c.toJson()).toList()});
    }
    if (old != null && old.trafficEnabled != w.trafficEnabled)
      _bridge.notify('setTrafficEnabled', {'enabled': w.trafficEnabled});
    if (old != null && old.darkMode != w.darkMode)
      _bridge.notify('setTheme', {'theme': w.darkMode ? 'dark' : 'light'});
  }

  @override
  void didUpdateWidget(TaiwantongMap old) {
    super.didUpdateWidget(old);
    if (_bridge.isReady) _pushAll(old: old);
  }

  @override
  void dispose() {
    _bridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(
      controller: _web, gestureRecognizers: widget.gestureRecognizers);
}

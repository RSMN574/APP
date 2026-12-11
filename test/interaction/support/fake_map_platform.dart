import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'platform_fakes.dart' show PlatformCall, PlatformLog, kFakeLat, kFakeLng;

/// 假的 WebView 平台，模擬台灣通地圖 SDK 的地圖頁（`/sdk/v1/embed.html`）。
///
/// `taiwantong_maps` 以 WebView 載入地圖頁、用 `window.twBridge.handle(<JSON>)` 下指令，
/// 地圖頁再以 JavaScript 通道 `TaiwantongChannel` 回傳事件。這裡在 Dart 端扮演地圖頁：
/// 解析指令、保存每張地圖的 Marker／線／相機，回應 `invoke` 請求，並讓測試觸發
/// Marker 點擊、地圖點擊、相機移動與載入失敗 —— 走與實機相同的訊息路徑。
class FakeMapWebViewPlatform extends WebViewPlatform {
  FakeMapWebViewPlatform._();
  static final FakeMapWebViewPlatform instance = FakeMapWebViewPlatform._();

  /// 目前存活的地圖頁（依建立順序）。
  final List<FakeMapPage> pages = [];

  /// 下一次載入的地圖頁直接失敗（模擬離線）。
  bool failNextLoad = false;

  FakeMapPage? get last => pages.isEmpty ? null : pages.last;

  void reset() {
    pages.clear();
    failNextLoad = false;
  }

  @override
  PlatformWebViewController createPlatformWebViewController(
          PlatformWebViewControllerCreationParams params) =>
      FakeMapPage._(params, this);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
          PlatformNavigationDelegateCreationParams params) =>
      _FakeNavigationDelegate(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
          PlatformWebViewWidgetCreationParams params) =>
      _FakeWebViewWidget(params);

  @override
  PlatformWebViewCookieManager createPlatformCookieManager(
          PlatformWebViewCookieManagerCreationParams params) =>
      _FakeCookieManager(params);
}

class _FakeNavigationDelegate extends PlatformNavigationDelegate {
  _FakeNavigationDelegate(super.params) : super.implementation();

  PageEventCallback? onPageStarted;
  NavigationRequestCallback? onNavigationRequest;
  WebResourceErrorCallback? onWebResourceError;

  @override
  Future<void> setOnPageStarted(PageEventCallback cb) async =>
      onPageStarted = cb;
  @override
  Future<void> setOnPageFinished(PageEventCallback cb) async {}
  @override
  Future<void> setOnProgress(ProgressCallback cb) async {}
  @override
  Future<void> setOnNavigationRequest(NavigationRequestCallback cb) async =>
      onNavigationRequest = cb;
  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback cb) async =>
      onWebResourceError = cb;
  @override
  Future<void> setOnHttpError(HttpResponseErrorCallback cb) async {}
  @override
  Future<void> setOnUrlChange(UrlChangeCallback cb) async {}
  @override
  Future<void> setOnHttpAuthRequest(HttpAuthRequestCallback cb) async {}
  @override
  Future<void> setOnSSlAuthError(SslAuthErrorCallback cb) async {}
}

class _FakeCookieManager extends PlatformWebViewCookieManager {
  _FakeCookieManager(super.params) : super.implementation();
}

/// 一個地圖頁（一個 WebView）。
class FakeMapPage extends PlatformWebViewController {
  FakeMapPage._(super.params, this._platform) : super.implementation() {
    id = _seq++;
  }
  static int _seq = 0;

  final FakeMapWebViewPlatform _platform;
  late final int id;
  Uri? url;
  bool ready = false;
  _FakeNavigationDelegate? _nav;
  void Function(JavaScriptMessage)? _channel;

  /// 地圖頁目前的狀態（依 id 保存的 JSON，形狀與 SDK 送出的相同）。
  final Map<String, Map<String, Object?>> markers = {};
  final Map<String, Map<String, Object?>> polylines = {};
  final Map<String, Map<String, Object?>> circles = {};
  double lat = kFakeLat, lng = kFakeLng, zoom = 15;
  String theme = 'light';
  Map<String, Object?>? myLocation;

  // ── 測試觸發的事件 ──
  void tapMarker(String markerId) =>
      _emit({'event': 'markerTap', 'markerId': markerId});
  void tapInfoWindow(String markerId) =>
      _emit({'event': 'infoWindowTap', 'markerId': markerId});
  void tapMap(double lat, double lng) => _emit({
        'event': 'tap',
        'latLng': {'lat': lat, 'lng': lng},
      });
  void simulateCameraMove(double toLat, double toLng, double toZoom) {
    lat = toLat;
    lng = toLng;
    zoom = toZoom;
    final pos = {
      'target': {'lat': lat, 'lng': lng},
      'zoom': zoom,
    };
    _emit({'event': 'cameraMoveStarted'});
    _emit({'event': 'cameraMove', 'position': pos});
    _emit({'event': 'cameraIdle'});
  }

  /// 模擬地圖頁重新載入（Release 實機 logcat：`MapBridgeException: 地圖頁重新載入`）：
  /// 再送一次 `ready`，SDK 會以 widget 目前的 initialCameraPosition 重新 init。
  void simulateReload() => _emit({'event': 'ready'});

  /// 模擬地圖頁內的連結（例如 OSM 授權標示）被點擊。
  Future<NavigationDecision?> clickLink(String href) async =>
      _nav?.onNavigationRequest
          ?.call(NavigationRequest(url: href, isMainFrame: true));

  void _emit(Map<String, Object?> msg) =>
      _channel?.call(JavaScriptMessage(message: jsonEncode(msg)));

  // ── WebView 介面 ──
  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}
  @override
  Future<void> setBackgroundColor(Color color) async {}
  @override
  Future<void> setPlatformNavigationDelegate(
          PlatformNavigationDelegate handler) async =>
      _nav = handler as _FakeNavigationDelegate;
  @override
  Future<void> addJavaScriptChannel(
      JavaScriptChannelParams javaScriptChannelParams) async {
    if (javaScriptChannelParams.name == 'TaiwantongChannel') {
      _channel = javaScriptChannelParams.onMessageReceived;
    }
  }

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    url = params.uri;
    _platform.pages.add(this);
    PlatformLog.calls
        .add(PlatformCall('taiwantong_maps', 'load', '${params.uri.path}'));
    final fail = _platform.failNextLoad;
    _platform.failNextLoad = false;
    scheduleMicrotask(() {
      _nav?.onPageStarted?.call(params.uri.toString());
      if (fail) {
        _nav?.onWebResourceError?.call(const WebResourceError(
            errorCode: -2,
            description: 'net::ERR_INTERNET_DISCONNECTED',
            isForMainFrame: true));
        return;
      }
      ready = true;
      _emit({'event': 'ready'});
    });
  }

  @override
  Future<void> runJavaScript(String javaScript) async {
    const head = 'window.twBridge.handle(';
    final start = javaScript.indexOf(head);
    final end = javaScript.lastIndexOf(');');
    if (start < 0 || end < 0) return;
    final inner =
        jsonDecode(javaScript.substring(start + head.length, end)) as String;
    final msg = (jsonDecode(inner) as Map).cast<String, Object?>();
    final method = msg['method'] as String;
    final args = ((msg['args'] as Map?) ?? const {}).cast<String, Object?>();
    PlatformLog.calls
        .add(PlatformCall('taiwantong_maps', method, args.keys.toList()));
    final result = _handle(method, args);
    final id = msg['id'];
    if (id != null) {
      scheduleMicrotask(
          () => _emit({'event': 'response', 'id': id, 'result': result}));
    }
  }

  Object? _handle(String method, Map<String, Object?> a) {
    void replace(Map<String, Map<String, Object?>> into, Object? list) {
      into.clear();
      for (final e in (list as List? ?? const [])) {
        final m = (e as Map).cast<String, Object?>();
        into['${m['id']}'] = m;
      }
    }

    void camera(Map<String, Object?> u) {
      final t = u['target'];
      if (t is Map) {
        lat = (t['lat'] as num).toDouble();
        lng = (t['lng'] as num).toDouble();
      }
      if (u['zoom'] is num) zoom = (u['zoom'] as num).toDouble();
      if (u['zoomBy'] is num) zoom += (u['zoomBy'] as num).toDouble();
    }

    switch (method) {
      case 'init':
        camera(a);
        theme = '${a['theme'] ?? 'light'}';
        return true;
      case 'setMarkers':
        replace(markers, a['markers']);
      case 'setPolylines':
        replace(polylines, a['polylines']);
      case 'setCircles':
        replace(circles, a['circles']);
      case 'moveCamera' || 'animateCamera':
        camera(a);
      case 'setTheme':
        theme = '${a['theme']}';
      case 'setMyLocation':
        myLocation = a.isEmpty ? null : a;
      case 'getZoomLevel':
        return zoom;
      case 'getVisibleRegion':
        return {
          'southwest': {'lat': lat - 0.02, 'lng': lng - 0.02},
          'northeast': {'lat': lat + 0.02, 'lng': lng + 0.02},
        };
      case 'getCameraPosition':
        return {
          'target': {'lat': lat, 'lng': lng},
          'zoom': zoom,
        };
      case 'getScreenCoordinate':
        return {'x': 100, 'y': 100};
      case 'getLatLng':
        return {'lat': lat, 'lng': lng};
      case 'isInfoWindowShown':
        return false;
      case 'route' || 'geocode':
        return const [];
    }
    return null;
  }
}

class _FakeWebViewWidget extends PlatformWebViewWidget {
  _FakeWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) {
    final page = params.controller as FakeMapPage;
    return _LivePage(
      page: page,
      child: Semantics(
        label: 'fake-taiwantong-map-${page.id}',
        child: const ColoredBox(
            color: Color(0xFFE0E8D8), child: SizedBox.expand()),
      ),
    );
  }
}

/// WebView 離開畫面時把地圖頁從 [FakeMapWebViewPlatform.pages] 移除。
class _LivePage extends StatefulWidget {
  const _LivePage({required this.page, required this.child});
  final FakeMapPage page;
  final Widget child;

  @override
  State<_LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<_LivePage> {
  @override
  void dispose() {
    widget.page._platform.pages.remove(widget.page);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

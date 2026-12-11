import 'dart:async';

import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/logging/dev_log.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics_events.dart';
import 'analytics_parameters.dart';

export 'analytics_events.dart';
export 'analytics_parameters.dart';

/// 實際送出事件的後端。正式環境為 Firebase Analytics，測試時換成假實作。
abstract class AnalyticsSink {
  Future<void> logEvent(String name, Map<String, Object> parameters);
  Future<void> logScreenView(String screenName);
  Future<void> logAppOpen();
  Future<void> setCollectionEnabled(bool enabled);
}

/// Firebase Analytics。Firebase 未初始化（初始化失敗、主機測試）時全部 no-op。
class FirebaseAnalyticsSink implements AnalyticsSink {
  const FirebaseAnalyticsSink();

  FirebaseAnalytics? get _analytics =>
      Firebase.apps.isEmpty ? null : FirebaseAnalytics.instance;

  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) async =>
      _analytics?.logEvent(name: name, parameters: parameters);

  @override
  Future<void> logScreenView(String screenName) async => _analytics
      ?.logScreenView(screenName: screenName, screenClass: screenName);

  @override
  Future<void> logAppOpen() async => _analytics?.logAppOpen();

  @override
  Future<void> setCollectionEnabled(bool enabled) async =>
      _analytics?.setAnalyticsCollectionEnabled(enabled);
}

/// 台灣通統一的 Analytics 服務。
///
/// - **開關**：使用者可在設定頁關閉（[setAnalyticsCollectionEnabled]，存在
///   SharedPreferences）。關閉後不送任何自訂事件，並呼叫 Firebase
///   `setAnalyticsCollectionEnabled(false)` 停止自動收集。
/// - **Debug／Release**：Debug 建置預設不收集，避免污染正式數據；要在 DebugView
///   驗證時以 `--dart-define=ANALYTICS_DEBUG=true` 開啟。Release 依使用者設定（預設開）。
/// - **去重與節流**：同一事件與參數 1 秒內只送一次；錯誤類事件同一來源 1 分鐘一次、
///   全部錯誤事件每分鐘最多 [maxErrorEventsPerMinute] 筆。
/// - **隱私**：參數經 [AnalyticsParams.sanitize]，只送代碼。
/// - **不影響功能**：所有方法都不會丟例外。
class AnalyticsService {
  AnalyticsService({
    AnalyticsSink? sink,
    DateTime Function()? clock,
    bool? debugBuild,
    bool? debugCollectionOverride,
  })  : _sink = sink ?? const FirebaseAnalyticsSink(),
        _clock = clock ?? DateTime.now,
        _debugBuild = debugBuild ?? kDebugMode,
        _debugOverride = debugCollectionOverride ??
            const bool.fromEnvironment('ANALYTICS_DEBUG');

  /// App 共用的實例；測試可替換。
  static AnalyticsService instance = AnalyticsService();

  static const prefsKey = 'analytics_collection_enabled';
  static const lastVersionKey = 'analytics_last_app_version';

  static const duplicateWindow = Duration(seconds: 1);
  static const errorWindow = Duration(minutes: 1);
  static const maxErrorEventsPerMinute = 10;
  static const locationWindow = Duration(minutes: 5);

  final AnalyticsSink _sink;
  final DateTime Function() _clock;
  final bool _debugBuild;
  final bool _debugOverride;

  bool _userEnabled = true;
  bool _initialized = false;

  /// 使用者的設定（設定頁開關顯示這個值）。
  final ValueNotifier<bool> userEnabled = ValueNotifier<bool>(true);

  final Map<String, DateTime> _recent = {};
  String? _lastScreen;
  DateTime? _lastScreenAt;
  final List<DateTime> _recentErrors = [];

  bool get isInitialized => _initialized;

  /// 目前是否真的會送出事件。
  bool get isCollecting => _userEnabled && (!_debugBuild || _debugOverride);

  /// 讀取使用者設定並套用到 Firebase；同時記錄版本更新、掛上錯誤事件。
  /// 只呼叫一次（重複呼叫會略過）。
  Future<void> initialize({SharedPreferences? prefs}) async {
    if (_initialized) return;
    _initialized = true;
    // 先掛上錯誤事件：讀偏好設定失敗時仍以預設（開）運作。
    AppErrorHandler.onErrorRecorded = _onErrorRecorded;
    try {
      final store = prefs ?? await SharedPreferences.getInstance();
      _userEnabled = store.getBool(prefsKey) ?? true;
      userEnabled.value = _userEnabled;
      await _sink.setCollectionEnabled(isCollecting);
      unawaited(_checkAppUpdate(store));
    } on Exception catch (e) {
      devLog('[Analytics] initialize failed: $e');
    }
  }

  /// 開關使用統計。關閉後不再送出任何自訂事件。
  Future<void> setAnalyticsCollectionEnabled(bool enabled) async {
    _userEnabled = enabled;
    userEnabled.value = enabled;
    try {
      final store = await SharedPreferences.getInstance();
      await store.setBool(prefsKey, enabled);
      await _sink.setCollectionEnabled(isCollecting);
    } on Exception catch (e) {
      devLog('[Analytics] set collection failed: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // 規格介面
  // ---------------------------------------------------------------------------

  Future<void> logAppOpen() => _guard(() async {
        if (!isCollecting) return;
        await _sink.logAppOpen();
      });

  /// 畫面名稱必須是固定代碼（路由名稱或分頁代碼），不可帶參數。
  Future<void> logScreenView(String screenName) => _guard(() async {
        if (!isCollecting) return;
        final screen = AnalyticsParams.code(screenName);
        // 只略過「連續」重複的同一畫面（例如 push 與 replace 同時觸發）；
        // home → profile → home 即使在 1 秒內也要各記一次。
        final now = _clock();
        final last = _lastScreenAt;
        if (screen == _lastScreen &&
            last != null &&
            now.difference(last) < duplicateWindow) {
          return;
        }
        _lastScreen = screen;
        _lastScreenAt = now;
        _debugEcho(AnalyticsEvents.screenView, {'screen_name': screen});
        await _sink.logScreenView(screen);
      });

  /// 自訂事件。名稱必須登記於 [AnalyticsEvents.all]。
  Future<void> logEvent(String name,
          [Map<String, Object?> parameters = const {}]) =>
      _guard(() async {
        assert(AnalyticsEvents.all.contains(name),
            'Analytics 事件需先登記於 AnalyticsEvents：$name');
        if (!isCollecting || !AnalyticsEvents.all.contains(name)) return;
        final clean = AnalyticsParams.sanitize(parameters);
        final signature = '$name:${_stable(clean)}';
        if (AnalyticsEvents.errorEvents.contains(name)) {
          if (!_allowError(signature)) return;
        } else if (_isRecent(signature, duplicateWindow)) {
          return;
        }
        _debugEcho(name, clean);
        await _sink.logEvent(name, clean);
      });

  Future<void> logFeatureUsage(String featureName) => logEvent(
      AnalyticsEvents.featureUsed,
      {AnalyticsParams.featureName: AnalyticsParams.code(featureName)});

  /// 搜尋：送 `search`，再依結果送 `search_result` 或 `search_empty`。
  /// 不送搜尋文字。
  Future<void> logSearch({
    required String searchType,
    required int resultCount,
    String? city,
  }) async {
    final params = <String, Object?>{
      AnalyticsParams.searchType: AnalyticsParams.code(searchType),
      if (city != null)
        AnalyticsParams.cityCode: AnalyticsParams.cityCodeOf(city),
    };
    await logEvent(AnalyticsEvents.search, params);
    await logEvent(
      resultCount > 0
          ? AnalyticsEvents.searchResult
          : AnalyticsEvents.searchEmpty,
      {
        ...params,
        AnalyticsParams.resultBucket: AnalyticsParams.bucket(resultCount)
      },
    );
  }

  /// [source]：`home_selector`、`bus_page`、`gps` 等固定代碼。
  Future<void> logCitySelection(
          {required String city, required String source}) =>
      logEvent(AnalyticsEvents.citySelected, {
        AnalyticsParams.cityCode: AnalyticsParams.cityCodeOf(city),
        AnalyticsParams.source: AnalyticsParams.code(source),
      });

  /// [apiName] 為固定代碼（例如 `bus_daily_timetable`），不可傳入網址。
  Future<void> logApiError({
    required String apiName,
    int? statusCode,
    String? errorType,
  }) =>
      logEvent(AnalyticsEvents.apiError, {
        AnalyticsParams.apiName: AnalyticsParams.code(apiName),
        if (statusCode != null) AnalyticsParams.statusCode: statusCode,
        if (errorType != null)
          AnalyticsParams.errorType: AnalyticsParams.code(errorType),
      });

  // ---------------------------------------------------------------------------
  // 交通功能事件
  // ---------------------------------------------------------------------------

  Future<void> logBusSearch({required String city, required int resultCount}) =>
      logEvent(AnalyticsEvents.busSearch, {
        AnalyticsParams.cityCode: AnalyticsParams.cityCodeOf(city),
        AnalyticsParams.resultBucket: AnalyticsParams.bucket(resultCount),
      });

  Future<void> logBusRouteView({required String city}) => logEvent(
      AnalyticsEvents.busRouteView,
      {AnalyticsParams.cityCode: AnalyticsParams.cityCodeOf(city)});

  Future<void> logBusStopView({required String city}) => logEvent(
      AnalyticsEvents.busStopView,
      {AnalyticsParams.cityCode: AnalyticsParams.cityCodeOf(city)});

  Future<void> logYouBikeSearch(
          {required String city, required int resultCount}) =>
      logEvent(AnalyticsEvents.youbikeSearch, {
        AnalyticsParams.cityCode: AnalyticsParams.cityCodeOf(city),
        AnalyticsParams.resultBucket: AnalyticsParams.bucket(resultCount),
      });

  Future<void> logYouBikeStationView({required String city}) => logEvent(
      AnalyticsEvents.youbikeStationView,
      {AnalyticsParams.cityCode: AnalyticsParams.cityCodeOf(city)});

  Future<void> logMrtSearch({String? city}) => logEvent(
      AnalyticsEvents.mrtSearch,
      {AnalyticsParams.cityCode: AnalyticsParams.cityCodeOf(city)});

  /// [mode]：交通方式代碼（`all`、`bus_metro` 等）。
  Future<void> logRouteSearch({required String mode, String? city}) =>
      logEvent(AnalyticsEvents.routeSearch, {
        AnalyticsParams.mode: AnalyticsParams.code(mode),
        if (city != null)
          AnalyticsParams.cityCode: AnalyticsParams.cityCodeOf(city),
      });

  /// [transportType]：`bus`、`tra`、`hsr`、`metro`。
  Future<void> logTimetableView({
    required String transportType,
    String? city,
    bool? supported,
  }) =>
      logEvent(AnalyticsEvents.timetableView, {
        AnalyticsParams.transportType: AnalyticsParams.code(transportType),
        if (city != null)
          AnalyticsParams.cityCode: AnalyticsParams.cityCodeOf(city),
        if (supported != null) AnalyticsParams.supported: supported ? 1 : 0,
      });

  /// [interactionType]：`marker_tap`、`cluster_tap`、`locate`。同類 1 秒內只送一次。
  Future<void> logMapInteraction(String interactionType) => logEvent(
      AnalyticsEvents.mapInteraction,
      {AnalyticsParams.interactionType: AnalyticsParams.code(interactionType)});

  /// 定位結果（`success`、`permission_denied`、`timeout`…）。同一結果 5 分鐘內只送一次。
  Future<void> logLocationRequest(String result) => _guard(() async {
        final code = AnalyticsParams.code(result);
        if (!isCollecting || _isRecent('location:$code', locationWindow)) {
          return;
        }
        await logEvent(
            AnalyticsEvents.locationRequest, {AnalyticsParams.result: code});
      });

  /// [permissionType]：`location`、`notification`、`camera`；[result]：`granted`、`denied`…
  Future<void> logPermissionResult({
    required String permissionType,
    required String result,
  }) =>
      logEvent(AnalyticsEvents.permissionResult, {
        AnalyticsParams.permissionType: AnalyticsParams.code(permissionType),
        AnalyticsParams.result: AnalyticsParams.code(result),
      });

  Future<void> logFavoriteAction(
          {required String feature, required bool added}) =>
      logEvent(AnalyticsEvents.favoriteAction, {
        AnalyticsParams.featureName: AnalyticsParams.code(feature),
        AnalyticsParams.action: added ? 'add' : 'remove',
      });

  Future<void> logNavigationStart({required String mode}) => logEvent(
      AnalyticsEvents.navigationStart,
      {AnalyticsParams.mode: AnalyticsParams.code(mode)});

  Future<void> logThemeChanged({required String mode}) => logEvent(
      AnalyticsEvents.themeChanged,
      {AnalyticsParams.mode: AnalyticsParams.code(mode)});

  // ---------------------------------------------------------------------------
  // 內部
  // ---------------------------------------------------------------------------

  /// AppErrorHandler 記錄錯誤後（已去重）轉成錯誤事件：
  /// 網路類 → network_error；有 HTTP 狀態 → api_error；其餘 → data_load_failed；
  /// Flutter 畫面錯誤 → app_error。取消的請求不記錄。
  void _onErrorRecorded(AppErrorReport report) {
    final feature = AnalyticsParams.code(report.feature);
    switch (report.category) {
      case AppErrorCategory.cancelled:
        return;
      case AppErrorCategory.network:
      case AppErrorCategory.timeout:
        unawaited(logEvent(AnalyticsEvents.networkError, {
          AnalyticsParams.errorType: report.category.name,
          AnalyticsParams.featureName: feature,
        }));
      case _ when report.feature == 'flutter_ui':
        unawaited(logEvent(AnalyticsEvents.appError, {
          AnalyticsParams.errorType: report.fatal ? 'fatal' : 'non_fatal',
        }));
      // 只有 HTTP 錯誤狀態才算 api_error；200 但內容壞掉屬於 data_load_failed。
      case _ when (report.statusCode ?? 0) >= 400:
        unawaited(logApiError(
          apiName: feature,
          statusCode: report.statusCode,
          errorType: report.category.name,
        ));
      default:
        unawaited(logEvent(AnalyticsEvents.dataLoadFailed, {
          AnalyticsParams.featureName: feature,
          AnalyticsParams.errorType: report.category.name,
        }));
    }
  }

  Future<void> _checkAppUpdate(SharedPreferences store) => _guard(() async {
        final info = await PackageInfo.fromPlatform();
        final current = info.version;
        final previous = store.getString(lastVersionKey);
        if (previous != current) {
          await store.setString(lastVersionKey, current);
          if (previous != null) {
            await logEvent(AnalyticsEvents.appUpdate, {
              AnalyticsParams.previousVersion: previous,
              AnalyticsParams.appVersion: current,
            });
          }
        }
      });

  bool _isRecent(String key, Duration window) {
    final now = _clock();
    final last = _recent[key];
    if (last != null && now.difference(last) < window) return true;
    _recent[key] = now;
    if (_recent.length > 200) {
      _recent.removeWhere((_, t) => now.difference(t) > errorWindow * 10);
    }
    return false;
  }

  bool _allowError(String signature) {
    final now = _clock();
    _recentErrors.removeWhere((t) => now.difference(t) >= errorWindow);
    if (_recentErrors.length >= maxErrorEventsPerMinute) return false;
    if (_isRecent(signature, errorWindow)) return false;
    _recentErrors.add(now);
    return true;
  }

  static String _stable(Map<String, Object> params) {
    final keys = params.keys.toList()..sort();
    return keys.map((k) => '$k=${params[k]}').join('&');
  }

  void _debugEcho(String name, Map<String, Object> params) {
    if (_debugBuild) devLog('[Analytics] $name $params');
  }

  static Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on Exception catch (e) {
      // 統計失敗不可影響 App 功能；也不把參數寫進 log。
      devLog('[Analytics] dropped: ${e.runtimeType}');
    }
  }

  @visibleForTesting
  static void resetForTest([AnalyticsService? service]) {
    AppErrorHandler.onErrorRecorded = null;
    instance = service ?? AnalyticsService();
  }
}

/// 畫面瀏覽：具名路由用名稱（`/auth/login` → `auth_login`、`/` → `home`）；
/// 未命名的 PageRoute（`MaterialPageRoute(builder: ...)`）在第一幀後取頁面 Widget
/// 的型別名稱（`BusTime` → `bus_time`）。Debug 專用頁、對話框、BottomSheet 不記錄。
class AnalyticsRouteObserver extends NavigatorObserver {
  AnalyticsRouteObserver({AnalyticsService? service}) : _service = service;

  final AnalyticsService? _service;
  AnalyticsService get _analytics => _service ?? AnalyticsService.instance;

  static String? screenNameFor(Route<dynamic>? route) {
    if (route is! PageRoute) return null;
    final name = route.settings.name;
    if (name == null || name.isEmpty) return null;
    if (name == '/') return 'home';
    if (name.startsWith('/debug') || name == 'test') return null;
    return AnalyticsParams.code(name);
  }

  /// 包住頁面內容的框架 Widget；往下找到第一個不是這些的就是頁面本身。
  static const _wrappers = {
    'RepaintBoundary',
    'Builder',
    'Semantics',
    'MergeSemantics',
    'PopScope',
    'Material',
    'DefaultTextStyle',
    'Padding',
  };

  /// 未命名頁面路由：從 [ModalRoute.subtreeContext] 往下找頁面 Widget 的型別名稱。
  @visibleForTesting
  static String? pageNameFor(Route<dynamic>? route) {
    if (route is! PageRoute) return null;
    var element = route.subtreeContext as Element?;
    for (var depth = 0; element != null && depth < 8; depth++) {
      final type = element.widget.runtimeType.toString().split('<').first;
      if (!_wrappers.contains(type)) return _snake(type);
      Element? child;
      element.visitChildElements((e) => child ??= e);
      element = child;
    }
    return null;
  }

  static String? _snake(String type) {
    final name = type
        .replaceAll(RegExp(r'^_+'), '')
        .replaceAllMapped(RegExp(r'(?<=[a-z0-9])([A-Z])'), (m) => '_${m[1]}');
    final code = AnalyticsParams.code(name);
    return code == 'other' ? null : code;
  }

  void _log(Route<dynamic>? route) {
    final screen = screenNameFor(route);
    if (screen != null) {
      unawaited(_analytics.logScreenView(screen));
      return;
    }
    if (route is! PageRoute || route.settings.name != null) return;
    // 頁面在 push 之後的第一幀才建立。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final name = pageNameFor(route);
      if (name != null) unawaited(_analytics.logScreenView(name));
    });
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _log(newRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log(previousRoute);
}

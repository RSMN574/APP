import 'package:com.rsmn574.app/core/navigation/app_navigation.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/services/widget_launch_router.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_stop_info_page.dart';
import 'package:com.rsmn574.app/features/notification/data/state/alighting_reminder_controller.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/state/home_widgets_controller.dart';
import 'package:com.rsmn574.app/core/widgets/app_custom_bar.dart';
import 'dart:async';

import 'package:com.rsmn574.app/features/airport/data/state/airport_provider.dart';
import 'package:com.rsmn574.app/features/parking/data/state/parking_provider.dart';
import 'package:com.rsmn574.app/features/traffic/data/state/traffic_provider.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/state/ev_station_provider.dart';
import 'package:com.rsmn574.app/features/weather/data/state/weather_provider.dart';
import 'package:com.rsmn574.app/features/railway/data/state/railway_provider.dart';
import 'package:com.rsmn574.app/features/notification/data/state/notification_provider.dart';
import 'package:com.rsmn574.app/features/settings/data/state/settings_provider.dart';
import 'dart:ui';

import 'package:com.rsmn574.app/features/ev_charging/data/pages/ev_station_page.dart';
import 'package:com.rsmn574.app/features/tools/data/pages/speedometer_page.dart';
import 'package:com.rsmn574.app/features/parking/data/pages/parking_page.dart';
import 'package:com.rsmn574.app/features/traffic/data/pages/traffic_page.dart';
import 'package:com.rsmn574.app/features/ferry/data/pages/ferry_page.dart';
import 'package:com.rsmn574.app/features/ferry/data/state/ferry_provider.dart';
import 'package:com.rsmn574.app/secure_storage/secure_storage.dart';
import 'package:com.rsmn574.app/features/notification/data/services/arrival_reminder_task.dart';
import 'package:com.rsmn574.app/features/diagnostics/data/pages/metro_map_test_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/update/code_push_controller.dart';
import 'core/update/code_push_restart_prompt.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/single_child_widget.dart';

import 'const/regular_class.dart';
import 'core/city/taiwan_city.dart';
import 'core/localization/app_language.dart';
import 'core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/features/diagnostics/data/pages/diagnostics_page.dart';
import 'package:com.rsmn574.app/design_system/gallery/design_system_gallery.dart';
import 'package:com.rsmn574.app/design_system/components/app_navigation.dart';
import 'package:com.rsmn574.app/const/app_design_tokens.dart' show AppMotion;
import 'core/startup/startup_metrics.dart';
import 'core/lifecycle/app_lifecycle_diagnostics.dart';
import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'firebase/app_check_service.dart';
import 'firebase/remote_config_service.dart';
import 'firebase/crashlytics_reporter.dart';
import 'const/regular_const.dart';
import 'database/bootstrap_service.dart';
import 'features/airport/data/pages/airport_page.dart';
import 'features/auth/data/repositories/firebase_auth_repository.dart';
import 'features/auth/data/repositories/unavailable_auth_repository.dart';
import 'features/auth/data/pages/login_page.dart';
import 'features/auth/data/pages/profile_page.dart';
import 'features/nearby_stations/data/pages/nearby_stations_page.dart';
import 'features/sync/data/state/cloud_sync_provider.dart';
import 'features/footprint/data/repositories/footprint_repository.dart';
import 'features/footprint/data/state/footprint_provider.dart';
import 'features/footprint/data/state/footprint_tracker.dart';
import 'features/footprint/data/widgets/footprint_unlock_listener.dart';
import 'features/mileage/data/repositories/mileage_history_repository.dart';
import 'features/mileage/data/state/mileage_history_provider.dart';
import 'features/auth/data/state/auth_provider.dart';
import 'features/bus/data/pages/bus_page.dart';
import 'features/bus/data/pages/intercity_bus_page.dart';
import 'features/metro/data/pages/metro_page.dart';
import 'features/notification/data/pages/notification_page.dart';
import 'features/railway/data/pages/commute_page.dart';
import 'features/railway/data/pages/hsr_page.dart';
import 'features/railway/data/pages/train_page.dart';
import 'features/railway/data/pages/hsr_station_page.dart';
import 'features/taxi/data/pages/taxi_page.dart';
import 'features/taxi/data/state/taxi_provider.dart';
import 'database/sql/schedule.dart';
import 'firebase/fcm.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'package:com.rsmn574.app/features/profile/data/pages/info_pages.dart';
import 'features/home/data/pages/home.dart';
import 'features/bus/data/state/bus_provider.dart';
import 'package:logging/logging.dart';
import 'features/metro/data/state/metro_provider.dart';
import 'features/metro/data/repositories/metro_data_repository.dart';
import 'core/cache/api_cache.dart';
import 'features/metro/data/repositories/metro_station_board_repository.dart';
import 'features/metro/data/state/metro_nearby_view_model.dart';
import 'features/startup/data/pages/startup_gate.dart';
import 'core/city/city_auto_detector.dart';
import 'core/lifecycle/lifecycle_coordinator.dart';
import 'core/widgets/horizontal_safe_area.dart';
import 'core/location/district_lookup_service.dart';
import 'core/location/location_service.dart';

final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

class AppInitializer {
  static bool firebaseInitialized = false;
  static bool bootstrapReady = false;
  static bool _deferredStarted = false;
  static final Logger _log = Logger('AppInitializer');

  static void _setupLogging() {
    Logger.root.level = kReleaseMode ? Level.INFO : Level.ALL;
    Logger.root.onRecord.listen((record) {
      debugPrint(
        '${record.level.name}: ${record.time}: ${record.message}'
        '${record.error != null ? '\n  error: ${record.error}' : ''}'
        '${record.stackTrace != null ? '\n${record.stackTrace}' : ''}',
      );
    });
  }

  /// 啟動關鍵路徑：只做「首頁顯示前一定要完成」且不需要網路的工作。
  ///
  /// QA B03：先前在 runApp 前依序等待 FCM 權限對話框、FCM getToken、
  /// TDX Token 與 bootstrap（HTTP timeout 20s），弱網路時白畫面 20 秒以上。
  static Future<void> initializeCritical() async {
    _setupLogging();
    AppErrorHandler.installGlobalHandlers();
    _log.info('app start');

    try {
      // Android 的 google-services 外掛會在原生端先建立 [DEFAULT] app，
      // 重複呼叫 initializeApp 會丟 core/duplicate-app，導致登入不可用。
      if (Firebase.apps.isEmpty) {
        try {
          await StartupMetrics.measure(
            'firebase_init',
            () => Firebase.initializeApp(
              options: DefaultFirebaseOptions.currentPlatform,
            ).timeout(
              const Duration(seconds: 5),
              onTimeout: () => throw TimeoutException(
                'Firebase initialization timed out',
              ),
            ),
          );
        } on FirebaseException catch (e) {
          if (e.code != 'duplicate-app') rethrow;
        }
      }
      firebaseInitialized = true;
      AppErrorHandler.attachReporter(CrashlyticsErrorReporter());
      // App Check 改在首幀後啟用（initializeDeferred）：實機量測它在關鍵路徑上
      // 固定花費約 32ms（首幀前工作的 ~21%），見 docs/reports/performance_report.md。
      // 背景執行時 FCM 需要在啟動時註冊 handler（同步、不需網路）。
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e, stack) {
      _log.severe('Firebase 初始化失敗', e, stack);
    }
    // 讀取使用者的「使用統計」設定並套用（Firebase 失敗時為 no-op）；
    // 必須在 app_open 之前，關閉統計的使用者才不會送出任何事件。
    await AnalyticsService.instance.initialize();
  }

  /// 首幀之後才執行的非必要初始化；各項彼此獨立，單一失敗不影響其他項目。
  static Future<void> initializeDeferred() async {
    if (_deferredStarted) return;
    _deferredStarted = true;

    if (firebaseInitialized) {
      // App Check 必須在 Remote Config／FCM 等後端請求之前啟用；兩者等它完成後才開始。
      // 排在首頁可互動之後（最多等 5 秒）：實機量測顯示首幀後立即並行執行會
      // 與城市偵測搶 CPU，使首頁可互動變慢。見 docs/reports/performance_report.md。
      // （Firestore／Storage 只在使用者操作後才存取。）
      final appCheckReady = StartupMetrics.homeInteractive
          .timeout(const Duration(seconds: 5), onTimeout: () {})
          .then((_) => _runGuarded(
                'app_check',
                () => StartupMetrics.measure(
                    'app_check', AppCheckService.activate),
              ));
      unawaited(_runGuarded('crashlytics_config', () async {
        final info = await PackageInfo.fromPlatform();
        final reporter = AppErrorHandler.reporter;
        if (reporter is CrashlyticsErrorReporter) {
          await reporter.configure(
            appVersion: info.version,
            buildNumber: info.buildNumber,
          );
        }
      }));
      // Remote Config：取得失敗時沿用 App 內預設值。
      unawaited(appCheckReady.then(
          (_) => _runGuarded('remote_config', AppRemoteConfig.initialize)));
      // 推播設定獨立處理：離線時 FCM getToken() 會丟例外，
      // 不可因此讓到站提醒與 TDX Token 自動更新一起被略過。
      unawaited(_runGuarded('fcm', () async {
        await appCheckReady;
        await requestPermission();
        await initializeNotifications();
        setupForegroundMessageHandler();
        await setupFirebaseMessaging();
      }));
    }

    unawaited(_runGuarded('secure_storage', SecureStorage.purgeLegacyApiKey));
    unawaited(
        _runGuarded('arrival_reminder', initializeArrivalReminderService));

    // TDX 改由後端代理（Token 只在伺服器上）：清掉舊版存在裝置上的 TDX Token。
    unawaited(
      _runGuarded('legacy_tdx_token', SecureStorage.purgeLegacyTdxToken),
    );

    // 首次預載資料（bus list → SQLite）：失敗不影響 App，保留本地快取。
    unawaited(_runGuarded('bootstrap', () async {
      await StartupMetrics.measure(
        'bootstrap',
        BootstrapService.instance.ensureLoaded,
      );
      bootstrapReady = true;
    }));
  }

  static Future<void> _runGuarded(
    String name,
    Future<void> Function() action,
  ) async {
    try {
      AppErrorHandler.breadcrumb('init $name');
      await action();
    } catch (e, stack) {
      _log.warning('$name 初始化失敗', e, stack);
      unawaited(AppErrorHandler.recordNonFatal(e, stack,
          feature: 'startup', reason: name));
    }
  }
}

class ProviderSetup {
  static List<SingleChildWidget> getProviders(
    AppProvider appProvider, {
    CityProvider? cityProvider,
    required bool firebaseInitialized,
    // 依賴注入點：測試可替換生命週期時鐘、定位與行政區查詢。
    LifecycleCoordinator Function()? lifecycleCoordinator,
    LocationService? locationService,
    DistrictLookupService? districtLookup,
    FootprintRepository? footprintRepository,
    MileageHistoryRepository? mileageHistoryRepository,
    ApiCache? apiCache,
    CodePushController Function()? codePushController,
  }) {
    return [
      if (cityProvider != null)
        ChangeNotifierProvider.value(value: cityProvider)
      else
        ChangeNotifierProvider(create: (_) => CityProvider()),
      ChangeNotifierProvider(create: (_) => LocationProvider()),
      // 核心服務（建構子注入；測試可替換成假實作）。
      Provider<LifecycleCoordinator>(
        create: (_) => lifecycleCoordinator?.call() ?? LifecycleCoordinator(),
        dispose: (_, c) => c.dispose(),
      ),
      Provider<LocationService>(
        create: (_) => locationService ?? const GeolocatorLocationService(),
      ),
      // 回應快取（離線時顯示最後有效資料）。正式環境寫檔，測試注入記憶體版本。
      Provider<ApiCache>(create: (_) => apiCache ?? FileApiCache()),
      Provider<DistrictLookupService>(
        // 同一個約 100 m 格子不重複查詢；城市偵測與足跡打卡共用同一份結果。
        create: (_) =>
            districtLookup ??
            CachedDistrictLookupService(TdxDistrictLookupService()),
      ),
      // 城市打卡／成就（我的足跡）：App 層級單一資料入口；
      // 資料庫在第一次打卡或開啟「我的足跡」時才開啟，不影響啟動。
      Provider<FootprintRepository>(
        create: (_) => footprintRepository ?? FootprintRepository(),
        dispose: (_, repository) => repository.dispose(),
      ),
      // 捷運資料層（App 層級單一實例）：捷運頁與附近站點共用同一份目錄快取、
      // 到站看板快取與請求合併，不各自建立 API 請求或解析邏輯。
      Provider<MetroDataRepository>(
        create: (context) =>
            MetroDataRepository(cache: context.read<ApiCache>()),
      ),
      Provider<MetroStationBoardRepository>(
        create: (_) => TdxMetroStationBoardRepository(),
      ),
      Provider<CityAutoDetector>(
        lazy: false,
        create: (context) {
          final lifecycle = context.read<LifecycleCoordinator>();
          final location = context.read<LocationProvider>();
          final detector = CityAutoDetector(
            cityProvider: context.read<CityProvider>(),
            location: context.read<LocationService>(),
            districts: context.read<DistrictLookupService>(),
            // 舊頁面仍讀 LocationProvider 的座標，在這裡同步。
            onFix: (fix) => location.setLocation(fix.latitude, fix.longitude),
          );
          lifecycle.register(detector);
          return detector;
        },
      ),
      // 熱更新（Shorebird）：首頁可互動後檢查一次，回前景離開夠久再查；
      // debug／一般 flutter build 無引擎，不會發出任何請求。
      ChangeNotifierProvider<CodePushController>(
        lazy: false,
        create: (context) {
          final controller = codePushController?.call() ?? CodePushController();
          context.read<LifecycleCoordinator>().register(controller);
          if (controller.isSupported) {
            unawaited(StartupMetrics.homeInteractive
                .timeout(const Duration(seconds: 5), onTimeout: () {})
                .then((_) => controller.check()));
          }
          return controller;
        },
      ),
      // 桌面小工具（「收藏站牌」「附近最快」）：首頁可互動後同步一次，之後回前景、
      // 收藏變動、取得新位置時同步。桌面上沒有小工具時不發出網路請求。
      Provider<HomeWidgetsController>(
        lazy: false,
        create: (context) {
          final location = context.read<LocationProvider>();
          // dispose 時 context 已失效，生命週期協調器在建立時就交給 controller 保管。
          final controller = HomeWidgetsController(
            lifecycle: context.read<LifecycleCoordinator>(),
            locationChanges: location,
            readLocation: () =>
                (latitude: location.latitude, longitude: location.longitude),
          );
          unawaited(StartupMetrics.homeInteractive
              .timeout(const Duration(seconds: 5), onTimeout: () {})
              .then((_) => controller.start()));
          return controller;
        },
        dispose: (_, controller) => controller.dispose(),
      ),
      // 桌面小工具點擊：首頁可互動後開啟對應畫面（站牌到站詳情、附近分頁…）。
      Provider<WidgetLaunchRouter>(
        lazy: false,
        create: (_) => WidgetLaunchRouter(
          ready: StartupMetrics.homeInteractive,
          open: WidgetLaunchRouter.defaultOpener(
            busStopPage: (link) => BusStopInfo(link.stopName, city: link.city),
            traStationPage: (link) {
              final now = DateTime.now();
              return StationPage(
                stationName: link.stationName.isNotEmpty
                    ? link.stationName
                    : link.stationNameEn,
                stationNameEn: link.stationNameEn,
                stationID: link.stationId,
                datetime: DateTime(now.year, now.month, now.day),
              );
            },
            hsrStationPage: (link) => HsrStationPage(
              stationId: link.stationId,
              stationName: link.stationName.isNotEmpty
                  ? link.stationName
                  : link.stationNameEn,
              stationNameEn: link.stationNameEn,
            ),
            metroRoute: AppRoutes.metro,
          ),
        )..start(),
        dispose: (_, router) => router.dispose(),
      ),
      // 自動打卡：首頁可互動後開始，沿用 LocationProvider 的定位；只在前景、
      // 已有「使用 App 時」定位權限時查詢行政區（不請求權限、不用背景定位）。
      Provider<FootprintTracker>(
        lazy: false,
        create: (context) {
          final location = context.read<LocationProvider>();
          final tracker = FootprintTracker(
            locationChanges: location,
            readLocation: () =>
                (latitude: location.latitude, longitude: location.longitude),
            location: context.read<LocationService>(),
            districts: context.read<DistrictLookupService>(),
            repository: context.read<FootprintRepository>(),
            lifecycle: context.read<LifecycleCoordinator>(),
          );
          unawaited(
            StartupMetrics.homeInteractive
                .timeout(const Duration(seconds: 5), onTimeout: () {})
                .then((_) => tracker.start()),
          );
          return tracker;
        },
        dispose: (_, tracker) => tracker.dispose(),
      ),
      // 下車提醒（前景定位服務；同時只追蹤一個目的地）。
      ChangeNotifierProvider(create: (_) => AlightingReminderController()),
      ChangeNotifierProvider(create: (_) => MarkerProvider()),
      ChangeNotifierProvider(create: (_) => PolylineProvider()),
      ChangeNotifierProvider.value(value: appProvider),
      ChangeNotifierProvider(create: (_) => BusProvider()),
      ChangeNotifierProvider(create: (_) => AirportProvider()..loadAirports()),
      ChangeNotifierProvider(create: (_) => ParkingProvider()),
      ChangeNotifierProvider(create: (_) => TrafficProvider()),
      ChangeNotifierProvider(create: (_) => EvStationProvider()),
      ChangeNotifierProvider(create: (_) => WeatherProvider()),
      ChangeNotifierProvider(create: (_) => RailwayProvider()),
      ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ChangeNotifierProvider<AuthProvider>(
        lazy: false,
        create: (_) => AuthProvider(
          repository: firebaseInitialized
              ? FirebaseAuthRepository()
              : const UnavailableAuthRepository(),
        ),
      ),
      ChangeNotifierProxyProvider<AuthProvider, CloudSyncProvider>(
        create: (_) => CloudSyncProvider(),
        update: (_, auth, sync) =>
            (sync ?? CloudSyncProvider())..attachUser(auth.currentUser?.uid),
      ),
      // 足跡即時備份：登入狀態交給資料層，「同步到雲端」開啟（預設）時新打卡即時寫入
      // Firestore。只傳 uid，不在啟動時讀寫雲端。
      ProxyProvider<AuthProvider, FootprintAccount>(
        lazy: false,
        update: (context, auth, _) {
          final uid = auth.currentUser?.uid;
          context.read<FootprintRepository>().attachUser(uid);
          return FootprintAccount(uid);
        },
      ),
      // 「我的足跡」畫面狀態：延遲建立（開頁才讀資料庫），登入後依設定同步。
      ChangeNotifierProxyProvider<AuthProvider, FootprintProvider>(
        create: (context) =>
            FootprintProvider(repository: context.read<FootprintRepository>()),
        update: (_, auth, footprints) =>
            footprints!..attachUser(auth.currentUser?.uid),
      ),
      // 里程頁與歷史查詢：延遲建立（開頁才讀資料庫），登入後合併雲端紀錄。
      ChangeNotifierProxyProvider<AuthProvider, MileageHistoryProvider>(
        create: (_) => MileageHistoryProvider(
          repository: mileageHistoryRepository ?? MileageHistoryRepository(),
        ),
        update: (_, auth, mileage) =>
            mileage!..attachUser(auth.currentUser?.uid),
      ),
    ];
  }
}

class AppRoutes {
  static const String plane = "plane";
  static const String train = "train";
  static const String metro = "metro";
  static const String bus = "bus";
  static const String notification = "notification";
  static const String home = "home";
  static const String bike = "bike";
  static const String HSR = "HSR";
  static const String EVStation = "EVStation";
  static const String IntercityBus = "IntercityBus";
  static const String test = "test";
  static const String diagnostics = "/debug/diagnostics";
  static const String designSystem = "/debug/design-system";
  static const String parking = "parking";
  static const String traffic = "traffic";
  static const String ferry = "ferry";
  static const String speedometer = "speedometer";
  static const String taxi = "taxi";
  static const String authLogin = "/auth/login";
  static const String authProfile = "/auth/profile";
}

Future<void> main() async {
  StartupMetrics.markMainStart();
  WidgetsFlutterBinding.ensureInitialized();
  AppLifecycleDiagnostics.instance.initialize();
  AppLifecycleDiagnostics.instance.log('app initialization started');
  // 偏好設定讀取與 Firebase 初始化並行，縮短首幀前的等待。
  final appProviderFuture = AppProvider.load();
  final cityProviderFuture = CityProvider.load();
  await AppInitializer.initializeCritical();
  StartupMetrics.attachPerformanceTrace();
  final appProvider = await appProviderFuture;
  final cityProvider = await cityProviderFuture;

  AppLifecycleDiagnostics.instance.setProviderState('providers_ready');
  AppLifecycleDiagnostics.instance.log('app initialization completed');
  runApp(MultiProvider(
    providers: ProviderSetup.getProviders(
      appProvider,
      cityProvider: cityProvider,
      firebaseInitialized: AppInitializer.firebaseInitialized,
    ),
    child: const NavigationBarApp(),
  ));

  WidgetsBinding.instance.addPostFrameCallback((_) {
    StartupMetrics.markFirstFrame();
    unawaited(AppInitializer.initializeDeferred());
    unawaited(AnalyticsService.instance.logAppOpen());
  });
}

// 定义 SVG 资源路径的常量类
class SvgAssets {
  static const String notifications = 'assets/icons/notifications-outline.svg';
  static const String navigateOutline = 'assets/icons/navigate-outline.svg';
  static const String navigate = 'assets/icons/navigate.svg';
}

class NavigationBarApp extends StatefulWidget {
  const NavigationBarApp({super.key, this.navigatorObservers = const []});

  /// 測試掛鉤：自動化互動測試以 NavigatorObserver 追蹤頁面推入／返回。
  final List<NavigatorObserver> navigatorObservers;

  @override
  _NavigationBarAppState createState() => _NavigationBarAppState();
}

class _NavigationBarAppState extends State<NavigationBarApp>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  // 使用 SingleTickerProviderStateMixin

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final diagnostics = AppLifecycleDiagnostics.instance;
      final resumeId = diagnostics.currentResumeId;
      final sw = Stopwatch()..start();
      diagnostics.logResumeStage(resumeId, 'resume handler started');
      diagnostics.logResumeStage(resumeId, 'provider state checked');
      diagnostics.logResumeStage(resumeId, 'cache validation started');
      diagnostics.logResumeStage(resumeId, 'cache validation completed');
      // App 不再直連 MySQL：回前景時不需要重新建立資料庫連線；
      // 後端是無狀態的 HTTP 請求，各功能的 PeriodicRefresher 會自行更新資料。
      diagnostics.logResumeStage(resumeId, 'data refresh queued');
      diagnostics.logResumeStage(
        resumeId,
        'resume handler completed',
        elapsedMs: sw.elapsedMilliseconds,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
// 監聽 Provider 中的狀態
    // QA B4：只監聽主題與語系，且不在 build 內輸出 log。
    final themeMode =
        context.select<AppProvider, ThemeMode>((p) => p.themeMode);
    final locale = context.select<AppProvider, Locale?>((p) => p.locale);

    return GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: MaterialApp(
          navigatorKey: appNavigatorKey,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          // 繁中使用 zh_Hant_TW，讓內建元件顯示繁體；跟隨系統時由
          // AppLocaleResolver 決定（非中英文回退英文）。
          supportedLocales: AppLocaleResolver.supportedLocales,
          localeListResolutionCallback: AppLocaleResolver.resolve,
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,

          debugShowCheckedModeBanner: false,
          // 橫向瀏海／挖孔：左右安全區統一處理（見 HorizontalSafeArea）。
          builder: (context, child) => CodePushRestartPrompt(
            child: FootprintUnlockListener(
              child:
                  HorizontalSafeArea(child: child ?? const SizedBox.shrink()),
            ),
          ),
          navigatorObservers: [
            AppLifecycleRouteObserver(),
            AnalyticsRouteObserver(),
            ...widget.navigatorObservers,
          ],
          routes: {
            AppRoutes.plane: (BuildContext context) => (Plane()),
            AppRoutes.train: (BuildContext context) => (Train()),
            AppRoutes.metro: (BuildContext context) => MultiProvider(
                  providers: [
                    // 頁面層級只放 UI 狀態（選取系統、搜尋、路線規劃）；
                    // 資料層（MetroDataRepository、MetroStationBoardRepository）為 App 層級共用。
                    ChangeNotifierProvider(
                        create: (ctx) => MetroProvider(
                            repository: ctx.read<MetroDataRepository>())),
                    ChangeNotifierProvider(
                        create: (ctx) => MetroNearbyViewModel(
                            location: ctx.read<LocationService>())),
                  ],
                  child: const Metro(),
                ),
            AppRoutes.bus: (BuildContext context) => (const Bus()),
            AppRoutes.notification: (BuildContext context) =>
                (NotificationPage()),
            AppRoutes.home: (BuildContext context) => (Home()),
            // AppRoutes.bike: (BuildContext context) => (Bike()),
            AppRoutes.HSR: (BuildContext context) => (HSR()),
            AppRoutes.EVStation: (BuildContext context) => (EVStation()),
            AppRoutes.IntercityBus: (BuildContext context) => (IntercityBus()),
            // QA B17：測試頁只在 Debug build 註冊。
            if (kDebugMode)
              AppRoutes.test: (BuildContext context) => (MetroMapScreen()),
            if (kDebugMode)
              AppRoutes.designSystem: (BuildContext context) =>
                  const DesignSystemGallery(),
            if (AppDiagnostics.enabled)
              AppRoutes.diagnostics: (BuildContext context) =>
                  const DiagnosticsPage(),
            AppRoutes.parking: (BuildContext context) => (Parking()),
            AppRoutes.traffic: (BuildContext context) => (Traffic()),
            AppRoutes.ferry: (BuildContext context) => ChangeNotifierProvider(
                  create: (_) => FerryProvider(),
                  child: const FerryPage(),
                ),
            AppRoutes.speedometer: (BuildContext context) => (Speedometer()),
            AppRoutes.taxi: (BuildContext context) => ChangeNotifierProvider(
                  create: (_) => TaxiProvider(),
                  child: const TaxiPage(),
                ),
            AppRoutes.authLogin: (BuildContext context) => const LoginPage(),
            AppRoutes.authProfile: (BuildContext context) =>
                const ProfilePage(),
          },
          theme: AppThemes.lightTheme,
          darkTheme: AppThemes.darkTheme,
          themeMode: themeMode,
          // null = 跟隨系統語言
          locale: locale,
          home: const StartupGate(home: TaiwanPass()),
        ));
  }
}

class TaiwanPass extends StatefulWidget {
  const TaiwanPass({super.key});

  @override
  State<TaiwanPass> createState() => _TaiwanPassState();
}

class _TaiwanPassState extends State<TaiwanPass> {
  int currentPageIndex = 0;

  /// 底部分頁的 Analytics 畫面代碼（順序同導覽列）。
  static const _tabScreenNames = ['home', 'commute', 'nearby', 'profile'];
  String? selectedRegion;
  final PageController _pageController = PageController(); // 控制 PageView
  // QA C4：縣市清單由 TaiwanCity 產生（id 為中文名稱，與 CityProvider 一致）。
  List<CityItem> get regions {
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    return [
      for (final city in TaiwanCity.all)
        CityItem(
            name: isEnglish ? city.cityNameEn : city.cityNameZh,
            id: city.cityNameZh),
    ];
  }

  /// 啟動後偵測一次城市（規則見 CitySelectionPolicy；不阻塞首頁）。
  Future<void> _detectCityOnStartup() async {
    final outcome =
        await context.read<CityAutoDetector>().detect(requestPermission: true);
    if (outcome.switched) {
      unawaited(AnalyticsService.instance.logCitySelection(
          city: outcome.detectedCity!.cityCode, source: 'gps'));
      unawaited(
          AppErrorHandler.setContext(city: outcome.detectedCity!.tdxCityName));
    }
  }

  @override
  void initState() {
    super.initState();
    final city = Provider.of<CityProvider>(context, listen: false).city;
    unawaited(AppErrorHandler.setContext(city: city, feature: 'home'));

    // 首頁先顯示，再背景取得定位（不阻塞首頁互動）。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      StartupMetrics.markHomeVisible();
      if (!mounted) return;
      unawaited(_detectCityOnStartup().catchError((Object e, StackTrace st) {
        unawaited(AppErrorHandler.recordNonFatal(e, st, feature: 'location'));
      }).whenComplete(StartupMetrics.markHomeInteractive));
    });

    appHomeTabRequest.addListener(_onHomeTabRequest);

    unawaited(Future<void>(ScheduleService.instance.initDatabase).catchError(
        (Object e, StackTrace st) =>
            AppErrorHandler.recordNonFatal(e, st, feature: 'schedule_db')));
  }

  /// 桌面小工具等外部入口要求切換分頁（見 [appHomeTabRequest]）。
  void _onHomeTabRequest() {
    final tab = appHomeTabRequest.value;
    if (tab == null || !mounted) return;
    appHomeTabRequest.value = null;
    _logTabScreen(tab.index);
    if (_pageController.hasClients) _pageController.jumpToPage(tab.index);
    setState(() => currentPageIndex = tab.index);
  }

  void _logTabScreen(int index) {
    if (index == currentPageIndex) return;
    unawaited(AnalyticsService.instance.logScreenView(_tabScreenNames[index]));
  }

  @override
  void dispose() {
    appHomeTabRequest.removeListener(_onHomeTabRequest);
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return Home();
      case 1:
        return Commute();
      case 2:
        return const NearbyStationsPage();
      case 3:
        return InfoPages();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    // QA B4：城市變更只重建城市選擇器，不重建整個首頁殼（PageView 與地圖）。
    final cityProvider = Provider.of<CityProvider>(context, listen: false);
    final colorScheme = Theme.of(context).colorScheme;
    final regionItems = regions;

    return Scaffold(
      appBar: AppCustomBar(
        titleWidget: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            AppLocalizations.of(context)!.text_220,
            maxLines: 1,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: colorScheme.primary,
              letterSpacing: -0.5,
            ),
          ),
        ),
        centerTitle: false,
        actions: [
          Selector<CityProvider, String>(
            selector: (_, p) => p.city,
            builder: (context, currentCity, _) {
              final selectedCity =
                  regionItems.any((region) => region.id == currentCity)
                      ? currentCity
                      : null;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedCity,
                        hint: Row(
                          children: [
                            Icon(Icons.location_on_rounded,
                                size: 18,
                                color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: 8),
                            Text(
                              AppLocalizations.of(context)!.text_221,
                              style: TextStyle(
                                fontSize: 14,
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        icon: Icon(Icons.arrow_drop_down_rounded,
                            size: 22,
                            color: Theme.of(context).colorScheme.primary),
                        dropdownColor: colorScheme.surfaceContainer,
                        elevation: 8,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        menuMaxHeight: 300,
                        onChanged: (String? newValue) {
                          if (newValue == null) return;
                          unawaited(cityProvider.setCity(newValue));
                          final code =
                              TaiwanCity.tryParse(newValue)?.tdxCityName;
                          if (code != null) {
                            unawaited(AnalyticsService.instance
                                .logCitySelection(
                                    city: code, source: 'home_selector'));
                            unawaited(AppErrorHandler.setContext(city: code));
                          }
                        },
                        selectedItemBuilder: (BuildContext context) {
                          return regionItems.map<Widget>((CityItem region) {
                            return Container(
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  Icon(Icons.location_on_rounded,
                                      size: 16,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary),
                                  const SizedBox(width: 6),
                                  Text(
                                    region.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList();
                        },
                        items: regionItems
                            .map<DropdownMenuItem<String>>((CityItem region) {
                          final isSelected = cityProvider.city == region.id;
                          return DropdownMenuItem<String>(
                            value: region.id,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colorScheme.primaryContainer
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Theme.of(context)
                                              .colorScheme
                                              .primary
                                          : colorScheme.outline,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      region.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                            : colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: colorScheme.primary,
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.pushNamed(context, "notification");
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  child: SvgPicture.asset(
                    SvgAssets.notifications,
                    width: 20,
                    height: 20,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildNavigationBar(),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: PageView.builder(
          physics: const NeverScrollableScrollPhysics(), // 禁用 PageView 的滑动手势
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              currentPageIndex = index;
            });
          },
          itemCount: 4,
          itemBuilder: (context, index) => _buildPage(index),
        ),
      ),
    );
  }

  /// 底部主導覽：設計系統 [AppNavigationBar]（高 64、標籤常駐、指示器
  /// primaryContainer、動畫走 `AppMotion.of`）。取代原本的 SVG 圖示＋漸層
  /// ShaderMask＋彈跳動畫＋毛玻璃自製導覽列。
  Widget _buildNavigationBar() {
    final l10n = AppLocalizations.of(context)!;
    return AppNavigationBar(
      selectedIndex: currentPageIndex,
      onSelected: (index) {
        // 只記錄目的分頁：animateToPage 會經過中間分頁並觸發 onPageChanged。
        _logTabScreen(index);
        final duration = AppMotion.of(context, AppMotion.normal);
        // 減少動態時直接跳頁（animateToPage 不接受 0 長度動畫，Debug 會 assert）。
        if (duration == Duration.zero) {
          _pageController.jumpToPage(index);
        } else {
          _pageController.animateToPage(
            index,
            duration: duration,
            curve: AppMotion.standard,
          );
        }
      },
      items: [
        AppNavigationItem(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          label: l10n.text_222,
        ),
        AppNavigationItem(
          icon: Icons.commute_outlined,
          selectedIcon: Icons.commute_rounded,
          label: l10n.text_223,
        ),
        AppNavigationItem(
          icon: Icons.directions_bus_outlined,
          selectedIcon: Icons.directions_bus_rounded,
          label: l10n.text_29,
        ),
        AppNavigationItem(
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: l10n.text_224,
        ),
      ],
    );
  }

  void hideKeyboard(BuildContext context) {
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }
}

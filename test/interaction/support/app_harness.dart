// 以與正式 main() 相同的 Provider 組合啟動 App，但：
//   - 不初始化 Firebase（AuthProvider 使用 UnavailableAuthRepository）。
//   - 不執行 initializeDeferred（FCM、Token 自動更新、bootstrap 網路預載）。
//   - 所有平台外掛、HTTP、Socket 皆已隔離（見 platform_fakes / network_isolation）。
import 'package:com.rsmn574.app/const/regular_class.dart';
import 'package:com.rsmn574.app/database/sql/app_database.dart';
import 'package:com.rsmn574.app/main.dart';
import 'package:com.rsmn574.app/models/bus_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:com.rsmn574.app/core/cache/api_cache.dart';
import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:com.rsmn574.app/features/footprint/data/services/footprint_settings_store.dart';

import 'crawler.dart';
import 'test_clock.dart';
import 'fixtures.dart';
import 'platform_fakes.dart';

bool _seeded = false;

/// 手機尺寸（Pixel 7 等級）。
const Size kPhoneSize = Size(1080, 2400);
const double kPhoneDpr = 2.75;

/// 響應式掃描的裝置設定（尺寸與安全區皆為邏輯像素）。
class TestViewport {
  const TestViewport(this.name, this.size,
      {this.dpr = 3, this.padding = EdgeInsets.zero, this.textScale = 1});
  final String name;
  final Size size;
  final double dpr;
  final EdgeInsets padding;
  final double textScale;
  @override
  String toString() => name;
}

Future<RouteTracker> launchApp(
  WidgetTester tester, {
  bool onboardingCompleted = true,
  String city = '臺中市',
  // 預設繁中（主要使用者語系）；英文由 CRAWL_LANGUAGE=en 另跑一輪。
  String language =
      const String.fromEnvironment('CRAWL_LANGUAGE', defaultValue: 'zh'),
  Map<String, Object> prefs = const {},
  // false：不等待啟動完成（用來觀察 Splash）。
  bool settle = true,
  // 響應式掃描用：邏輯尺寸、系統安全區（瀏海／手勢列，邏輯像素）、系統字級。
  TestViewport? viewport,
}) async {
  // 主機端模擬手機尺寸；實機使用真實螢幕。
  if (tester.binding is! LiveTestWidgetsFlutterBinding) {
    final v = viewport;
    if (v == null) {
      tester.view.physicalSize = kPhoneSize;
      tester.view.devicePixelRatio = kPhoneDpr;
    } else {
      tester.view.devicePixelRatio = v.dpr;
      tester.view.physicalSize = v.size * v.dpr;
      final pad = FakeViewPadding(
        left: v.padding.left * v.dpr,
        top: v.padding.top * v.dpr,
        right: v.padding.right * v.dpr,
        bottom: v.padding.bottom * v.dpr,
      );
      tester.view.padding = pad;
      tester.view.viewPadding = pad;
      tester.platformDispatcher.textScaleFactorTestValue = v.textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    addTearDown(tester.view.reset);
  }

  TestClock.instance.reset();
  await PlatformFakes.install(
    onboardingCompleted: onboardingCompleted,
    prefs: {
      CityProvider.prefsKey: city,
      AppProvider.languageKey: language,
      // 自動打卡的提示列會蓋住其他情境要點的按鈕；需要時由 prefs 開啟
      // （test/features/footprint/footprint_startup_test.dart）。
      FootprintSettingsStore.autoCheckInKey: false,
      ...prefs,
    },
  );
  // 種子資料：公車路線快取（正式環境由 MySQL bootstrap 寫入；測試中 MySQL 被阻擋，
  // BusRepository 會退回讀本地資料庫）。
  if (PlatformFakes.usingRealSqlite && !_seeded) {
    _seeded = true;
    await BusRouteDb.instance.replaceCity('Taichung', [
      for (final r in kBusRoutesSeed) BusRoute.fromJson(r),
    ]);
  }
  final appProvider = await AppProvider.load();
  final cityProvider = await CityProvider.load();
  final tracker = RouteTracker();

  await tester.pumpWidget(MultiProvider(
    providers: ProviderSetup.getProviders(
      appProvider,
      cityProvider: cityProvider,
      firebaseInitialized: false,
      lifecycleCoordinator: () =>
          LifecycleCoordinator(clock: TestClock.instance.now),
      // 檔案快取的非同步 I/O 在 fake async 中不會完成，改用記憶體快取。
      apiCache: MemoryApiCache(),
    ),
    child: NavigationBarApp(navigatorObservers: [tracker]),
  ));
  if (!settle) return tracker;
  // 啟動畫面 → 首頁
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return tracker;
}

/// 結束時卸載 widget 樹，讓頁面 dispose 並取消計時器。
Future<void> shutdownApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

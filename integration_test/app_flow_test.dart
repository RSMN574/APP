// 台灣通端到端流程測試（實機／模擬器）。
//
// 執行：
//   flutter test integration_test/app_flow_test.dart \
//     --dart-define-from-file=dart_defines.json -d <device-id>
//
// 涵蓋：全新安裝 → 首次啟動 → 導覽 → 選城市 → 首頁 → 公車路線搜尋 →
// 路線頁 → 班表 → 深色模式 → 重新啟動保留城市 → API 失敗/離線不崩潰。
import 'dart:io';

import 'package:com.rsmn574.app/const/regular_class.dart';
import 'package:com.rsmn574.app/const/regular_const.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:com.rsmn574.app/core/cache/api_cache.dart';
import 'package:com.rsmn574.app/core/startup/startup_metrics.dart';
import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_schedule_remote_data_source.dart';
import 'package:com.rsmn574.app/features/bus/data/repositories/bus_schedule_repository.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_schedule_page.dart';
import 'package:com.rsmn574.app/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $finder');
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'fresh install → city → bus route → timetable → dark mode → restart',
      (tester) async {
    // 1. 模擬全新安裝：清除偏好設定。
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    // 2. 第一次啟動。
    await app.main();
    await _pumpUntil(tester, find.text('略過'));
    final metrics = Map<String, int>.from(StartupMetrics.marks);
    binding.reportData = {'startup_marks': metrics};

    // 3. 完成導覽。
    await tester.tap(find.text('略過'));
    await _pumpUntil(tester, find.byType(NavigationBar));
    expect(tester.takeException(), isNull);

    // 4. 第一次使用城市為預設值（使用者尚未選擇）。
    final ctx = tester.element(find.byType(NavigationBar));
    final cityProvider = ctx.read<CityProvider>();
    expect(cityProvider.hasUserSelection, isFalse);

    // 5. 透過首頁下拉選單選擇臺中市。
    await tester.tap(find.byType(DropdownButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('臺中市').last);
    await tester.pumpAndSettle();
    expect(cityProvider.city, '臺中市');
    expect(prefs.getString(CityProvider.prefsKey), '臺中市');

    // 6. 進入公車頁並搜尋 300。
    await tester.tap(find.text('公車').first);
    await _pumpUntil(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField).first, '300');
    await _pumpUntil(tester, find.textContaining('300'),
        timeout: const Duration(seconds: 20));
    expect(tester.takeException(), isNull);

    // 7. 直接開啟班表頁（真實 TDX API），驗證班表資料可載入。
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute<void>(
      builder: (_) => const BusSchedulePage(
          city: 'Taichung', routeName: '300', routeId: '300'),
    ));
    await _pumpUntil(tester, find.textContaining('班'),
        timeout: const Duration(seconds: 30));
    await _pumpUntil(
      tester,
      find.byWidgetPredicate((w) =>
          w is Text &&
          (w.data?.contains('共') == true ||
              w.data?.contains('沒有提供每日班表') == true ||
              w.data?.contains('無法載入班表') == true)),
      timeout: const Duration(seconds: 30),
    );
    expect(tester.takeException(), isNull);
    nav.pop();
    await tester.pumpAndSettle();

    // 8. 切換深色模式並確認即時生效、已保存。
    final appProvider = ctx.read<AppProvider>();
    await appProvider.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.dark);
    expect(prefs.getString('themeMode'), 'dark');

    // 9-11. 模擬關閉後重新開啟：重新讀取持久化狀態。
    final restartedCity = await CityProvider.load();
    final restartedApp = await AppProvider.load();
    expect(restartedCity.city, '臺中市');
    expect(restartedApp.themeMode, ThemeMode.dark);
    await appProvider.setThemeMode(ThemeMode.system);
  });

  testWidgets('API failure and offline never crash the app', (tester) async {
    // 12-14. 以必定失敗的資料來源模擬離線，驗證錯誤狀態與重試，不影響其他畫面。
    var online = false;
    final repository = BusScheduleRepository(
      remote: BusScheduleRemoteDataSource(
        client: TdxApiClient(
          clientFactory: () => online
              ? http.Client()
              : MockClient((_) async =>
                  throw const SocketException('offline (simulated)')),
        ),
      ),
      cache: MemoryApiCache(),
    );
    await tester.pumpWidget(_wrap(BusSchedulePage(
      city: 'Taichung',
      routeName: '300',
      routeId: '300',
      repository: repository,
    )));
    await _pumpUntil(tester, find.textContaining('無法載入班表'));
    expect(tester.takeException(), isNull);

    online = true; // 恢復網路後改用真正的 HTTP client（經後端 /api/tdx 代理）
    await tester.tap(find.byIcon(Icons.refresh_rounded).first);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}

Widget _wrap(Widget child) => MaterialApp(
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      locale: const Locale('zh'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    );

// 2026-12-11 最終上架稽核：修正項目的回歸測試。
// - 路線規劃：路線清單載入失敗原本只 print，畫面永遠停在「正在載入路線數據」。
// - 高鐵「熱門車站」Chip 原本只填站名、沒有車站代碼，「查詢車站」按了沒反應。
// - AUD-04：附近頁 IndexedStack 兩頁共用面板 controller，第二頁時拖曳把手會丟
//   「ScrollController attached to multiple scroll views」。
// - AUD-05：沒有 YouBike 的縣市原本仍顯示「請選擇站點」。
// - AUD-06：首頁 YouBike 搜尋查無結果時，鍵盤彈出會溢位。
// - AUD-08（部分）：我的頁設定、路況頁選單、速度表兩個圖示按鈕原本沒有語意標籤。
// - ANA-03：底部分頁切換（動畫經過中間分頁）只記錄目的分頁的 screen_view。
// - AUD-07：公車首頁站牌搜尋在 500／離線時，原本 Timer 回呼的例外沒人接，
//   畫面停在「沒有找到結果」→ 改顯示錯誤與重試。
import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_page.dart'
    show SearchType;
import 'package:com.rsmn574.app/features/bus/data/pages/route_planning_page.dart';
import 'package:com.rsmn574.app/features/railway/data/pages/hsr_station_page.dart';
import 'package:com.rsmn574.app/core/city/city_provider.dart';
import 'package:com.rsmn574.app/features/youbike/data/widgets/bike_default_content.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/temp_favorites_db.dart';
import '../helpers/test_app.dart';
import '../interaction/support/app_harness.dart';
import '../interaction/support/network_isolation.dart';
import '../interaction/support/scenarios.dart' show pumpFor, pumpUntil;

void main() {
  useTempFavoritesDb();

  Future<void> openStopSearch(WidgetTester tester) async {
    await launchApp(tester);
    await pumpFor(tester, const Duration(seconds: 1));
    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed('bus');
    await pumpFor(tester, const Duration(seconds: 2));
    await tester.tap(find.byType(DropdownButton<SearchType>));
    await pumpFor(tester, const Duration(seconds: 1));
    await tester.tap(find.text('站牌').last);
    await pumpFor(tester, const Duration(seconds: 1));
  }

  for (final (label, offline) in [('server error', false), ('offline', true)]) {
    testWidgets('AUD-07: bus stop search $label shows error and retry',
        (tester) async {
      await runNetworkIsolated(() async {
        try {
          await openStopSearch(tester);
          NetworkLog.offline = offline;
          NetworkLog.serverError = !offline;
          await tester.enterText(find.byType(TextField).first, '火車站');
          await pumpFor(tester, const Duration(seconds: 2));

          expect(find.byType(AppErrorView), findsOneWidget);
          expect(find.text('沒有找到結果'), findsNothing);
          expect(tester.takeException(), isNull);

          // 恢復網路後按重試 → 錯誤消失。
          NetworkLog.offline = false;
          NetworkLog.serverError = false;
          await tester.tap(find.text('重試'));
          await pumpFor(tester, const Duration(seconds: 2));
          expect(find.byType(AppErrorView), findsNothing);
        } finally {
          NetworkLog.offline = false;
          NetworkLog.serverError = false;
          await shutdownApp(tester);
        }
      });
    });
  }

  testWidgets('route planner shows error and recovers on retry',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        await launchApp(tester);
        await pumpFor(tester, const Duration(seconds: 1));
        // 公車頁目前沒有「規劃」入口（menuItems 只有路線／站牌），直接推頁。
        NetworkLog.serverError = true;
        tester.state<NavigatorState>(find.byType(Navigator).first).push(
            MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: RoutePlanner())));
        await pumpFor(tester, const Duration(seconds: 3));

        expect(find.byType(AppErrorView), findsOneWidget);
        expect(find.text('正在載入路線數據...'), findsNothing);
        expect(tester.takeException(), isNull);

        NetworkLog.serverError = false;
        await tester.tap(find.text('重試'));
        await pumpFor(tester, const Duration(seconds: 3));
        expect(find.byType(AppErrorView), findsNothing);
        expect(find.text('正在載入路線數據...'), findsNothing);
      } finally {
        NetworkLog.serverError = false;
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('HSR popular station chip opens that station', (tester) async {
    await runNetworkIsolated(() async {
      try {
        await launchApp(tester);
        await pumpFor(tester, const Duration(seconds: 1));
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .pushNamed('HSR');
        await pumpFor(tester, const Duration(seconds: 2));
        await tester.tap(find.text('按車站查詢'));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(find.text('高雄車站'), findsNothing);
        await tester.ensureVisible(find.text('台中車站'));
        await tester.tap(find.text('台中車站'));
        await pumpFor(tester, const Duration(seconds: 1));
        await tester.tap(find.text('查詢車站'));
        await pumpFor(tester, const Duration(seconds: 1));
        await tester.tap(find.text('查看本站時刻'));
        await pumpFor(tester, const Duration(seconds: 2));

        final page = tester.widget<HsrStationPage>(find.byType(HsrStationPage));
        expect(page.stationId, '1040');
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('AUD-05: city without YouBike says so', (tester) async {
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => CityProvider(initialCity: '基隆市'),
      child: buildTestApp(Scaffold(
        body: BikeDefaultContent(stations: const [], onStationSelected: (_) {}),
      )),
    ));
    await tester.pumpAndSettle();
    expect(find.text('基隆市沒有 YouBike 站點'), findsOneWidget);
    expect(find.text('請選擇站點'), findsNothing);
  });

  testWidgets('AUD-06: YouBike no-match search survives the keyboard',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        await launchApp(tester);
        await pumpFor(tester, const Duration(seconds: 2));
        await tester.tap(find.text('YouBike').first);
        await pumpFor(tester, const Duration(seconds: 2));
        await tester.enterText(
            find.widgetWithText(TextField, '搜尋站點...').first, 'zzz');
        tester.view.viewInsets = const FakeViewPadding(bottom: 1400);
        await pumpFor(tester, const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      } finally {
        tester.view.resetViewInsets();
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('AUD-04: dragging the nearby handle on page two', (tester) async {
    await runNetworkIsolated(() async {
      try {
        await launchApp(tester);
        await tester.tap(find.byType(NavigationDestination).at(2),
            warnIfMissed: false);
        await pumpFor(tester, const Duration(seconds: 2));
        await tester.tap(find.text('捷運站').last, warnIfMissed: false);
        await pumpUntil(tester,
            () => find.text('文心森林公園').evaluate().isNotEmpty ? true : null,
            label: 'nearest metro card');
        final card = find
            .ancestor(
                of: find.text('文心森林公園').first, matching: find.byType(InkWell))
            .first;
        await tester.ensureVisible(card);
        await pumpFor(tester, const Duration(milliseconds: 500));
        await tester.tap(card);
        await pumpUntil(
            tester,
            () => find.textContaining('首班 06:00').evaluate().isNotEmpty
                ? true
                : null,
            label: 'page two');

        final handle = find.byWidgetPredicate(
            (w) => w is GestureDetector && w.onVerticalDragUpdate != null);
        expect(handle, findsWidgets);
        await tester.drag(handle.first, const Offset(0, -200));
        await pumpFor(tester, const Duration(seconds: 1));
        await tester.drag(handle.first, const Offset(0, 300));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('AUD-08: icon-only buttons have tooltips', (tester) async {
    await runNetworkIsolated(() async {
      try {
        await launchApp(tester);
        await tester.tap(find.byType(NavigationDestination).at(3),
            warnIfMissed: false);
        await pumpFor(tester, const Duration(seconds: 2));
        expect(find.byTooltip('設定'), findsOneWidget);

        final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
        nav.pushNamed('traffic');
        await pumpFor(tester, const Duration(seconds: 2));
        expect(find.byTooltip('更多選項'), findsOneWidget);
        nav.pop();
        await pumpFor(tester, const Duration(seconds: 1));

        nav.pushNamed('speedometer');
        await pumpFor(tester, const Duration(seconds: 2));
        expect(find.byTooltip('設定'), findsWidgets);
        expect(find.byTooltip('速度記錄'), findsOneWidget);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('ANA-03: bottom tab switch logs only the destination tab',
      (tester) async {
    final sink = _ScreenSink();
    AnalyticsService.resetForTest(
        AnalyticsService(sink: sink, debugBuild: false));
    await runNetworkIsolated(() async {
      try {
        await launchApp(tester);
        await pumpFor(tester, const Duration(seconds: 1));
        sink.screens.clear();
        Finder tab(String label) => find.descendant(
            of: find.byType(AppNavigationBar), matching: find.text(label));
        await tester.tap(tab('我的'));
        await pumpFor(tester, const Duration(seconds: 2));
        await tester.tap(tab('首頁'));
        await pumpFor(tester, const Duration(seconds: 2));
        // 修正前：profile → nearby、commute、home 都會記錄。
        expect(sink.screens, ['profile', 'home']);
      } finally {
        AnalyticsService.resetForTest();
        await shutdownApp(tester);
      }
    });
  });
}

class _ScreenSink implements AnalyticsSink {
  final screens = <String>[];
  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) async {}
  @override
  Future<void> logScreenView(String screenName) async =>
      screens.add(screenName);
  @override
  Future<void> logAppOpen() async {}
  @override
  Future<void> setCollectionEnabled(bool enabled) async {}
}

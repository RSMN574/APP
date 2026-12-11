// 第三十一批：既有頁面改用設計系統元件後的行為。
//
// - 導覽頁、首頁交通入口：AppPageIndicator（朗讀頁碼；減少動態時換頁不拋例外）
// - 車站收藏鈕：AppFavoriteButton（車站專用提示文字、收藏後實心愛心）
// - 通勤頁頂部：AppTabBar 與 PageView 雙向同步
import 'package:com.rsmn574.app/core/transit/favorite_station_mode.dart';
import 'package:com.rsmn574.app/core/widgets/favorite_station_button.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/features/home/data/widgets/transport_grid.dart';
import 'package:com.rsmn574.app/features/startup/data/pages/onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/temp_favorites_db.dart';
import '../helpers/test_app.dart';
import '../interaction/support/app_harness.dart';
import '../interaction/support/network_isolation.dart';
import '../interaction/support/scenarios.dart' show pumpFor, pumpUntil;

void main() {
  useTempFavoritesDb();

  group('OnboardingPage', () {
    for (final reduceMotion in [false, true]) {
      testWidgets('page indicator follows Next (reduceMotion: $reduceMotion)',
          (tester) async {
        final handle = tester.ensureSemantics();
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: reduceMotion);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester
            .pumpWidget(buildTestApp(OnboardingPage(onCompleted: () async {})));
        await tester.pumpAndSettle();
        final indicator =
            tester.widget<AppPageIndicator>(find.byType(AppPageIndicator));
        expect(indicator.index, 0);
        expect(indicator.activeColor, isNotNull,
            reason: 'onboarding keeps the per-page accent colour');
        expect(find.bySemanticsLabel('第 1 頁，共 4 頁'), findsOneWidget);
        // 減少動態時以 jumpToPage 換頁（animateToPage 長度 0 會觸發 assert）。
        await tester.tap(find.text('下一步'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
            tester
                .widget<AppPageIndicator>(find.byType(AppPageIndicator))
                .index,
            1);
        expect(find.bySemanticsLabel('第 2 頁，共 4 頁'), findsOneWidget);
        handle.dispose();
      });
    }
  });

  testWidgets('TransportGrid: tapping a page dot switches the page',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
        buildTestApp(Scaffold(body: TransportGrid(onClick: (_) {}))));
    await tester.pumpAndSettle();
    final indicator = find.byType(AppPageIndicator);
    expect(indicator, findsOneWidget);
    final count = tester.widget<AppPageIndicator>(indicator).count;
    expect(count, greaterThan(1));
    final dots = find.descendant(
        of: indicator, matching: find.byType(AnimatedContainer));
    await tester.tap(dots.last);
    await tester.pumpAndSettle();
    expect(tester.widget<AppPageIndicator>(indicator).index, count - 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FavoriteStationButton uses AppFavoriteButton with station copy',
      (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(buildTestApp(const Scaffold(
        body: Center(
          child: FavoriteStationButton(
            mode: FavoriteStationMode.thsr,
            stationId: '1040',
            nameZh: '台中',
            nameEn: 'Taichung',
          ),
        ),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    expect(find.byType(AppFavoriteButton), findsOneWidget);
    expect(find.byTooltip('加入收藏'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.byType(IconButton));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(find.byTooltip('取消收藏'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    // 清掉：取消收藏，避免影響同一資料庫的其他測試。
    await tester.runAsync(() async {
      await tester.tap(find.byType(IconButton));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(find.byTooltip('加入收藏'), findsOneWidget);
  });

  testWidgets('Commute: AppTabBar and PageView stay in sync', (tester) async {
    await runNetworkIsolated(() async {
      try {
        await launchApp(tester);
        await tester.tap(find.byType(NavigationDestination).at(1),
            warnIfMissed: false);
        await pumpUntil(tester,
            () => find.byType(AppTabBar).evaluate().isNotEmpty ? true : null,
            label: 'commute tabs');
        TabController controller() =>
            tester.widget<TabBar>(find.byType(TabBar).first).controller!;
        expect(controller().index, 0);
        // 等主導覽換頁動畫結束再點分頁。
        await pumpFor(tester, const Duration(seconds: 2));
        await tester.tap(find.text('旅行'));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(controller().index, 1);
        // 反向：滑動 PageView 回第一頁，分頁跟著切換。
        final pageView = find.byType(PageView).last;
        await tester.fling(pageView, const Offset(400, 0), 1000);
        await pumpFor(tester, const Duration(seconds: 1));
        expect(controller().index, 0);
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  }, timeout: const Timeout(Duration(minutes: 3)));
}

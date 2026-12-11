// 第三十二批：既有頁面改用設計系統元件（第二輪）。
//
// - 高鐵座位徽章 SeatStatusBadge → AppBadge（朗讀帶上座位狀態）
// - 會員錯誤橫幅 AuthErrorBanner → AppBanner(danger)
// - 充電站詳情接頭卡 ExpansionTile → AppExpansionTile(titleBadge, details)
// - 主導覽列（SVG＋漸層＋彈跳）→ AppNavigationBar
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/features/auth/data/model/auth_failure.dart';
import 'package:com.rsmn574.app/features/auth/data/widgets/auth_error_banner.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/pages/ev_station_page.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/repositories/ev_station_repository.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/state/ev_station_provider.dart';
import 'package:com.rsmn574.app/features/railway/data/widgets/seat_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/test_app.dart';
import '../interaction/support/app_harness.dart';
import '../interaction/support/network_isolation.dart';
import '../interaction/support/scenarios.dart' show pumpFor, pumpUntil;

/// 充電站資料：兩個接頭類型（CCS2 可用、CHAdeMO 維護中）。
class _FakeEvRepository extends EvStationRepository {
  const _FakeEvRepository();

  @override
  Future<List<Map<String, dynamic>>> chargingPoints(
          String tdxCity, String stationId) async =>
      [
        {
          'ChargingPointID': 'CP-01',
          'ChargingRate': '120',
          'Floor': 'B2',
          'Connectors': [
            {'Type': '5', 'Quantity': 2},
          ],
        },
        {
          'ChargingPointID': 'CP-02',
          'ChargingRate': '50',
          'Floor': '1F',
          'Connectors': [
            {'Type': '3', 'Quantity': 1},
          ],
        },
      ];

  @override
  Future<List<dynamic>> connectorLiveStatus(
          String tdxCity, String stationId) async =>
      [
        {'ConnectorType': '5', 'ConnectorStatus': 1},
        {'ConnectorType': '3', 'ConnectorStatus': 3},
      ];
}

void main() {
  group('SeatStatusBadge → AppBadge', () {
    final cases = <(bool?, bool, AppTone, String)>[
      (true, false, AppTone.success, '標準座艙：有座'),
      (false, false, AppTone.danger, '標準座艙：無座'),
      (null, false, AppTone.neutral, '標準座艙：未知'),
      (null, true, AppTone.neutral, '標準座艙：載入中…'),
    ];
    for (final (hasSeat, loading, tone, semantics) in cases) {
      testWidgets('hasSeat=$hasSeat loading=$loading', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildTestApp(Scaffold(
          body: Center(
            child: SeatStatusBadge(
              label: '標準座艙',
              hasSeat: hasSeat,
              isLoading: loading,
            ),
          ),
        )));
        final badge = tester.widget<AppBadge>(find.byType(AppBadge));
        expect(badge.tone, tone);
        // 原本只朗讀座艙名稱，聽不出有沒有位子。
        expect(find.bySemanticsLabel(semantics), findsOneWidget);
        handle.dispose();
      });
    }
  });

  testWidgets('AuthErrorBanner → AppBanner(danger) with live region',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(const Scaffold(
      body: AuthErrorBanner(error: AuthFailureCode.networkRequestFailed),
    )));
    final banner = tester.widget<AppBanner>(find.byType(AppBanner));
    expect(banner.tone, AppTone.danger);
    expect(banner.message, isNotEmpty);
    expect(find.text(banner.message), findsOneWidget);
    expect(find.byIcon(AppTone.danger.icon), findsOneWidget);
    // 錯誤出現時螢幕閱讀器自動朗讀（liveRegion）。
    expect(
        find.descendant(
            of: find.byType(AppBanner),
            matching: find.byWidgetPredicate(
                (w) => w is Semantics && w.properties.liveRegion == true)),
        findsOneWidget);
    handle.dispose();
  });

  group('StationDetailPage connector cards → AppExpansionTile', () {
    Widget page(Locale locale) => ChangeNotifierProvider(
          create: (_) =>
              EvStationProvider(repository: const _FakeEvRepository()),
          child: buildTestApp(
            const StationDetailPage(station: {
              'StationID': 'EV-TEST',
              'StationNameZh_tw': '測試充電站',
              EvStationRepository.cityKey: 'Taichung',
            }),
            locale: locale,
          ),
        );

    for (final width in const [320.0, 360.0]) {
      for (final locale in const [zhTW, en]) {
        testWidgets('${width.toInt()}dp $locale ×1.3: status badge, expand',
            (tester) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);

          await tester.pumpWidget(page(locale));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          expect(find.byType(AppExpansionTile), findsNWidgets(2));
          final badges = tester
              .widgetList<AppBadge>(find.byType(AppBadge))
              .map((b) => b.tone)
              .toList();
          // 每張卡：狀態（可用／維護中）＋樓層（info）＋接口數（success）。
          expect(badges.where((t) => t == AppTone.danger), hasLength(1));
          expect(badges.where((t) => t == AppTone.info), hasLength(2));

          // 展開第一張：分佈位置出現；預設箭頭（會旋轉）取代原本的靜態圖示。
          final distribution =
              locale == zhTW ? '分佈位置' : 'Distribution Location';
          expect(find.text(distribution), findsNothing);
          await tester.tap(find.byType(AppExpansionTile).first);
          await tester.pumpAndSettle();
          expect(find.text(distribution), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('dark theme renders without exceptions', (tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(
        create: (_) => EvStationProvider(repository: const _FakeEvRepository()),
        child: buildTestApp(
          const StationDetailPage(station: {
            'StationID': 'EV-TEST',
            EvStationRepository.cityKey: 'Taichung',
          }),
          themeMode: ThemeMode.dark,
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(AppExpansionTile), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('AppExpansionTile titleBadge wraps instead of overflowing',
      (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(buildTestApp(
      const Scaffold(
        body: AppExpansionTile(
          title: 'Combined Charging System Type 2 (CCS2)',
          titleBadge:
              AppBadge(label: 'Under maintenance', tone: AppTone.danger),
          details: Wrap(children: [AppBadge(label: 'B2')]),
          children: [Text('child')],
        ),
      ),
      locale: en,
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('B2'), findsOneWidget);
  });

  group('Main navigation → AppNavigationBar', () {
    for (final reduceMotion in [false, true]) {
      testWidgets('4 labelled tabs switch pages (reduceMotion: $reduceMotion)',
          (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: reduceMotion);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await runNetworkIsolated(() async {
          try {
            await launchApp(tester);
            await pumpUntil(
                tester,
                () => find.byType(AppNavigationBar).evaluate().isNotEmpty
                    ? true
                    : null,
                label: 'main nav');
            final bar =
                tester.widget<AppNavigationBar>(find.byType(AppNavigationBar));
            expect(bar.items.map((i) => i.label), ['首頁', '行程', '站牌', '我的']);
            expect(tester.getSize(find.byType(NavigationBar)).height,
                AppSizes.navigationBarHeight);
            // 標籤常駐（不只靠圖示辨識）。
            expect(
                tester
                    .widget<NavigationBar>(find.byType(NavigationBar))
                    .labelBehavior,
                NavigationDestinationLabelBehavior.alwaysShow);
            for (final index in [2, 3, 1, 0]) {
              await tester.tap(find.byType(NavigationDestination).at(index),
                  warnIfMissed: false);
              await pumpFor(tester, const Duration(seconds: 1));
              // 減少動態時 jumpToPage（animateToPage 長度 0 會 assert）。
              expect(tester.takeException(), isNull);
              expect(
                  tester
                      .widget<AppNavigationBar>(find.byType(AppNavigationBar))
                      .selectedIndex,
                  index);
            }
          } finally {
            await shutdownApp(tester);
          }
        });
      }, timeout: const Timeout(Duration(minutes: 3)));
    }
  });
}

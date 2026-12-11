// 行車資訊頁的國道分頁：路段車速、事件地圖、資訊看板、總覽依距離排序。
// HTTP 由 fixtures（正式回應形狀）提供。
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../interaction/support/app_harness.dart';
import '../../interaction/support/fake_map_platform.dart';
import '../../interaction/support/network_isolation.dart';
import '../../interaction/support/scenarios.dart' show pumpFor, pumpUntil;

Future<void> _openTraffic(WidgetTester tester) async {
  await launchApp(tester);
  await pumpFor(tester, const Duration(seconds: 1));
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .pushNamed('traffic');
  await pumpUntil(
      tester, () => find.text('國道即時事件').evaluate().isNotEmpty ? true : null,
      label: 'traffic page');
}

Future<void> _tab(WidgetTester tester, String label) async {
  await tester.tap(
      find.descendant(of: find.byType(AppTabBar), matching: find.text(label)));
  await pumpFor(tester, const Duration(seconds: 2));
}

void main() {
  testWidgets('page title has no "(範例)" placeholder wording', (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _openTraffic(tester);
        expect(find.text('高速公路行車資訊'), findsOneWidget);
        expect(find.textContaining('範例'), findsNothing);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('tab labels are not truncated on a phone-width screen',
      (tester) async {
    // MI 9 實機：1080 px／約 393 dp 寬時四個分頁被截成「路段…」。
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await runNetworkIsolated(() async {
      try {
        await _openTraffic(tester);
        // 等推頁轉場結束，量到的是最終位置。
        await pumpFor(tester, const Duration(seconds: 1));
        for (final label in ['總覽', '路段車速', '事件地圖', '資訊看板']) {
          final text = find.descendant(
              of: find.byType(AppTabBar), matching: find.text(label));
          expect(text, findsOneWidget, reason: label);
          final paragraph = tester.renderObject<RenderParagraph>(text);
          expect(paragraph.didExceedMaxLines, isFalse, reason: label);
          // 內容頁不能左右滑，分頁要整個在畫面內（不靠捲動分頁列才找得到）。
          final screenWidth =
              tester.view.physicalSize.width / tester.view.devicePixelRatio;
          expect(tester.getRect(text).right, lessThanOrEqualTo(screenWidth),
              reason: label);
        }
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('overview lists nearest incidents with distance', (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _openTraffic(tester);
        await pumpFor(tester, const Duration(seconds: 1));
        expect(find.text('離我最近的事件'), findsOneWidget);
        // 天候事件位在測試 GPS 位置，排第一並顯示距離；施工事件沒有座標、無距離。
        expect(find.textContaining(RegExp(r'^• 天候事件 · 距離')), findsOneWidget);
        expect(find.text('• 施工'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('section speeds: travel order, congestion bands, direction',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _openTraffic(tester);
        await _tab(tester, '路段車速');
        // 預設第一個方向（北向）；切到南向看兩個路段的順序。
        expect(find.text('基隆 → 基隆端'), findsOneWidget);
        await tester.tap(find.text('南向'));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(find.text('基隆端 → 基隆'), findsOneWidget);
        expect(find.text('基隆 → 八堵'), findsOneWidget);
        expect(tester.getTopLeft(find.text('基隆端 → 基隆')).dy,
            lessThan(tester.getTopLeft(find.text('基隆 → 八堵')).dy),
            reason: 'southbound sections in increasing km');
        expect(find.text('71 km/h'), findsOneWidget);
        expect(find.text('順暢'), findsOneWidget);
        expect(find.text('35 km/h'), findsOneWidget);
        expect(find.text('壅塞'), findsOneWidget);
        expect(find.textContaining('行駛約 3 分'), findsOneWidget,
            reason: '160 s rounds up to 3 min');
        expect(find.textContaining('資料時間 02:06'), findsOneWidget);
        await tester.tap(find.text('北向'));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(find.text('基隆 → 八堵'), findsNothing);
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('incident map: located events as markers, type filter',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _openTraffic(tester);
        final before = FakeMapWebViewPlatform.instance.pages.length;
        await _tab(tester, '事件地圖');
        final page = FakeMapWebViewPlatform.instance.pages
            .skip(before)
            .lastWhere((p) => p.ready);
        expect(page.markers.keys, contains('TEST-EVENT-1'));
        expect(page.markers.keys, isNot(contains('TEST-EVENT-2')),
            reason: 'event without position is not placed on the map');
        expect(find.text('另有 1 則事件沒有座標，未顯示在地圖上'), findsOneWidget);
        await tester.tap(find.text('施工'));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(page.markers, isEmpty);
        expect(find.text('目前沒有可在地圖上顯示的事件'), findsOneWidget);
        await tester.tap(find.text('全部'));
        await pumpFor(tester, const Duration(seconds: 1));
        page.tapMarker('TEST-EVENT-1');
        await pumpFor(tester, const Duration(seconds: 1));
        expect(find.textContaining('國道三號 南向 42K+000'), findsOneWidget,
            reason: 'tapping a marker shows the incident details');
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('CMS: messages by road and nearest first', (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _openTraffic(tester);
        await _tab(tester, '資訊看板');
        expect(find.text('至 汐止 約 7分'), findsOneWidget);
        expect(find.textContaining('0.7 公里處'), findsOneWidget);
        await tester.tap(find.text('離我最近'));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(find.textContaining(RegExp(r'· 距離 ')), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('offline: speed tab shows an error with retry, not empty',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _openTraffic(tester);
        NetworkLog.offline = true;
        await _tab(tester, '路段車速');
        expect(find.byType(AppErrorView), findsWidgets);
        expect(find.text('這個方向沒有路段資料'), findsNothing);
        NetworkLog.offline = false;
        await tester.tap(find
            .descendant(
                of: find.byType(AppErrorView), matching: find.text('重試'))
            .last);
        await pumpFor(tester, const Duration(seconds: 2));
        expect(find.text('91 km/h'), findsOneWidget);
      } finally {
        NetworkLog.offline = false;
        await shutdownApp(tester);
      }
    });
  });
}

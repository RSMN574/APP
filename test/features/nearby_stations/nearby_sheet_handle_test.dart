// 附近站點頁底部面板的拖曳把手：必須能拖動面板（原本把手在面板外，點不到；
// 橫向時清單被底部導覽列蓋住，面板因此完全無法拉高）。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../interaction/support/app_harness.dart';
import '../../interaction/support/crawl_suite.dart';
import '../../interaction/support/crawler.dart';
import '../../interaction/support/network_isolation.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/widgets/nearby_station_card.dart';

double _sheetTop(WidgetTester tester) => tester
    .getTopLeft(find
        .descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byType(Stack))
        .first)
    .dy;

/// 右下角浮動重新整理鈕（Positioned bottom/right 20）裡的重新整理圖示。
Finder _fabRefresh() => find.descendant(
      of: find.byWidgetPredicate(
          (w) => w is Positioned && w.bottom == 20 && w.right == 20),
      matching: find.byIcon(Icons.refresh_rounded),
    );

void main() {
  testWidgets(
      'floating refresh shows on the station lists and hides on the stop detail',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        final tracker = await launchApp(tester);
        final crawler = Crawler(tester, tracker, suite: 'sheet_fab');
        await tab(2)(tester, tracker, crawler);
        await crawler.settle();
        expect(_fabRefresh(), findsOneWidget);

        await tester.tap(find.text('公車站').first, warnIfMissed: false);
        await crawler.settle(const Duration(seconds: 2));
        final card = find.byType(NearbyStationCard);
        expect(card, findsWidgets, reason: 'fixtures provide nearby bus stops');
        await tester.tap(card.first, warnIfMissed: false);
        await crawler.settle();

        expect(find.byIcon(Icons.close_rounded), findsWidgets,
            reason: 'stop detail is open');
        expect(_fabRefresh(), findsNothing,
            reason:
                'the detail header has its own refresh; the floating one would cover the route rows');

        await tester.tap(find.byIcon(Icons.close_rounded).first,
            warnIfMissed: false);
        await crawler.settle();
        expect(_fabRefresh(), findsOneWidget);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  for (final v in const [
    TestViewport('portrait', Size(393, 852),
        padding: EdgeInsets.only(top: 59, bottom: 34)),
    TestViewport('landscape_statusbar', Size(851, 393),
        dpr: 2.75, padding: EdgeInsets.only(top: 24, bottom: 16)),
  ]) {
    testWidgets('dragging the sheet handle raises the nearby sheet (${v.name})',
        (tester) async {
      await runNetworkIsolated(() async {
        try {
          final tracker = await launchApp(tester, viewport: v);
          final crawler = Crawler(tester, tracker, suite: 'sheet_handle');
          await tab(2)(tester, tracker, crawler);
          await crawler.settle();

          final before = _sheetTop(tester);
          // 把手位於面板最上方 24 px 內。
          final sheet = find.byType(DraggableScrollableSheet);
          final topCenter = tester.getTopLeft(sheet) +
              Offset(tester.getSize(sheet).width / 2, 0);
          final handlePoint = Offset(topCenter.dx, before + 12);
          await tester.dragFrom(handlePoint, const Offset(0, -150));
          await crawler.settle();
          final after = _sheetTop(tester);

          expect(after, lessThan(before - 50),
              reason:
                  'sheet top should move up after dragging the handle (before=$before, after=$after)');
        } finally {
          await shutdownApp(tester);
        }
      });
    });
  }
}

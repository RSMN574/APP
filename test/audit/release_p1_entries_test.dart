// 2026-12-10 上架稽核 P1：
// - AUD-01：通勤頁空狀態「新增行程」原本沒有反應 → 開啟來源選單，導到臺鐵／高鐵查詢頁。
// - AUD-02：未實作的「接駁車」分頁（顯示「功能開發中」）不再出現在公車首頁。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/temp_favorites_db.dart';
import '../interaction/support/app_harness.dart';
import '../interaction/support/network_isolation.dart';
import '../interaction/support/scenarios.dart' show pumpFor, pumpUntil;

void main() {
  useTempFavoritesDb();

  for (final (label, route) in [('臺鐵時刻查詢', 'train'), ('高鐵時刻查詢', 'HSR')]) {
    testWidgets('AUD-01: empty commute "新增行程" opens $route', (tester) async {
      await runNetworkIsolated(() async {
        try {
          final tracker = await launchApp(tester);
          await tester.tap(find.byType(NavigationDestination).at(1),
              warnIfMissed: false);
          await pumpUntil(tester,
              () => find.text('新增行程').evaluate().isNotEmpty ? true : null,
              label: 'commute empty state');
          await pumpFor(tester, const Duration(seconds: 2));
          await tester.tap(find.text('新增行程').first);
          await pumpFor(tester, const Duration(seconds: 1));
          expect(find.text('從哪裡加入行程'), findsOneWidget);
          await tester.tap(find.text(label));
          await pumpFor(tester, const Duration(seconds: 2));
          expect(tracker.top?.settings.name, route);
          expect(tester.takeException(), isNull);
        } finally {
          await shutdownApp(tester);
        }
      });
    });
  }

  testWidgets('AUD-02: bus home has no unimplemented shuttle tab',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        final tracker = await launchApp(tester);
        await pumpFor(tester, const Duration(seconds: 1));
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .pushNamed('bus');
        await pumpFor(tester, const Duration(seconds: 2));
        expect(tracker.top?.settings.name, 'bus');
        expect(find.text('接駁車'), findsNothing);
        expect(find.text('功能開發中'), findsNothing);
      } finally {
        await shutdownApp(tester);
      }
    });
  });
}

// 上架稽核 §6.5 無障礙探針：主要頁面逐一檢查 Android 點擊區域（48dp）、
// 可點元件標籤、文字對比。只記錄結果（輸出到 test/reports/a11y_probe.json），不讓測試失敗；
// 結果由稽核報告判讀。
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../interaction/support/app_harness.dart';
import '../interaction/support/crawl_suite.dart';
import '../interaction/support/crawler.dart';
import '../interaction/support/network_isolation.dart';

final _pages =
    <String, Future<void> Function(WidgetTester, RouteTracker, Crawler)>{
  'home': tab(0),
  'commute': tab(1),
  'nearby': tab(2),
  'profile': tab(3),
  'bus': named('bus'),
  'metro': named('metro'),
  'train': named('train'),
  'HSR': named('HSR'),
  'plane': named('plane'),
  'parking': named('parking'),
  'EVStation': named('EVStation'),
  'IntercityBus': named('IntercityBus'),
  'traffic': named('traffic'),
  'taxi': named('taxi'),
  'speedometer': named('speedometer'),
  'notification': named('notification'),
  'login': named('/auth/login'),
};

final _results = <String, Map<String, String>>{};

void main() {
  tearDownAll(() {
    final f = File('test/reports/a11y_probe.json');
    f.createSync(recursive: true);
    f.writeAsStringSync(const JsonEncoder.withIndent(' ').convert(_results));
  });

  for (final brightness in ['light', 'dark']) {
    for (final e in _pages.entries) {
      testWidgets('a11y ${e.key} ($brightness)', (tester) async {
        await runNetworkIsolated(() async {
          final handle = tester.ensureSemantics();
          try {
            final tracker = await launchApp(tester,
                prefs: {'themeMode': brightness == 'dark' ? 'dark' : 'light'});
            final crawler = Crawler(tester, tracker, suite: 'a11y');
            await e.value(tester, tracker, crawler);
            await crawler.settle(const Duration(seconds: 2));
            final r = <String, String>{};
            for (final (name, g) in [
              ('tapTarget', androidTapTargetGuideline),
              ('labeled', labeledTapTargetGuideline),
              ('contrast', textContrastGuideline),
            ]) {
              final res = await g.evaluate(tester);
              r[name] = res.passed ? 'PASS' : res.reason ?? 'FAIL';
            }
            _results['${e.key}/$brightness'] = r;
          } finally {
            handle.dispose();
            await shutdownApp(tester);
          }
        });
      });
    }
  }
}

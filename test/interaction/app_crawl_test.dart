// 全 App 互動元件自動化點擊測試（主機端）。
//
// 執行：
//   flutter test test/interaction/app_crawl_test.dart
//   （選項）--dart-define=CRAWL_SCREENSHOTS=none|pages|failures|all
//           --dart-define=CRAWL_MAX_DEPTH=3
//           --dart-define=CRAWL_ONLY=tab0_home,route_bus   只跑指定起點
//
// 結果：test/reports/results/host.json → 以
//   dart run tool/interactive_scanner/bin/merge_results.dart
// 回填 interactive_inventory.{json,md} 並產生 interactive_test_report.md。
//
// 每個起點都是獨立的 testWidgets；某起點崩潰不影響其他起點，
// 已執行過的動作與已探索的頁面跨起點共用，不重複測試。
import 'package:flutter_test/flutter_test.dart';

import 'support/crawl_suite.dart';

void main() {
  const only = String.fromEnvironment('CRAWL_ONLY');
  final selected = only.isEmpty ? kCrawlStarts : kCrawlStarts.where((s) => only.split(',').contains(s.name));

  for (final start in selected) {
    testWidgets('crawl ${start.name}', (tester) async {
      await runCrawlStart(tester, start, suite: 'host');
    }, timeout: const Timeout(Duration(minutes: 20)));
  }
}

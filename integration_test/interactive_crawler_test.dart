// 全 App 互動元件自動化點擊測試（實機／模擬器）。
//
// 與主機端 test/interaction/app_crawl_test.dart 使用同一套爬蟲與清單索引，
// 差別在於使用真實的渲染、字型與觸控事件管線。
//
// 執行（輸出 log 供合併結果）：
//   flutter test integration_test/interactive_crawler_test.dart -d <device-id> > device_crawl.log
//   dart run tool/interactive_scanner/bin/merge_results.dart device_crawl.log
// 選項：
//   --dart-define=CRAWL_ONLY=tab0_home,route_bus
//   --dart-define=CRAWL_REAL_PLUGINS=true   使用真實外掛（定位等），HTTP 仍走 fixtures
// 使用 flutter drive 時，結果也會寫入 build/integration_response_data.json：
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/interactive_crawler_test.dart -d <device-id>
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/interaction/support/coverage.dart';
import '../test/interaction/support/crawl_suite.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const only = String.fromEnvironment('CRAWL_ONLY');
  final selected = only.isEmpty ? kCrawlStarts : kCrawlStarts.where((s) => only.split(',').contains(s.name));

  for (final start in selected) {
    testWidgets('device crawl ${start.name}', (tester) async {
      await runCrawlStart(tester, start, suite: 'device');
      binding.reportData = Coverage.instance.toJson('device', const {});
    }, timeout: const Timeout(Duration(minutes: 30)));
  }
}

// 整合情境（實機）：flutter test integration_test/app_scenarios_test.dart -d <device>
// 與主機端 test/integration_scenarios_test.dart 使用同一份情境；API 仍由 fixtures 回應。
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/interaction/support/scenarios.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // debugPrint 預設有節流；最後一個情境失敗時，例外內容常在 App 結束前來不及印出，
  // 只剩「See exception logs above」。改為同步輸出，確保失敗原因留在日誌裡。
  debugPrint = debugPrintSynchronously;
  for (final s in kScenarios) {
    testWidgets(s.name, s.body, timeout: const Timeout(Duration(minutes: 5)));
  }
}

// 整合情境（主機端）：flutter test test/integration_scenarios_test.dart
// 實機版：integration_test/app_scenarios_test.dart（同一份情境）。
import 'package:flutter_test/flutter_test.dart';

import 'interaction/support/scenarios.dart';

void main() {
  for (final s in kScenarios) {
    testWidgets(s.name, s.body, timeout: const Timeout(Duration(minutes: 3)));
  }
}

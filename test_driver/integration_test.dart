// flutter drive 驅動程式：把 integration_test 的 reportData 寫到
// build/integration_response_data.json（互動爬蟲結果）。
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver();

// 足跡打卡在完整 App（與 main() 相同的 Provider 組合）中的行為：
// 自動打卡開啟時，啟動只會發出一次 GeoLocating（與城市自動偵測共用），
// 並在任何頁面顯示打卡／成就提示。
import 'package:com.rsmn574.app/features/footprint/data/services/footprint_settings_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../interaction/support/app_harness.dart';
import '../../interaction/support/network_isolation.dart';

void main() {
  testWidgets('startup with auto check-in shares the city-detection lookup',
      (tester) async {
    await runNetworkIsolated(() async {
      final mark = NetworkLog.length;
      try {
        await launchApp(tester,
            prefs: {FootprintSettingsStore.autoCheckInKey: true});
        // 提示會到時自動關閉（showAppSnackBar 不再 persist），所以在等待期間記錄是否出現過。
        var unlockedShown = false;
        for (var i = 0; i < 50; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          unlockedShown |= find.text('解鎖成就：初來乍到').evaluate().isNotEmpty;
        }
        final lookups = NetworkLog.since(mark)
            .where((r) => r.url.contains('GeoLocating/District'))
            .toList();
        // ignore: avoid_print
        print('GEOLOCATING_REQUESTS ${lookups.length}');
        expect(lookups, hasLength(1), reason: '城市偵測與足跡打卡共用同一次查詢');
        // 打卡確實發生（fixture 的 GeoLocating 回傳臺中市西屯區）：首次打卡解鎖成就並提示。
        expect(unlockedShown, isTrue);
      } finally {
        await shutdownApp(tester);
      }
    });
  });
}

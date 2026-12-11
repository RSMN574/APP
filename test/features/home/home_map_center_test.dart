// AUD-14（2026-12-10 上架稽核）：Release 實機上城市已判斷為臺中，首頁地圖卻停在預設的臺北。
// 首次安裝時首頁自己拿不到定位（權限還沒回應），城市偵測之後取得的定位也沒有拿來移動地圖。
import 'package:flutter_test/flutter_test.dart';

import '../../interaction/support/app_harness.dart';
import '../../interaction/support/crawler.dart';
import '../../interaction/support/fake_map_platform.dart';
import '../../interaction/support/network_isolation.dart';
import '../../interaction/support/platform_fakes.dart';

void main() {
  testWidgets('home map moves to the user location found by city detection',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        // 首次安裝：首頁只檢查權限、拿不到定位；啟動時的城市偵測請求權限後
        // 才取得定位並寫入 LocationProvider。
        PlatformFakes.locationNotYetGranted = true;
        final tracker = await launchApp(tester);
        await Crawler(tester, tracker, suite: 'home_map')
            .settle(const Duration(seconds: 2));
        final pages = FakeMapWebViewPlatform.instance.pages
            .where((p) => p.ready)
            .toList();
        expect(pages, isNotEmpty, reason: 'home map page is loaded');
        final home = pages.first;
        expect(home.lat, closeTo(kFakeLat, 0.001),
            reason: 'camera should be at the user (fake GPS in Taichung), '
                'not the default Taipei 25.033');
        expect(home.lng, closeTo(kFakeLng, 0.001));
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  // Final Release Audit（Release 實機，已授權的冷啟動）：地圖頁在啟動中重新載入，
  // SDK 以 HomeMap 建立時的初始位置（臺北）重新 init 並再呼叫 onMapCreated；
  // 首頁已標記「移動過」而不再置中 → 地圖停在臺北。
  testWidgets('home map re-centers on the user after the map page reloads',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        final tracker = await launchApp(tester);
        final crawler = Crawler(tester, tracker, suite: 'home_map_reload');
        await crawler.settle(const Duration(seconds: 2));
        final home =
            FakeMapWebViewPlatform.instance.pages.where((p) => p.ready).first;
        home.simulateReload();
        await crawler.settle(const Duration(seconds: 2));
        expect(home.lat, closeTo(kFakeLat, 0.001),
            reason: 'after a reload the camera must return to the user, '
                'not the initial Taipei 25.033');
        expect(home.lng, closeTo(kFakeLng, 0.001));
        expect(home.myLocation, isNotNull,
            reason: 'blue dot is restored after the reload');
      } finally {
        await shutdownApp(tester);
      }
    });
  });
}

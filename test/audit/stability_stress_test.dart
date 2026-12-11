// 上架稽核 §8.2 長時間穩定性（主機版）：在同一個 App 實例內頻繁切換 22 縣市、
// 切換底部分頁、開關網路、背景／前景，最後不得有未攔截的例外（含 setState after dispose）。
// 記憶體與 ANR 需實機量測，不在此測試範圍。
//
// 2026-12-10 稽核：此測試抓到一個未攔截的 SocketException（AUD-13）。
// 2026-12-11 定位：附近頁 `_busInit`（initState 呼叫、無人 await）載入地圖 Marker 時
// 離線拋出 → 已在該處攔截並記錄 non-fatal，恢復執行。

import 'package:com.rsmn574.app/core/city/city_provider.dart';
import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../interaction/support/app_harness.dart';
import '../interaction/support/crawl_suite.dart';
import '../interaction/support/crawler.dart';
import '../interaction/support/network_isolation.dart';

void main() {
  testWidgets(
      'repeated city / tab / network / lifecycle switching stays stable',
      (tester) async {
    await runNetworkIsolated(() async {
      final errors = <Object>[];
      final oldOnError = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(
          '${d.library} | ${d.context} | ${d.exception} | ${d.stack.toString().split('\n').take(8).join(' <- ')}');
      try {
        final tracker = await launchApp(tester);
        final crawler = Crawler(tester, tracker, suite: 'stress');
        final ctx = tester.element(find.byType(Scaffold).first);
        final cities = TaiwanCity.enabled.map((c) => c.cityNameZh).toList();
        for (var round = 0; round < 2; round++) {
          for (var i = 0; i < cities.length; i++) {
            await ctx.read<CityProvider>().setCity(cities[i]);
            await tab(i % 4)(tester, tracker, crawler);
            await tester.pump(const Duration(milliseconds: 300));
            if (i % 5 == 0) {
              NetworkLog.offline = !NetworkLog.offline;
            }
            if (i % 7 == 0) {
              for (final s in const [
                AppLifecycleState.inactive,
                AppLifecycleState.hidden,
                AppLifecycleState.paused,
                AppLifecycleState.hidden,
                AppLifecycleState.inactive,
                AppLifecycleState.resumed,
              ]) {
                tester.binding.handleAppLifecycleStateChanged(s);
                await tester.pump(const Duration(milliseconds: 50));
              }
            }
            await tester.pump(const Duration(milliseconds: 300));
          }
        }
        NetworkLog.offline = false;
        await crawler.settle(const Duration(seconds: 2));
        FlutterError.onError = oldOnError;
        final exc = tester.takeException();
        expect(exc, isNull);
        expect(errors, isEmpty, reason: errors.join('\n'));
      } finally {
        FlutterError.onError = oldOnError;
        NetworkLog.offline = false;
        await shutdownApp(tester);
      }
    });
  });
}

// 稽核回歸：App 啟動到首頁時不應請求使用者尚未開啟的功能資料。
// `AirportProvider()..loadAirports()` 寫在 ProviderSetup，但 ChangeNotifierProvider 預設延遲建立，
// 只有第一次讀取（進入航空頁）時才會載入。此測試以實際量測固定這個行為（2026-11-24 稽核時曾誤判為啟動即請求）。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../interaction/support/app_harness.dart';
import '../interaction/support/network_isolation.dart';

void main() {
  testWidgets('startup → home does not request airport data; opening the airport page does', (tester) async {
    await runNetworkIsolated(() async {
      final mark = NetworkLog.length;
      try {
        await launchApp(tester);
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final startup = NetworkLog.since(mark);
        // ignore: avoid_print
        print('STARTUP_REQUESTS ${startup.length}: ${startup.map((r) => r.matchedRule).toList()}');
        expect(startup.where((r) => r.url.contains('api/airports')), isEmpty);

        final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
        nav.pushNamed('plane');
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(NetworkLog.since(mark).where((r) => r.url.contains('api/airports')), hasLength(1));
      } finally {
        await shutdownApp(tester);
      }
    });
  });
}

// 自行車道：WKT 解析與抽稀、縣市不支援（400）、地圖折線、點選聚焦、離線。
import 'package:com.rsmn574.app/features/youbike/data/model/cycling_route.dart';
import 'package:com.rsmn574.app/features/youbike/data/pages/cycling_routes_page.dart';
import 'package:com.rsmn574.app/features/youbike/data/services/cycling_route_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../interaction/support/app_harness.dart';
import '../../interaction/support/fake_map_platform.dart';
import '../../interaction/support/network_isolation.dart';
import '../../interaction/support/scenarios.dart' show pumpFor, pumpUntil;

Future<void> _open(WidgetTester tester, String city) async {
  CyclingRouteService.clearCache();
  await launchApp(tester);
  await pumpFor(tester, const Duration(seconds: 1));
  tester.state<NavigatorState>(find.byType(Navigator).first).push(
      MaterialPageRoute<void>(
          builder: (_) => CyclingRoutesPage(tdxCity: city)));
  await pumpUntil(
      tester,
      () => find.byType(CyclingRoutesPage).evaluate().isNotEmpty &&
              find.byType(CircularProgressIndicator).evaluate().isEmpty
          ? true
          : null,
      label: 'cycling page');
  await pumpFor(tester, const Duration(seconds: 1));
}

void main() {
  group('WKT', () {
    test('parses MULTILINESTRING (lon lat) into (lat, lon) lines', () {
      final lines = parseWktLines(
          'MULTILINESTRING ((120.1 24.1,120.2 24.2),(121 25,121.1 25.1))');
      expect(lines, [
        [(24.1, 120.1), (24.2, 120.2)],
        [(25.0, 121.0), (25.1, 121.1)],
      ]);
      expect(parseWktLines('LINESTRING (120.1 24.1, 120.2 24.2)').single,
          hasLength(2));
      expect(parseWktLines('MULTILINESTRING ((0 0,1 1))'), isEmpty,
          reason: 'points outside Taiwan dropped');
    });

    test('thinning drops points closer than the spacing, keeps ends', () {
      // 每點相距約 11 公尺。
      final line = [for (var i = 0; i <= 10; i++) (24.0 + i * 0.0001, 120.0)];
      final thin = thinLine(line, 40);
      expect(thin.first, line.first);
      expect(thin.last, line.last);
      expect(thin.length, lessThan(line.length));
      expect(thinLine(line, 0), line);
    });

    test('route without drawable lines is dropped', () {
      expect(CyclingRoute.fromJson({'RouteName': 'x', 'Geometry': ''}), isNull);
      expect(CyclingRoute.fromJson({'Geometry': 'LINESTRING (120 24,121 25)'}),
          isNull);
    });
  });

  testWidgets('draws all routes; tapping one highlights it', (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _open(tester, 'Taichung');
        expect(find.text('自行車道 · 臺中市'), findsOneWidget);
        expect(find.text('共 2 條'), findsOneWidget);
        expect(find.text('i遊甲水勇腳挑戰行'), findsOneWidget);
        expect(find.text('38.0 公里 · 清水區 · 清水車站 → 大甲車站、高美濕地'), findsOneWidget);
        expect(find.text('沒有線段'), findsNothing);

        final page = FakeMapWebViewPlatform.instance.pages.last;
        await pumpUntil(tester, () => page.polylines.length == 3 ? true : null,
            label: 'three polyline segments');

        await tester.tap(find.text('旱溪自行車道'));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(find.text('顯示全部'), findsOneWidget);
        await tester.tap(find.text('顯示全部'));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(find.text('顯示全部'), findsNothing);
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('HTTP 400 city says "no data", not an error', (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _open(tester, 'Hsinchu');
        expect(find.text('新竹市沒有提供自行車道資料'), findsOneWidget);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('offline shows a retryable error', (tester) async {
    await runNetworkIsolated(() async {
      try {
        NetworkLog.offline = true;
        await _open(tester, 'Taichung');
        expect(find.text('重試'), findsWidgets);
        NetworkLog.offline = false;
        await tester.tap(find.text('重試').first);
        await pumpUntil(tester,
            () => find.text('共 2 條').evaluate().isNotEmpty ? true : null,
            label: 'recovered');
      } finally {
        NetworkLog.offline = false;
        await shutdownApp(tester);
      }
    });
  });
}

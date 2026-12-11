// 路邊停車：解析（正式回應形狀）、依距離排序、只看有空位、縣市不支援、離線。
import 'package:com.rsmn574.app/features/parking/data/model/on_street_parking.dart';
import 'package:com.rsmn574.app/features/parking/data/pages/on_street_parking_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../interaction/support/app_harness.dart';
import '../../interaction/support/fake_map_platform.dart';
import '../../interaction/support/network_isolation.dart';
import '../../interaction/support/scenarios.dart' show pumpFor, pumpUntil;

Future<void> _open(WidgetTester tester, String city) async {
  await launchApp(tester);
  await pumpFor(tester, const Duration(seconds: 1));
  tester.state<NavigatorState>(find.byType(Navigator).first).push(
      MaterialPageRoute<void>(
          builder: (_) => OnStreetParkingPage(tdxCity: city)));
  await pumpUntil(
      tester,
      () => find.byType(OnStreetParkingPage).evaluate().isNotEmpty &&
              find.byType(CircularProgressIndicator).evaluate().isEmpty
          ? true
          : null,
      label: 'on-street page');
  await pumpFor(tester, const Duration(seconds: 1));
}

void main() {
  group('models', () {
    test('segment needs an id; partial coordinates are dropped', () {
      expect(OnStreetSegment.fromJson({'ParkingSegmentName': 'x'}), isNull);
      final s = OnStreetSegment.fromJson({
        'ParkingSegmentID': 'A',
        'ParkingSegmentName': {'Zh_tw': '國光路'},
        'ParkingSegmentPosition': {'PositionLat': 24.1, 'PositionLon': 0},
      })!;
      expect(s.name, '國光路');
      expect(s.hasPosition, isFalse);
    });

    test('availability rejects bad totals and clamps vacancy', () {
      expect(
          OnStreetAvailability.fromJson({
            'ParkingSegmentID': 'A',
            'TotalSpaces': 0,
            'AvailableSpaces': 0
          }),
          isNull);
      final a = OnStreetAvailability.fromJson(
          {'ParkingSegmentID': 'A', 'TotalSpaces': 5, 'AvailableSpaces': 9})!;
      expect(a.available, 5);
    });

    test('join keeps segments without live data', () {
      final spots = joinOnStreet(
        [
          const OnStreetSegment(id: 'A', name: 'a'),
          const OnStreetSegment(id: 'B', name: 'b'),
        ],
        [const OnStreetAvailability(id: 'B', total: 3, available: 1)],
      );
      expect(spots.map((s) => s.availability?.available), [null, 1]);
      expect(spots.map((s) => s.hasVacancy), [false, true]);
    });
  });

  testWidgets('lists segments by distance with vacancy, full and no-live',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _open(tester, 'Taichung');
        expect(find.text('路邊停車 · 臺中市'), findsOneWidget);
        expect(find.text('空位 5／23'), findsOneWidget);
        expect(find.text('已滿'), findsOneWidget);
        expect(find.text('無即時空位資料'), findsOneWidget);
        // 測試 GPS 就在惠中路：排第一；河南路最遠排最後。
        final near = tester.getTopLeft(find.text('惠中路')).dy;
        final full = tester.getTopLeft(find.text('市政路')).dy;
        final far = tester.getTopLeft(find.text('河南路')).dy;
        expect(near, lessThan(full));
        expect(full, lessThan(far));
        expect(find.text('每日收費; 差別費率；15元/三十分鐘；大型車加倍'), findsOneWidget);
        // 地圖：三個路段都有座標，聚合後至少有 Marker。
        final page = FakeMapWebViewPlatform.instance.pages.last;
        expect(page.markers, isNotEmpty);

        await tester.tap(find.text('只看有空位'));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(find.text('惠中路'), findsOneWidget);
        expect(find.text('市政路'), findsNothing);
        expect(find.text('河南路'), findsNothing);
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('city without on-street data says so (not an error)',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        // 預設 fixture 對其他城市回傳 {}（沒有 ParkingSegments）→ 查無資料。
        await _open(tester, 'Keelung');
        expect(find.text('基隆市沒有提供路邊停車資料'), findsOneWidget);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('offline shows a retryable error, not an empty state',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        NetworkLog.offline = true;
        await _open(tester, 'Taichung');
        expect(find.text('臺中市沒有提供路邊停車資料'), findsNothing);
        expect(find.textContaining('重試'), findsWidgets);
        NetworkLog.offline = false;
        await tester.tap(find.text('重試'));
        await pumpUntil(tester,
            () => find.text('空位 5／23').evaluate().isNotEmpty ? true : null,
            label: 'recovered');
      } finally {
        NetworkLog.offline = false;
        await shutdownApp(tester);
      }
    });
  });
}

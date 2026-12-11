// 2026-12-11 實機觀察：臺中停車資訊地圖把數百個停車場 Marker 直接畫出、整片重疊。
// 停車場 Marker 必須交給 AppMapView 聚合（clusteredMarkers），低縮放時顯示聚合點。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../interaction/support/app_harness.dart';
import '../../interaction/support/fake_map_platform.dart';
import '../../interaction/support/fixtures.dart';
import '../../interaction/support/network_isolation.dart';
import '../../interaction/support/platform_fakes.dart';
import '../../interaction/support/scenarios.dart' show pumpFor;

void main() {
  const count = 200;
  final carParks = FixtureRule(
    'test-parking-carparks',
    RegExp(r'CarPark/City/'),
    (_) => {
      'CarParks': [
        for (var i = 0; i < count; i++)
          {
            'CarParkID': 'P$i',
            'CarParkName': {'Zh_tw': '測試停車場$i', 'En': 'Lot $i'},
            'CarParkPosition': {
              'PositionLat': kFakeLat + (i % 20) * 0.0004,
              'PositionLon': kFakeLng + (i ~/ 20) * 0.0004,
            },
            'Address': '臺中市',
          },
      ],
    },
  );

  testWidgets('parking lots are clustered on the map', (tester) async {
    await runNetworkIsolated(() async {
      kFixtureRules.insert(0, carParks);
      try {
        final tracker = await launchApp(tester);
        await pumpFor(tester, const Duration(seconds: 1));
        final before = FakeMapWebViewPlatform.instance.pages.length;
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .pushNamed('parking');
        await pumpFor(tester, const Duration(seconds: 4));
        expect(tracker.top?.settings.name, 'parking');
        final pages = FakeMapWebViewPlatform.instance.pages
            .skip(before)
            .where((p) => p.ready)
            .toList();
        expect(pages, isNotEmpty, reason: 'parking map page loaded');
        final ids = pages.last.markers.keys.toList();
        expect(ids.any((k) => k.startsWith('cluster:')), isTrue,
            reason: 'dense lots should be drawn as clusters');
        expect(ids.length, lessThan(count),
            reason: 'not every lot is drawn as its own marker');
        expect(tester.takeException(), isNull);
      } finally {
        kFixtureRules.remove(carParks);
        await shutdownApp(tester);
      }
    });
  });
}

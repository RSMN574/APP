import 'package:com.rsmn574.app/core/location/geo_distance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeoDistance (Haversine)', () {
    test('zero for the same point and symmetric', () {
      expect(GeoDistance.meters(24.16, 120.64, 24.16, 120.64), 0);
      final ab = GeoDistance.meters(25.0478, 121.5170, 25.0340, 121.5645);
      final ba = GeoDistance.meters(25.0340, 121.5645, 25.0478, 121.5170);
      expect(ab, closeTo(ba, 1e-6));
    });

    test('one degree of latitude is about 111.2 km', () {
      expect(GeoDistance.meters(24, 121, 25, 121), closeTo(111195, 50));
    });

    test('one degree of longitude in Taiwan is shorter (~101.6 km at 24°N)', () {
      // 這就是不能直接比較經緯度差的原因：東西向 1 度比南北向 1 度短約 9%。
      final eastWest = GeoDistance.meters(24, 120, 24, 121);
      expect(eastWest, closeTo(101600, 300));
      expect(eastWest, lessThan(GeoDistance.meters(24, 121, 25, 121)));
    });

    test('Taipei Main Station to Taipei 101 is about 5 km', () {
      final d = GeoDistance.meters(25.0478, 121.5170, 25.0340, 121.5645);
      expect(d, inInclusiveRange(4800, 5100));
    });
  });
}

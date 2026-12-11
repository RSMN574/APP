import 'package:com.rsmn574.app/core/location/district_lookup_service.dart';
import 'package:com.rsmn574.app/core/location/location_models.dart';
import 'package:flutter_test/flutter_test.dart';

class _CountingLookup implements DistrictLookupService {
  int calls = 0;
  bool fail = false;
  DistrictInfo? result =
      const DistrictInfo(cityCode: 'Taipei', district: '信義區');

  @override
  Future<DistrictInfo?> lookup(
      {required double latitude, required double longitude}) async {
    calls++;
    await Future<void>.delayed(Duration.zero);
    if (fail) throw Exception('offline');
    return result;
  }
}

void main() {
  group('TdxDistrictLookupService.parse', () {
    test('real GeoLocating shape (TownName / TownCode / CityName)', () {
      final info = TdxDistrictLookupService.parse([
        {
          'City': 'Taipei',
          'CityName': '臺北市',
          'TownCode': '63000020',
          'TownName': '信義區'
        },
      ])!;
      expect(info.cityCode, 'Taipei');
      expect(info.cityName, '臺北市');
      expect(info.district, '信義區');
      expect(info.townCode, '63000020');
    });

    test('legacy District / Town keys still work', () {
      expect(
          TdxDistrictLookupService.parse([
            {'City': 'Taichung', 'District': '西屯區'}
          ])!
              .district,
          '西屯區');
      expect(
          TdxDistrictLookupService.parse([
            {'City': 'Taichung', 'Town': '北屯區'}
          ])!
              .district,
          '北屯區');
    });

    test('empty result (e.g. at sea) is "no district", not an error', () {
      expect(TdxDistrictLookupService.parse(<Object?>[]), isNull);
      expect(
          TdxDistrictLookupService.parse([
            {'City': ''}
          ]),
          isNull);
    });

    test('malformed body throws', () {
      expect(() => TdxDistrictLookupService.parse({'message': 'error'}),
          throwsFormatException);
      expect(
          () => TdxDistrictLookupService.parse(['x']), throwsFormatException);
    });
  });

  group('CachedDistrictLookupService', () {
    test(
        'same ~100 m cell is looked up once; concurrent calls share one request',
        () async {
      final inner = _CountingLookup();
      final cached = CachedDistrictLookupService(inner);
      final results = await Future.wait([
        cached.lookup(latitude: 25.03301, longitude: 121.56541),
        cached.lookup(latitude: 25.03302, longitude: 121.56542),
      ]);
      expect(inner.calls, 1);
      expect(results.every((r) => r?.district == '信義區'), isTrue);
      await cached.lookup(latitude: 25.0331, longitude: 121.5654);
      expect(inner.calls, 1);
      await cached.lookup(latitude: 25.0500, longitude: 121.5654);
      expect(inner.calls, 2, reason: '不同格子要重新查詢');
    });

    test('expires after ttl and does not cache failures', () async {
      var now = DateTime(2026, 12, 9, 8);
      final inner = _CountingLookup()..fail = true;
      final cached = CachedDistrictLookupService(inner,
          ttl: const Duration(minutes: 30), clock: () => now);
      await expectLater(
          cached.lookup(latitude: 24.16, longitude: 120.64), throwsException);
      inner.fail = false;
      await cached.lookup(latitude: 24.16, longitude: 120.64);
      expect(inner.calls, 2, reason: '失敗不快取');
      now = now.add(const Duration(minutes: 31));
      await cached.lookup(latitude: 24.16, longitude: 120.64);
      expect(inner.calls, 3);
    });

    test('null result ("no district") is cached', () async {
      final inner = _CountingLookup()..result = null;
      final cached = CachedDistrictLookupService(inner);
      expect(await cached.lookup(latitude: 23.0, longitude: 119.0), isNull);
      expect(await cached.lookup(latitude: 23.0, longitude: 119.0), isNull);
      expect(inner.calls, 1);
    });

    test('bounded size evicts the oldest cell', () async {
      final inner = _CountingLookup();
      final cached = CachedDistrictLookupService(inner, maxEntries: 2);
      await cached.lookup(latitude: 24.1, longitude: 120.1);
      await cached.lookup(latitude: 24.2, longitude: 120.1);
      await cached.lookup(latitude: 24.3, longitude: 120.1);
      await cached.lookup(latitude: 24.1, longitude: 120.1);
      expect(inner.calls, 4);
    });
  });
}

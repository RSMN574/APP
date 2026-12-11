import 'package:com.rsmn574.app/features/mileage/data/model/mileage_history_filter.dart';
import 'package:com.rsmn574.app/features/mileage/data/model/mileage_trip.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mileage_test_support.dart';

void main() {
  final now = DateTime(2026, 12, 9, 15, 30);

  group('MileageHistoryFilter.resolve', () {
    test('last 30 days covers today and the 29 days before', () {
      final r = const MileageHistoryFilter().resolve(now);
      expect(r.from, DateTime(2026, 11, 10));
      expect(r.to, DateTime(2026, 12, 10));
      expect(r.contains(DateTime(2026, 12, 9, 23, 59)), isTrue);
      expect(r.contains(DateTime(2026, 11, 9, 23, 59)), isFalse);
    });

    test('this year and all time', () {
      final y = const MileageHistoryFilter(preset: MileageRangePreset.thisYear)
          .resolve(now);
      expect(y.from, DateTime(2026));
      expect(y.to, DateTime(2027));
      final all = MileageHistoryFilter.everything.resolve(now);
      expect(all.from, isNull);
      expect(all.to, isNull);
      expect(all.contains(DateTime(1999)), isTrue);
    });

    test('custom range includes the whole end day and swaps reversed dates',
        () {
      final f = const MileageHistoryFilter()
          .withCustomRange(DateTime(2026, 3, 31, 18), DateTime(2026, 3, 1, 7));
      expect(f.preset, MileageRangePreset.custom);
      expect(f.customStart, DateTime(2026, 3, 1, 7));
      final r = f.resolve(now);
      expect(r.from, DateTime(2026, 3, 1));
      expect(r.to, DateTime(2026, 4, 1));
    });

    test('changing preset or kinds keeps the other part', () {
      final f = const MileageHistoryFilter()
          .withKinds({MileageKind.hsr}).withPreset(MileageRangePreset.all);
      expect(f.kinds, {MileageKind.hsr});
      expect(f.preset, MileageRangePreset.all);
      expect(f.matchesKind(MileageKind.hsr), isTrue);
      expect(f.matchesKind(MileageKind.tra), isFalse);
      expect(
          const MileageHistoryFilter().matchesKind(MileageKind.flight), isTrue);
      expect(f, f.withKinds({MileageKind.hsr}));
      expect(f == f.withKinds({}), isFalse);
    });
  });

  test('summary totals by kind', () {
    final s = MileageSummary.of([
      trip('a', km: 10),
      trip('b', km: 5.5, kind: MileageKind.hsr),
      trip('c', km: 300, kind: MileageKind.flight),
      trip('d', km: 2),
    ]);
    expect(s.count, 4);
    expect(s.totalKm, 317.5);
    expect(s.byKind[MileageKind.tra], 12);
    expect(s.byKind[MileageKind.hsr], 5.5);
    expect(s.byKind[MileageKind.flight], 300);
    expect(MileageSummary.of(const []).totalKm, 0);
  });

  test('month groups keep order and sum each month', () {
    final groups = MileageMonthGroup.group([
      trip('a', at: DateTime(2026, 12, 3), km: 1),
      trip('b', at: DateTime(2026, 12, 1), km: 2),
      trip('c', at: DateTime(2026, 11, 30), km: 4),
      trip('d', at: DateTime(2025, 11, 30), km: 8),
    ]);
    expect(groups.map((g) => g.month),
        [DateTime(2026, 12), DateTime(2026, 11), DateTime(2025, 11)]);
    expect(groups.map((g) => g.totalKm), [3, 4, 8]);
    expect(groups.first.trips.map((t) => t.id), ['a', 'b']);
  });

  group('MileageTrip conversions', () {
    test('legacy SharedPreferences JSON', () {
      final t = MileageTrip.fromLegacyJson({
        'id': '1700000000',
        'operator': 'hsr',
        'origin': '台北',
        'destination': '左營',
        'trainNo': '0803',
        'distanceKm': 330.1,
        'rawQr': '',
        'createdAt': '2026-11-20T08:15:00.000',
      });
      expect(t.kind, MileageKind.hsr);
      expect(t.number, '0803');
      expect(t.travelledAt, DateTime(2026, 11, 20, 8, 15));
      expect(
          () => MileageTrip.fromLegacyJson({'id': 'x'}), throwsFormatException);
    });

    test('rail and flight cloud records round trip', () {
      final rail = trip('r', kind: MileageKind.hsr, note: 'n');
      final back = MileageTrip.fromRail(rail.toRail());
      expect(back.kind, MileageKind.hsr);
      expect(back.number, rail.number);
      expect(back.travelledAt, rail.travelledAt);
      expect(back.note, 'n');

      final flight =
          trip('f', kind: MileageKind.flight, carrier: '華信', number: 'AE 781');
      final f2 = MileageTrip.fromFlight(flight.toFlight());
      expect(f2.toRow(), flight.toRow());
    });
  });
}

import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/features/footprint/data/model/achievement.dart';
import 'package:com.rsmn574.app/features/footprint/data/model/footprint_models.dart';
import 'package:com.rsmn574.app/features/footprint/data/model/taiwan_towns.dart';
import 'package:flutter_test/flutter_test.dart';

import 'footprint_test_support.dart';

AchievementProgress _of(List<AchievementProgress> all, AchievementId id) =>
    all.firstWhere((p) => p.id == id);

FootprintSnapshot _snap(List<FootprintCheckIn> c,
        {Set<String> days = const {}}) =>
    FootprintSnapshot(checkIns: c, visitDays: days);

void main() {
  group('TaiwanTowns', () {
    test('368 towns, every TaiwanCity covered, no duplicates within a city',
        () {
      expect(TaiwanCity.all, hasLength(22));
      expect(AchievementRules.coversAllCities(), isTrue);
      var total = 0;
      for (final e in TaiwanTowns.byCity.entries) {
        expect(e.value.toSet(), hasLength(e.value.length), reason: e.key);
        expect(TaiwanCity.tryParse(e.key), isNotNull, reason: e.key);
        total += e.value.length;
      }
      expect(total, TaiwanTowns.total);
      expect(TaiwanTowns.countFor('Taipei'), 12);
      expect(TaiwanTowns.countFor('Kaohsiung'), 38);
      expect(TaiwanTowns.countFor('LienchiangCounty'), 4);
    });

    test('names normalise 台 → 臺', () {
      expect(TaiwanTowns.contains('YunlinCounty', '台西鄉'), isTrue);
      expect(TaiwanTowns.contains('TaitungCounty', ' 台東市 '), isTrue);
      expect(TaiwanTowns.contains('Taipei', '西屯區'), isFalse);
    });
  });

  group('AchievementRules', () {
    test('empty footprint unlocks nothing', () {
      final all = AchievementRules.evaluate(FootprintSnapshot.empty);
      expect(all, hasLength(AchievementId.values.length));
      expect(all.where((p) => p.achieved), isEmpty);
    });

    test('first check-in', () {
      final all =
          AchievementRules.evaluate(_snap([checkIn('Taichung', '西屯區')]));
      expect(_of(all, AchievementId.firstCheckIn).achieved, isTrue);
      expect(_of(all, AchievementId.districts10).current, 1);
      expect(_of(all, AchievementId.cities5).current, 1);
    });

    test('N districts in the same city picks the best city', () {
      final all = AchievementRules.evaluate(_snap([
        for (final t in TaiwanTowns.byCity['Tainan']!.take(5))
          checkIn('Tainan', t),
        for (final t in TaiwanTowns.byCity['Taipei']!.take(3))
          checkIn('Taipei', t),
      ]));
      final p = _of(all, AchievementId.cityDistricts5);
      expect(p.achieved, isTrue);
      expect(p.city, 'Tainan');
      expect(_of(all, AchievementId.cityComplete).achieved, isFalse);
    });

    test('city complete: every district of a city', () {
      final towns = TaiwanTowns.byCity['Chiayi']!; // 嘉義市 2 區
      final partial =
          AchievementRules.evaluate(_snap([checkIn('Chiayi', towns.first)]));
      final p0 = _of(partial, AchievementId.cityComplete);
      expect(p0.achieved, isFalse);
      expect((p0.current, p0.target, p0.city), (1, 2, 'Chiayi'));

      final full = AchievementRules.evaluate(
          _snap([for (final t in towns) checkIn('Chiayi', t)]));
      expect(_of(full, AchievementId.cityComplete).achieved, isTrue);
    });

    test('city complete prefers the highest ratio, not the highest count', () {
      final all = AchievementRules.evaluate(_snap([
        for (final t in TaiwanTowns.byCity['Kaohsiung']!.take(10))
          checkIn('Kaohsiung', t), // 10/38
        checkIn('Hsinchu', '東區'), checkIn('Hsinchu', '北區'), // 2/3
      ]));
      final p = _of(all, AchievementId.cityComplete);
      expect((p.city, p.current, p.target), ('Hsinchu', 2, 3));
    });

    test('22 cities', () {
      final all = AchievementRules.evaluate(_snap([
        for (final c in TaiwanCity.all)
          checkIn(c.tdxCityName, TaiwanTowns.byCity[c.tdxCityName]!.first),
      ]));
      expect(_of(all, AchievementId.allCities).achieved, isTrue);
      expect(_of(all, AchievementId.cities11).achieved, isTrue);
      expect(_of(all, AchievementId.islandAll).achieved, isTrue);
      expect(_of(all, AchievementId.districts10).achieved, isTrue);
    });

    test('outlying islands: Penghu, Kinmen, Lienchiang', () {
      final one =
          AchievementRules.evaluate(_snap([checkIn('KinmenCounty', '金城鎮')]));
      expect(_of(one, AchievementId.islandFirst).achieved, isTrue);
      expect(_of(one, AchievementId.islandAll).current, 1);

      final none =
          AchievementRules.evaluate(_snap([checkIn('TaitungCounty', '綠島鄉')]));
      expect(_of(none, AchievementId.islandFirst).achieved, isFalse,
          reason: '綠島屬臺東縣，不是離島縣');
    });

    test('longest streak counts consecutive local days and ignores gaps', () {
      expect(AchievementRules.longestStreak({}), 0);
      expect(AchievementRules.longestStreak({'2026-12-01'}), 1);
      expect(
          AchievementRules.longestStreak(
              {'2026-12-01', '2026-12-02', '2026-12-03', '2026-12-05'}),
          3);
      // 跨月、跨年
      expect(
          AchievementRules.longestStreak(
              {'2026-12-30', '2026-12-31', '2027-01-01'}),
          3);
      // 夏令時間不影響（以日期計算）
      expect(
          AchievementRules.longestStreak(
              {'2026-03-07', '2026-03-08', '2026-03-09'}),
          3);

      final all = AchievementRules.evaluate(_snap(
        [checkIn('Taipei', '大安區')],
        days: {
          for (var d = 1; d <= 7; d++) '2026-12-${d.toString().padLeft(2, '0')}'
        },
      ));
      expect(_of(all, AchievementId.streak3).achieved, isTrue);
      expect(_of(all, AchievementId.streak7).achieved, isTrue);
      expect(_of(all, AchievementId.streak30).current, 7);
    });

    test('saved unlock time is kept even if progress is not reached any more',
        () {
      final at = DateTime(2026, 1, 1);
      final all = AchievementRules.evaluate(
        FootprintSnapshot(
            checkIns: const [],
            visitDays: const {},
            unlocked: {AchievementId.streak3: at}),
      );
      final p = _of(all, AchievementId.streak3);
      expect(p.achieved, isFalse);
      expect(p.unlocked, isTrue);
      expect(p.unlockedAt, at);
    });

    test('achievement ids are stable storage values', () {
      expect(
          AchievementId.tryParse('cityComplete'), AchievementId.cityComplete);
      expect(AchievementId.tryParse('nope'), isNull);
    });
  });

  group('DistrictVisit', () {
    test('accepts TDX English code or Chinese name, rejects unknown', () {
      final v = DistrictVisit.tryCreate(
          cityValue: 'Taichung', townName: '西屯區', townCode: '66000060')!;
      expect((v.city, v.town, v.key), ('Taichung', '西屯區', 'Taichung|西屯區'));
      expect(DistrictVisit.tryCreate(cityValue: '臺東縣', townName: '台東市')!.key,
          'TaitungCounty|臺東市');
      expect(
          DistrictVisit.tryCreate(cityValue: 'Tokyo', townName: '新宿區'), isNull);
      expect(
          DistrictVisit.tryCreate(cityValue: 'Taipei', townName: ' '), isNull);
    });

    test('day key uses local date', () {
      expect(footprintDayKey(DateTime(2026, 1, 2, 23, 59)), '2026-01-02');
    });
  });
}

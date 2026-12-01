import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:flutter_test/flutter_test.dart';

NextDeparture dep({
  TransitMode mode = TransitMode.bus,
  DepartureSource source = DepartureSource.live,
  String station = 'S1',
  String line = 'R1',
  int? direction = 0,
  required DateTime at,
}) =>
    NextDeparture(
      mode: mode,
      source: source,
      stationId: station,
      stationNameZh: '站$station',
      stationNameEn: 'Stop $station',
      lineId: line,
      lineNameZh: line,
      lineNameEn: line,
      direction: direction,
      departAt: at,
    );

void main() {
  final now = DateTime(2026, 12, 1, 8, 0);
  const ranker = CatchableRanker();

  group('NextDeparture', () {
    test('minutesFrom 無條件捨去且不為負', () {
      expect(
          dep(at: now.add(const Duration(seconds: 179))).minutesFrom(now), 2);
      expect(dep(at: now.subtract(const Duration(minutes: 1))).minutesFrom(now),
          0);
    });

    test('英文名稱缺少時退回中文', () {
      final d = NextDeparture(
        mode: TransitMode.tra,
        source: DepartureSource.live,
        stationId: '1000',
        stationNameZh: '臺北',
        stationNameEn: '',
        lineId: '123',
        lineNameZh: '自強 123',
        lineNameEn: 'Tze-Chiang 123',
        departAt: _epoch,
      );
      expect(d.stationName('en'), '臺北');
      expect(d.lineName('en'), 'Tze-Chiang 123');
      expect(d.lineName('zh'), '自強 123');
    });
  });

  group('CatchableRanker', () {
    test('步行時間含繞行係數與緩衝', () {
      // 140 m × 1.25 ÷ 70 = 2.5 分 = 150 秒，加 1 分鐘緩衝。
      expect(ranker.walkTime(140), const Duration(seconds: 210));
    });

    test('排除來不及、太遠、超出時間範圍的班次', () {
      final soon = dep(line: 'soon', at: now.add(const Duration(minutes: 2)));
      final ok = dep(line: 'ok', at: now.add(const Duration(minutes: 10)));
      final far = dep(
          line: 'far',
          station: 'FAR',
          at: now.add(const Duration(minutes: 10)));
      final late = dep(line: 'late', at: now.add(const Duration(minutes: 120)));
      final result = ranker.rank(
        [soon, ok, far, late],
        distanceOf: (d) => d.stationId == 'FAR' ? 3000 : 280, // 280 m → 6 分鐘
        now: now,
      );
      expect(result.map((c) => c.departure.lineId), ['ok']);
      expect(result.single.leaveWithinMinutes(), 4);
    });

    test('距離未知的班次略過', () {
      final result = ranker.rank(
        [dep(at: now.add(const Duration(minutes: 10)))],
        distanceOf: (_) => null,
        now: now,
      );
      expect(result, isEmpty);
    });

    test('同站同路線同方向只留最早能搭上的一班', () {
      final result = ranker.rank(
        [
          dep(at: now.add(const Duration(minutes: 15))),
          dep(at: now.add(const Duration(minutes: 5))),
          dep(direction: 1, at: now.add(const Duration(minutes: 7))),
        ],
        distanceOf: (_) => 50,
        now: now,
      );
      expect(result, hasLength(2));
      expect(
          result.first.departure.departAt, now.add(const Duration(minutes: 5)));
      expect(result.last.departure.direction, 1);
    });

    test('跨交通工具依到站時間排序，同時間近者與即時優先', () {
      final at = now.add(const Duration(minutes: 12));
      final result = ranker.rank(
        [
          dep(
              mode: TransitMode.tra,
              station: 'T',
              line: 'T1',
              at: now.add(const Duration(minutes: 20))),
          dep(
              mode: TransitMode.metro,
              station: 'M',
              line: 'BL',
              source: DepartureSource.scheduled,
              at: at),
          dep(mode: TransitMode.bus, station: 'B', line: '307', at: at),
          dep(mode: TransitMode.bus, station: 'B2', line: '262', at: at),
        ],
        distanceOf: (d) => switch (d.stationId) { 'B2' => 300.0, _ => 100.0 },
        now: now,
      );
      expect(result.map((c) => c.departure.lineId), ['307', 'BL', '262', 'T1']);
    });

    test('limit 限制筆數', () {
      final result = ranker.rank(
        [
          for (var i = 0; i < 5; i++)
            dep(line: 'L$i', at: now.add(Duration(minutes: 5 + i))),
        ],
        distanceOf: (_) => 10,
        now: now,
        limit: 3,
      );
      expect(result, hasLength(3));
    });
  });
}

final _epoch = DateTime(2026);

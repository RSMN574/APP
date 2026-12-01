import 'package:com.rsmn574.app/core/transit/next_departure.dart';

/// 臺鐵與高鐵 → [NextDeparture]。
///
/// - 臺鐵：TDX v2 `Rail/TRA/LiveBoard/Station/{StationID}`（即時看板，含誤點）。
/// - 高鐵：TDX v2 `Rail/THSR/DailyTimetable/Station/{StationID}/{TrainDate}`（當日站別時刻）。
abstract final class RailDepartureAdapter {
  /// 臺鐵即時看板。時間以 `ScheduledDepartureTime` + `DelayTime` 計算。
  static List<NextDeparture> fromTraLiveBoard(
    Iterable<Map<String, dynamic>> rows, {
    required DateTime now,
  }) {
    final result = <NextDeparture>[];
    for (final row in rows) {
      final scheduled = _clock(
          row['ScheduledDepartureTime'] ?? row['ScheduledArrivalTime'], now);
      if (scheduled == null) continue;
      final delay = _int(row['DelayTime']) ?? 0;
      final departAt = scheduled.add(Duration(minutes: delay));
      if (departAt.isBefore(now)) continue;
      final trainNo = (row['TrainNo'] ?? '').toString();
      if (trainNo.isEmpty) continue;
      final type = _localized(row['TrainTypeName']);
      final station = _localized(row['StationName']);
      final ending = _localized(row['EndingStationName']);
      result.add(NextDeparture(
        mode: TransitMode.tra,
        source: DepartureSource.live,
        stationId: (row['StationID'] ?? '').toString(),
        stationNameZh: station.$1,
        stationNameEn: station.$2,
        lineId: trainNo,
        lineNameZh: _join(_shortTraType(type.$1), trainNo),
        lineNameEn: _join(_shortTraType(type.$2), trainNo),
        headsignZh: ending.$1,
        headsignEn: ending.$2,
        direction: _int(row['Direction']),
        departAt: departAt,
        delayMinutes: delay,
        updatedAt: _iso(row['UpdateTime']),
      ));
    }
    return result;
  }

  /// 高鐵當日站別時刻表（固定班表）。
  static List<NextDeparture> fromThsrStationTimetable(
    Iterable<Map<String, dynamic>> rows, {
    required DateTime now,
  }) {
    final result = <NextDeparture>[];
    for (final row in rows) {
      final departAt = _clock(row['DepartureTime'] ?? row['ArrivalTime'], now);
      if (departAt == null || departAt.isBefore(now)) continue;
      final trainNo = (row['TrainNo'] ?? '').toString();
      if (trainNo.isEmpty) continue;
      final station = _localized(row['StationName']);
      final ending = _localized(row['EndingStationName']);
      result.add(NextDeparture(
        mode: TransitMode.thsr,
        source: DepartureSource.scheduled,
        stationId: (row['StationID'] ?? '').toString(),
        stationNameZh: station.$1,
        stationNameEn: station.$2,
        lineId: trainNo,
        lineNameZh: '高鐵 $trainNo',
        lineNameEn: 'THSR $trainNo',
        headsignZh: ending.$1,
        headsignEn: ending.$2,
        direction: _int(row['Direction']),
        departAt: departAt,
        updatedAt: _iso(row['UpdateTime']),
      ));
    }
    return result;
  }

  /// 「HH:mm」或「HH:mm:ss」→ 今天的時間；比現在早 6 小時以上視為隔天（跨午夜班次）。
  static DateTime? _clock(dynamic raw, DateTime now) {
    if (raw is! String) return null;
    final parts = raw.trim().split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final s = parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;
    if (h == null || m == null || h < 0 || h > 47 || m < 0 || m > 59)
      return null;
    var t = DateTime(now.year, now.month, now.day)
        .add(Duration(hours: h, minutes: m, seconds: s));
    if (now.difference(t) > const Duration(hours: 6)) {
      t = t.add(const Duration(days: 1));
    }
    return t;
  }

  static DateTime? _iso(dynamic raw) => raw is String && raw.isNotEmpty
      ? DateTime.tryParse(raw)?.toLocal()
      : null;

  static int? _int(dynamic raw) =>
      raw is int ? raw : int.tryParse('${raw ?? ''}');

  static (String, String) _localized(dynamic raw) {
    if (raw is Map) {
      final zh = (raw['Zh_tw'] ?? '').toString();
      final en = (raw['En'] ?? '').toString();
      return (zh.isNotEmpty ? zh : en, en.isNotEmpty ? en : zh);
    }
    final s = (raw ?? '').toString();
    return (s, s);
  }

  static String _join(String type, String trainNo) =>
      type.isEmpty ? trainNo : '$type $trainNo';

  /// 「自強(3000)(EMU3000 型電車)」→「自強」、「區間快」維持。
  static String _shortTraType(String name) {
    final i = name.indexOf('(');
    return (i > 0 ? name.substring(0, i) : name).trim();
  }
}

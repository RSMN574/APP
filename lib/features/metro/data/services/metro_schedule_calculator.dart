import '../model/metro_board_models.dart';

/// 由「預定時刻表」推算下一班與目前班距（UseCase：純邏輯，無 I/O）。
///
/// 營運日以凌晨 [serviceDayStartsAtHour] 點為分界：捷運末班車常在 00:xx，
/// 00:30 的班次屬於「前一天」的營運日時刻表，不能用當天星期判斷。
class MetroScheduleCalculator {
  const MetroScheduleCalculator({this.serviceDayStartsAtHour = 4});

  final int serviceDayStartsAtHour;

  /// 目前時間所屬營運日（日期部分）。
  DateTime serviceDate(DateTime now) {
    final d = DateTime(now.year, now.month, now.day);
    return now.hour < serviceDayStartsAtHour ? d.subtract(const Duration(days: 1)) : d;
  }

  /// 把營運日內的 "HH:mm" 轉成實際時間；小於分界點的時刻視為隔天凌晨。
  DateTime? at(DateTime serviceDate, String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    final base = DateTime(serviceDate.year, serviceDate.month, serviceDate.day);
    final dayOffset = h < serviceDayStartsAtHour || h >= 24 ? 1 : 0;
    return base.add(Duration(days: dayOffset, hours: h % 24, minutes: m));
  }

  /// 每個目的地取接下來 [perDestination] 班（依時間排序）。
  List<MetroUpcomingDeparture> upcoming(
    List<MetroStationTimetable> tables,
    DateTime now, {
    int perDestination = 3,
  }) {
    final date = serviceDate(now);
    final byDest = <String, List<MetroUpcomingDeparture>>{};
    for (final t in tables) {
      if (!t.serviceDay.appliesTo(date)) continue;
      for (final e in t.entries) {
        final time = at(date, e.departure.isNotEmpty ? e.departure : e.arrival);
        if (time == null || time.isBefore(now)) continue;
        byDest.putIfAbsent('${t.lineId}|${t.destinationId}', () => []).add(MetroUpcomingDeparture(
              lineId: t.lineId,
              destinationName: t.destinationName,
              at: time,
              direction: t.direction,
            ));
      }
    }
    final out = <MetroUpcomingDeparture>[];
    for (final list in byDest.values) {
      list.sort((a, b) => a.at.compareTo(b.at));
      out.addAll(list.take(perDestination));
    }
    out.sort((a, b) => a.at.compareTo(b.at));
    return out;
  }

  /// 今日適用的首末班車。
  List<MetroFirstLast> firstLastToday(List<MetroFirstLast> all, DateTime now) {
    final date = serviceDate(now);
    final today = all.where((f) => f.serviceDay.appliesTo(date)).toList();
    return today.isNotEmpty ? today : all;
  }

  /// 目前時段的班距（取該車站所屬路線、今日適用、時間區間包含現在者，取最短）。
  MetroHeadway? currentHeadway(List<MetroFrequency> frequencies, Set<String> lineIds, DateTime now) {
    final date = serviceDate(now);
    MetroHeadway? best;
    for (final f in frequencies) {
      if (lineIds.isNotEmpty && !lineIds.contains(f.lineId)) continue;
      if (!f.serviceDay.appliesTo(date)) continue;
      for (final h in f.headways) {
        final start = at(date, h.start);
        final end = at(date, h.end);
        if (start == null || end == null) continue;
        final bool inWindow;
        if (end.isBefore(start)) {
          // 「00:00–23:59」這類起點早於營運日分界、終點晚於分界的時段：
          // 以營運日換算會讓結束早於開始。這是以「時鐘時間」描述的全天時段，
          // 直接比對時分（含凌晨 00:00–04:00 仍在營運的末班時間）。
          final s0 = _minutes(h.start)!, e0 = _minutes(h.end)!;
          final m = now.hour * 60 + now.minute;
          inWindow = m >= s0 && m <= e0;
        } else {
          inWindow = !now.isBefore(start) && now.isBefore(end);
        }
        if (inWindow && (best == null || h.minMinutes < best.minMinutes)) best = h;
      }
    }
    return best;
  }

  static int? _minutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    return h == null || m == null ? null : h * 60 + m;
  }
}

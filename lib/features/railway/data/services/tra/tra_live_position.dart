/// TDX 臺鐵即時位置（v3 TrainLiveBoard）相對於當日時刻表的判斷結果。
enum TraLivePosition {
  /// 列車在時刻表上的停靠站（進站中、在站上或剛離站），可標示目前車站。
  atStop,

  /// 列車正通過不停靠的車站：誤點資訊可信，但時刻表上沒有對應的列可標示。
  passing,

  /// 位置或誤點與時刻表明顯不符（例如前一班的殘留資料），不應顯示。
  stale,
}

/// 表定時間與「實際時間 − 誤點」最多可相差幾分鐘。
const _maxScheduleDriftMinutes = 120;

/// 判斷即時位置是否可信。
///
/// 以「現在 − 誤點」對照該站的表定發車（或到站）時間，差值取 −12 到 +12 小時之間的
/// 最近值，所以列車在表定時間前就進站（差值為負）或跨越午夜都不會被誤判。
TraLivePosition checkTraLivePosition({
  required List<dynamic> stopTimes,
  required String? stationId,
  required int delayMinutes,
  required DateTime now,
}) {
  if (stationId == null || stationId.isEmpty || stopTimes.isEmpty) {
    return TraLivePosition.stale;
  }
  if (delayMinutes < -5 || delayMinutes > 180) return TraLivePosition.stale;

  final stop = stopTimes.cast<Object?>().firstWhere(
        (s) => s is Map && s['StationID'] == stationId,
        orElse: () => null,
      );
  // TrainLiveBoard 也會回報通過但不停靠的車站
  if (stop is! Map) return TraLivePosition.passing;

  final scheduled = _minutesOfDay(stop['DepartureTime']) ??
      _minutesOfDay(stop['ArrivalTime']);
  if (scheduled == null) return TraLivePosition.atStop;

  final nowMinutes = now.hour * 60 + now.minute;
  // 只取 [-720, 720) 之間的差值：負數代表比表定（含誤點）早
  final drift = (nowMinutes - delayMinutes - scheduled + 720) % (24 * 60) - 720;
  return drift.abs() > _maxScheduleDriftMinutes
      ? TraLivePosition.stale
      : TraLivePosition.atStop;
}

int? _minutesOfDay(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value.trim());
  if (match == null) return null;
  return int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
}

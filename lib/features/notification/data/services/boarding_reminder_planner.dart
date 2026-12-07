import '../model/boarding_reminder.dart';

/// 一筆上車提醒在某次檢查後該怎麼處理。
sealed class BoardingDecision {
  const BoardingDecision();
}

/// 發出通知（之後標記為已通知）。
class NotifyNow extends BoardingDecision {
  const NotifyNow(this.minutes);

  /// 目前預估還有幾分鐘到站。
  final int minutes;
}

/// 稍後再檢查。
class CheckAt extends BoardingDecision {
  const CheckAt(this.at);
  final DateTime at;
}

/// 移除（逾時未到站，或已通知且已過當天）。
class Drop extends BoardingDecision {
  const Drop();
}

/// 上車提醒的判斷規則。純函式：不呼叫外掛、不讀時鐘（[now] 由呼叫端傳入）。
abstract final class BoardingReminderPlanner {
  /// 建立後超過這段時間仍未到站就放棄（避免背景永遠檢查下去）。
  static const maxActive = Duration(hours: 3);

  /// 兩次檢查最短間隔（系統鬧鐘也不保證更短）。
  static const minInterval = Duration(minutes: 1);

  /// 兩次檢查最長間隔（預估時間會變動，不能等太久）。
  static const maxInterval = Duration(minutes: 10);

  /// 沒有即時預估（尚未發車、末班已過等）時的檢查間隔。
  static const noEstimateInterval = Duration(minutes: 3);

  /// 查詢失敗後的重試間隔。
  static const retryInterval = Duration(minutes: 1);

  /// [estimateSeconds]：這次查到的預估到站秒數；沒有即時預估時為 null。
  /// [fetchFailed]：這次查詢失敗（網路、TDX 錯誤）。
  static BoardingDecision evaluate(
    BoardingReminder reminder, {
    required DateTime now,
    int? estimateSeconds,
    bool fetchFailed = false,
  }) {
    if (reminder.isNotified) {
      return _isSameDay(reminder.notifiedAt!, now)
          ? CheckAt(_endOfDay(now))
          : const Drop();
    }
    if (now.difference(reminder.createdAt) >= maxActive) return const Drop();
    if (fetchFailed) return CheckAt(now.add(retryInterval));
    if (estimateSeconds == null || estimateSeconds < 0) {
      return CheckAt(now.add(noEstimateInterval));
    }
    final lead = reminder.leadMinutes * 60;
    if (estimateSeconds <= lead) return NotifyNow(estimateSeconds ~/ 60);

    // 預估在「提醒時間點」前 1 分鐘再查一次（預估會變動，最長等 10 分鐘）。
    var wait = Duration(seconds: estimateSeconds - lead) - minInterval;
    if (wait < minInterval) wait = minInterval;
    if (wait > maxInterval) wait = maxInterval;
    return CheckAt(now.add(wait));
  }

  /// 已通知的提醒只用來去重，不需要喚醒檢查：排程時忽略。
  static bool needsWakeUp(BoardingReminder reminder) => !reminder.isNotified;

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime _endOfDay(DateTime now) =>
      DateTime(now.year, now.month, now.day + 1);
}

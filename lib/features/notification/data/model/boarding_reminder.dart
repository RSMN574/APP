/// 公車「上車提醒」：預估到站時間小於 [leadMinutes] 分鐘時通知一次。
///
/// 存在 SharedPreferences（見 `BoardingReminderStore`），是背景檢查唯一的資料來源；
/// 系統鬧鐘只是「下次什麼時候檢查」的快取，任何時候都能由這份清單重建。
class BoardingReminder {
  const BoardingReminder({
    required this.routeName,
    required this.routeId,
    required this.city,
    required this.stopId,
    required this.stopName,
    required this.leadMinutes,
    required this.createdAt,
    this.notifiedAt,
  });

  /// 預設提前幾分鐘提醒（與舊版固定 5 分鐘相同）。
  static const defaultLeadMinutes = 5;

  /// 使用者可選的提前分鐘數。
  static const leadChoices = [3, 5, 10];

  /// TDX 路線名稱（查詢預估到站用）。
  final String routeName;
  final String routeId;

  /// TDX 城市名稱（例如 `Taichung`）。
  final String city;
  final String stopId;

  /// 顯示用站名。
  final String stopName;
  final int leadMinutes;
  final DateTime createdAt;

  /// 已通知的時間；已通知的提醒保留到當天結束，避免同一天被重複加入、重複通知。
  final DateTime? notifiedAt;

  bool get isNotified => notifiedAt != null;

  /// 同一路線、同一站只會有一筆。
  String get key => 'bus|$city|$routeId|$stopId';

  BoardingReminder markNotified(DateTime at) => BoardingReminder(
        routeName: routeName,
        routeId: routeId,
        city: city,
        stopId: stopId,
        stopName: stopName,
        leadMinutes: leadMinutes,
        createdAt: createdAt,
        notifiedAt: at,
      );

  Map<String, dynamic> toJson() => {
        'v': 2,
        'routeName': routeName,
        'routeId': routeId,
        'city': city,
        'stopId': stopId,
        'stopName': stopName,
        'leadMinutes': leadMinutes,
        'createdAt': createdAt.millisecondsSinceEpoch,
        if (notifiedAt != null)
          'notifiedAt': notifiedAt!.millisecondsSinceEpoch,
      };

  /// 解析目前格式（v2）或舊版 `reminderTasks` 的任務資料；欄位不足時回傳 null。
  ///
  /// 舊版沒有建立時間：以 [now] 當作建立時間（因此會在 [now] 之後依新規則過期）。
  static BoardingReminder? fromJson(Map<String, dynamic> json,
      {required DateTime now}) {
    if (json['v'] == 2) {
      final routeName = '${json['routeName'] ?? ''}';
      final routeId = '${json['routeId'] ?? ''}';
      final city = '${json['city'] ?? ''}';
      final stopId = '${json['stopId'] ?? ''}';
      final created = json['createdAt'];
      if ([routeName, routeId, city, stopId].any((v) => v.isEmpty) ||
          created is! int) {
        return null;
      }
      final notified = json['notifiedAt'];
      final lead = json['leadMinutes'];
      return BoardingReminder(
        routeName: routeName,
        routeId: routeId,
        city: city,
        stopId: stopId,
        stopName: '${json['stopName'] ?? ''}',
        leadMinutes: lead is int && lead > 0 ? lead : defaultLeadMinutes,
        createdAt: DateTime.fromMillisecondsSinceEpoch(created),
        notifiedAt: notified is int
            ? DateTime.fromMillisecondsSinceEpoch(notified)
            : null,
      );
    }

    // 舊版（arrival_reminder_task 第一代）：只支援公車，已通知者不再遷移。
    if (json['transportType'] != 'bus' || json['notified'] == true) return null;
    final routeName = '${json['routeName'] ?? ''}'.trim();
    final routeId = '${json['routeID'] ?? ''}'.trim();
    final city = '${json['city'] ?? ''}'.trim();
    final stopId = '${json['stopID'] ?? ''}'.trim();
    if ([routeName, routeId, city, stopId].any((v) => v.isEmpty)) return null;
    return BoardingReminder(
      routeName: routeName,
      routeId: routeId,
      city: city,
      stopId: stopId,
      stopName: '${json['UserDestinationStopName'] ?? ''}',
      leadMinutes: defaultLeadMinutes,
      createdAt: now,
    );
  }
}

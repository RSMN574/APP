import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_widget/home_widget.dart';

import 'package:com.rsmn574.app/core/localization/background_l10n.dart';
import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';

import '../model/boarding_reminder.dart';
import 'boarding_reminder_planner.dart';
import 'boarding_reminder_store.dart';

export '../model/boarding_reminder.dart' show BoardingReminder;

/// 背景檢查用的鬧鐘 ID（與舊版相同：新的單次鬧鐘會取代舊版每分鐘一次的週期鬧鐘）。
const int _alarmId = 9999;
const String _channelId = 'arrival_alerts_channel';
const String _alightingChannelId = 'alighting_alerts_channel';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

const InitializationSettings _notificationSettings = InitializationSettings(
  android: AndroidInitializationSettings('@mipmap/ic_launcher'),
);

const _store = BoardingReminderStore();

NotificationDetails _arrivalDetails(AppLocalizations l10n) =>
    NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        l10n.busReminderChannelName,
        channelDescription: l10n.busReminderTitle,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
    );

NotificationDetails _alightingDetails(AppLocalizations l10n) =>
    NotificationDetails(
      android: AndroidNotificationDetails(
        _alightingChannelId,
        l10n.alightingChannelName,
        channelDescription: l10n.alightingTitle,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        category: AndroidNotificationCategory.reminder,
      ),
    );

/// 在 main() 的 runApp() 之前呼叫。
Future<void> initializeArrivalReminderService() async {
  WidgetsFlutterBinding.ensureInitialized();

  final initialized = await AndroidAlarmManager.initialize();
  debugPrint('[ArrivalReminder] AlarmManager initialized: $initialized');

  await flutterLocalNotificationsPlugin.initialize(_notificationSettings);

  final androidPlugin =
      flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  final permissionGranted =
      await androidPlugin?.requestNotificationsPermission();
  debugPrint('[ArrivalReminder] Notification permission: $permissionGranted');

  // App 啟動時依清單重建下一次檢查（清單是唯一來源，鬧鐘可能因強制停止等原因遺失）。
  try {
    await _reconcile(await _store.load(now: DateTime.now()), DateTime.now());
  } on Exception catch (e) {
    debugPrint('[ArrivalReminder] reconcile failed: $e');
  }
}

/// 查詢 TDX 公車預估到站資料。
Future<List<dynamic>> fetchBusTimeByTask(
  String routeName,
  String routeID,
  String city,
  String stopID,
) async {
  final filter = "StopID eq '$stopID' and RouteID eq '$routeID'";

  final uri = Uri.https(
    'tdx.transportdata.tw',
    '/api/basic/v2/Bus/EstimatedTimeOfArrival/City/$city/$routeName',
    {
      r'$filter': filter,
      r'$format': 'JSON',
    },
  );

  final response = await TdxApiClient().getRaw(
    uri,
    headers: const {'accept': 'application/json'},
  );

  if (response.statusCode != 200) {
    throw HttpException('TDX HTTP ${response.statusCode}', uri: uri);
  }

  final decoded = jsonDecode(response.body);
  if (decoded is! List) {
    throw const FormatException('TDX 回傳格式不是清單');
  }
  return decoded;
}

/// 穩定的通知 ID。
int _notificationId(String key) {
  var hash = 0;
  for (final unit in key.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash == 0 ? 1 : hash;
}

/// 從預估資料取出指定路線、站牌的 EstimateTime（秒）；沒有即時預估時回傳 null。
int? _estimateSeconds(List<dynamic> data, BoardingReminder r) {
  int? best;
  for (final item in data) {
    if (item is! Map) continue;
    if ('${item['RouteID']}' != r.routeId || '${item['StopID']}' != r.stopId) {
      continue;
    }
    final estimate = item['EstimateTime'];
    final seconds =
        estimate is num ? estimate.round() : int.tryParse('${estimate ?? ''}');
    if (seconds != null && seconds >= 0 && (best == null || seconds < best)) {
      best = seconds;
    }
  }
  return best;
}

/// 背景檢查入口（AlarmManager 回呼，必須是頂層函式）。
///
/// 依清單逐筆查詢預估到站 → 依 [BoardingReminderPlanner] 決定通知／下次檢查／移除
/// → 寫回清單 → 只排一個「最早需要檢查」的單次鬧鐘；清單沒有待檢查的提醒時取消鬧鐘。
@pragma('vm:entry-point')
Future<void> backgroundTask() async {
  try {
    DartPluginRegistrant.ensureInitialized();
    await flutterLocalNotificationsPlugin.initialize(_notificationSettings);

    final now = DateTime.now();
    final reminders = await _store.load(now: now);
    if (reminders.isEmpty) {
      await AndroidAlarmManager.cancel(_alarmId);
      return;
    }

    AppLocalizations? l10n;
    final kept = <BoardingReminder>[];
    DateTime? nextCheck;
    for (final r in reminders) {
      if (!BoardingReminderPlanner.needsWakeUp(r)) {
        if (BoardingReminderPlanner.evaluate(r, now: now) is! Drop) kept.add(r);
        continue;
      }
      int? seconds;
      var failed = false;
      try {
        seconds = _estimateSeconds(
          await fetchBusTimeByTask(r.routeName, r.routeId, r.city, r.stopId),
          r,
        );
      } on Exception catch (e) {
        // 查詢失敗：保留提醒，1 分鐘後重試。
        debugPrint('[ArrivalReminder] fetch failed: $e');
        failed = true;
      }
      final decision = BoardingReminderPlanner.evaluate(
        r,
        now: now,
        estimateSeconds: seconds,
        fetchFailed: failed,
      );
      switch (decision) {
        case NotifyNow():
          l10n ??= await loadBackgroundL10n();
          await flutterLocalNotificationsPlugin.show(
            _notificationId(r.key),
            l10n.busReminderTitle,
            l10n.busReminderBody(r.routeName, r.stopName),
            _arrivalDetails(l10n),
          );
          kept.add(r.markNotified(now));
        case CheckAt(:final at):
          kept.add(r);
          if (nextCheck == null || at.isBefore(nextCheck)) nextCheck = at;
        case Drop():
          break;
      }
    }

    await _store.save(kept);
    await _reconcile(kept, now, at: nextCheck);
  } on Exception catch (error, stackTrace) {
    debugPrint('[ArrivalReminder] 背景工作失敗：$error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

/// 依清單排下一次檢查（只排一個單次鬧鐘）。
///
/// 有精準鬧鐘權限時用精準鬧鐘；沒有時改用非精準（`android_alarm_manager_plus` 在權限
/// 被撤銷時排精準鬧鐘只會記錄錯誤、不會排程，提醒會靜默失效）。
///
/// [at] 為背景檢查依預估時間算出的最早下次檢查時間；新增提醒、App 啟動時不傳，
/// 1 分鐘後檢查（之後再由背景檢查依預估時間拉長間隔）。
Future<void> _reconcile(
  List<BoardingReminder> reminders,
  DateTime now, {
  DateTime? at,
}) async {
  final pending = reminders.where(BoardingReminderPlanner.needsWakeUp).toList();
  if (pending.isEmpty) {
    await AndroidAlarmManager.cancel(_alarmId);
    return;
  }
  final earliest = now.add(BoardingReminderPlanner.minInterval);
  final when = at == null || at.isBefore(earliest) ? earliest : at;
  final exact = await _canScheduleExact();
  final scheduled = await AndroidAlarmManager.oneShotAt(
    when,
    _alarmId,
    backgroundTask,
    exact: exact,
    allowWhileIdle: true,
    wakeup: true,
    rescheduleOnReboot: true,
  );
  if (!scheduled) {
    throw const BoardingReminderScheduleException();
  }
}

Future<bool> _canScheduleExact() async {
  try {
    // home_widget 直接轉呼叫 AlarmManager.canScheduleExactAlarms()（背景 isolate 也可用）。
    return await HomeWidget.canScheduleExactWidgetUpdates() ?? false;
  } on Exception {
    return false;
  }
}

/// 建立公車上車提醒：預估到站小於 [leadMinutes] 分鐘時通知一次。
///
/// 目前只支援公車（[transportType] 為 `bus`）；其他類型丟出 [ArgumentError]。
/// 同一路線同一站已有提醒（含今天已通知過）時不重複建立。
Future<void> startReminder({
  required String transportType,
  required String routeName,
  required String routeID,
  required String city,
  String? stopID,
  required String UserStartingStopName,
  required String UserDestinationStopName,
  int leadMinutes = BoardingReminder.defaultLeadMinutes,
}) async {
  final normalizedStopID = stopID?.trim() ?? '';

  if (transportType != 'bus') {
    throw ArgumentError('目前只支援公車到站提醒');
  }
  if (routeName.trim().isEmpty ||
      routeID.trim().isEmpty ||
      city.trim().isEmpty ||
      normalizedStopID.isEmpty) {
    throw ArgumentError('路線名稱、路線 ID、城市及站牌 ID 不可為空');
  }

  final now = DateTime.now();
  final reminders = await _store.load(now: now);
  final reminder = BoardingReminder(
    routeName: routeName.trim(),
    routeId: routeID.trim(),
    city: city.trim(),
    stopId: normalizedStopID,
    stopName: UserDestinationStopName,
    leadMinutes: leadMinutes,
    createdAt: now,
  );
  final index = reminders.indexWhere((r) => r.key == reminder.key);
  if (index == -1) {
    reminders.add(reminder);
  } else if (!reminders[index].isNotified) {
    // 尚未通知：以新的設定（例如提前分鐘數）取代。
    reminders[index] = reminder;
  }
  await _store.save(reminders);
  await _reconcile(reminders, now);
  debugPrint('[ArrivalReminder] 提醒建立成功：${reminder.key}');
}

/// 移除指定路線的所有提醒。
Future<void> removeReminder(String routeID) =>
    _removeWhere((r) => r.routeId == routeID);

/// 移除指定站牌的提醒。
Future<void> removeReminderByStop({
  required String routeID,
  required String city,
  required String stopID,
}) =>
    _removeWhere(
        (r) => r.routeId == routeID && r.city == city && r.stopId == stopID);

Future<void> _removeWhere(bool Function(BoardingReminder) test) async {
  final now = DateTime.now();
  final reminders = await _store.load(now: now);
  final remaining = <BoardingReminder>[];
  for (final r in reminders) {
    if (test(r)) {
      await flutterLocalNotificationsPlugin.cancel(_notificationId(r.key));
    } else {
      remaining.add(r);
    }
  }
  await _store.save(remaining);
  await _reconcile(remaining, now);
}

/// 下車提醒的通知（由 `AlightingReminderController` 呼叫）。
Future<void> showAlightingNotification({
  required String stopName,
  required AppLocalizations l10n,
}) {
  return flutterLocalNotificationsPlugin.show(
    _notificationId('alighting|$stopName'),
    l10n.alightingTitle,
    l10n.alightingBody(stopName),
    _alightingDetails(l10n),
  );
}

/// 手動測試本機通知。
Future<void> testTask() async {
  final l10n = await loadBackgroundL10n();
  await flutterLocalNotificationsPlugin.show(
    777001,
    l10n.busReminderTestTitle,
    l10n.busReminderTestBody,
    _arrivalDetails(l10n),
  );
}

/// 系統拒絕建立背景檢查鬧鐘。
class BoardingReminderScheduleException implements Exception {
  const BoardingReminderScheduleException();

  @override
  String toString() => 'BoardingReminderScheduleException';
}

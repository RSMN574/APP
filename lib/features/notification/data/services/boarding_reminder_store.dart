import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/boarding_reminder.dart';

/// 上車提醒清單（SharedPreferences）。前景與背景 isolate 共用。
///
/// 第一次讀取時把舊版 `reminderTasks`（固定 5 分鐘、通知後不移除）遷移過來並刪除舊 key。
class BoardingReminderStore {
  const BoardingReminderStore();

  static const storageKey = 'boardingReminders.v2';
  static const legacyKey = 'reminderTasks';

  Future<List<BoardingReminder>> load({required DateTime now}) async {
    final prefs = await SharedPreferences.getInstance();
    // 背景 isolate 寫入的內容要重新讀取才看得到。
    await prefs.reload();
    final reminders = <String, BoardingReminder>{};
    for (final raw in [
      ...?prefs.getStringList(storageKey),
      ...?prefs.getStringList(legacyKey),
    ]) {
      final r = _decode(raw, now);
      if (r != null) reminders.putIfAbsent(r.key, () => r);
    }
    if (prefs.containsKey(legacyKey)) {
      await _write(prefs, reminders.values);
      await prefs.remove(legacyKey);
    }
    return reminders.values.toList();
  }

  Future<void> save(Iterable<BoardingReminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    await _write(prefs, reminders);
  }

  static Future<void> _write(
      SharedPreferences prefs, Iterable<BoardingReminder> reminders) async {
    final ok = await prefs.setStringList(
      storageKey,
      [for (final r in reminders) jsonEncode(r.toJson())],
    );
    if (!ok) throw const BoardingReminderSaveException();
  }

  static BoardingReminder? _decode(String raw, DateTime now) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return BoardingReminder.fromJson(Map<String, dynamic>.from(decoded),
          now: now);
    } on FormatException {
      return null;
    }
  }
}

/// 寫入 SharedPreferences 失敗（是 [Exception]，呼叫端可以顯示「設定提醒失敗」）。
class BoardingReminderSaveException implements Exception {
  const BoardingReminderSaveException();

  @override
  String toString() => 'BoardingReminderSaveException';
}

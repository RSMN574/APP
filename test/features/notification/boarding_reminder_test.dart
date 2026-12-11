import 'dart:convert';

import 'package:com.rsmn574.app/features/notification/data/model/boarding_reminder.dart';
import 'package:com.rsmn574.app/features/notification/data/services/boarding_reminder_planner.dart';
import 'package:com.rsmn574.app/features/notification/data/services/boarding_reminder_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final now = DateTime(2026, 12, 2, 8, 0);

BoardingReminder reminder(
        {int lead = 5, DateTime? createdAt, DateTime? notifiedAt}) =>
    BoardingReminder(
      routeName: '300',
      routeId: '300',
      city: 'Taichung',
      stopId: 'S1',
      stopName: '臺中二中',
      leadMinutes: lead,
      createdAt: createdAt ?? now.subtract(const Duration(minutes: 1)),
      notifiedAt: notifiedAt,
    );

void main() {
  group('BoardingReminderPlanner', () {
    test('預估小於等於提前時間 → 通知', () {
      final d = BoardingReminderPlanner.evaluate(reminder(),
          now: now, estimateSeconds: 280);
      expect(d, isA<NotifyNow>().having((n) => n.minutes, 'minutes', 4));
      expect(
          BoardingReminderPlanner.evaluate(reminder(),
              now: now, estimateSeconds: 300),
          isA<NotifyNow>());
    });

    test('預估還很久 → 在提醒時間點前 1 分鐘再查，最長 10 分鐘', () {
      // 12 分鐘到站、提前 5 分鐘 → 6 分鐘後再查。
      final soon = BoardingReminderPlanner.evaluate(reminder(),
          now: now, estimateSeconds: 12 * 60);
      expect(
          soon,
          isA<CheckAt>()
              .having((c) => c.at, 'at', now.add(const Duration(minutes: 6))));
      // 40 分鐘到站 → 上限 10 分鐘。
      final far = BoardingReminderPlanner.evaluate(reminder(),
          now: now, estimateSeconds: 40 * 60);
      expect((far as CheckAt).at, now.add(const Duration(minutes: 10)));
      // 剛好超過提前時間一點點 → 下限 1 分鐘。
      final edge = BoardingReminderPlanner.evaluate(reminder(),
          now: now, estimateSeconds: 5 * 60 + 20);
      expect((edge as CheckAt).at, now.add(const Duration(minutes: 1)));
    });

    test('提前 10 分鐘的提醒用自己的門檻', () {
      expect(
          BoardingReminderPlanner.evaluate(reminder(lead: 10),
              now: now, estimateSeconds: 9 * 60),
          isA<NotifyNow>());
      expect(
          BoardingReminderPlanner.evaluate(reminder(lead: 3),
              now: now, estimateSeconds: 4 * 60),
          isA<CheckAt>());
    });

    test('沒有即時預估 → 3 分鐘後；查詢失敗 → 1 分鐘後重試', () {
      expect(
          (BoardingReminderPlanner.evaluate(reminder(), now: now) as CheckAt)
              .at,
          now.add(const Duration(minutes: 3)));
      expect(
          (BoardingReminderPlanner.evaluate(reminder(),
                  now: now, fetchFailed: true) as CheckAt)
              .at,
          now.add(const Duration(minutes: 1)));
    });

    test('建立超過 3 小時仍未到站 → 移除', () {
      final old = reminder(createdAt: now.subtract(const Duration(hours: 3)));
      expect(
          BoardingReminderPlanner.evaluate(old,
              now: now, estimateSeconds: 20 * 60),
          isA<Drop>());
    });

    test('已通知：當天保留（不需喚醒），隔天移除', () {
      final notified = reminder(notifiedAt: now);
      expect(BoardingReminderPlanner.needsWakeUp(notified), isFalse);
      expect(
          BoardingReminderPlanner.evaluate(notified,
              now: now.add(const Duration(hours: 2))),
          isA<CheckAt>());
      expect(
          BoardingReminderPlanner.evaluate(notified,
              now: now.add(const Duration(days: 1))),
          isA<Drop>());
    });
  });

  group('BoardingReminder JSON', () {
    test('v2 來回轉換', () {
      final r = reminder(lead: 10, notifiedAt: now);
      final back = BoardingReminder.fromJson(r.toJson(), now: now)!;
      expect(back.key, r.key);
      expect(back.leadMinutes, 10);
      expect(back.notifiedAt, now);
    });

    test('舊版任務：未通知的公車遷移為 5 分鐘提醒；已通知或欄位不足者略過', () {
      final legacy = BoardingReminder.fromJson({
        'taskKey': 'bus|Taichung|300|S1',
        'transportType': 'bus',
        'routeName': '300',
        'routeID': '300',
        'city': 'Taichung',
        'stopID': 'S1',
        'UserDestinationStopName': '臺中二中',
        'notified': false,
      }, now: now)!;
      expect(legacy.key, 'bus|Taichung|300|S1');
      expect(legacy.leadMinutes, 5);
      expect(legacy.createdAt, now);
      expect(
          BoardingReminder.fromJson({'transportType': 'bus', 'notified': true},
              now: now),
          isNull);
      expect(
          BoardingReminder.fromJson(
              {'transportType': 'bus', 'routeName': '300'},
              now: now),
          isNull);
    });
  });

  group('BoardingReminderStore', () {
    test('讀取時遷移舊版 key 並刪除，去除重複', () async {
      SharedPreferences.setMockInitialValues({
        BoardingReminderStore.legacyKey: [
          jsonEncode({
            'transportType': 'bus',
            'routeName': '300',
            'routeID': '300',
            'city': 'Taichung',
            'stopID': 'S1',
            'UserDestinationStopName': '臺中二中',
            'notified': false,
          }),
          jsonEncode({'transportType': 'bus', 'notified': true}),
          'not json',
        ],
        BoardingReminderStore.storageKey: [
          jsonEncode(reminder(lead: 10).toJson())
        ],
      });
      const store = BoardingReminderStore();
      final loaded = await store.load(now: now);
      expect(loaded, hasLength(1));
      expect(loaded.single.leadMinutes, 10, reason: '新格式優先於舊版同一筆');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(BoardingReminderStore.legacyKey), isFalse);
      expect(
          prefs.getStringList(BoardingReminderStore.storageKey), hasLength(1));
    });
  });
}

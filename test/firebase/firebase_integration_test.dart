import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:com.rsmn574.app/firebase/app_check_service.dart';
import 'package:com.rsmn574.app/firebase/fcm.dart';
import 'package:com.rsmn574.app/firebase/remote_config_service.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Analytics 的隱私、開關、節流測試在 test/core/analytics/analytics_service_test.dart。
  test('analytics is a no-op without Firebase and never throws', () async {
    final service = AnalyticsService(debugBuild: false);
    await service.logFeatureUsage('nearby_metro');
    await service.logCitySelection(city: 'Taichung', source: 'manual');
    await service.logAppOpen();
    await service.logScreenView('home');
  });

  group('App Check providers', () {
    test('release uses Play Integrity / DeviceCheck, debug uses debug provider',
        () {
      expect(AppCheckService.androidProviderFor(release: true),
          AndroidProvider.playIntegrity);
      expect(AppCheckService.androidProviderFor(release: false),
          AndroidProvider.debug);
      expect(AppCheckService.appleProviderFor(release: true),
          AppleProvider.deviceCheck);
      expect(AppCheckService.appleProviderFor(release: false),
          AppleProvider.debug);
    });

    test('activate is a no-op when Firebase is not initialised', () async {
      await AppCheckService.activate();
      expect(AppCheckService.activated, isFalse);
    });
  });

  group('Remote Config', () {
    setUp(AppRemoteConfig.reset);

    test('defaults equal current behaviour and are used without Firebase',
        () async {
      expect(RemoteConfigKeys.defaults[RemoteConfigKeys.nearbyMetroLimit], 5);
      await AppRemoteConfig.initialize();
      expect(AppRemoteConfig.nearbyMetroLimit, 5);
    });
  });

  group('FCM background notification', () {
    test('notification messages are left to the system (no duplicate)', () {
      const m = RemoteMessage(
          notification: RemoteNotification(title: 'T', body: 'B'));
      expect(backgroundNotificationContent(m), isNull);
    });

    test('data-only messages with title/body are shown', () {
      const m = RemoteMessage(data: {'title': '到站提醒', 'body': '300 即將進站'});
      expect(
          backgroundNotificationContent(m), (title: '到站提醒', body: '300 即將進站'));
    });

    test('empty data-only messages show nothing (no blank notification)', () {
      expect(
          backgroundNotificationContent(const RemoteMessage(data: {'k': 'v'})),
          isNull);
      expect(backgroundNotificationContent(const RemoteMessage()), isNull);
    });
  });

  group('FCM message → 訊息頁紀錄', () {
    final now = DateTime(2026, 12, 1, 9, 30);

    test(
        'notification messages are recorded (background ones used to be dropped)',
        () {
      const m = RemoteMessage(
          notification: RemoteNotification(title: '公告', body: '系統維護'));
      expect(notificationRecordFor(m, now: now), {
        'title': '公告',
        'description': '系統維護',
        'time': now.toString(),
      });
    });

    test('data-only messages with title/body are recorded', () {
      const m = RemoteMessage(data: {'title': '到站提醒', 'body': '300 即將進站'});
      expect(notificationRecordFor(m, now: now)?['title'], '到站提醒');
      expect(notificationRecordFor(m, now: now)?['description'], '300 即將進站');
    });

    test('missing title or body falls back to placeholders', () {
      const m = RemoteMessage(notification: RemoteNotification(body: '只有內容'));
      expect(notificationRecordFor(m, now: now)?['title'], '無標題');
    });

    test('messages without any text are not recorded', () {
      expect(
          notificationRecordFor(const RemoteMessage(data: {'k': 'v'})), isNull);
      expect(notificationRecordFor(const RemoteMessage()), isNull);
    });
  });
}

import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../database/sql/sqlite.dart';
import '../firebase_options.dart';
import 'package:com.rsmn574.app/core/logging/dev_log.dart';

FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
String? FCMtoken;

int _notificationId(RemoteMessage message) {
  final seed =
      '${message.messageId ?? ''}|${message.sentTime?.millisecondsSinceEpoch ?? 0}';
  var hash = 0;
  for (final unit in seed.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash == 0 ? 1 : hash;
}

// 初始化本地通知插件
Future<void> initializeNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
}

StreamSubscription<RemoteMessage>? _onMessageSubscription;
StreamSubscription<RemoteMessage>? _onMessageOpenedAppSubscription;

void setupForegroundMessageHandler() {
  // 先取消已有的监听器，避免重复触发
  _onMessageSubscription?.cancel();

  devLog("前台消息处理已启动");
  _onMessageSubscription =
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final record = notificationRecordFor(message);
    if (record == null) return;
    unawaited(_persistAndShowNotification(message, record));
  });
}

/// 推播要寫進「訊息」頁的資料；同時支援 `notification` 與僅含 data 的訊息。
///
/// 標題與內容都沒有時回傳 null（例如純資料同步訊息），不寫入也不顯示。
@visibleForTesting
Map<String, String>? notificationRecordFor(RemoteMessage message,
    {DateTime? now}) {
  final title =
      message.notification?.title ?? message.data['title']?.toString() ?? '';
  final body =
      message.notification?.body ?? message.data['body']?.toString() ?? '';
  if (title.isEmpty && body.isEmpty) return null;
  return {
    'title': title.isEmpty ? '無標題' : title,
    'description': body.isEmpty ? '無内容' : body,
    'time': (now ?? DateTime.now()).toString(),
  };
}

Future<void> _persistNotification(Map<String, String> record) async {
  try {
    await DatabaseHelper().insertNotification(record);
  } catch (error, stackTrace) {
    debugPrint('Unable to persist notification: $error');
    debugPrint('$stackTrace');
  }
}

Future<void> _persistAndShowNotification(
  RemoteMessage message,
  Map<String, String> record,
) async {
  await _persistNotification(record);
  await flutterLocalNotificationsPlugin.show(
    _notificationId(message),
    record['title'],
    record['description'],
    _androidNotificationDetails,
  );
}

void disposeFirebaseMessagingListeners() {
  _onMessageSubscription?.cancel();
  _onMessageSubscription = null;
  _onMessageOpenedAppSubscription?.cancel();
  _onMessageOpenedAppSubscription = null;
}

// 前景與背景 isolate 共用的通知樣式
const NotificationDetails _androidNotificationDetails = NotificationDetails(
  android: AndroidNotificationDetails(
    'high_importance_channel', // 通知渠道 ID
    'High Importance Notifications', // 通知渠道名称
    channelDescription: 'This channel is used for important notifications.',
    importance: Importance.max,
    priority: Priority.high,
  ),
);

// 请求通知权限
Future<void> requestPermission() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  unawaited(AnalyticsService.instance.logPermissionResult(
    permissionType: 'notification',
    result: switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized => 'granted',
      AuthorizationStatus.provisional => 'provisional',
      AuthorizationStatus.denied => 'denied',
      AuthorizationStatus.notDetermined => 'not_determined',
    },
  ));
  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    devLog('User granted permission');
  } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    devLog('User granted provisional permission');
  } else {
    devLog('User declined or has not accepted permission');
  }
}

// 初始化 Firebase Messaging 并获取设备令牌
Future<void> setupFirebaseMessaging() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // 创建通知渠道
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  // 获取设备令牌
  FCMtoken = await messaging.getToken();
  // QA B23：FCM Token 是裝置識別碼，release/profile 不可寫入 logcat。
  // 不把完整 Token 寫入日誌（logcat 可被其他工具讀取）。
  if (kDebugMode) debugPrint('FCM token acquired: ${FCMtoken != null}');

  final initialMessage = await messaging.getInitialMessage();
  if (initialMessage != null) {
    debugPrint('App opened from notification: ${initialMessage.messageId}');
  }

  // 处理点击通知
  _onMessageOpenedAppSubscription?.cancel();
  _onMessageOpenedAppSubscription =
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    devLog('A message was opened: ${message.notification?.title}');
  });
}

/// 背景訊息該不該由 App 自行顯示本地通知。
///
/// 帶 `notification` 的訊息在 App 位於背景時，Android 系統會自動顯示；
/// 若這裡再顯示一次就會出現重複通知。只有「僅含 data」且帶標題或內容的訊息
/// 才需要自行顯示。
@visibleForTesting
({String title, String body})? backgroundNotificationContent(
    RemoteMessage message) {
  if (message.notification != null) return null;
  final title = message.data['title']?.toString() ?? '';
  final body = message.data['body']?.toString() ?? '';
  if (title.isEmpty && body.isEmpty) return null;
  return (title: title, body: body);
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // 背景 isolate 需要自行初始化 Firebase；使用與主程式相同的設定，
  // 並避免同一 isolate 重複初始化（core/duplicate-app）。
  if (Firebase.apps.isEmpty) {
    try {
      await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform);
    } on FirebaseException catch (e) {
      if (e.code != 'duplicate-app') rethrow;
    }
  }

  // 背景／關閉時收到的推播也要寫進「訊息」頁。帶 notification 的訊息由系統顯示，
  // 但先前在這裡直接 return，導致訊息頁永遠看不到背景收到的 Firebase 通知。
  final record = notificationRecordFor(message);
  if (record != null) await _persistNotification(record);

  final content = backgroundNotificationContent(message);
  if (content == null) return;

  // 初始化本地通知插件（背景 isolate 不共用主程式的實例）
  final backgroundNotifications = FlutterLocalNotificationsPlugin();
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);
  await backgroundNotifications.initialize(initializationSettings);

  await backgroundNotifications.show(
    _notificationId(message),
    content.title,
    content.body,
    _androidNotificationDetails,
  );
}

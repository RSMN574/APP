import 'package:flutter/foundation.dart';
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../database/sql/sqlite.dart';
import '../firebase_options.dart';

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

  print("前台消息处理已启动");
  _onMessageSubscription =
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (message.notification != null) {
      unawaited(_persistAndShowNotification(message));
    }
  });
}

Future<void> _persistAndShowNotification(RemoteMessage message) async {
  final notification = {
    'title': message.notification?.title ?? '無標題',
    'description': message.notification?.body ?? '無内容',
    'time': DateTime.now().toString(),
  };
  try {
    await DatabaseHelper().insertNotification(notification);
  } catch (error, stackTrace) {
    debugPrint('Unable to persist notification: $error');
    debugPrint('$stackTrace');
  }
  await showFlutterNotification(message);
}

void disposeFirebaseMessagingListeners() {
  _onMessageSubscription?.cancel();
  _onMessageSubscription = null;
  _onMessageOpenedAppSubscription?.cancel();
  _onMessageOpenedAppSubscription = null;
}

// 显示通知
Future<void> showFlutterNotification(RemoteMessage message) async {
  const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
    'high_importance_channel', // 通知渠道 ID
    'High Importance Notifications', // 通知渠道名称
    channelDescription: 'This channel is used for important notifications.',
    importance: Importance.max,
    priority: Priority.high,
  );

  const NotificationDetails platformChannelSpecifics =
      NotificationDetails(android: androidPlatformChannelSpecifics);

  await flutterLocalNotificationsPlugin.show(
    _notificationId(message),
    message.notification?.title,
    message.notification?.body,
    platformChannelSpecifics,
  );
}

// 请求通知权限
Future<void> requestPermission() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    print('User granted permission');
  } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    print('User granted provisional permission');
  } else {
    print('User declined or has not accepted permission');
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
    print('A message was opened: ${message.notification?.title}');
  });
}

/// 背景訊息該不該由 App 自行顯示本地通知。
///
/// 帶 `notification` 的訊息在 App 位於背景時，Android 系統會自動顯示；
/// 若這裡再顯示一次就會出現重複通知。只有「僅含 data」且帶標題或內容的訊息
/// 才需要自行顯示。
@visibleForTesting
({String title, String body})? backgroundNotificationContent(RemoteMessage message) {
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
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } on FirebaseException catch (e) {
      if (e.code != 'duplicate-app') rethrow;
    }
  }

  final content = backgroundNotificationContent(message);
  if (content == null) return;

  // 初始化本地通知插件
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
    'high_importance_channel',
    'High Importance Notifications',
    channelDescription: 'This channel is used for important notifications.',
    importance: Importance.max,
    priority: Priority.high,
  );

  const NotificationDetails platformChannelSpecifics =
      NotificationDetails(android: androidPlatformChannelSpecifics);

  await flutterLocalNotificationsPlugin.show(
    _notificationId(message),
    content.title,
    content.body,
    platformChannelSpecifics,
  );
}

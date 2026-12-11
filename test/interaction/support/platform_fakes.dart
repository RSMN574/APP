// 平台外掛隔離：所有 MethodChannel／Pigeon 訊息都在 Dart 端被攔截，
// 測試不會呼叫任何原生外掛（定位、相機、通知、分享、外部網址、Firebase…）。
//
// 作法：TestDefaultBinaryMessenger.allMessagesHandler 為「總攔截器」：
//   1. 有專用假實作的通道 → 回傳擬真資料（定位、檔案路徑、安全儲存、sqflite…）。
//   2. 框架本身的通道（assets、textinput、platform…）→ 交回 flutter_test 原本的處理。
//   3. 其他外掛通道 → 記錄呼叫並回傳成功的 null，不讓 MissingPluginException 中斷流程。
// 所有外部動作（開網址、分享、Toast、通知）都記錄在 [PlatformLog]，供驗證預期行為。
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'fake_map_platform.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io' show Platform;

import 'package:sqflite/sqflite.dart' show databaseFactorySqflitePlugin;
import 'memory_sqflite.dart';
// ignore: implementation_imports
import 'package:sqflite_common/src/sqflite_database_factory.dart'
    as sqflite_global;

/// 外部動作紀錄。
class PlatformCall {
  PlatformCall(this.channel, this.method, this.arguments);
  final String channel;
  final String method;
  final Object? arguments;

  @override
  String toString() => '$channel#$method';
}

class PlatformLog {
  static final List<PlatformCall> calls = [];
  static final Set<String> unmockedChannels = {};

  static int get length => calls.length;
  static List<PlatformCall> since(int mark) =>
      calls.sublist(mark.clamp(0, calls.length));

  /// 依通道分類的外部動作摘要（用於「預期行為」驗證）。
  static List<String> describe(Iterable<PlatformCall> list) {
    final out = <String>[];
    for (final c in list) {
      if (c.channel.contains('url_launcher') && c.method.startsWith('launch')) {
        out.add('開啟外部連結');
      } else if (c.channel.contains('share')) {
        out.add('開啟分享面板');
      } else if (c.channel.contains('fluttertoast')) {
        out.add('顯示 Toast');
      } else if (c.channel.contains('local_notifications') &&
          c.method == 'show') {
        out.add('發送本地通知');
      } else if (c.channel.contains('alarm_manager')) {
        out.add('排程鬧鐘');
      } else if (c.channel == 'flutter/platform' &&
          c.method == 'Clipboard.setData') {
        out.add('複製到剪貼簿');
      } else if (c.channel.contains('geolocator') &&
          c.method.contains('Settings')) {
        out.add('開啟定位設定');
      } else if (c.channel.contains('image_picker') ||
          c.channel.contains('mobile_scanner')) {
        out.add('開啟相機／相簿');
      }
    }
    return out.toSet().toList();
  }
}

/// 台中市政府附近（與 fixtures 的站牌資料一致）。
const double kFakeLat = 24.1618;
const double kFakeLng = 120.6469;

const _frameworkChannels = {
  'flutter/assets',
  'flutter/textinput',
  'flutter/platform',
  'flutter/navigation',
  'flutter/keyevent',
  'flutter/keyboard',
  'flutter/lifecycle',
  'flutter/system',
  'flutter/accessibility',
  'flutter/mousecursor',
  'flutter/restoration',
  'flutter/platform_views',
  'flutter/spellcheck',
  'flutter/undomanager',
  'flutter/contextmenu',
  'flutter/scribe',
  'flutter/processtext',
  'flutter/backgesture',
  'flutter/settings',
  'flutter/localization',
  'flutter/deferredcomponent',
  'flutter/sensitivecontent',
};

class PlatformFakes {
  static final Map<String, String> secureStorage = {};
  static Object? _memoryDb;

  /// 主機端是否使用真正的 SQLite（FFI）。
  static bool usingRealSqlite = false;
  static int _sqfliteDbId = 0;

  /// 模擬首次安裝：定位權限在 App 呼叫 `requestPermission` 之前都是「未決定」，
  /// 只檢查不請求的呼叫端拿不到定位（AUD-14）。每次 [install] 重設為 false。
  static bool locationNotYetGranted = false;
  static bool _locationGranted = true;

  /// 安裝所有平台假實作。每個 testWidgets 開始時呼叫。
  static Future<void> install({
    Map<String, Object> prefs = const {},
    bool onboardingCompleted = true,
  }) async {
    final binding = TestWidgetsFlutterBinding.instance;
    final messenger = binding.defaultBinaryMessenger;
    _locationGranted = !locationNotYetGranted;
    locationNotYetGranted = false;

    SharedPreferences.setMockInitialValues({
      'onboarding_completed': onboardingCompleted,
      ...prefs,
    });
    PackageInfo.setMockInitialValues(
      appName: '台灣通',
      packageName: 'com.rsmn574.app',
      version: '1.2.1',
      buildNumber: '25',
      buildSignature: 'test',
    );

    // TDX 改由後端代理，App 不再保存 TDX Token。
    secureStorage.clear();

    // 地圖：台灣通地圖 SDK 以 WebView 載入地圖頁；改由假的地圖頁回應。
    WebViewPlatform.instance = FakeMapWebViewPlatform.instance..reset();
    // sqflite：主機端使用真正的 SQLite（FFI 記憶體資料庫，整次執行共用），
    // 讓收藏、歷史、公車路線快取等依本地資料庫的畫面能被測到；
    // 實機為避免讀寫手機上真實 App 的資料庫，改用下方的空結果假通道。
    if (binding is! LiveTestWidgetsFlutterBinding &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      _memoryDb ??= createMemorySqfliteFactory();
      sqflite_global.databaseFactoryOrNull = _memoryDb! as dynamic;
      usingRealSqlite = true;
    } else {
      sqflite_global.databaseFactoryOrNull = databaseFactorySqflitePlugin;
      usingRealSqlite = false;
    }

    // 實機可選擇保留真實外掛（定位、通知…），只隔離網路。
    const realPlugins = bool.fromEnvironment('CRAWL_REAL_PLUGINS');
    if (realPlugins && binding is LiveTestWidgetsFlutterBinding) return;

    messenger.allMessagesHandler =
        (String channel, MessageHandler? handler, ByteData? message) {
      // 框架通道（以及 flutter_test 已註冊的 mock）交回原處理。
      if (handler != null) {
        if (channel == 'flutter/platform') _logFrameworkPlatform(message);
        return handler(message);
      }
      if (_frameworkChannels.contains(channel)) {
        if (channel == 'flutter/platform') {
          _logFrameworkPlatform(message);
          return _platformChannel(message);
        }
        // 資源檔（圖片、AssetManifest.bin）：主機上由 flutter_test 註冊的處理者回應（走上面 handler 分支）；
        // 實機上沒有該處理者，必須交給真正的引擎讀 APK 內的資源，否則所有 asset 都會讀不到。
        if (channel == 'flutter/assets')
          return messenger.delegate.send(channel, message);
        return null;
      }
      if (channel.startsWith('dev.flutter.pigeon.')) {
        final method = channel.split('.').last;
        PlatformLog.calls.add(PlatformCall(channel, method, null));
        // 實機的 url_launcher_android 走 pigeon（主機走 plugins.flutter.io/url_launcher），
        // 回傳型別是非 null 的 bool；回 null 會讓 launchUrl 丟 PlatformException(null-error)。
        if (channel.contains('.url_launcher_android.UrlLauncherApi.')) {
          return Future.value(
              const StandardMessageCodec().encodeMessage(<Object?>[true]));
        }
        PlatformLog.unmockedChannels.add(channel);
        return Future.value(
            const StandardMessageCodec().encodeMessage(<Object?>[null]));
      }
      return _handleMethodChannel(channel, message);
    };
  }

  static void uninstall() {
    TestWidgetsFlutterBinding
        .instance.defaultBinaryMessenger.allMessagesHandler = null;
  }

  static void _logFrameworkPlatform(ByteData? message) {
    try {
      final call = const JSONMethodCodec().decodeMethodCall(message);
      if (call.method == 'Clipboard.setData' ||
          call.method == 'SystemNavigator.pop') {
        PlatformLog.calls
            .add(PlatformCall('flutter/platform', call.method, call.arguments));
      }
    } catch (_) {}
  }

  static Future<ByteData?> _platformChannel(ByteData? message) async {
    const codec = JSONMethodCodec();
    try {
      final call = codec.decodeMethodCall(message);
      if (call.method == 'Clipboard.getData') {
        return codec.encodeSuccessEnvelope({'text': ''});
      }
      if (call.method == 'Clipboard.hasStrings') {
        return codec.encodeSuccessEnvelope({'value': false});
      }
    } catch (_) {}
    return codec.encodeSuccessEnvelope(null);
  }

  static Future<ByteData?> _handleMethodChannel(
      String channel, ByteData? message) async {
    const codec = StandardMethodCodec();
    MethodCall call;
    try {
      call = codec.decodeMethodCall(message);
    } catch (_) {
      // EventChannel listen/cancel 等非 MethodCall 訊息。
      return codec.encodeSuccessEnvelope(null);
    }
    PlatformLog.calls.add(PlatformCall(channel, call.method, call.arguments));
    final result = _fakeResult(channel, call);
    if (result is _Unmocked) {
      PlatformLog.unmockedChannels.add(channel);
      return codec.encodeSuccessEnvelope(null);
    }
    return codec.encodeSuccessEnvelope(result);
  }

  static Object? _fakeResult(String channel, MethodCall call) {
    final args = call.arguments;
    switch (channel) {
      case 'plugins.flutter.io/path_provider':
        return '/tmp/taiwan_pass_test';
      case 'home_widget':
        // 測試環境桌面上沒有小工具：不會觸發收藏站牌的網路請求。
        switch (call.method) {
          case 'getInstalledWidgets':
            return const <Object?>[];
          case 'getWidgetData':
          case 'initiallyLaunchedFromHomeWidget':
          case 'initiallyLaunchedFromHomeWidgetConfigure':
            return null;
        }
        return true;
      case 'plugins.it_nomads.com/flutter_secure_storage':
        final key = args is Map ? args['key'] as String? : null;
        switch (call.method) {
          case 'read':
            return secureStorage[key];
          case 'write':
            secureStorage[key!] = args['value'] as String;
            return null;
          case 'delete':
            secureStorage.remove(key);
            return null;
          case 'deleteAll':
            secureStorage.clear();
            return null;
          case 'containsKey':
            return secureStorage.containsKey(key);
          case 'readAll':
            return Map<String, String>.from(secureStorage);
        }
        return null;
      case 'flutter.baseflow.com/geolocator':
      case 'flutter.baseflow.com/geolocator_android':
        switch (call.method) {
          case 'checkPermission':
            // whileInUse／denied（未決定）
            return PlatformFakes._locationGranted ? 2 : 0;
          case 'requestPermission':
            PlatformFakes._locationGranted = true;
            return 2; // LocationPermission.whileInUse
          case 'isLocationServiceEnabled':
            return true;
          case 'getCurrentPosition':
          case 'getLastKnownPosition':
            return _fakePosition();
          case 'openAppSettings':
          case 'openLocationSettings':
            return true;
          case 'getLocationAccuracy':
            return 0;
        }
        return null;
      case 'flutter.baseflow.com/geocoding':
        if (call.method == 'placemarkFromCoordinates') {
          return [
            {
              'name': '臺灣大道三段99號',
              'street': '臺灣大道三段',
              'isoCountryCode': 'TW',
              'country': '臺灣',
              'postalCode': '407',
              'administrativeArea': '臺中市',
              'subAdministrativeArea': '',
              'locality': '西屯區',
              'subLocality': '',
              'thoroughfare': '臺灣大道三段',
              'subThoroughfare': '99號',
            }
          ];
        }
        if (call.method == 'locationFromAddress') {
          return [
            {'latitude': kFakeLat, 'longitude': kFakeLng, 'timestamp': 0}
          ];
        }
        return null;
      case 'plugins.flutter.io/url_launcher':
        return true;
      case 'dev.fluttercommunity.plus/share':
        return 'dev.fluttercommunity.plus/share/unavailable';
      case 'PonnamKarthik/fluttertoast':
        return true;
      case 'dexterous.com/flutter/local_notifications':
        switch (call.method) {
          case 'initialize':
            return true;
          case 'pendingNotificationRequests':
          case 'getActiveNotifications':
            return <Object?>[];
          case 'getNotificationAppLaunchDetails':
            return {'notificationLaunchedApp': false};
          case 'areNotificationsEnabled':
          case 'requestNotificationsPermission':
          case 'requestExactAlarmsPermission':
            return true;
        }
        return null;
      case 'dev.fluttercommunity.plus/android_alarm_manager':
      case 'dev.fluttercommunity.plus/android_alarm_manager_background':
        return true;
      case 'com.tekartik.sqflite':
        return _sqflite(call);
      case 'plugins.flutter.io/firebase_messaging':
        if (call.method == 'Messaging#getToken')
          return {'token': 'test-fcm-token'};
        if (call.method == 'Messaging#requestPermission') {
          return {'authorizationStatus': 1};
        }
        return null;
    }
    return const _Unmocked();
  }

  static Map<String, Object?> _fakePosition() => {
        'latitude': kFakeLat,
        'longitude': kFakeLng,
        // 與真實裝置一樣回傳「現在」的時間戳；固定舊時間會被城市穩定機制判為過期定位。
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'accuracy': 5.0,
        'altitude': 80.0,
        'altitude_accuracy': 1.0,
        'heading': 0.0,
        'heading_accuracy': 1.0,
        'speed': 0.0,
        'speed_accuracy': 0.0,
        'is_mocked': true,
      };

  /// 精簡版 sqflite：只記錄 SQL，查詢一律回傳空結果。
  /// 需要資料的情境由 HTTP fixtures 驅動（App 在本地查無資料時會改打 API）。
  static Object? _sqflite(MethodCall call) {
    switch (call.method) {
      case 'getDatabasesPath':
        return '/tmp/taiwan_pass_test/databases';
      case 'openDatabase':
        return {'id': ++_sqfliteDbId};
      case 'databaseExists':
        return false;
      case 'query':
        return {'columns': <Object?>[], 'rows': <Object?>[]};
      case 'insert':
        return 1;
      case 'update':
      case 'delete':
        return 0;
      case 'batch':
        final ops =
            (call.arguments as Map?)?['operations'] as List? ?? const [];
        final noResult = (call.arguments as Map?)?['noResult'] == true;
        if (noResult) return null;
        return [
          for (final op in ops)
            {
              'result': switch ((op as Map)['method']) {
                'query' => {'columns': <Object?>[], 'rows': <Object?>[]},
                'insert' => 1,
                'update' || 'delete' => 0,
                _ => null,
              }
            }
        ];
      case 'getPlatformVersion':
        return 'test';
      case 'options':
      case 'debugMode':
      case 'debug':
      case 'execute':
      case 'closeDatabase':
      case 'deleteDatabase':
        return null;
    }
    return null;
  }
}

class _Unmocked {
  const _Unmocked();
}

/// 讓 JSON 編碼在 log 中可讀。
String compactJson(Object? o) {
  try {
    final s = jsonEncode(o);
    return s.length > 200 ? '${s.substring(0, 200)}…' : s;
  } catch (_) {
    return '$o';
  }
}

/// 只在 debug 下才有 widget 建立位置；提供給 coverage 使用。
bool get creationTrackingAvailable => kDebugMode;

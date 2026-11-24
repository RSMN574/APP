import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// Remote Config 參數（key 與 App 內預設值）。
///
/// 預設值即目前 App 行為；Console 尚未建立參數或取得失敗時一律使用預設值，
/// 因此 Remote Config 不可用不會改變任何功能。新增參數時：
/// 1. 在此加入 key 與預設值；2. 在 `docs/firebase/firebase_integration_report.md` 登記；
/// 3. 由專案擁有者在 Console 建立同名參數（型別一致）。
abstract final class RemoteConfigKeys {
  /// NearStation 捷運分頁顯示的車站數。
  static const nearbyMetroLimit = 'nearby_metro_limit';

  static const Map<String, Object> defaults = {
    nearbyMetroLimit: 5,
  };
}

/// 讀取 Remote Config 的唯一入口；值經過範圍檢查，避免錯誤設定影響畫面。
class AppRemoteConfig {
  AppRemoteConfig._();

  static FirebaseRemoteConfig? _config;

  /// 首幀後呼叫：設定預設值並嘗試取得。失敗時保留預設值。
  static Future<void> initialize({FirebaseRemoteConfig? remoteConfig}) async {
    if (Firebase.apps.isEmpty) return;
    final config = remoteConfig ?? FirebaseRemoteConfig.instance;
    await config.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      // 正式版 12 小時取一次（避免節流）；開發版 5 分鐘方便驗證。
      minimumFetchInterval: kReleaseMode ? const Duration(hours: 12) : const Duration(minutes: 5),
    ));
    await config.setDefaults(RemoteConfigKeys.defaults);
    _config = config;
    await config.fetchAndActivate();
  }

  /// 測試用：重設狀態。
  @visibleForTesting
  static void reset() => _config = null;

  static int _int(String key, {required int min, required int max}) {
    final fallback = RemoteConfigKeys.defaults[key]! as int;
    final config = _config;
    if (config == null) return fallback;
    try {
      final v = config.getInt(key);
      return v < min || v > max ? fallback : v;
    } catch (_) {
      return fallback;
    }
  }

  static int get nearbyMetroLimit => _int(RemoteConfigKeys.nearbyMetroLimit, min: 1, max: 20);
}

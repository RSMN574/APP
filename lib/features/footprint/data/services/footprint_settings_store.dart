import 'package:shared_preferences/shared_preferences.dart';

/// 足跡偏好設定：自動打卡（預設開）、雲端同步（預設開；只在登入後生效，可關閉）。
class FootprintSettingsStore {
  const FootprintSettingsStore();

  static const autoCheckInKey = 'footprint_auto_check_in';
  static const cloudSyncKey = 'footprint_cloud_sync';

  Future<bool> autoCheckIn() async =>
      (await SharedPreferences.getInstance()).getBool(autoCheckInKey) ?? true;

  Future<void> setAutoCheckIn(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(autoCheckInKey, value);

  Future<bool> cloudSync() async =>
      (await SharedPreferences.getInstance()).getBool(cloudSyncKey) ?? true;

  Future<void> setCloudSync(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(cloudSyncKey, value);
}

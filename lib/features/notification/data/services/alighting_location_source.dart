import 'dart:io' show Platform;

import 'package:geolocator/geolocator.dart';

import '../../../../core/location/location_models.dart';

/// 下車提醒的連續定位來源（測試可替換）。
abstract interface class AlightingLocationSource {
  /// 確認「使用 App 時」定位權限與定位服務；必要時跳出系統權限詢問（由使用者決定）。
  Future<bool> ensurePermission();

  /// 連續定位。Android 上以前景服務執行（通知列顯示 [title]／[text]），
  /// App 退到背景時仍持續；取消訂閱即停止服務。
  Stream<LocationFix> watch(
      {required String title,
      required String text,
      required String channelName});
}

class GeolocatorAlightingLocationSource implements AlightingLocationSource {
  const GeolocatorAlightingLocationSource();

  @override
  Future<bool> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  @override
  Stream<LocationFix> watch(
      {required String title,
      required String text,
      required String channelName}) {
    final LocationSettings settings = Platform.isAndroid
        ? AndroidSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 25,
            intervalDuration: const Duration(seconds: 5),
            foregroundNotificationConfig: ForegroundNotificationConfig(
              notificationTitle: title,
              notificationText: text,
              notificationChannelName: channelName,
              enableWakeLock: true,
              setOngoing: true,
            ),
          )
        : const LocationSettings(
            accuracy: LocationAccuracy.high, distanceFilter: 25);
    return Geolocator.getPositionStream(locationSettings: settings).map(
      (p) => LocationFix(
        latitude: p.latitude,
        longitude: p.longitude,
        accuracyMeters: p.accuracy,
        timestamp: p.timestamp,
      ),
    );
  }
}

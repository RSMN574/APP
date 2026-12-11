import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'dart:async';

import 'package:geolocator/geolocator.dart';

import 'location_models.dart';

/// 裝置定位服務介面。
///
/// 全 App 只有這裡會直接呼叫 geolocator：權限檢查、請求、逾時、精度判斷
/// 先前在首頁、地圖、計程車、速度表、路況、附近站牌各自重複實作。
abstract interface class LocationService {
  /// 取得目前位置。
  ///
  /// - [requestPermission]：尚未授權時是否請求（背景自動偵測應傳 false，
  ///   避免沒有使用者操作就跳出權限對話框）。
  /// - [allowLastKnown]：可接受多新的「最後已知位置」；null 表示不使用。
  /// - [maxAccuracyMeters]：超過此精度回傳 [LocationStatus.lowAccuracy]（仍附座標）。
  Future<LocationResult> current({
    bool requestPermission = true,
    Duration? allowLastKnown,
    Duration timeout = const Duration(seconds: 8),
    double maxAccuracyMeters = 1500,
  });

  /// 目前權限狀態（不會跳出對話框）。
  Future<LocationPermissionStatus> permissionStatus();

  /// 開啟系統設定：[app] 為 App 權限設定，否則為定位服務設定。
  Future<bool> openSettings({bool app = true});
}

/// geolocator 實作。
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService({DateTime Function()? clock})
      : _clock = clock;

  final DateTime Function()? _clock;

  DateTime _now() => _clock?.call() ?? DateTime.now();

  @override
  Future<LocationPermissionStatus> permissionStatus() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationPermissionStatus.serviceDisabled;
      }
      return _map(await Geolocator.checkPermission());
    } catch (_) {
      return LocationPermissionStatus.unknown;
    }
  }

  @override
  Future<LocationResult> current({
    bool requestPermission = true,
    Duration? allowLastKnown,
    Duration timeout = const Duration(seconds: 8),
    double maxAccuracyMeters = 1500,
  }) async {
    final result = await _current(
      requestPermission: requestPermission,
      allowLastKnown: allowLastKnown,
      timeout: timeout,
      maxAccuracyMeters: maxAccuracyMeters,
    );
    // 只記錄結果狀態（同一結果 5 分鐘一次），不記錄座標。
    unawaited(AnalyticsService.instance.logLocationRequest(result.status.name));
    return result;
  }

  Future<LocationResult> _current({
    required bool requestPermission,
    required Duration? allowLastKnown,
    required Duration timeout,
    required double maxAccuracyMeters,
  }) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(LocationStatus.serviceDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
        unawaited(AnalyticsService.instance.logPermissionResult(
          permissionType: 'location',
          result: switch (permission) {
            LocationPermission.always ||
            LocationPermission.whileInUse =>
              'granted',
            LocationPermission.deniedForever => 'denied_forever',
            _ => 'denied',
          },
        ));
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(LocationStatus.permissionDeniedForever);
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        return const LocationResult(LocationStatus.permissionDenied);
      }

      if (allowLastKnown != null) {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          final fix = _fix(last, isLastKnown: true);
          if (fix.ageAt(_now()) <= allowLastKnown) {
            return _judge(fix, maxAccuracyMeters);
          }
        }
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          // 公車／捷運情境 medium 即可：更省電，且城市判斷有穩定機制容忍誤差。
          accuracy: LocationAccuracy.medium,
          timeLimit: timeout,
        ),
      );
      return _judge(_fix(position), maxAccuracyMeters);
    } on TimeoutException catch (e) {
      return LocationResult(LocationStatus.timeout, error: e);
    } on LocationServiceDisabledException catch (e) {
      return LocationResult(LocationStatus.serviceDisabled, error: e);
    } on PermissionDeniedException catch (e) {
      return LocationResult(LocationStatus.permissionDenied, error: e);
    } catch (e) {
      return LocationResult(LocationStatus.unavailable, error: e);
    }
  }

  @override
  Future<bool> openSettings({bool app = true}) async {
    try {
      return app
          ? await Geolocator.openAppSettings()
          : await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }

  LocationResult _judge(LocationFix fix, double maxAccuracyMeters) =>
      fix.accuracyMeters <= maxAccuracyMeters
          ? LocationResult.success(fix)
          : LocationResult(LocationStatus.lowAccuracy, fix: fix);

  LocationFix _fix(Position p, {bool isLastKnown = false}) => LocationFix(
        latitude: p.latitude,
        longitude: p.longitude,
        accuracyMeters: p.accuracy > 0 ? p.accuracy : double.infinity,
        timestamp: p.timestamp,
        isLastKnown: isLastKnown,
      );

  static LocationPermissionStatus _map(LocationPermission p) => switch (p) {
        LocationPermission.always ||
        LocationPermission.whileInUse =>
          LocationPermissionStatus.granted,
        LocationPermission.denied => LocationPermissionStatus.denied,
        LocationPermission.deniedForever =>
          LocationPermissionStatus.deniedForever,
        LocationPermission.unableToDetermine =>
          LocationPermissionStatus.unknown,
      };
}

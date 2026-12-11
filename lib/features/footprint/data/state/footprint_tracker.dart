import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/app_error_handler.dart';
import '../../../../core/lifecycle/lifecycle_coordinator.dart';
import '../../../../core/location/district_lookup_service.dart';
import '../../../../core/location/geo_distance.dart';
import '../../../../core/location/location_models.dart';
import '../../../../core/location/location_service.dart';
import '../model/footprint_models.dart';
import '../repositories/footprint_repository.dart';

/// 自動打卡：App 在前景、已取得「使用 App 時」定位權限時，把位置轉成行政區並打卡。
///
/// 省電與限頻：
/// - 主要沿用 App 其他地方已取得的定位（[locationChanges]，即 `LocationProvider`），
///   本身不持續開 GPS；只在前景每 [pollInterval] 補一次（可用 10 分鐘內的最後已知位置）。
/// - 距離上次查詢不到 [minMoveMeters]、或距離上次查詢不到 [minInterval] 都不查詢。
/// - 行政區查詢經 [CachedDistrictLookupService]：同一個約 100 m 格子不會重複呼叫 API，
///   與城市自動偵測同時拿到同一個定位時也只發一次請求。
/// - 背景時完全不處理（[LifecycleAware]）；不請求權限、不使用背景定位。
class FootprintTracker implements LifecycleAware {
  FootprintTracker({
    required Listenable locationChanges,
    required ({double latitude, double longitude}) Function() readLocation,
    required LocationService location,
    required DistrictLookupService districts,
    required FootprintRepository repository,
    LifecycleCoordinator? lifecycle,
    this.minMoveMeters = 300,
    this.minInterval = const Duration(minutes: 1),
    this.pollInterval = const Duration(minutes: 15),
    DateTime Function()? clock,
  })  : _locationChanges = locationChanges,
        _readLocation = readLocation,
        _location = location,
        _districts = districts,
        _repository = repository,
        _lifecycle = lifecycle,
        _clock = clock ?? DateTime.now {
    _refresher = PeriodicRefresher(
      interval: pollInterval,
      staleAfter: pollInterval,
      onRefresh: _poll,
    );
  }

  final Listenable _locationChanges;
  final ({double latitude, double longitude}) Function() _readLocation;
  final LocationService _location;
  final DistrictLookupService _districts;
  final FootprintRepository _repository;
  final LifecycleCoordinator? _lifecycle;
  final DateTime Function() _clock;
  final double minMoveMeters;
  final Duration minInterval;
  final Duration pollInterval;

  late final PeriodicRefresher _refresher;
  bool _started = false;
  bool _disposed = false;
  bool _inBackground = false;
  bool _busy = false;
  ({double latitude, double longitude})? _lastQueried;
  DateTime? _lastQueriedAt;

  /// 實際送出的行政區查詢次數（測試與診斷用）。
  @visibleForTesting
  int lookups = 0;

  @visibleForTesting
  Future<void>? pending;

  /// 開始打卡（App 啟動後、首頁可互動時呼叫）。dispose 之後呼叫不做事。
  void start() {
    if (_started || _disposed) return;
    _started = true;
    _lifecycle?.register(this);
    _locationChanges.addListener(_onLocationChanged);
    _refresher.start();
    // 啟動前已有的定位（例如城市偵測已完成）也算一次。
    _onLocationChanged();
  }

  void dispose() {
    _disposed = true;
    if (!_started) return;
    _started = false;
    _lifecycle?.unregister(this);
    _locationChanges.removeListener(_onLocationChanged);
    _refresher.stop();
  }

  @override
  void onAppBackground() {
    _inBackground = true;
    _refresher.onAppBackground();
  }

  @override
  void onAppForeground(Duration backgroundFor) {
    _inBackground = false;
    _refresher.onAppForeground(backgroundFor);
  }

  void _onLocationChanged() {
    final p = _readLocation();
    final future = consider(p.latitude, p.longitude);
    pending = future;
    unawaited(future);
  }

  Future<void> _poll() async {
    if (!_started || _inBackground) return;
    final result = await _location.current(
      requestPermission: false,
      allowLastKnown: const Duration(minutes: 10),
    );
    final fix = result.fix;
    if (fix != null) await consider(fix.latitude, fix.longitude);
  }

  /// 是否需要為這個座標查詢行政區（純判斷，測試用）。
  @visibleForTesting
  bool shouldQuery(double latitude, double longitude) {
    if (!_started || _inBackground || _busy) return false;
    if (latitude == 0 && longitude == 0) return false;
    if (!latitude.isFinite || !longitude.isFinite) return false;
    final lastAt = _lastQueriedAt;
    if (lastAt != null && _clock().difference(lastAt) < minInterval) {
      return false;
    }
    final last = _lastQueried;
    if (last != null &&
        GeoDistance.meters(last.latitude, last.longitude, latitude, longitude) <
            minMoveMeters) {
      return false;
    }
    return true;
  }

  @visibleForTesting
  Future<void> consider(double latitude, double longitude) async {
    if (!shouldQuery(latitude, longitude)) return;
    _busy = true;
    try {
      if (!await _repository.autoCheckInEnabled()) return;
      if (await _location.permissionStatus() !=
          LocationPermissionStatus.granted) {
        return;
      }
      _lastQueriedAt = _clock();
      lookups++;
      final DistrictInfo? info;
      try {
        info =
            await _districts.lookup(latitude: latitude, longitude: longitude);
      } on Exception catch (e) {
        // 離線或伺服器錯誤：等下一次定位／輪詢再試，不記錄成錯誤（常見且無害）。
        debugPrint('[Footprint] district lookup failed: $e');
        return;
      }
      _lastQueried = (latitude: latitude, longitude: longitude);
      if (info == null) return;
      final visit = DistrictVisit.tryCreate(
        cityValue: info.cityCode,
        townName: info.district,
        townCode: info.townCode,
      );
      if (visit == null) return;
      await _repository.recordVisit(visit);
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'footprint', reason: 'check-in'));
    } finally {
      _busy = false;
    }
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:com.rsmn574.app/core/location/geo_distance.dart';
import 'package:com.rsmn574.app/database/sql/favorite_feature.dart';

import '../../../nearby_stations/data/repositories/nearby_stations_repository.dart';
import '../services/favorite_stops_widget_sync.dart';
import '../services/home_widget_background.dart';
import '../services/last_location_store.dart';
import '../services/nearby_fastest_widget_sync.dart';

/// App 執行中時讓桌面小工具保持最新（「收藏站牌」與「附近最快」）。
///
/// - 首頁可互動後同步一次；回前景且離開超過 [staleAfter] 時同步；
/// - 收藏站牌新增／移除時同步「收藏站牌」；
/// - App 取得新位置時記下「最後位置」（移動超過 [minMoveMeters] 或超過 [minSaveInterval]
///   才記），並同步「附近最快」。
///
/// 只有桌面上真的放了對應的小工具時才會發出網路請求。
class HomeWidgetsController implements LifecycleAware {
  HomeWidgetsController({
    FavoriteStopsWidgetSync? favorites,
    NearbyFastestWidgetSync? nearby,
    LastLocationStore locations = const LastLocationStore(),
    LifecycleCoordinator? lifecycle,
    Listenable? locationChanges,
    ({double latitude, double longitude})? Function()? readLocation,
    DateTime Function()? clock,
    this.staleAfter = const Duration(minutes: 1),
    this.minMoveMeters = 150,
    this.minSaveInterval = const Duration(minutes: 5),
    bool registerCallback = true,
  })  : _favorites = favorites ?? FavoriteStopsWidgetSync(),
        _nearby = nearby ?? NearbyFastestWidgetSync(),
        _locations = locations,
        _lifecycle = lifecycle,
        _locationChanges = locationChanges,
        _readLocation = readLocation,
        _clock = clock ?? DateTime.now {
    _lifecycle?.register(this);
    FavoriteService.stopChanges.addListener(_onFavoritesChanged);
    _locationChanges?.addListener(_onLocationChanged);
    if (registerCallback) unawaited(_registerCallback());
  }

  final FavoriteStopsWidgetSync _favorites;
  final NearbyFastestWidgetSync _nearby;
  final LastLocationStore _locations;
  final LifecycleCoordinator? _lifecycle;
  final Listenable? _locationChanges;
  final ({double latitude, double longitude})? Function()? _readLocation;
  final DateTime Function() _clock;
  final Duration staleAfter;
  final double minMoveMeters;
  final Duration minSaveInterval;

  LastLocation? _lastSaved;
  bool _disposed = false;

  Future<void> _registerCallback() async {
    try {
      await HomeWidget.registerInteractivityCallback(
          homeWidgetBackgroundCallback);
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'home_widget', reason: 'register_callback'));
    }
  }

  /// 首頁可互動後呼叫。
  Future<void> start() async {
    if (_disposed) return;
    _lastSaved ??= await _locations.load();
    await _saveLocationIfMoved();
    await _syncBoth();
  }

  /// 依序同步（不同時發出）：兩個小工具加上 App 首頁同時打 TDX 會被限流（429）。
  Future<void> _syncBoth() async {
    await _favorites.syncIfInstalled();
    if (_disposed) return;
    await _nearby.syncIfInstalled();
  }

  void _onFavoritesChanged() {
    if (!_disposed) unawaited(_favorites.syncIfInstalled());
  }

  void _onLocationChanged() => unawaited(_handleLocationChanged());

  Future<void> _handleLocationChanged() async {
    if (_disposed) return;
    if (await _saveLocationIfMoved()) await _nearby.syncIfInstalled();
  }

  /// 有新的有效位置且移動夠遠（或距上次記錄夠久）時記下；有記錄時回傳 true。
  Future<bool> _saveLocationIfMoved() async {
    final current = _readLocation?.call();
    if (current == null ||
        !NearbyStationsRepository.isValidLocation(
            current.latitude, current.longitude)) {
      return false;
    }
    final now = _clock();
    final last = _lastSaved;
    if (last != null) {
      final moved = GeoDistance.meters(
          last.latitude, last.longitude, current.latitude, current.longitude);
      if (moved < minMoveMeters && now.difference(last.at) < minSaveInterval) {
        return false;
      }
    }
    final next = LastLocation(
        latitude: current.latitude, longitude: current.longitude, at: now);
    _lastSaved = next;
    try {
      await _locations.save(next);
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'home_widget', reason: 'save_location'));
      return false;
    }
    return true;
  }

  @override
  void onAppBackground() {}

  @override
  void onAppForeground(Duration backgroundFor) {
    if (_disposed || backgroundFor < staleAfter) return;
    unawaited(_syncBoth());
  }

  @visibleForTesting
  bool get isDisposed => _disposed;

  void dispose() {
    _disposed = true;
    _lifecycle?.unregister(this);
    FavoriteService.stopChanges.removeListener(_onFavoritesChanged);
    _locationChanges?.removeListener(_onLocationChanged);
  }
}

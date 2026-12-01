import 'package:flutter/foundation.dart';

import '../../../../core/lifecycle/lifecycle_coordinator.dart';
import '../../../../core/state/load_state.dart';
import '../repositories/nearby_stations_repository.dart';
import '../services/nearby_departure_service.dart';

/// 附近頁「最快能搭上」分頁的 ViewModel。
///
/// - 座標由附近頁提供（頁面已定位），這裡不呼叫定位服務；
/// - 顯示中每 [interval] 自動刷新；App 進背景時暫停，回前景超過 30 秒立即刷新；
/// - 刷新失敗時保留上次成功的資料（`LoadState.error(previous)`）。
class NearbyDeparturesViewModel extends ChangeNotifier {
  NearbyDeparturesViewModel({
    required NearbyDepartureService service,
    LifecycleCoordinator? lifecycle,
    this.interval = const Duration(seconds: 30),
    DateTime Function()? clock,
  })  : _service = service,
        _lifecycle = lifecycle,
        _clock = clock ?? DateTime.now {
    _refresher =
        PeriodicRefresher(interval: interval, onRefresh: () => refresh());
    _lifecycle?.register(_refresher);
  }

  final NearbyDepartureService _service;
  final LifecycleCoordinator? _lifecycle;
  final DateTime Function() _clock;
  final Duration interval;
  late final PeriodicRefresher _refresher;

  LoadState<NearbyDepartures> _state = const LoadState.initial();
  LoadState<NearbyDepartures> get state => _state;

  double? _lat;
  double? _lon;
  bool _invalidLocation = false;
  bool _disposed = false;
  int _seq = 0;

  /// 尚未取得有效座標。
  bool get hasInvalidLocation => _invalidLocation;

  bool get isAutoRefreshing => _refresher.isRunning;

  /// 以新座標載入（切到分頁、重新定位時呼叫）。
  Future<void> update(double latitude, double longitude) {
    _lat = latitude;
    _lon = longitude;
    return _load(keepData: false);
  }

  /// 以目前座標重新整理（下拉、定時、重試）。
  Future<void> refresh() => _load(keepData: true);

  /// 分頁顯示時開始定時刷新；離開分頁時停止。
  void setActive(bool active) {
    if (_disposed) return;
    if (active) {
      if (!_refresher.isRunning && !(_lifecycle?.isInBackground ?? false)) {
        _refresher.start();
      }
    } else {
      _refresher.stop();
    }
  }

  Future<void> _load({required bool keepData}) async {
    final lat = _lat, lon = _lon;
    if (_disposed || lat == null || lon == null) return;
    _invalidLocation = !NearbyStationsRepository.isValidLocation(lat, lon);
    if (_invalidLocation) {
      _set(const LoadState.initial());
      return;
    }
    final seq = ++_seq;
    _set(keepData ? _state.toLoading() : const LoadState.loading());
    try {
      final result =
          await _service.load(latitude: lat, longitude: lon, now: _clock());
      if (_disposed || seq != _seq) return;
      _set(result.items.isEmpty && result.failedModes.isEmpty
          ? LoadState.empty(updatedAt: result.fetchedAt)
          : LoadState.success(result, updatedAt: result.fetchedAt));
    } on Exception catch (e) {
      if (_disposed || seq != _seq) return;
      _set(LoadState.error(e, previous: _state.data));
    }
  }

  void _set(LoadState<NearbyDepartures> next) {
    _state = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _refresher.stop();
    _lifecycle?.unregister(_refresher);
    super.dispose();
  }
}

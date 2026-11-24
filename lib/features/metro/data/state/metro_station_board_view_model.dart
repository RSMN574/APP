import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/lifecycle/lifecycle_coordinator.dart';
import '../../../../core/state/load_state.dart';
import '../repositories/metro_station_board_repository.dart';
import '../model/metro_board_models.dart';

export '../model/metro_board_models.dart' show MetroBoardTarget;

/// 車站看板 ViewModel：一個實體站的所有站碼。
///
/// - 首次載入：[ViewState.loading]；之後刷新為 [ViewState.refreshing]（保留舊資料，不顯示整頁 Loading）。
/// - 有即時看板時每 [liveInterval] 自動刷新；背景時停止，回前景超過 30 秒立即刷新。
/// - 失敗時保留最後一次成功資料（[LoadState.error] 的 previous）。
class MetroStationBoardViewModel extends ChangeNotifier implements LifecycleAware {
  MetroStationBoardViewModel({
    required MetroStationBoardRepository repository,
    required List<MetroBoardTarget> targets,
    LifecycleCoordinator? lifecycle,
    this.liveInterval = const Duration(seconds: 30),
    this.arrivalsOnly = false,
  })  : _repo = repository,
        _targets = List.unmodifiable(targets),
        _lifecycle = lifecycle {
    _refresher = PeriodicRefresher(interval: liveInterval, onRefresh: () => load(refresh: true));
    _lifecycle?.register(this);
  }

  final MetroStationBoardRepository _repo;
  final List<MetroBoardTarget> _targets;
  final LifecycleCoordinator? _lifecycle;
  final Duration liveInterval;

  /// 只載入到站資料（附近站點卡片用）；捷運頁的完整看板為 false。
  final bool arrivalsOnly;
  late final PeriodicRefresher _refresher;

  LoadState<List<MetroStationBoard>> _state = const LoadState.initial();
  LoadState<List<MetroStationBoard>> get state => _state;
  List<MetroBoardTarget> get targets => _targets;

  bool _disposed = false;
  int _seq = 0;

  bool get isAutoRefreshing => _refresher.isRunning;

  Future<void> load({bool refresh = false}) async {
    if (_disposed || _targets.isEmpty) return;
    final seq = ++_seq;
    _set(refresh ? _state.toLoading() : const LoadState.loading());
    try {
      final boards = await Future.wait([
        for (final t in _targets)
          _repo.load(
              system: t.system,
              stationId: t.stationId,
              lineIds: t.lineIds,
              forceLive: refresh,
              arrivalsOnly: arrivalsOnly),
      ]);
      if (_disposed || seq != _seq) return;
      final hasAny = boards.any((b) =>
          b.source != MetroArrivalSource.none || b.firstLast.isNotEmpty || b.exits.isNotEmpty || b.headway != null);
      _set(hasAny
          ? LoadState.success(boards, updatedAt: DateTime.now())
          : LoadState.empty(updatedAt: DateTime.now()));
      // 只有即時資料才需要定時刷新。
      if (boards.any((b) => b.source == MetroArrivalSource.live)) {
        if (!_refresher.isRunning && !(_lifecycle?.isInBackground ?? false)) _refresher.start();
      } else {
        _refresher.stop();
      }
    } catch (e) {
      if (_disposed || seq != _seq) return;
      _set(LoadState.error(e, previous: _state.data));
    }
  }

  void _set(LoadState<List<MetroStationBoard>> s) {
    _state = s;
    if (!_disposed) notifyListeners();
  }

  @override
  void onAppBackground() => _refresher.onAppBackground();

  @override
  void onAppForeground(Duration backgroundFor) => _refresher.onAppForeground(backgroundFor);

  @override
  void dispose() {
    _disposed = true;
    _refresher.stop();
    _lifecycle?.unregister(this);
    super.dispose();
  }
}

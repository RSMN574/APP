import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/state/load_state.dart';
import '../model/mileage_history_filter.dart';
import '../model/mileage_trip.dart';
import '../repositories/mileage_history_repository.dart';

/// 里程頁與歷史查詢頁的 ViewModel。
///
/// - [records]：全部紀錄（主頁統計與最近紀錄）。
/// - [history]：依 [filter] 查詢的結果（歷史查詢頁）。
///
/// 只接收 uid（由 ProviderSetup 從 AuthProvider 轉交），不依賴 auth 模組。
class MileageHistoryProvider extends ChangeNotifier {
  MileageHistoryProvider({required MileageHistoryRepository repository})
      : _repository = repository;

  final MileageHistoryRepository _repository;
  bool _disposed = false;

  LoadState<List<MileageTrip>> _records = const LoadState.initial();
  LoadState<List<MileageTrip>> get records => _records;

  LoadState<List<MileageTrip>> _history = const LoadState.initial();
  LoadState<List<MileageTrip>> get history => _history;

  MileageHistoryFilter _filter = const MileageHistoryFilter();
  MileageHistoryFilter get filter => _filter;

  String? _uid;
  bool get signedIn => _uid != null;

  /// 最近一次從雲端合併失敗的錯誤；成功後清除。
  Object? _syncError;
  Object? get syncError => _syncError;

  bool _busy = false;

  /// 刪除／清除進行中（按鈕停用）。
  bool get busy => _busy;

  DateTime now() => _repository.now();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// 頁面第一次讀取時呼叫（Provider 延遲建立，不在 App 啟動時讀資料庫）。
  Future<void> load() async {
    _records = _records.toLoading();
    _notify();
    try {
      final trips = await _repository.query(MileageHistoryFilter.everything);
      _records = LoadState.success(trips, updatedAt: DateTime.now());
    } on Exception catch (e) {
      _records = LoadState.error(e, previous: _records.data);
    }
    _notify();
  }

  /// 以 [next]（省略時沿用目前條件）查詢歷史紀錄。
  Future<void> search([MileageHistoryFilter? next]) async {
    final changed = next != null && next != _filter;
    if (next != null) _filter = next;
    // 換條件時舊結果不適用，遮擋重載；同條件重新整理保留舊資料。
    _history = changed
        ? LoadState.loading(previous: _history.data)
        : _history.toLoading();
    _notify();
    final requested = _filter;
    try {
      final trips = await _repository.query(requested);
      if (requested != _filter) return; // 已換成更新的條件
      _history = LoadState.success(trips, updatedAt: DateTime.now());
    } on Exception catch (e) {
      if (requested != _filter) return;
      _history = LoadState.error(e, previous: _history.data);
    }
    _notify();
  }

  /// 登入狀態改變：登入後把雲端紀錄合併進本機。
  void attachUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _syncError = null;
    _notify();
    if (uid != null) unawaited(Future.microtask(() => pullFromCloud()));
  }

  /// 從雲端合併；未登入時不做事。失敗記在 [syncError]（本機紀錄照常顯示）。
  Future<void> pullFromCloud() async {
    final uid = _uid;
    if (uid == null || _disposed) return;
    try {
      final inserted = await _repository.pullFromCloud(uid);
      _syncError = null;
      if (inserted > 0) await _reload();
    } on Exception catch (e) {
      _syncError = e;
    }
    _notify();
  }

  Future<void> _reload() async {
    if (_disposed) return;
    if (_records.status != ViewState.initial) await load();
    if (_history.status != ViewState.initial) await search();
  }

  /// 新增紀錄。本機失敗拋出；雲端失敗拋 [MileageCloudSyncException]（本機已保存）。
  Future<void> add(MileageTrip trip) async {
    try {
      await _repository.add(trip, uid: _uid);
    } finally {
      await _reload();
    }
  }

  /// 刪除一筆。失敗拋出（雲端失敗為 [MileageCloudSyncException]，本機已刪除）。
  Future<void> delete(MileageTrip trip) => _mutate(
        () => _repository.delete(trip, uid: _uid),
      );

  /// 清除目前查詢條件下的全部紀錄，回傳刪除筆數。
  Future<int> clearMatching() =>
      _mutate(() => _repository.deleteMatching(_filter, uid: _uid));

  Future<T> _mutate<T>(Future<T> Function() action) async {
    _busy = true;
    _notify();
    try {
      return await action();
    } finally {
      _busy = false;
      await _reload();
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

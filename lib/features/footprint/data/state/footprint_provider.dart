import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/state/load_state.dart';
import '../model/footprint_overview.dart';
import '../repositories/footprint_repository.dart';

/// 「我的足跡」畫面的 ViewModel：載入足跡、設定、雲端同步、清除。
///
/// 只接收 uid（由 ProviderSetup 從 AuthProvider 轉交），不依賴 auth 模組。
class FootprintProvider extends ChangeNotifier {
  FootprintProvider({required FootprintRepository repository})
      : _repository = repository {
    _subscription = _repository.changes.listen((_) => unawaited(load()));
  }

  final FootprintRepository _repository;
  late final StreamSubscription<Object?> _subscription;
  bool _disposed = false;

  LoadState<FootprintOverview> _state = const LoadState.initial();
  LoadState<FootprintOverview> get state => _state;

  bool _settingsLoaded = false;
  bool _autoCheckIn = true;
  bool _cloudSync = true;
  bool get autoCheckIn => _autoCheckIn;
  bool get cloudSync => _cloudSync;

  String? _uid;
  bool get signedIn => _uid != null;

  bool _syncing = false;
  bool get syncing => _syncing;
  Object? _syncError;

  /// 最近一次同步失敗的錯誤（交給 `AppErrorView` 顯示）；成功後清除。
  Object? get syncError => _syncError;
  DateTime? _lastSyncedAt;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  bool _clearing = false;
  bool get clearing => _clearing;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// 頁面第一次讀取時呼叫（Provider 延遲建立，不在 App 啟動時讀資料庫）。
  Future<void> load() async {
    _state = _state.toLoading();
    _notify();
    try {
      if (!_settingsLoaded) {
        _autoCheckIn = await _repository.autoCheckInEnabled();
        _cloudSync = await _repository.cloudSyncEnabled();
        _settingsLoaded = true;
      }
      final snapshot = await _repository.load();
      _state = LoadState.success(FootprintOverview.from(snapshot),
          updatedAt: DateTime.now());
    } on Exception catch (e) {
      _state = LoadState.error(e, previous: _state.data);
    }
    _notify();
  }

  void attachUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _lastSyncedAt = null;
    _syncError = null;
    _notify();
    if (uid != null) {
      unawaited(Future.microtask(() async {
        if (await _repository.cloudSyncEnabled()) await syncNow();
      }));
    }
  }

  Future<void> setAutoCheckIn(bool value) async {
    _autoCheckIn = value;
    _notify();
    await _repository.setAutoCheckIn(value);
  }

  Future<void> setCloudSync(bool value) async {
    _cloudSync = value;
    _syncError = null;
    _notify();
    await _repository.setCloudSync(value);
    if (value) await syncNow();
  }

  /// 立即同步；未登入或未開啟同步時不做事。回傳是否成功。
  Future<bool> syncNow() async {
    final uid = _uid;
    if (uid == null || !_cloudSync || _syncing || _disposed) return false;
    _syncing = true;
    _syncError = null;
    _notify();
    try {
      await _repository.sync(uid);
      if (_uid != uid) return false;
      _lastSyncedAt = DateTime.now();
      return true;
    } on Exception catch (e) {
      _syncError = e;
      return false;
    } finally {
      _syncing = false;
      _notify();
    }
  }

  /// 清除足跡；有開雲端同步且已登入時一併刪除雲端副本。失敗拋出，由畫面顯示。
  Future<void> clear() async {
    _clearing = true;
    _notify();
    try {
      await _repository.clear(uid: _cloudSync ? _uid : null);
    } finally {
      _clearing = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

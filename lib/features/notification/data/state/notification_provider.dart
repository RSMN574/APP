import 'dart:async';

import 'package:com.rsmn574.app/core/state/load_state.dart';
import 'package:com.rsmn574.app/database/sql/sqlite.dart';
import 'package:com.rsmn574.app/features/notification/data/repositories/notification_repository.dart';
import 'package:flutter/foundation.dart';

class NotificationProvider extends ChangeNotifier {
  /// [changes]：通知資料寫入後的事件（預設為 [DatabaseHelper.changes]）。
  /// 已載入過的話，收到事件就重新讀取，讓開著的訊息頁即時出現新推播。
  NotificationProvider({
    NotificationRepository? repository,
    Stream<void>? changes,
  }) : _repository = repository ?? NotificationRepository() {
    _changesSubscription = (changes ?? DatabaseHelper.changes).listen((_) {
      if (_state.status == ViewState.initial) return;
      unawaited(load());
    });
  }

  final NotificationRepository _repository;
  late final StreamSubscription<void> _changesSubscription;
  LoadState<List<NotificationItem>> _state = const LoadState.initial();
  int _requestId = 0;
  bool _disposed = false;

  LoadState<List<NotificationItem>> get state => _state;
  List<NotificationItem> get items => _state.data ?? const [];

  Future<void> load() async {
    final requestId = ++_requestId;
    _setState(LoadState.loading(previous: _state.data));
    try {
      final items = await _repository.getNotifications();
      if (requestId != _requestId) return;
      _setState(
          items.isEmpty ? const LoadState.empty() : LoadState.success(items));
    } catch (error) {
      if (requestId != _requestId) return;
      // 保留上次成功的列表：重新讀取失敗不應讓已顯示的通知消失。
      _setState(LoadState.error(error, previous: _state.data));
    }
  }

  void _setState(LoadState<List<NotificationItem>> next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_changesSubscription.cancel());
    super.dispose();
  }
}

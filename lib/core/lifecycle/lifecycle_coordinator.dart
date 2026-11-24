import 'dart:async';

import 'package:flutter/widgets.dart';

import 'app_lifecycle_diagnostics.dart';

/// 需要在背景暫停、回前景恢復的服務／ViewModel 實作此介面，
/// 並向 [LifecycleCoordinator] 註冊。頁面不需要各自實作 WidgetsBindingObserver。
abstract interface class LifecycleAware {
  /// App 進入背景（hidden／paused）。只會在「前景→背景」時呼叫一次。
  void onAppBackground();

  /// App 回到前景。[backgroundFor] 為在背景的時間，
  /// 由實作者決定要不要刷新（例如即時資料超過 30 秒才重抓）。
  void onAppForeground(Duration backgroundFor);
}

/// 全 App 唯一的生命週期協調者。
///
/// 平台狀態順序並不固定：Android 通常 resumed→inactive→hidden→paused，
/// iOS 可能只到 inactive（例如下拉控制中心），桌面版會有 hidden 但沒有 paused。
/// 這裡把它們正規化成兩個事件：
///   - 背景：第一次進入 hidden 或 paused（inactive 不算，否則來電／控制中心就會誤判）。
///   - 前景：之後第一次回到 resumed，附上背景時間。
/// detached 時通知背景並清除，避免引擎重新附著時重複恢復。
class LifecycleCoordinator {
  LifecycleCoordinator({
    DateTime Function()? clock,
    bool listen = true,
  }) : _clock = clock ?? DateTime.now {
    if (listen) {
      _listener = AppLifecycleListener(onStateChange: handleStateChange);
    }
  }

  final DateTime Function() _clock;
  AppLifecycleListener? _listener;
  final List<LifecycleAware> _participants = [];
  DateTime? _backgroundSince;
  AppLifecycleState? _last;

  bool get isInBackground => _backgroundSince != null;
  int get participantCount => _participants.length;

  void register(LifecycleAware participant) {
    if (!_participants.contains(participant)) _participants.add(participant);
  }

  void unregister(LifecycleAware participant) => _participants.remove(participant);

  /// 狀態入口（測試可直接呼叫）。
  @visibleForTesting
  void handleStateChange(AppLifecycleState state) {
    if (state == _last) return;
    _last = state;
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        if (_backgroundSince == null) {
          _backgroundSince = _clock();
          AppLifecycleDiagnostics.instance
              .log('coordinator background', fields: 'state=$state participants=${_participants.length}');
          _dispatch((p) => p.onAppBackground());
        }
      case AppLifecycleState.resumed:
        final since = _backgroundSince;
        if (since != null) {
          _backgroundSince = null;
          final away = _clock().difference(since);
          AppLifecycleDiagnostics.instance
              .log('coordinator foreground', fields: 'away=${away.inSeconds}s participants=${_participants.length}');
          _dispatch((p) => p.onAppForeground(away));
        }
      case AppLifecycleState.inactive:
        break;
    }
  }

  void _dispatch(void Function(LifecycleAware p) action) {
    // 複製一份：參與者可能在回呼中取消註冊。
    for (final p in List.of(_participants)) {
      try {
        action(p);
      } catch (e, st) {
        // 單一參與者失敗不可影響其他人恢復。
        FlutterError.reportError(FlutterErrorDetails(
          exception: e,
          stack: st,
          library: 'lifecycle_coordinator',
          context: ErrorDescription('dispatching lifecycle event to ${p.runtimeType}'),
        ));
      }
    }
  }

  void dispose() {
    _listener?.dispose();
    _listener = null;
    _participants.clear();
  }
}

/// 以「每隔一段時間刷新」為主的參與者常用的輔助：背景停止計時器、
/// 回前景時若超過 [staleAfter] 立即刷新並重啟計時器。
class PeriodicRefresher implements LifecycleAware {
  PeriodicRefresher({
    required this.interval,
    required this.onRefresh,
    this.staleAfter = const Duration(seconds: 30),
  });

  final Duration interval;
  final Duration staleAfter;
  final FutureOr<void> Function() onRefresh;
  Timer? _timer;
  bool _active = false;

  bool get isRunning => _timer?.isActive ?? false;

  void start() {
    _active = true;
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => onRefresh());
  }

  void stop() {
    _active = false;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void onAppBackground() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void onAppForeground(Duration backgroundFor) {
    if (!_active) return;
    if (backgroundFor >= staleAfter) onRefresh();
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => onRefresh());
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../error/app_error_handler.dart';
import '../lifecycle/lifecycle_coordinator.dart';
import 'code_push_updater.dart';

/// 熱更新流程狀態。
enum CodePushStatus {
  idle,
  checking,
  downloading,
  upToDate,

  /// 修補已下載，重新啟動 App 後生效。
  restartRequired,

  /// 此建置不支援熱更新。
  unavailable,
  failed,
}

/// 熱更新（Shorebird）控制器：首頁可互動後檢查一次，
/// 回前景且離開超過 [foregroundRecheckAfter] 時再檢查；有修補就背景下載，
/// 下載完成後狀態變為 [CodePushStatus.restartRequired]，由 UI 提示重新啟動。
///
/// 不阻塞啟動、不在背景時發請求；失敗只記錄非致命錯誤，下次再試。
class CodePushController extends ChangeNotifier implements LifecycleAware {
  CodePushController({
    CodePushUpdater? updater,
    DateTime Function()? clock,
    this.minCheckInterval = const Duration(hours: 1),
    this.foregroundRecheckAfter = const Duration(minutes: 30),
  })  : _updater = updater ?? CodePushUpdater.platformDefault(),
        _clock = clock ?? DateTime.now;

  final CodePushUpdater _updater;
  final DateTime Function() _clock;

  /// 兩次自動檢查的最短間隔（手動檢查不受限）。
  final Duration minCheckInterval;

  /// 在背景超過此時間才於回前景時檢查。
  final Duration foregroundRecheckAfter;

  CodePushStatus _status = CodePushStatus.idle;
  int? _currentPatch;
  DateTime? _lastCheck;
  Future<void>? _inFlight;
  bool _promptDismissed = false;
  bool _disposed = false;

  CodePushStatus get status => _status;

  /// 目前執行中的修補編號（沒有修補為 null）。
  int? get currentPatch => _currentPatch;

  bool get isSupported => _updater.isAvailable;

  /// 是否該顯示「重新啟動以套用更新」提示（使用者按「稍後」後本次啟動不再顯示）。
  bool get shouldPromptRestart =>
      _status == CodePushStatus.restartRequired && !_promptDismissed;

  void dismissRestartPrompt() {
    if (_promptDismissed) return;
    _promptDismissed = true;
    _notify();
  }

  /// 檢查並下載修補。[force] 為 true 時忽略 [minCheckInterval]（設定頁手動檢查）。
  /// 同時呼叫會合併成同一次；永遠不拋出例外。
  Future<void> check({bool force = false}) {
    final running = _inFlight;
    if (running != null) return running;
    if (!_updater.isAvailable) {
      _setStatus(CodePushStatus.unavailable);
      return Future.value();
    }
    // 已下載完成就不必再查，等待重新啟動即可。
    if (_status == CodePushStatus.restartRequired) return Future.value();
    final last = _lastCheck;
    if (!force &&
        last != null &&
        _clock().difference(last) < minCheckInterval) {
      return Future.value();
    }
    final future = _run().whenComplete(() => _inFlight = null);
    _inFlight = future;
    return future;
  }

  Future<void> _run() async {
    _lastCheck = _clock();
    _setStatus(CodePushStatus.checking);
    try {
      _currentPatch ??= await _updater.currentPatchNumber();
      final result = await _updater.checkForUpdate();
      switch (result) {
        case CodePushCheckResult.upToDate:
          _setStatus(CodePushStatus.upToDate);
        case CodePushCheckResult.unavailable:
          _setStatus(CodePushStatus.unavailable);
        case CodePushCheckResult.restartRequired:
          _setStatus(CodePushStatus.restartRequired);
        case CodePushCheckResult.outdated:
          _setStatus(CodePushStatus.downloading);
          await _updater.downloadUpdate();
          _setStatus(CodePushStatus.restartRequired);
      }
    } on Exception catch (e, st) {
      _setStatus(CodePushStatus.failed);
      unawaited(AppErrorHandler.recordNonFatal(e, st, feature: 'code_push'));
    }
  }

  @override
  void onAppBackground() {}

  @override
  void onAppForeground(Duration backgroundFor) {
    if (backgroundFor >= foregroundRecheckAfter) unawaited(check());
  }

  void _setStatus(CodePushStatus status) {
    if (_status == status) return;
    _status = status;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

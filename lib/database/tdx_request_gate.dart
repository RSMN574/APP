import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

/// 全 App 共用的 TDX 請求閘門：限制同時進行中的請求數，並在被限流（429）後
/// 讓所有排隊中的請求一起冷卻，避免啟動時首頁、附近站點與小工具同時打 TDX
/// 而連續收到 429。
///
/// `TdxApiClient` 在各 service 中多半是即建即用，因此閘門必須是共用的
/// （見 [TdxRequestGate.shared]），而不是每個 client 一個。
class TdxRequestGate {
  TdxRequestGate({this.maxConcurrent = defaultMaxConcurrent})
      : assert(maxConcurrent > 0);

  /// TDX 免費額度每秒請求數有限；回應通常 200–800 ms，同時 4 個約等於每秒
  /// 5–20 個請求，再由 429 冷卻兜底。
  static const int defaultMaxConcurrent = 4;

  static TdxRequestGate shared = TdxRequestGate();

  /// 測試用：還原成全新的共用閘門（避免前一個測試留下冷卻或佔用的名額）。
  @visibleForTesting
  static void resetShared({int maxConcurrent = defaultMaxConcurrent}) {
    shared = TdxRequestGate(maxConcurrent: maxConcurrent);
  }

  final int maxConcurrent;
  final Queue<Completer<void>> _waiters = Queue<Completer<void>>();
  int _active = 0;
  DateTime? _coolDownUntil;
  Timer? _coolDownTimer;

  /// 目前進行中的請求數（測試與診斷用）。
  int get active => _active;

  /// 正在排隊等名額的請求數（測試與診斷用）。
  int get waiting => _waiters.length;

  /// 取得一個名額；名額已滿或冷卻中時排隊。
  ///
  /// [abortTrigger] 完成時若仍在排隊，會移出佇列並以 [onAbort] 的例外結束。
  /// 成功取得後呼叫端必須以 [release] 歸還。
  Future<void> acquire({
    Future<void>? abortTrigger,
    Object Function()? onAbort,
  }) {
    if (_waiters.isEmpty && _canStart) {
      _active++;
      return Future<void>.value();
    }
    final waiter = Completer<void>();
    _waiters.add(waiter);
    abortTrigger?.then<void>((_) {
      if (!waiter.isCompleted && _waiters.remove(waiter)) {
        waiter.completeError(onAbort?.call() ?? StateError('aborted'));
      }
    });
    return waiter.future;
  }

  /// 歸還名額並喚醒下一個排隊者。
  void release() {
    assert(_active > 0, 'release() without a matching acquire()');
    if (_active > 0) _active--;
    _drain();
  }

  /// 收到 429：在 [duration] 內不放行新請求（已在進行中的不受影響）。
  void coolDown(Duration duration) {
    final until = DateTime.now().add(duration);
    if (_coolDownUntil != null && !until.isAfter(_coolDownUntil!)) return;
    _coolDownUntil = until;
    _coolDownTimer?.cancel();
    _coolDownTimer = Timer(duration, () {
      _coolDownUntil = null;
      _coolDownTimer = null;
      _drain();
    });
  }

  bool get _coolingDown {
    final until = _coolDownUntil;
    return until != null && DateTime.now().isBefore(until);
  }

  bool get _canStart => _active < maxConcurrent && !_coolingDown;

  void _drain() {
    while (_waiters.isNotEmpty && _canStart) {
      _active++;
      _waiters.removeFirst().complete();
    }
  }
}

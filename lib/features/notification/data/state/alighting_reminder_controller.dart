import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/app_error_handler.dart';
import '../../../../core/localization/background_l10n.dart';
import '../../../../core/location/location_models.dart';
import '../services/alighting_location_source.dart';
import '../services/alighting_tracker.dart';
import '../services/arrival_reminder_task.dart' show showAlightingNotification;

/// [AlightingReminderController.start] 的結果。
enum AlightingStartResult { started, permissionDenied, failed }

/// 下車提醒（App 層級，同時只追蹤一個目的地）。
///
/// 以前景定位服務追蹤位置，接近目的地站牌時通知一次並自動停止；超過上限時間也會停止。
/// 前景服務是在使用者按下「下車提醒」時（App 在前景）啟動，只需要「使用 App 時」的定位權限。
class AlightingReminderController extends ChangeNotifier {
  AlightingReminderController({
    AlightingLocationSource source = const GeolocatorAlightingLocationSource(),
    Future<void> Function(String stopName)? notify,
    DateTime Function()? clock,
  })  : _source = source,
        _notify = notify ?? _defaultNotify,
        _clock = clock ?? DateTime.now;

  final AlightingLocationSource _source;
  final Future<void> Function(String stopName) _notify;
  final DateTime Function() _clock;

  AlightingTracker? _tracker;
  StreamSubscription<LocationFix>? _subscription;
  Timer? _timeout;
  double? _distanceMeters;
  bool _disposed = false;

  static Future<void> _defaultNotify(String stopName) async =>
      showAlightingNotification(
          stopName: stopName, l10n: await loadBackgroundL10n());

  /// 目前追蹤的目的地；沒有進行中的提醒時為 null。
  AlightingTarget? get active => _tracker?.target;

  bool get isActive => _tracker != null;

  /// 最近一次有效定位到目的地的距離（公尺）。
  double? get distanceMeters => _distanceMeters;

  /// 開始追蹤 [target]（已有進行中的提醒時先取消）。
  ///
  /// [serviceTitle]／[serviceText]／[channelName] 是前景服務通知的文字（由呼叫端依語言提供）。
  Future<AlightingStartResult> start(
    AlightingTarget target, {
    required String serviceTitle,
    required String serviceText,
    required String channelName,
  }) async {
    await cancel();
    try {
      if (!await _source.ensurePermission())
        return AlightingStartResult.permissionDenied;
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'alighting', reason: 'permission'));
      return AlightingStartResult.failed;
    }
    if (_disposed) return AlightingStartResult.failed;

    final tracker = AlightingTracker(target: target, startedAt: _clock());
    _tracker = tracker;
    _distanceMeters = null;
    try {
      _subscription = _source
          .watch(
              title: serviceTitle, text: serviceText, channelName: channelName)
          .listen(_onFix, onError: _onError);
    } on Exception catch (e, st) {
      _tracker = null;
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'alighting', reason: 'watch'));
      return AlightingStartResult.failed;
    }
    // 即使定位一直沒有更新（例如在地下道），時間到也要停止。
    _timeout = Timer(tracker.maxDuration, () => unawaited(cancel()));
    notifyListeners();
    return AlightingStartResult.started;
  }

  /// 取消進行中的提醒（停止前景定位服務）。
  Future<void> cancel() async {
    final hadTracker = _tracker != null;
    _tracker = null;
    _distanceMeters = null;
    _timeout?.cancel();
    _timeout = null;
    final sub = _subscription;
    _subscription = null;
    await sub?.cancel();
    if (hadTracker && !_disposed) notifyListeners();
  }

  void _onFix(LocationFix fix) {
    final tracker = _tracker;
    if (tracker == null) return;
    final update = tracker.update(fix);
    switch (update.status) {
      case AlightingStatus.tracking:
        if (update.distanceMeters != null) {
          _distanceMeters = update.distanceMeters;
          notifyListeners();
        }
      case AlightingStatus.arrived:
        final stop = tracker.target.stopName;
        unawaited(cancel());
        // 只攔截 Exception（Error 照常往上拋）。
        unawaited(_notify(stop).catchError(
          (Object e, StackTrace st) => AppErrorHandler.recordNonFatal(
              e as Exception, st,
              feature: 'alighting', reason: 'notify'),
          test: (e) => e is Exception,
        ));
      case AlightingStatus.expired:
        unawaited(cancel());
    }
  }

  void _onError(Object error, StackTrace stack) {
    // 定位服務中途被關閉、權限被撤銷等：停止追蹤（前景服務通知也會消失）。
    if (error is Exception) {
      unawaited(AppErrorHandler.recordNonFatal(error, stack,
          feature: 'alighting', reason: 'stream'));
    }
    unawaited(cancel());
  }

  @override
  void dispose() {
    _disposed = true;
    _timeout?.cancel();
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}

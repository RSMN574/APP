import 'package:flutter/foundation.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

/// 熱更新（Shorebird code push）檢查結果。
enum CodePushCheckResult {
  /// 已是最新修補。
  upToDate,

  /// 有新修補可下載。
  outdated,

  /// 新修補已下載，重新啟動後生效。
  restartRequired,

  /// 此建置不支援熱更新（debug、`flutter build`／`flutter run`、測試環境）。
  unavailable,
}

/// 熱更新引擎的抽象層；正式版包住 [ShorebirdUpdater]，測試注入假實作。
abstract interface class CodePushUpdater {
  bool get isAvailable;

  /// 目前執行中的修補編號；沒有修補時為 null。
  Future<int?> currentPatchNumber();

  Future<CodePushCheckResult> checkForUpdate();

  /// 下載並安裝最新修補（下次啟動生效）。失敗時拋出例外。
  Future<void> downloadUpdate();

  /// 依建置模式選擇實作：只有 release 版可能內含 Shorebird 引擎。
  factory CodePushUpdater.platformDefault() => kReleaseMode
      ? ShorebirdCodePushUpdater()
      : const UnavailableCodePushUpdater();
}

/// debug／測試用：永遠回報不支援，不觸碰 FFI。
class UnavailableCodePushUpdater implements CodePushUpdater {
  const UnavailableCodePushUpdater();

  @override
  bool get isAvailable => false;

  @override
  Future<int?> currentPatchNumber() async => null;

  @override
  Future<CodePushCheckResult> checkForUpdate() async =>
      CodePushCheckResult.unavailable;

  @override
  Future<void> downloadUpdate() async {}
}

/// 正式版：以 `shorebird release android` 建置時才會有引擎；
/// 一般 `flutter build` 的 release 版 [isAvailable] 為 false。
class ShorebirdCodePushUpdater implements CodePushUpdater {
  ShorebirdCodePushUpdater({ShorebirdUpdater? updater})
      : _updater = updater ?? ShorebirdUpdater();

  final ShorebirdUpdater _updater;

  @override
  bool get isAvailable => _updater.isAvailable;

  @override
  Future<int?> currentPatchNumber() async =>
      (await _updater.readCurrentPatch())?.number;

  @override
  Future<CodePushCheckResult> checkForUpdate() async {
    return switch (await _updater.checkForUpdate()) {
      UpdateStatus.upToDate => CodePushCheckResult.upToDate,
      UpdateStatus.outdated => CodePushCheckResult.outdated,
      UpdateStatus.restartRequired => CodePushCheckResult.restartRequired,
      UpdateStatus.unavailable => CodePushCheckResult.unavailable,
    };
  }

  @override
  Future<void> downloadUpdate() => _updater.update();
}

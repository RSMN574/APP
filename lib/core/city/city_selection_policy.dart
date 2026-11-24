import '../location/location_models.dart';
import 'taiwan_city.dart';

/// 目前城市的來源。
enum CitySource {
  /// 第一次使用，沒有保存值也還沒定位成功。
  defaultCity,

  /// App 啟動時讀取的上次城市。
  saved,

  /// 使用者手動選擇。
  manual,

  /// GPS 自動判斷。
  gps,
}

/// 一次 GPS 城市偵測的輸入。
class CityDetection {
  const CityDetection({required this.city, required this.fix});
  final TaiwanCity city;
  final LocationFix fix;
}

/// 城市選擇規則（純邏輯、無 I/O，可直接單元測試）。
///
/// 規則：
/// 1. 啟動時使用上次保存的城市（沒有則預設城市）。
/// 2. 取得 GPS 城市：與目前相同 → 沿用；不同 → 經穩定判斷後切換並保存（來源 gps）。
/// 3. GPS 失敗或權限被拒 → 保留目前城市。
/// 4. 使用者手動切換 → 立即套用並保存；之後在「手動鎖定期間」不被 GPS 覆蓋。
///    手動鎖定在下列情況解除，重新採用 GPS：
///      a. App 冷啟動（新的一次使用）；
///      b. App 在背景超過 [manualLockResetAfterBackground]（使用者可能已移動到別的城市）。
/// 5. 使用者可關閉自動偵測（設定頁），關閉時只記錄 GPS 城市，不切換。
///
/// 穩定機制（避免在縣市交界附近來回切換）：
/// - 精度 > [maxAcceptedAccuracyMeters]、或最後已知位置超過 [maxFixAge] → 忽略。
/// - 精度 ≤ [confidentAccuracyMeters] 的即時定位 → 一次即確認。
/// - 其餘 → 需要連續 [requiredConsecutive] 次偵測到同一個新城市才切換。
class CitySelectionPolicy {
  const CitySelectionPolicy({
    this.confidentAccuracyMeters = 200,
    this.maxAcceptedAccuracyMeters = 1500,
    this.maxFixAge = const Duration(minutes: 10),
    this.requiredConsecutive = 2,
    this.manualLockResetAfterBackground = const Duration(minutes: 30),
  });

  final double confidentAccuracyMeters;
  final double maxAcceptedAccuracyMeters;
  final Duration maxFixAge;
  final int requiredConsecutive;
  final Duration manualLockResetAfterBackground;

  /// 判斷一次偵測是否應切換城市。回傳新的「待確認」狀態與決定。
  CityDecision evaluate({
    required TaiwanCity current,
    required CityDetection detection,
    required bool autoDetectEnabled,
    required bool manualLock,
    required PendingCity? pending,
    required DateTime now,
  }) {
    final fix = detection.fix;
    if (fix.accuracyMeters > maxAcceptedAccuracyMeters) {
      return CityDecision.ignore(CityDecisionReason.inaccurate, pending: pending);
    }
    if (fix.ageAt(now) > maxFixAge) {
      return CityDecision.ignore(CityDecisionReason.stale, pending: pending);
    }
    if (detection.city == current) {
      // 與目前城市相同：沿用，清除待確認。
      return const CityDecision.ignore(CityDecisionReason.sameCity);
    }
    if (!autoDetectEnabled) {
      return const CityDecision.ignore(CityDecisionReason.autoDetectDisabled);
    }
    if (manualLock) {
      return const CityDecision.ignore(CityDecisionReason.manualLock);
    }

    final confident = !fix.isLastKnown && fix.accuracyMeters <= confidentAccuracyMeters;
    final count = pending != null && pending.city == detection.city ? pending.count + 1 : 1;
    if (confident || count >= requiredConsecutive) {
      return CityDecision.switchTo(detection.city);
    }
    return CityDecision.ignore(
      CityDecisionReason.awaitingConfirmation,
      pending: PendingCity(detection.city, count),
    );
  }

  /// 回前景時是否解除手動鎖定。
  bool shouldReleaseManualLock(Duration backgroundFor) => backgroundFor >= manualLockResetAfterBackground;
}

/// 尚未確認的新城市（連續偵測計數）。
class PendingCity {
  const PendingCity(this.city, this.count);
  final TaiwanCity city;
  final int count;
}

enum CityDecisionReason {
  switched,
  sameCity,
  inaccurate,
  stale,
  autoDetectDisabled,
  manualLock,
  awaitingConfirmation,
}

class CityDecision {
  const CityDecision.switchTo(TaiwanCity this.city)
      : reason = CityDecisionReason.switched,
        pending = null;

  const CityDecision.ignore(this.reason, {this.pending}) : city = null;

  final TaiwanCity? city;
  final CityDecisionReason reason;
  final PendingCity? pending;

  bool get shouldSwitch => city != null;
}

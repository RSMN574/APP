import 'dart:async';

import '../lifecycle/lifecycle_coordinator.dart';
import '../location/district_lookup_service.dart';
import '../location/location_models.dart';
import '../location/location_service.dart';
import 'city_provider.dart';
import 'city_selection_policy.dart';
import 'taiwan_city.dart';

/// 一次城市偵測的結果（給 UI 顯示提示用）。
class CityDetectOutcome {
  const CityDetectOutcome({
    required this.locationStatus,
    this.fix,
    this.detectedCity,
    this.decision,
    this.unsupportedCityCode,
  });

  final LocationStatus locationStatus;
  final LocationFix? fix;
  final TaiwanCity? detectedCity;
  final CityDecision? decision;

  /// GPS 在台灣通尚未支援的縣市（例如外島或未列入的縣）。
  final String? unsupportedCityCode;

  bool get switched => decision?.shouldSwitch ?? false;
}

/// 城市自動偵測服務：協調定位、行政區查詢與 [CityProvider]。
///
/// 觸發時機（不會在每次 Widget 重建或每筆 GPS 更新時觸發）：
/// - 首頁第一幀之後（App 啟動）；
/// - 回到前景且背景超過 [redetectAfterBackground]；
/// - 地圖定位按鈕（使用者主動，可請求權限）。
class CityAutoDetector implements LifecycleAware {
  CityAutoDetector({
    required CityProvider cityProvider,
    required LocationService location,
    required DistrictLookupService districts,
    this.redetectAfterBackground = const Duration(minutes: 5),
    this.onFix,
  })  : _city = cityProvider,
        _location = location,
        _districts = districts;

  final CityProvider _city;
  final LocationService _location;
  final DistrictLookupService _districts;
  final Duration redetectAfterBackground;

  /// 每次取得座標時通知（給仍使用 LocationProvider 的舊頁面同步座標）。
  final void Function(LocationFix fix)? onFix;

  Future<CityDetectOutcome>? _inFlight;

  /// 偵測一次。並行呼叫會共用同一個進行中的請求。
  Future<CityDetectOutcome> detect({bool requestPermission = false, LocationFix? knownFix}) {
    return _inFlight ??= _detect(requestPermission, knownFix).whenComplete(() => _inFlight = null);
  }

  Future<CityDetectOutcome> _detect(bool requestPermission, LocationFix? knownFix) async {
    final LocationResult result = knownFix != null
        ? LocationResult.success(knownFix)
        : await _location.current(
            requestPermission: requestPermission,
            allowLastKnown: const Duration(minutes: 10),
          );
    final fix = result.fix;
    if (fix == null) {
      _city.recordLocationFailure(result.permission);
      return CityDetectOutcome(locationStatus: result.status);
    }
    onFix?.call(fix);

    DistrictInfo? info;
    try {
      info = await _districts.lookup(latitude: fix.latitude, longitude: fix.longitude);
    } catch (_) {
      info = null;
    }
    if (info == null) {
      // 行政區查詢失敗（離線、API 錯誤）：保留目前城市。
      return CityDetectOutcome(locationStatus: LocationStatus.unavailable, fix: fix);
    }
    final city = TaiwanCity.tryParse(info.cityCode);
    if (city == null) {
      return CityDetectOutcome(locationStatus: result.status, fix: fix, unsupportedCityCode: info.cityCode);
    }
    var decision = _city.applyDetection(CityDetection(city: city, fix: fix));
    // 快取的「最後已知位置」指出新城市時，立即取一次即時定位確認，
    // 不必等到下一次（可能數分鐘後）偵測；確認結果仍走同一套穩定規則。
    if (decision.reason == CityDecisionReason.awaitingConfirmation && fix.isLastKnown) {
      final fresh = await _location.current(requestPermission: false);
      final freshFix = fresh.fix;
      if (freshFix != null) {
        onFix?.call(freshFix);
        try {
          final again = await _districts.lookup(latitude: freshFix.latitude, longitude: freshFix.longitude);
          final confirmed = again == null ? null : TaiwanCity.tryParse(again.cityCode);
          if (confirmed != null) {
            decision = _city.applyDetection(CityDetection(city: confirmed, fix: freshFix));
          }
        } catch (_) {}
      }
    }
    return CityDetectOutcome(locationStatus: result.status, fix: fix, detectedCity: city, decision: decision);
  }

  @override
  void onAppBackground() {}

  @override
  void onAppForeground(Duration backgroundFor) {
    _city.handleForeground(backgroundFor);
    if (backgroundFor >= redetectAfterBackground) {
      unawaited(detect());
    }
  }
}

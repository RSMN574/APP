import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../location/location_models.dart';
import 'city_selection_policy.dart';
import 'taiwan_city.dart';

/// App 唯一的「目前城市」狀態（ViewModel）。所有 Feature 透過它取得城市，
/// 不再各自維護預設值。規則見 [CitySelectionPolicy]。
///
/// 保存：`last_city`（中文名，與舊版相容）、`city_auto_detect`、`city_source`。
class CityProvider with ChangeNotifier {
  CityProvider({
    String? initialCity,
    bool hasUserSelection = false,
    CitySource? source,
    bool autoDetectEnabled = true,
    CitySelectionPolicy policy = const CitySelectionPolicy(),
    DateTime Function()? clock,
  })  : _city = TaiwanCity.tryParse(initialCity) ?? TaiwanCity.defaultCity,
        _lastSelected = hasUserSelection ? TaiwanCity.tryParse(initialCity) : null,
        _source = source ??
            (hasUserSelection && TaiwanCity.tryParse(initialCity) != null
                ? CitySource.saved
                : CitySource.defaultCity),
        _autoDetect = autoDetectEnabled,
        _policy = policy,
        _clock = clock ?? DateTime.now;

  static const String prefsKey = 'last_city';
  static const String autoDetectKey = 'city_auto_detect';
  static const String sourceKey = 'city_source';

  final CitySelectionPolicy _policy;
  final DateTime Function() _clock;

  TaiwanCity _city;
  TaiwanCity? _lastSelected;
  TaiwanCity? _gpsDetected;
  CitySource _source;
  bool _autoDetect;
  DateTime? _lastLocationUpdate;
  LocationPermissionStatus _permission = LocationPermissionStatus.unknown;
  bool _manualLock = false;
  PendingCity? _pending;

  // ---- 相容舊 API ----

  /// 目前城市中文名稱（既有頁面與資料庫使用）。
  String get city => _city.cityNameZh;

  /// TDX API 使用的城市代碼（例如 `Taichung`、`HsinchuCounty`）。
  String get tdxCode => _city.tdxCityName;

  /// 是否有保存過的城市（使用者曾選擇或 GPS 曾套用並保存）。
  bool get hasUserSelection => _lastSelected != null;

  // ---- 規格要求的城市狀態 ----

  TaiwanCity get currentCity => _city;

  /// 上次保存（使用者選擇或 GPS 確認）的城市。
  TaiwanCity? get lastSelectedCity => _lastSelected;

  /// 最近一次 GPS 判斷到的城市（不一定已套用）。
  TaiwanCity? get gpsDetectedCity => _gpsDetected;
  CitySource get citySource => _source;
  bool get isAutoDetectEnabled => _autoDetect;
  DateTime? get lastLocationUpdate => _lastLocationUpdate;
  LocationPermissionStatus get locationPermissionStatus => _permission;

  /// 手動選擇後、尚未解除的鎖定（此期間 GPS 不覆蓋）。
  bool get isManualLockActive => _manualLock;

  /// 讀取上次城市與設定。保存值損壞時回退預設並清除，避免每次都讀到錯誤資料。
  static Future<CityProvider> load({SharedPreferences? prefs, CitySelectionPolicy policy = const CitySelectionPolicy()}) async {
    try {
      final store = prefs ??
          await SharedPreferences.getInstance().timeout(
            const Duration(seconds: 3),
            onTimeout: () => throw TimeoutException('SharedPreferences timed out'),
          );
      final Object? raw = store.get(prefsKey);
      final parsed = raw is String ? TaiwanCity.tryParse(raw) : null;
      if (raw != null && parsed == null) await store.remove(prefsKey);
      final auto = store.get(autoDetectKey);
      return CityProvider(
        initialCity: parsed?.cityNameZh,
        hasUserSelection: parsed != null,
        autoDetectEnabled: auto is bool ? auto : true,
        policy: policy,
      );
    } catch (_) {
      return CityProvider(policy: policy);
    }
  }

  /// 使用者手動選擇城市：立即套用並保存，啟動手動鎖定。無效城市回傳 false。
  Future<bool> setCity(String newCity) async {
    final parsed = TaiwanCity.tryParse(newCity);
    if (parsed == null) return false;
    final changed = parsed != _city || _source != CitySource.manual;
    _city = parsed;
    _lastSelected = parsed;
    _source = CitySource.manual;
    _manualLock = true;
    _pending = null;
    if (changed) notifyListeners();
    await _save(parsed, CitySource.manual);
    return true;
  }

  /// 套用一次 GPS 偵測結果（經 [CitySelectionPolicy] 穩定判斷）。
  CityDecision applyDetection(CityDetection detection) {
    final now = _clock();
    var dirty = _gpsDetected != detection.city || _permission != LocationPermissionStatus.granted;
    _gpsDetected = detection.city;
    _lastLocationUpdate = now;
    _permission = LocationPermissionStatus.granted;

    final decision = _policy.evaluate(
      current: _city,
      detection: detection,
      autoDetectEnabled: _autoDetect,
      manualLock: _manualLock,
      pending: _pending,
      now: now,
    );
    _pending = decision.pending;
    if (decision.shouldSwitch) {
      _city = decision.city!;
      _lastSelected = decision.city;
      _source = CitySource.gps;
      dirty = true;
      unawaited(_save(decision.city!, CitySource.gps));
    } else if (decision.reason == CityDecisionReason.sameCity && _source == CitySource.defaultCity) {
      _source = CitySource.gps;
      dirty = true;
    }
    if (dirty) notifyListeners();
    return decision;
  }

  /// 定位失敗：保留目前城市，只記錄權限狀態。
  void recordLocationFailure(LocationPermissionStatus status) {
    if (_permission == status) return;
    _permission = status;
    notifyListeners();
  }

  /// 回前景：背景夠久就解除手動鎖定，讓 GPS 重新判斷（使用者可能已換城市）。
  void handleForeground(Duration backgroundFor) {
    if (_manualLock && _policy.shouldReleaseManualLock(backgroundFor)) {
      _manualLock = false;
    }
  }

  Future<void> setAutoDetectEnabled(bool enabled) async {
    if (_autoDetect == enabled) return;
    _autoDetect = enabled;
    _pending = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(autoDetectKey, enabled);
    } catch (_) {}
  }

  Future<void> _save(TaiwanCity city, CitySource source) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, city.cityNameZh);
      await prefs.setString(sourceKey, source.name);
    } catch (_) {
      // 保存失敗不影響目前畫面；下次啟動回退到上次成功保存的城市。
    }
  }
}

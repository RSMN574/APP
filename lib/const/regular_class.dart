import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'dart:async';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_language.dart';

export '../core/localization/app_language.dart' show AppLanguage;

import 'package:flutter/foundation.dart';
export '../core/city/city_provider.dart';

class LocationProvider with ChangeNotifier {
  double _latitude = 0.0;
  double _longitude = 0.0;

  /// GPS 實際所在縣市（TDX City 代碼，如 "Taichung"）
  String _city = '';

  /// GPS 實際所在行政區
  String _district = '';

  double get latitude => _latitude;
  double get longitude => _longitude;
  String get city => _city;
  String get district => _district;

  /// 是否已成功取得 GPS 所在城市
  bool get hasCity => _city.isNotEmpty;

  void setLocation(double latitude, double longitude) {
    _latitude = latitude;
    _longitude = longitude;
    notifyListeners();
  }

  /// 由 GPS 反查的行政區資訊寫入
  void setDistrict({required String city, required String district}) {
    _city = city;
    _district = district;
    notifyListeners();
  }

  /// 清除（例如定位失效時）
  void clearDistrict() {
    _city = '';
    _district = '';
    notifyListeners();
  }
}
// CityProvider 已移至 core/city/city_provider.dart（城市選擇規則與 GPS 判斷集中管理）。
// 這裡保留 export，讓既有 import 在分階段遷移期間仍可編譯。

/// App 唯一的主題與語言狀態來源（取代舊的 `localeNotifier` 與頁面內副本）。
class AppProvider with ChangeNotifier {
  static const String languageKey = 'language';
  static const String themeModeKey = 'themeMode';

  ThemeMode _themeMode;
  AppLanguage _language;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkTheme => _themeMode == ThemeMode.dark;

  /// 使用者的語言偏好（含「跟隨系統」）。
  AppLanguage get languagePreference => _language;

  /// 保存值：`system` / `zh` / `en`。
  String get language => _language.storageValue;

  AppProvider({
    bool isDarkTheme = false,
    ThemeMode? themeMode,
    String language = 'zh',
  })  : _themeMode =
            themeMode ?? (isDarkTheme ? ThemeMode.dark : ThemeMode.light),
        _language = AppLanguage.tryParse(language) ?? AppLanguage.zhTW;

  static Future<AppProvider> load() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 3),
        onTimeout: () => throw TimeoutException('SharedPreferences timed out'),
      );
      // 從未設定過語言的新安裝跟隨系統；舊版保存的 zh/en 照舊沿用。
      final savedLanguage = prefs.getString(languageKey) ?? 'system';
      final savedThemeMode = prefs.getString(themeModeKey);
      final themeMode = switch (savedThemeMode) {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        'light' => ThemeMode.light,
        _ => prefs.getBool('darkTheme') == true
            ? ThemeMode.dark
            : ThemeMode.system,
      };
      return AppProvider(
        themeMode: themeMode,
        language: (AppLanguage.tryParse(savedLanguage) ?? AppLanguage.system)
            .storageValue,
      );
    } catch (_) {
      // SharedPreferences 暫時不可用時仍允許冷啟動，後續設定操作可再次嘗試。
      return AppProvider(themeMode: ThemeMode.system, language: 'system');
    }
  }

  Future<void> toggleTheme(bool value) async {
    await setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    // 先更新畫面再保存，切換立即生效。
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(themeModeKey, mode.name);
    await prefs.setBool('darkTheme', mode == ThemeMode.dark);
  }

  /// 接受 `system` / `zh` / `en`。
  Future<void> setLanguage(String value) async {
    final parsed = AppLanguage.tryParse(value);
    if (parsed == null) {
      throw ArgumentError.value(value, 'value', 'Unsupported language');
    }
    await setLanguagePreference(parsed);
  }

  Future<void> setLanguagePreference(AppLanguage value) async {
    _language = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(languageKey, value.storageValue);
  }

  /// 交給 MaterialApp；跟隨系統時為 null，由 [AppLocaleResolver] 決定。
  Locale? get locale => _language.locale;
}

class CityItem {
  final String name;
  final String id;

  const CityItem({
    required this.name,
    required this.id,
  });
}

class youbike {
  final String name;
  final LatLng latLng;

  youbike(this.name, this.latLng);

  @override
  LatLng get location => latLng;
}

class PolylineProvider extends ChangeNotifier {
  Set<Polyline> _polylines = {};

  // 取得 Polyline
  Set<Polyline> get polylines => _polylines;

  // 設定 Polyline
  void setPolylines(Set<Polyline> polylines) {
    _polylines = polylines;
    notifyListeners();
  }

  // 新增 Polyline
  void addPolyline(Polyline polyline) {
    _polylines.add(polyline);
    notifyListeners();
  }

  // 清空 Polyline
  void clearPolylines() {
    _polylines.clear();
    notifyListeners();
  }
}

class MarkerProvider extends ChangeNotifier {
  Set<Marker> _markers = {};
  List<youbike> _items = []; // ClusterManager 需要的是這個

  Set<Marker> get markers => _markers;
  List<youbike> get items => _items;

  bool _disposed = false;

  // 頁面可能在離開後（延到下一幀）才清除標記；App 關閉時 Provider 已釋放，此時忽略。
  void setMarkers(Set<Marker> markers) {
    if (_disposed) return;
    _markers = markers;
    notifyListeners();
  }

  void setItems(List<youbike> items) {
    if (_disposed) return;
    _items = items;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

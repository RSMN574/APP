import 'package:flutter/widgets.dart';

/// 使用者可選的介面語言。
///
/// 只有一份語言狀態：由 `AppProvider` 持有並保存在 SharedPreferences
/// （key: `language`，值為 [storageValue]）。頁面不要自行保存語言副本。
enum AppLanguage {
  /// 跟隨系統語言；系統不是中文或英文時回退英文。
  system('system'),

  /// 繁體中文（台灣）
  zhTW('zh'),

  /// English
  en('en');

  const AppLanguage(this.storageValue);

  /// 寫入 SharedPreferences 的值。`zh` / `en` 與舊版相容。
  final String storageValue;

  /// 解析保存值；`english`、`zh_TW` 等舊格式也能辨識，未知值回傳 null。
  static AppLanguage? tryParse(String? raw) {
    final v = raw?.trim().toLowerCase().replaceAll('-', '_');
    return switch (v) {
      'system' => AppLanguage.system,
      'zh' || 'zh_tw' || 'zh_hant' || 'zh_hant_tw' => AppLanguage.zhTW,
      'en' || 'english' || 'en_us' => AppLanguage.en,
      _ => null,
    };
  }

  /// 交給 MaterialApp 的 locale；跟隨系統時回傳 null。
  Locale? get locale => switch (this) {
        AppLanguage.system => null,
        AppLanguage.zhTW => AppLocaleResolver.zhTW,
        AppLanguage.en => AppLocaleResolver.en,
      };
}

/// 把裝置語系對應到 App 支援的語系。
class AppLocaleResolver {
  const AppLocaleResolver._();

  /// 繁體中文（台灣）。帶 script / country，讓 Flutter 內建元件
  /// （日期選擇器、確定/取消按鈕）使用繁體字而不是 `zh` 預設的簡體字。
  static const Locale zhTW = Locale.fromSubtags(
      languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW');
  static const Locale en = Locale('en');

  /// MaterialApp.supportedLocales
  static const List<Locale> supportedLocales = [zhTW, en];

  /// 依偏好順序挑選第一個支援的語系：
  /// - 任何中文（zh、zh_TW、zh_HK、zh_CN）→ 繁體中文（App 只提供繁體）
  /// - 英文 → English
  /// - 其他語言 → English（國際旅客較易理解）
  static Locale resolve(List<Locale>? preferred, Iterable<Locale> supported) {
    for (final locale in preferred ?? const <Locale>[]) {
      switch (locale.languageCode.toLowerCase()) {
        case 'zh':
          return zhTW;
        case 'en':
          return en;
      }
    }
    return en;
  }
}

import 'dart:ui' show PlatformDispatcher;

import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import 'app_language.dart';

/// 沒有 BuildContext 的地方（背景鬧鐘、推播、Isolate）取得目前語言的字串。
///
/// 與 UI 使用同一份偏好（SharedPreferences `language`），
/// 「跟隨系統」時依裝置語系解析，規則與 [AppLocaleResolver] 相同。
Future<AppLocalizations> loadBackgroundL10n({SharedPreferences? prefs}) async {
  AppLanguage language = AppLanguage.system;
  try {
    final store = prefs ?? await SharedPreferences.getInstance();
    language =
        AppLanguage.tryParse(store.getString('language')) ?? AppLanguage.system;
  } catch (_) {
    // 讀不到偏好時跟隨系統
  }
  final locale = language.locale ??
      AppLocaleResolver.resolve(
        PlatformDispatcher.instance.locales,
        AppLocaleResolver.supportedLocales,
      );
  return lookupAppLocalizations(locale);
}

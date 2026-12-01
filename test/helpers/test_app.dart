import 'package:com.rsmn574.app/const/regular_const.dart';
import 'package:com.rsmn574.app/core/localization/app_language.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// 測試用 App 殼：與正式 App 使用相同的語系代理、語系解析與主題。
///
/// - [locale] 為 null 時跟隨（測試環境的）系統語系，用來驗證 System 模式。
/// - [themeMode] 預設淺色。
Widget buildTestApp(
  Widget home, {
  Locale? locale = AppLocaleResolver.zhTW,
  ThemeMode themeMode = ThemeMode.light,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocaleResolver.supportedLocales,
    localeListResolutionCallback: AppLocaleResolver.resolve,
    theme: AppThemes.lightTheme,
    darkTheme: AppThemes.darkTheme,
    themeMode: themeMode,
    home: home,
  );
}

/// 常用測試語系
const zhTW = AppLocaleResolver.zhTW;
const en = AppLocaleResolver.en;

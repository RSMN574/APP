import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

/// `context.l10n.xxx`：取代 `AppLocalizations.of(context)!.xxx`。
extension AppL10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  /// 目前介面是否為英文。只用來挑選資料來源的語言欄位
  /// （例如 TDX 的 `Zh_tw` / `En`），不要用來切換 UI 文字。
  bool get isEnglishUi => Localizations.localeOf(this).languageCode == 'en';

  /// intl 使用的語系代碼：`zh_TW`（繁體星期/月份名稱）或 `en`。
  /// GlobalMaterialLocalizations 載入時會初始化對應的日期符號。
  String get intlLocale => isEnglishUi ? 'en' : 'zh_TW';
}

/// TDX 等資料常見的雙語欄位：英文介面優先取英文，沒有英文時回退中文原文。
String pickLocalized(
  BuildContext context, {
  required String? zh,
  String? en,
  String fallback = '',
}) {
  String? clean(String? v) => (v == null || v.trim().isEmpty) ? null : v;
  if (context.isEnglishUi) return clean(en) ?? clean(zh) ?? fallback;
  return clean(zh) ?? clean(en) ?? fallback;
}

/// 從 TDX `{Zh_tw: ..., En: ...}` 結構取出目前語言的名稱。
String pickTdxName(BuildContext context, Object? nameObject,
    {String fallback = ''}) {
  if (nameObject is String) return nameObject;
  if (nameObject is Map) {
    return pickLocalized(
      context,
      zh: nameObject['Zh_tw']?.toString(),
      en: nameObject['En']?.toString(),
      fallback: fallback,
    );
  }
  return fallback;
}

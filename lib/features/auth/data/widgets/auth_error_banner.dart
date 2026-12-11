import 'package:flutter/material.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../model/auth_failure.dart';

/// 登入／註冊／忘記密碼／個人資料頁的錯誤橫幅。
///
/// 外觀交給設計系統 [AppBanner]（danger：錯誤圖示＋淡紅底＋邊框，
/// `liveRegion` 讓螢幕閱讀器自動朗讀），這裡只負責錯誤碼 → 文案。
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.error});

  final AuthFailureCode error;

  String _message(AppLocalizations l10n) {
    return switch (error) {
      AuthFailureCode.invalidEmail => l10n.authErrorInvalidEmail,
      AuthFailureCode.userDisabled => l10n.authErrorUserDisabled,
      AuthFailureCode.userNotFound => l10n.authErrorInvalidCredentials,
      AuthFailureCode.wrongPassword => l10n.authErrorInvalidCredentials,
      AuthFailureCode.emailAlreadyInUse => l10n.authErrorEmailInUse,
      AuthFailureCode.weakPassword => l10n.authErrorWeakPassword,
      AuthFailureCode.operationNotAllowed => l10n.authErrorNotEnabled,
      AuthFailureCode.tooManyRequests => l10n.authErrorTooManyRequests,
      AuthFailureCode.networkRequestFailed => l10n.authErrorNetwork,
      AuthFailureCode.requiresRecentLogin => l10n.authErrorRecentLogin,
      AuthFailureCode.storageFailed => l10n.authErrorStorage,
      AuthFailureCode.unavailable => l10n.authErrorUnavailable,
      AuthFailureCode.unknown => l10n.authErrorUnknown,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AppBanner(
      tone: AppTone.danger,
      message: _message(AppLocalizations.of(context)!),
    );
  }
}

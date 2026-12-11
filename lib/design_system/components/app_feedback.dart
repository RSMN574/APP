import 'package:flutter/material.dart';

import '../foundations/app_design_tokens.dart';
import '../foundations/app_tone.dart';

/// 統一 Snackbar：色調底 + 色調圖示 + 訊息 + 選用動作。
///
/// 取代各頁 `ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(...)))`
/// 的零散寫法；預設會先隱藏目前的 Snackbar，避免連點時排隊（[replaceCurrent]）。
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showAppSnackBar(
  BuildContext context, {
  required String message,
  AppTone tone = AppTone.neutral,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = AppMotion.snackBar,
  bool replaceCurrent = true,
  bool showCloseIcon = false,
  bool? persist,
}) {
  final colors = tone.resolve(context);
  final messenger = ScaffoldMessenger.of(context);
  // 使用者操作的回饋預設取代目前的提示（連點不排隊）；背景事件（例如足跡打卡）
  // 傳 false 排在後面，不蓋掉使用者剛觸發的提示。
  if (replaceCurrent) messenger.hideCurrentSnackBar();
  return messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.container,
      duration: duration,
      // Flutter 3.35 起有 action 的 SnackBar 預設 persist=true（不會自動消失），
      // 導致「解鎖成就」等提示一直蓋在畫面上。改為到時自動關閉；只有螢幕閱讀器
      // 開啟時保留（讓使用者有時間操作動作），與舊版 Flutter 行為相同。
      persist: persist ??
          (actionLabel != null && MediaQuery.accessibleNavigationOf(context)),
      showCloseIcon: showCloseIcon,
      closeIconColor: colors.foreground,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.roundedMd,
        side: BorderSide(color: colors.accent.withValues(alpha: 0.3)),
      ),
      content: Row(
        children: [
          Icon(tone.icon, size: AppSizes.iconMd, color: colors.foreground),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: colors.foreground),
            ),
          ),
        ],
      ),
      action: actionLabel == null
          ? null
          : SnackBarAction(
              label: actionLabel,
              textColor: colors.foreground,
              onPressed: onAction ?? () {},
            ),
    ),
  );
}

import 'package:flutter/material.dart';

import '../foundations/app_design_tokens.dart';
import '../foundations/app_tone.dart';

/// 統一 Snackbar：色調底 + 色調圖示 + 訊息 + 選用動作。
///
/// 取代各頁 `ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(...)))`
/// 的零散寫法；會先隱藏目前的 Snackbar，避免連點時排隊。
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showAppSnackBar(
  BuildContext context, {
  required String message,
  AppTone tone = AppTone.neutral,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = AppMotion.snackBar,
}) {
  final colors = tone.resolve(context);
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  return messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.container,
      duration: duration,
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

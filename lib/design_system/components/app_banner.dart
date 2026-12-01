import 'package:flutter/material.dart';

import '../foundations/app_design_tokens.dart';
import '../foundations/app_tone.dart';

/// 頁內提示橫幅：服務異常、離線、資料延遲、表單錯誤等。
///
/// 三種訊號同時存在：色調圖示（[AppTone.icon]）、標題／文字、色調底色。
/// warning / danger 會宣告為 live region，讀屏會主動朗讀。
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = AppTone.info,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.dismissTooltip,
  }) : assert((actionLabel == null) == (onAction == null),
            'actionLabel 與 onAction 必須同時提供');

  final String message;
  final String? title;
  final AppTone tone;

  /// 覆寫色調預設圖示。
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// 提供時右上角顯示關閉按鈕。
  final VoidCallback? onDismiss;
  final String? dismissTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = tone.resolve(context);
    final text = Theme.of(context).textTheme;
    final urgent = tone == AppTone.warning || tone == AppTone.danger;

    return Semantics(
      liveRegion: urgent,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: colors.container,
          borderRadius: AppRadius.roundedMd,
          border: Border.all(
            color: colors.accent.withValues(alpha: 0.3),
            width: AppSizes.borderWidth,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Icon(icon ?? tone.icon,
                  size: AppSizes.iconMd, color: colors.foreground),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                        child: Text(title!,
                            style: text.titleSmall
                                ?.copyWith(color: colors.foreground)),
                      ),
                    Text(message,
                        style:
                            text.bodyMedium?.copyWith(color: colors.foreground)),
                    if (actionLabel != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: colors.foreground,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, AppSizes.minTouchTarget),
                            tapTargetSize: MaterialTapTargetSize.padded,
                          ),
                          onPressed: onAction,
                          child: Text(actionLabel!),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (onDismiss != null)
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: dismissTooltip ??
                    MaterialLocalizations.of(context).closeButtonTooltip,
                icon: Icon(Icons.close_rounded,
                    size: AppSizes.iconSm, color: colors.foreground),
                onPressed: onDismiss,
              ),
          ],
        ),
      ),
    );
  }
}

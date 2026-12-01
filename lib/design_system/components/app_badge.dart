import 'package:flutter/material.dart';

import '../foundations/app_colors.dart';
import '../foundations/app_design_tokens.dart';
import '../foundations/app_tone.dart';

/// 狀態膠囊：座位、營運狀態、即時／預估、資料來源等短標籤。
///
/// 與 `SeatStatusBadge` 同一外觀（淡底 + 30% 邊框 + 小圖示），但色調統一由
/// [AppTone] 推導。[icon] 為 null 時使用色調預設圖示；`showIcon: false` 只在
/// 文字本身已能表達狀態時使用。
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.tone = AppTone.neutral,
    this.icon,
    this.showIcon = true,
    this.semanticsLabel,
  });

  final String label;
  final AppTone tone;
  final IconData? icon;
  final bool showIcon;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = tone.resolve(context);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: colors.foreground,
          fontWeight: FontWeight.w600,
        );
    return Semantics(
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + AppSpacing.xxs,
          vertical: AppSpacing.xs,
        ),
        decoration: ShapeDecoration(
          color: colors.container,
          shape: StadiumBorder(
            side: BorderSide(
              color: colors.accent.withValues(alpha: 0.3),
              width: AppSizes.borderWidth,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showIcon) ...[
              Icon(icon ?? tone.icon,
                  size: AppSizes.iconXs, color: colors.foreground),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(label,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
            ),
          ],
        ),
      ),
    );
  }
}

/// 路線號碼／捷運線徽章：識別色實心底，文字自動取黑或白（[AppColors.onColor]）。
///
/// 識別色來自資料（公車路線色、捷運線色、`TransitBrandColors`），不是主題色，
/// 因此由呼叫端傳入 [color]。
class AppRouteBadge extends StatelessWidget {
  const AppRouteBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.dense = false,
    this.semanticsLabel,
  });

  final String label;
  final Color color;
  final IconData? icon;

  /// 列表內使用較小尺寸。
  final bool dense;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final fg = AppColors.onColor(color);
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: Container(
        constraints: BoxConstraints(
          minWidth: dense
              ? AppSizes.iconContainerSmall
              : AppSizes.routeBadgeMinWidth,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: dense ? AppSpacing.xs + AppSpacing.xxs : AppSpacing.sm,
          vertical: dense ? AppSpacing.xxs : AppSpacing.xs,
        ),
        decoration: BoxDecoration(color: color, borderRadius: AppRadius.roundedSm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: dense ? AppSizes.iconXs : AppSizes.iconSm, color: fg),
              const SizedBox(width: AppSpacing.xxs),
            ],
            Text(
              label,
              maxLines: 1,
              style: (dense ? text.labelMedium : text.titleSmall)?.copyWith(
                color: fg,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

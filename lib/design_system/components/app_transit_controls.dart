import 'package:flutter/material.dart';

import '../../core/localization/l10n.dart';
import '../foundations/app_colors.dart';
import '../foundations/app_design_tokens.dart';
import '../foundations/app_tone.dart';
import '../foundations/transit_operator.dart';

/// 地圖站點標記：業者色實心圓＋圖示，可帶站名標籤與數量徽章。
///
/// 選中時放大並加上主題色外圈（尺寸＋外圈雙重訊號）。台灣通地圖 SDK 以
/// 圖片當 Marker，呼叫端可把這個 widget 轉成 `BitmapDescriptor.bytes`；
/// 也可直接疊在地圖上方（例如預覽卡片的圖例）。
class AppStationMarker extends StatelessWidget {
  const AppStationMarker({
    super.key,
    this.operator = AppTransitOperator.bus,
    this.lineColor,
    this.label,
    this.selected = false,
    this.count,
    this.semanticsLabel,
    this.onTap,
  });

  final AppTransitOperator operator;
  final Color? lineColor;

  /// 站名（顯示在圓點下方，最多一行）。
  final String? label;
  final bool selected;

  /// 聚合數量或路線數；null 不顯示。
  final int? count;
  final String? semanticsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = operator.resolve(lineColor);
    final size =
        selected ? AppSizes.iconContainer : AppSizes.iconContainerSmall;
    final duration = AppMotion.of(context, AppMotion.fast);

    final dot = AnimatedContainer(
      duration: duration,
      curve: AppMotion.standard,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? scheme.primary : c.cardBackground,
          width: selected ? AppSpacing.xs : AppSpacing.xxs,
        ),
        boxShadow: AppShadows.card(c.shadow),
      ),
      child: Icon(
        operator.icon,
        size: selected ? AppSizes.iconMd : AppSizes.iconXs,
        color: AppColors.onColor(color),
      ),
    );

    return Semantics(
      container: true,
      button: onTap != null,
      selected: selected,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                dot,
                if (count != null)
                  Positioned(
                    top: -AppSpacing.xs,
                    right: -AppSpacing.xs,
                    child: Container(
                      constraints: const BoxConstraints(
                          minWidth: AppSizes.iconSm,
                          minHeight: AppSizes.iconSm),
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: scheme.error,
                        borderRadius: AppRadius.roundedFull,
                        border: Border.all(
                            color: c.cardBackground,
                            width: AppSizes.borderWidth),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        count! > 99 ? '99+' : '$count',
                        style: text.labelSmall?.copyWith(
                          color: scheme.onError,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (label != null) ...[
              const SizedBox(height: AppSpacing.xxs),
              Container(
                constraints: const BoxConstraints(
                    maxWidth: AppSizes.iconContainerLarge * 2),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs + AppSpacing.xxs,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: c.cardBackground,
                  borderRadius: AppRadius.roundedSm,
                  boxShadow: AppShadows.card(c.shadow),
                ),
                child: Text(
                  label!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium?.copyWith(
                    color: c.textPrimary,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 收藏按鈕：空心／實心愛心（形狀＋顏色雙重訊號），切換時縮放動畫
/// （減少動態時直接切換），朗讀「加入收藏」／「取消收藏」並帶選中語意。
class AppFavoriteButton extends StatelessWidget {
  const AppFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onChanged,
    this.addTooltip,
    this.removeTooltip,
  });

  final bool isFavorite;

  /// 覆寫預設的「加入收藏」／「取消收藏」（例如車站用「收藏車站」）。
  final String? addTooltip;
  final String? removeTooltip;

  /// 回傳切換後的值；null 時停用。
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.appColors;
    final duration = AppMotion.of(context, AppMotion.fast);
    return IconButton(
      tooltip: isFavorite
          ? (removeTooltip ?? l10n.dsFavoriteRemove)
          : (addTooltip ?? l10n.dsFavoriteAdd),
      isSelected: isFavorite,
      onPressed: onChanged == null ? null : () => onChanged!(!isFavorite),
      icon: AnimatedSwitcher(
        duration: duration,
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(isFavorite),
          color: isFavorite ? c.danger : c.textSecondary,
        ),
      ),
    );
  }
}

/// 地圖浮動提示（「已暫停自動更新」「顯示 3 公里內站點」）：反相底色，
/// 淺／深色地圖上都清楚；可帶動作與關閉鈕。為 live region。
///
/// 放在有寬度限制的位置（`Positioned(left:, right:)`、`Align`）。
class AppMapToast extends StatelessWidget {
  const AppMapToast({
    super.key,
    required this.message,
    this.icon,
    this.tone = AppTone.info,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  final String message;

  /// 預設為 [tone] 的圖示。
  final IconData? icon;
  final AppTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final fg = scheme.onInverseSurface;
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: AppRadius.roundedLg,
          boxShadow: AppShadows.floating(c.shadow),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.md,
            end: onDismiss == null && actionLabel == null
                ? AppSpacing.md
                : AppSpacing.xxs,
            top: AppSpacing.xxs,
            bottom: AppSpacing.xxs,
          ),
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(minHeight: AppSizes.minTouchTarget),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon ?? tone.icon, size: AppSizes.iconMd, color: fg),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Text(
                      message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(color: fg),
                    ),
                  ),
                ),
                if (actionLabel != null)
                  TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                        foregroundColor: scheme.inversePrimary),
                    child: Text(actionLabel!),
                  ),
                if (onDismiss != null)
                  IconButton(
                    tooltip: context.l10n.commonClose,
                    color: fg,
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

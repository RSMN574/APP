import 'package:flutter/material.dart';

import '../foundations/app_colors.dart';
import '../foundations/app_design_tokens.dart';
import '../foundations/app_tone.dart';

/// 數據磚：大號等寬數字 + 單位 + 標籤（YouBike 可借／可還、停車剩餘、班次數）。
///
/// 色調只影響數字顏色與左上圖示；[label] 必填，數字本身的意義不靠顏色。
class AppMetricTile extends StatelessWidget {
  const AppMetricTile({
    super.key,
    required this.value,
    required this.label,
    this.unit,
    this.icon,
    this.tone = AppTone.info,
    this.onTap,
  });

  final String value;
  final String label;
  final String? unit;
  final IconData? icon;
  final AppTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final t = tone.resolve(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: '$label $value${unit ?? ''}',
      button: onTap != null,
      excludeSemantics: true,
      child: Material(
        color: c.mutedBackground,
        borderRadius: AppRadius.roundedLg,
        child: InkWell(
          borderRadius: AppRadius.roundedLg,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: AppSizes.iconSm, color: t.foreground),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    Expanded(
                      child: Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium
                              ?.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        value,
                        style: text.headlineSmall?.copyWith(
                          color: t.foreground,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (unit != null) ...[
                        const SizedBox(width: AppSpacing.xxs),
                        Text(unit!,
                            style: text.labelMedium
                                ?.copyWith(color: c.textSecondary)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 容量條：剩餘車位、可借車輛、車廂擁擠度。
///
/// 未指定 [tone] 時依比例自動判斷（≤ 10% danger、≤ 30% warning、其餘 success）；
/// [lowIsGood] 為 true 時反轉（例如擁擠度）。標籤文字與 `Semantics.value`
/// 一律顯示，不只靠顏色或長度。
class AppCapacityBar extends StatelessWidget {
  const AppCapacityBar({
    super.key,
    required this.value,
    required this.max,
    required this.label,
    this.valueLabel,
    this.tone,
    this.lowIsGood = false,
  });

  final num value;
  final num max;
  final String label;

  /// 右側文字，預設「value / max」。
  final String? valueLabel;
  final AppTone? tone;
  final bool lowIsGood;

  double get ratio => max <= 0 ? 0 : (value / max).clamp(0, 1).toDouble();

  /// 依比例推導的色調（可單獨測試）。
  static AppTone toneFor(double ratio, {bool lowIsGood = false}) {
    final r = lowIsGood ? 1 - ratio : ratio;
    if (r <= 0.1) return AppTone.danger;
    if (r <= 0.3) return AppTone.warning;
    return AppTone.success;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final resolved = tone ?? toneFor(ratio, lowIsGood: lowIsGood);
    final t = resolved.resolve(context);
    final shown = valueLabel ?? '$value / $max';

    return Semantics(
      label: label,
      value: shown,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(resolved.icon, size: AppSizes.iconXs, color: t.foreground),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: c.textSecondary)),
              ),
              Text(shown,
                  style: text.labelMedium?.copyWith(
                    color: t.foreground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
            ],
          ),
          const SizedBox(height: AppSpacing.xs + AppSpacing.xxs),
          ClipRRect(
            borderRadius: AppRadius.roundedFull,
            child: SizedBox(
              height: AppSizes.capacityBarHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: c.mutedBackground),
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: ratio),
                    duration: AppMotion.of(context, AppMotion.slow),
                    curve: AppMotion.standard,
                    builder: (context, r, _) => FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: r,
                      child: ColoredBox(color: t.accent),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 時間軸節點狀態。
enum AppTimelineState { passed, current, upcoming }

/// 時間軸項目：公車／台鐵停靠站、行程步驟。
///
/// 目前站：較大的實心節點 + 外圈 + 粗體標題 + 讀屏「目前」提示；
/// 已過站：淡色文字與空心節點。三種狀態在灰階下也能分辨。
class AppTimelineTile extends StatelessWidget {
  const AppTimelineTile({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.state = AppTimelineState.upcoming,
    this.isFirst = false,
    this.isLast = false,
    this.currentSemanticsLabel,
    this.onTap,
  });

  final String title;
  final String? subtitle;

  /// 一般放 `ArrivalChip` 或時間文字。
  final Widget? trailing;
  final AppTimelineState state;
  final bool isFirst;
  final bool isLast;

  /// 目前站的讀屏前綴，例如 l10n「目前位置」。
  final String? currentSemanticsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isCurrent = state == AppTimelineState.current;
    final passed = state == AppTimelineState.passed;
    final lineColor = c.border;
    final activeColor = scheme.primary;

    final dotSize =
        isCurrent ? AppSizes.timelineDotCurrent : AppSizes.timelineDot;
    final Widget dot = Container(
      width: dotSize,
      height: dotSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: passed ? c.cardBackground : activeColor,
        border: Border.all(
          color: passed ? c.textHint : activeColor,
          width: AppSizes.timelineLine,
        ),
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.25),
                  spreadRadius: AppSpacing.xs,
                ),
              ]
            : null,
      ),
    );

    return Semantics(
      label: isCurrent && currentSemanticsLabel != null
          ? currentSemanticsLabel
          : null,
      selected: isCurrent,
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: AppSizes.iconContainerSmall,
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: AppSizes.timelineLine,
                        color: isFirst ? Colors.transparent : lineColor,
                      ),
                    ),
                    dot,
                    Expanded(
                      child: Container(
                        width: AppSizes.timelineLine,
                        color: isLast ? Colors.transparent : lineColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: text.titleSmall?.copyWith(
                          color: passed
                              ? c.textHint
                              : (isCurrent ? c.primaryText : c.textPrimary),
                          fontWeight:
                              isCurrent ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null)
                        Text(subtitle!,
                            style: text.bodySmall
                                ?.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
              ),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(
                      left: AppSpacing.sm, right: AppSpacing.pageMargin),
                  child: Center(child: trailing),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 資訊卡：圓形圖示 + 標題 + 右側動作，下方為內容（天氣、YouBike、路況卡片）。
class AppInfoCard extends StatelessWidget {
  const AppInfoCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.subtitle,
    this.action,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? action;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    return Material(
      color: c.cardBackground,
      borderRadius: AppRadius.roundedXl,
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.roundedXl,
          boxShadow: AppShadows.card(c.shadow),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (icon != null) ...[
                      Container(
                        width: AppSizes.iconContainerSmall,
                        height: AppSizes.iconContainerSmall,
                        decoration: BoxDecoration(
                          color: c.mutedBackground,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: AppSizes.iconSm, color: c.info),
                      ),
                      const SizedBox(width: AppSpacing.sm + AppSpacing.xxs),
                    ],
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title,
                                style: text.titleMedium
                                    ?.copyWith(color: c.textPrimary)),
                            if (subtitle != null)
                              Text(subtitle!,
                                  style: text.bodySmall
                                      ?.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                    if (action != null) action!,
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

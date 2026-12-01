import 'package:flutter/material.dart';

import '../foundations/app_colors.dart';
import '../foundations/app_design_tokens.dart';
import '../foundations/surface_decoration.dart';

/// 分段選項。
@immutable
class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// 等寬分段切換：圓形圖示底 + 標籤的卡片（公車頁收藏分類的通用版）。
///
/// - 等寬 `Expanded`，360dp 也不會裁切；英文標籤最多兩行。
/// - 選中狀態：Muted 底 + 主色邊框 + 粗體 + `Semantics(selected)`，不只靠顏色。
/// - 沒有圖示時改為單行膠囊樣式（[AppSegmentedControl.compact]）。
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.compact = false,
  }) : assert(segments.length >= 2);

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  /// 單行膠囊（不顯示圖示）：用於卡片內的小型切換，例如「去程／返程」。
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final children = [
      for (final s in segments)
        Expanded(
          child: _SegmentTile<T>(
            segment: s,
            selected: s.value == selected,
            compact: compact,
            onTap: () => onChanged(s.value),
          ),
        ),
    ];
    if (compact) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: SurfaceDecoration.muted(context, radius: AppRadius.md),
        child: IntrinsicHeight(
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children),
        ),
      );
    }
    // IntrinsicHeight：父層多為 Column，stretch 需要有界高度。
    return IntrinsicHeight(
      child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

class _SegmentTile<T> extends StatelessWidget {
  const _SegmentTile({
    required this.segment,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final AppSegment<T> segment;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final labelStyle = TextStyle(
      fontSize: AppTypography.labelMedium,
      height: AppTypography.labelHeight,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
      color: compact && !selected ? c.textSecondary : c.primaryText,
    );
    final duration = AppMotion.of(context, AppMotion.normal);

    if (compact) {
      return Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: AppRadius.roundedSm,
          onTap: onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.standard,
            constraints:
                const BoxConstraints(minHeight: AppSizes.minTouchTarget - AppSpacing.sm),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              color: selected ? c.cardBackground : Colors.transparent,
              borderRadius: AppRadius.roundedSm,
              boxShadow: selected ? AppShadows.card(c.shadow) : null,
            ),
            child: Text(segment.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: labelStyle),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: AppRadius.roundedLg,
          onTap: onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.standard,
            constraints:
                const BoxConstraints(minHeight: AppSizes.segmentMinHeight),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.sm + AppSpacing.xxs,
            ),
            decoration: selected
                ? SurfaceDecoration.selected(context, radius: AppRadius.lg)
                : SurfaceDecoration.outlined(context, radius: AppRadius.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (segment.icon != null) ...[
                  Container(
                    width: AppSizes.iconContainerSmall,
                    height: AppSizes.iconContainerSmall,
                    decoration: BoxDecoration(
                      color: selected
                          ? c.info.withValues(alpha: 0.12)
                          : c.mutedBackground,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(segment.icon,
                        size: AppSizes.iconSm, color: c.info),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                Text(
                  segment.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: labelStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 單選篩選膠囊列（可水平捲動）：路線類型、車種、縣市篩選。
///
/// 使用 Material `ChoiceChip` + `ChipThemeData`，選中時顯示勾選圖示。
class AppChoiceChipBar<T> extends StatelessWidget {
  const AppChoiceChipBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.padding =
        const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
  });

  final List<AppSegment<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            ChoiceChip(
              avatar: options[i].icon == null || options[i].value == selected
                  ? null
                  : Icon(options[i].icon, size: AppSizes.iconSm),
              label: Text(options[i].label),
              selected: options[i].value == selected,
              showCheckmark: true,
              onSelected: (_) => onSelected(options[i].value),
            ),
          ],
        ],
      ),
    );
  }
}

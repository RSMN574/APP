import 'package:flutter/material.dart';

import '../foundations/app_colors.dart';
import '../foundations/app_design_tokens.dart';
import 'app_components.dart';

/// 列表項目：圓角方形圖示容器 + 標題／副標 + 右側內容。
///
/// 用於設定頁、站點清單、搜尋結果。高度依副標自動取 56 / 72，
/// 字級放大時自然長高（不固定高度）。
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.leading,
    this.iconTone = AppIconTone.primary,
    this.trailing,
    this.onTap,
    this.showChevron,
    this.selected = false,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.pageMargin,
      vertical: AppSpacing.sm,
    ),
  });

  final String title;
  final String? subtitle;

  /// 便利參數：自動包成 [AppIconContainer]。與 [leading] 擇一。
  final IconData? leadingIcon;
  final Widget? leading;
  final AppIconTone iconTone;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// 預設：有 [onTap] 且沒有 [trailing] 時顯示箭頭。
  final bool? showChevron;
  final bool selected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final chevron = showChevron ?? (onTap != null && trailing == null);

    final lead = leading ??
        (leadingIcon == null
            ? null
            : AppIconContainer(
                tone: iconTone,
                child: Icon(leadingIcon),
              ));

    return Semantics(
      button: onTap != null,
      selected: selected,
      child: Material(
        color: selected ? c.infoContainer : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: subtitle == null
                  ? AppSizes.listItemHeight
                  : AppSizes.listItemHeightTwoLine,
            ),
            child: Padding(
              padding: padding,
              child: Row(
                children: [
                  if (lead != null) ...[
                    lead,
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium?.copyWith(
                            color: selected ? c.primaryText : c.textPrimary,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null)
                          Padding(
                            padding:
                                const EdgeInsets.only(top: AppSpacing.xxs),
                            child: Text(
                              subtitle!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall
                                  ?.copyWith(color: c.textSecondary),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    trailing!,
                  ],
                  if (selected && trailing == null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Icon(Icons.check_rounded,
                        size: AppSizes.iconMd, color: c.primaryText),
                  ] else if (chevron) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Icon(Icons.chevron_right_rounded,
                        size: AppSizes.iconLg, color: c.textHint),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 標籤／數值列：詳細頁的「營運時間　06:00–24:00」這類資訊。
///
/// 窄螢幕或大字級時數值自動換到下一行，不會擠壓溢出。
class AppKeyValueRow extends StatelessWidget {
  const AppKeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueStyle,
  });

  final String label;
  final String value;
  final IconData? icon;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + AppSpacing.xxs),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xxs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppSizes.iconSm, color: c.textSecondary),
                  const SizedBox(width: AppSpacing.xs + AppSpacing.xxs),
                ],
                Text(label,
                    style: text.bodyMedium?.copyWith(color: c.textSecondary)),
              ],
            ),
            Text(
              value,
              style: valueStyle ??
                  text.bodyMedium?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

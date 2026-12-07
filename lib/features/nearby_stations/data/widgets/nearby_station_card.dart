import 'package:flutter/material.dart';

import '../../../../const/app_design_tokens.dart';

/// 附近站點頁右下角浮動重新整理鈕（距底 20、高 56）佔用的高度再加 12 間距：
/// 各分頁清單底部留這段空白，最後一項可捲到按鈕上方，不會被蓋住。
const double kNearbyFabClearance = 20 + 56 + 12;

/// 附近站點頁第一頁（公車、捷運、火車分頁）共用的車站卡片外觀。
///
/// 只負責樣式：左側色條、圓形圖示、站名、副標、距離、箭頭，以及可選的 [footer]
/// （例如捷運的路線標籤與下一班車）。點擊行為由呼叫端以 [onTap] 傳入。
class NearbyStationCard extends StatelessWidget {
  const NearbyStationCard({
    super.key,
    required this.accent,
    required this.icon,
    required this.title,
    this.subtitle,
    this.distance,
    this.footer,
    this.onTap,
    this.trailing,
  });

  /// 色條與圖示的顏色（例如路線色、品牌色）。
  final Color accent;
  final IconData icon;
  final String title;
  final String? subtitle;

  /// 已格式化的距離文字；為 null 時不顯示距離標籤。
  final String? distance;
  final Widget? footer;
  final VoidCallback? onTap;

  /// 距離標籤之後的額外動作（例如收藏按鈕）；有設定時取代右側箭頭。
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Material(
        color: cs.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.roundedLg,
          side: BorderSide(
              color: cs.outlineVariant.withValues(alpha: 0.6),
              width: AppSizes.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md,
                        AppSpacing.md, AppSpacing.sm, AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            NearbyStationBadge(color: accent, icon: icon),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title,
                                      style: text.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis),
                                  if (subtitle != null &&
                                      subtitle!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(subtitle!,
                                        style: text.bodySmall?.copyWith(
                                            color: cs.onSurfaceVariant),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            if (distance != null)
                              NearbyDistancePill(text: distance!),
                            // 有額外動作（收藏）時不放箭頭：整張卡片仍可點，
                            // 也讓小螢幕＋大字時標題列放得下。
                            if (trailing != null)
                              trailing!
                            else
                              Icon(Icons.chevron_right_rounded,
                                  color: cs.onSurfaceVariant,
                                  size: AppSizes.iconMd),
                          ],
                        ),
                        if (footer != null) footer!,
                      ],
                    ),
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

/// 圓形淡色底的車站圖示。
class NearbyStationBadge extends StatelessWidget {
  const NearbyStationBadge(
      {super.key, required this.color, required this.icon});
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: AppSizes.iconMd),
    );
  }
}

/// 膠囊形的距離標籤（步行圖示＋距離）。
class NearbyDistancePill extends StatelessWidget {
  const NearbyDistancePill({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
          color: cs.primaryContainer, borderRadius: AppRadius.roundedFull),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.directions_walk_rounded,
              size: 14, color: cs.onPrimaryContainer),
          const SizedBox(width: 2),
          Flexible(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: cs.onPrimaryContainer)),
          ),
        ],
      ),
    );
  }
}

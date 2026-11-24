import 'package:flutter/material.dart';

import '../../../../const/app_colors.dart';
import '../../../../const/app_design_tokens.dart';
import '../../../../const/surface_decoration.dart';

/// 公車頁收藏分類切換列（收藏路線／收藏站牌／接駁車）。
///
/// - 等寬分段：原本 3 張固定 100px 卡片放在水平 ListView（含邊距共 368px），
///   360dp 螢幕第 3 張被裁切。
/// - `IntrinsicHeight`：父層通常是 `Column`（高度不受限），stretch 需要有界高度；
///   少了它會丟出版面例外，整個收藏區變成空白（實機發現）。
/// - 英文標籤最多兩行；動畫尊重「減少動態效果」。
class BusFavoritesTabStrip extends StatelessWidget {
  const BusFavoritesTabStrip({
    super.key,
    required this.labels,
    required this.icons,
    required this.selectedIndex,
    required this.onSelected,
  }) : assert(labels.length == icons.length);

  final List<String> labels;
  final List<IconData> icons;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(child: _tab(context, i)),
        ],
      ),
    );
  }

  Widget _tab(BuildContext context, int index) {
    final colors = context.appColors;
    final isSelected = selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Semantics(
        button: true,
        selected: isSelected,
        child: InkWell(
          borderRadius: AppRadius.roundedLg,
          onTap: () => onSelected(index),
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.normal),
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.sm + 2,
            ),
            decoration: isSelected
                ? SurfaceDecoration.selected(context, radius: AppRadius.lg)
                : SurfaceDecoration.outlined(context, radius: AppRadius.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.info.withValues(alpha: 0.12)
                        : colors.mutedBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icons[index],
                    size: AppSizes.iconSm,
                    color: colors.info,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  labels[index],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppTypography.labelMedium,
                    height: AppTypography.labelHeight,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    // 小字用 primaryText（4.5:1），info 原色只適合圖示。
                    color: colors.primaryText,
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

import 'package:flutter/material.dart';

import '../../core/localization/l10n.dart';
import '../foundations/app_colors.dart';
import '../foundations/app_design_tokens.dart';
import '../foundations/transit_operator.dart';
import 'app_components.dart';

/// 底部導覽目的地。
@immutable
class AppNavigationItem {
  const AppNavigationItem({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badgeCount,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  /// 未讀數；0 或 null 不顯示，> 99 顯示「99+」。
  final int? badgeCount;
}

/// 底部導覽列：整理 `NavigationBarThemeData`（高 64、指示器 primaryContainer、
/// 卡片底色），標籤一律顯示（不只靠圖示）。
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget badged(IconData icon, int? count) {
      final i = Icon(icon);
      if (count == null || count <= 0) return i;
      return Badge(label: Text(count > 99 ? '99+' : '$count'), child: i);
    }

    return NavigationBar(
      height: AppSizes.navigationBarHeight,
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      animationDuration: AppMotion.of(context, AppMotion.slow),
      destinations: [
        for (final item in items)
          NavigationDestination(
            icon: badged(item.icon, item.badgeCount),
            selectedIcon:
                badged(item.selectedIcon ?? item.icon, item.badgeCount),
            label: item.label,
          ),
      ],
    );
  }
}

/// 分頁標籤。
@immutable
class AppTabItem {
  const AppTabItem({required this.label, this.icon});

  final String label;
  final IconData? icon;
}

/// 分頁列：整理 `TabBarThemeData`（主色標籤與指示器、無分隔線），
/// 圖示與文字同一行，高度固定 48（觸控目標）。
///
/// 標籤多或英文長時用 [isScrollable]；固定寬度時文字會省略。
class AppTabBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.isScrollable = false,
    this.onTap,
  });

  final List<AppTabItem> tabs;
  final TabController? controller;
  final bool isScrollable;
  final ValueChanged<int>? onTap;

  /// Tab 高度＋預設指示器粗細。
  @override
  Size get preferredSize =>
      const Size.fromHeight(AppSizes.minTouchTarget + AppSizes.timelineLine);

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      isScrollable: isScrollable,
      tabAlignment: isScrollable ? TabAlignment.start : TabAlignment.fill,
      onTap: onTap,
      tabs: [
        for (final t in tabs)
          Tab(
            height: AppSizes.minTouchTarget,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (t.icon != null) ...[
                  Icon(t.icon, size: AppSizes.iconSm),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Flexible(
                  child: Text(
                    t.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 交通入口項目。
@immutable
class AppTransportEntry {
  const AppTransportEntry({
    required this.label,
    required this.onTap,
    this.icon,
    this.operator,
    this.color,
  });

  final String label;
  final VoidCallback? onTap;

  /// 預設取 [operator] 的圖示。
  final IconData? icon;

  /// 有值時以業者識別色實心圓呈現。
  final AppTransitOperator? operator;

  /// 自訂識別色（優先於 [operator]）。
  final Color? color;
}

/// 首頁交通入口格：圓形 56 圖示＋最多兩行標籤，等寬欄位。
///
/// 寬度 < 400dp 時 4 欄，否則 5 欄；項目不足一列時保持左對齊。
class AppTransportGrid extends StatelessWidget {
  const AppTransportGrid({
    super.key,
    required this.entries,
    this.columns,
  });

  final List<AppTransportEntry> entries;

  /// 指定欄數；null 時依寬度決定。
  final int? columns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final cols = columns ?? (constraints.maxWidth < 400 ? 4 : 5);
      final rows = <Widget>[];
      for (var i = 0; i < entries.length; i += cols) {
        rows.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = i; j < i + cols; j++)
              Expanded(
                child: j < entries.length
                    ? _TransportCell(entry: entries[j])
                    : const SizedBox.shrink(),
              ),
          ],
        ));
      }
      return Column(mainAxisSize: MainAxisSize.min, children: rows);
    });
  }
}

class _TransportCell extends StatelessWidget {
  const _TransportCell({required this.entry});

  final AppTransportEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final brand = entry.color ?? entry.operator?.color;
    final icon = entry.icon ?? entry.operator?.icon ?? Icons.apps_rounded;
    final Widget circle = brand == null
        ? AppIconContainer(
            circle: true,
            size: AppSizes.iconContainerLarge,
            child: Icon(icon),
          )
        : Container(
            width: AppSizes.iconContainerLarge,
            height: AppSizes.iconContainerLarge,
            decoration: BoxDecoration(color: brand, shape: BoxShape.circle),
            child: Icon(icon,
                size: AppSizes.iconLg, color: AppColors.onColor(brand)),
          );
    return Semantics(
      button: true,
      enabled: entry.onTap != null,
      label: entry.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: entry.onTap,
        borderRadius: AppRadius.roundedMd,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxs,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              circle,
              const SizedBox(height: AppSpacing.xs + AppSpacing.xxs),
              Text(
                entry.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 頁碼圓點（導覽頁、輪播）：目前頁為加長膠囊（形狀＋顏色雙重訊號），
/// 朗讀「第 N 頁，共 M 頁」。
class AppPageIndicator extends StatelessWidget {
  const AppPageIndicator({
    super.key,
    required this.count,
    required this.index,
    this.onSelected,
    this.activeColor,
  }) : assert(count > 0);

  final int count;
  final int index;

  /// 目前頁顏色；預設主色。導覽頁可傳每頁的插圖強調色。
  final Color? activeColor;

  /// 點圓點跳頁；null 時只顯示。
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = context.appColors;
    final duration = AppMotion.of(context, AppMotion.normal);
    const dot = AppSpacing.sm;
    return Semantics(
      container: true,
      label: context.l10n.commonPageIndicator(index + 1, count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSelected == null ? null : () => onSelected!(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.sm,
                ),
                child: AnimatedContainer(
                  duration: duration,
                  curve: AppMotion.standard,
                  width: i == index ? AppSpacing.xl : dot,
                  height: dot,
                  decoration: BoxDecoration(
                    color: i == index
                        ? (activeColor ?? scheme.primary)
                        : c.textHint,
                    borderRadius: AppRadius.roundedFull,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

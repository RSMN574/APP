import 'package:flutter/material.dart';

import '../foundations/app_colors.dart';
import '../foundations/app_design_tokens.dart';

/// 全 App 唯一的頂部列（取代各頁自行設定的 `AppBar`）。
///
/// 統一項目：背景（`surface`，不隨捲動染色）、標題字級與顏色、單行省略、
/// 返回按鈕樣式與「只有可返回時才顯示」、動作按鈕樣式、無障礙標題語意。
///
/// 特殊頁面（例如夜間儀表板）可用 [backgroundColor] / [foregroundColor] 覆寫顏色，
/// 但仍沿用同一套結構與返回行為。可捲動頁面請改用 [AppCustomSliverBar]。
class AppCustomBar extends StatelessWidget implements PreferredSizeWidget {
  const AppCustomBar({
    super.key,
    this.title,
    this.titleWidget,
    this.bottom,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.centerTitle = true,
    this.showDecoration = false,
    this.backgroundColor,
    this.foregroundColor,
    this.toolbarHeight,
  });

  /// 純文字標題（套用統一樣式）。與 [titleWidget] 擇一；都沒有時不顯示標題。
  final String? title;

  /// 自訂標題（例如城市選單、搜尋框）。
  final Widget? titleWidget;
  final PreferredSizeWidget? bottom;
  final List<Widget>? actions;
  final Widget? leading;

  /// 為 true 時，若目前路由可返回，會自動顯示統一樣式的返回按鈕。
  final bool automaticallyImplyLeading;
  final bool centerTitle;

  /// 上方圓角外框（用於底部面板／地圖上的浮動頁面）。
  final bool showDecoration;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? toolbarHeight;

  @override
  Size get preferredSize => Size.fromHeight(
        (toolbarHeight ?? kToolbarHeight) + (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    final style = AppBarStyle.of(context,
        backgroundColor: backgroundColor, foregroundColor: foregroundColor);
    final appBar = AppBar(
      backgroundColor: style.background,
      foregroundColor: style.foreground,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      toolbarHeight: toolbarHeight,
      automaticallyImplyLeading: false,
      centerTitle: centerTitle,
      leading: leading ??
          (automaticallyImplyLeading
              ? AppBarBackButton.maybe(context, color: style.foreground)
              : null),
      title: AppBarTitle.build(
          title: title, titleWidget: titleWidget, color: style.titleColor),
      actions: actions,
      bottom: bottom,
    );
    if (!showDecoration) return appBar;
    return Material(
      color: style.background,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: appBar,
    );
  }
}

/// [AppCustomBar] 的 Sliver 版本：同一套顏色、標題與返回行為，供 `CustomScrollView` 使用。
class AppCustomSliverBar extends StatelessWidget {
  const AppCustomSliverBar({
    super.key,
    this.title,
    this.titleWidget,
    this.bottom,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.centerTitle = true,
    this.pinned = true,
    this.floating = false,
    this.snap = false,
    this.expandedHeight,
    this.flexibleSpace,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String? title;
  final Widget? titleWidget;
  final PreferredSizeWidget? bottom;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final bool centerTitle;
  final bool pinned;
  final bool floating;
  final bool snap;
  final double? expandedHeight;
  final Widget? flexibleSpace;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final style = AppBarStyle.of(context,
        backgroundColor: backgroundColor, foregroundColor: foregroundColor);
    return SliverAppBar(
      backgroundColor: style.background,
      foregroundColor: style.foreground,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      pinned: pinned,
      floating: floating,
      snap: snap,
      expandedHeight: expandedHeight,
      flexibleSpace: flexibleSpace,
      automaticallyImplyLeading: false,
      centerTitle: centerTitle,
      leading: leading ??
          (automaticallyImplyLeading
              ? AppBarBackButton.maybe(context, color: style.foreground)
              : null),
      title: AppBarTitle.build(
          title: title, titleWidget: titleWidget, color: style.titleColor),
      actions: actions,
      bottom: bottom,
    );
  }
}

/// 頂部列配色：預設 `surface` 背景、`primary` 標題；覆寫背景時標題跟隨前景色。
class AppBarStyle {
  const AppBarStyle._(this.background, this.foreground, this.titleColor);

  factory AppBarStyle.of(BuildContext context,
      {Color? backgroundColor, Color? foregroundColor}) {
    final cs = Theme.of(context).colorScheme;
    final background = backgroundColor ?? cs.surface;
    // 透明／半透明背景（例如疊在底部面板上）沿用主題色；只有不透明的自訂背景才依亮度推算前景。
    final opaqueCustom = backgroundColor != null && backgroundColor.a >= 0.5;
    final foreground = foregroundColor ??
        (opaqueCustom ? AppColors.onColor(background) : cs.primary);
    return AppBarStyle._(background, foreground, foreground);
  }

  final Color background;
  final Color foreground;
  final Color titleColor;
}

/// 統一標題：單行、超出省略、標記為標題（螢幕閱讀器）。
abstract final class AppBarTitle {
  static Widget? build(
      {String? title, Widget? titleWidget, required Color color}) {
    if (titleWidget != null) return titleWidget;
    if (title == null) return null;
    return Semantics(
      header: true,
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: AppTypography.titleLarge,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: -0.35,
        ),
      ),
    );
  }
}

/// 統一返回按鈕。
class AppBarBackButton extends StatelessWidget {
  const AppBarBackButton({super.key, this.color, this.onPressed});

  final Color? color;
  final VoidCallback? onPressed;

  /// 只有目前路由可以返回時才產生按鈕（根頁面、分頁不顯示無作用的返回鍵）。
  static Widget? maybe(BuildContext context, {Color? color}) {
    final route = ModalRoute.of(context);
    final canPop = route?.impliesAppBarDismissal ??
        Navigator.maybeOf(context)?.canPop() ??
        false;
    return canPop ? AppBarBackButton(color: color) : null;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = color ?? cs.primary;
    return Container(
      margin: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: appBarButtonFill(context, fg),
        borderRadius: AppRadius.roundedMd,
      ),
      child: IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        icon:
            const Icon(Icons.arrow_back_ios_new_rounded, size: AppSizes.iconMd),
        color: fg,
        onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

/// 頂部列按鈕的底色。
///
/// 一般頂部列（前景＝主色）用 `surfaceContainerHighest`；自訂品牌底色（例如台鐵 `tra`、
/// 夜間儀表板）時前景是白字，若仍用淺色底，淺色主題下會是「#EEF3FB 底配白色圖示」幾乎看不見
/// （Design System v2.1「已知問題」）。此時改用前景色的半透明層，底色跟著頂部列走。
Color appBarButtonFill(BuildContext context, Color foreground) {
  final cs = Theme.of(context).colorScheme;
  return foreground == cs.primary
      ? cs.surfaceContainerHighest
      : foreground.withValues(alpha: 0.18);
}

/// AppBar actions 通用按鈕：與返回按鈕同一外觀。
Widget appBarActionButton({
  required BuildContext context,
  required IconData icon,
  required VoidCallback onPressed,
  String? tooltip,
  double size = AppSizes.iconMd,

  /// 自訂頂部列前景（品牌底色時傳入 [AppBarStyle.foreground]）。
  Color? color,
}) {
  final fg = color ?? Theme.of(context).colorScheme.primary;
  return Container(
    margin: const EdgeInsets.all(AppSpacing.xs),
    decoration: BoxDecoration(
      color: appBarButtonFill(context, fg),
      borderRadius: AppRadius.roundedMd,
    ),
    child: IconButton(
      tooltip: tooltip,
      icon: Icon(icon, size: size),
      color: fg,
      onPressed: onPressed,
    ),
  );
}

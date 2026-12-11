import 'package:flutter/material.dart';

import '../foundations/app_design_tokens.dart';

/// 按鈕外觀。
///
/// - [filled]：頁面主要動作（每個畫面最多一個）。
/// - [tonal]：次要但仍需強調（例如「設定提醒」）。
/// - [outlined]：次要動作。
/// - [text]：低強調、卡片內動作。
/// - [danger]：刪除、取消收藏等破壞性動作（另需確認對話框）。
enum AppButtonVariant { filled, tonal, outlined, text, danger }

/// 統一按鈕：整理既有 ThemeData 的 Material 按鈕樣式（高 48、圓角 12、
/// 左右內距 20），並補上「載入中」與「滿版」兩個各頁重複實作的狀態。
///
/// 載入中時按鈕停用、圖示換成進度圈，文字保留（不只靠動畫表達狀態）。
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.loading = false,
    this.expand = false,
  });

  final String label;

  /// null 時為停用狀態。
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool loading;

  /// 撐滿父層寬度（表單底部主要按鈕）。
  final bool expand;

  /// 所有變體共用的尺寸與形狀（與 `AppThemes` 一致，元件自帶以免主題被覆寫）。
  static const ButtonStyle baseStyle = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(
        Size(AppSizes.buttonHeight, AppSizes.buttonHeight)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(
      horizontal: AppSpacing.xl20,
      vertical: AppSpacing.md,
    )),
    shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.roundedMd)),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null && !loading;
    final VoidCallback? action = enabled ? onPressed : null;

    final style = variant == AppButtonVariant.danger
        ? baseStyle.merge(FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ))
        : baseStyle;

    final Widget text = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    // 減少動態時以靜態沙漏圖示表示載入中（不播放旋轉動畫）。
    final Widget? leading = loading
        ? (MediaQuery.disableAnimationsOf(context)
            ? const Icon(Icons.hourglass_top_rounded, size: AppSizes.iconSm)
            : const SizedBox.square(
                dimension: AppSizes.iconSm,
                child: CircularProgressIndicator(
                    strokeWidth: AppSizes.timelineLine),
              ))
        : (icon == null ? null : Icon(icon, size: AppSizes.iconSm));

    final Widget button = switch (variant) {
      AppButtonVariant.filled || AppButtonVariant.danger => leading == null
          ? FilledButton(onPressed: action, style: style, child: text)
          : FilledButton.icon(
              onPressed: action, style: style, icon: leading, label: text),
      AppButtonVariant.tonal => leading == null
          ? FilledButton.tonal(onPressed: action, style: style, child: text)
          : FilledButton.tonalIcon(
              onPressed: action, style: style, icon: leading, label: text),
      AppButtonVariant.outlined => leading == null
          ? OutlinedButton(onPressed: action, style: style, child: text)
          : OutlinedButton.icon(
              onPressed: action, style: style, icon: leading, label: text),
      AppButtonVariant.text => leading == null
          ? TextButton(onPressed: action, style: style, child: text)
          : TextButton.icon(
              onPressed: action, style: style, icon: leading, label: text),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// 圖示按鈕外觀。
enum AppIconButtonVariant { standard, filled, tonal, outlined }

/// 圖示按鈕：觸控範圍至少 48×48，[tooltip] 必填（同時是螢幕閱讀器標籤）。
///
/// [isSelected] 非 null 時為切換按鈕（例如「靜音提醒」），選中時顯示
/// [selectedIcon] 並帶 `selected` 語意。
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = AppIconButtonVariant.standard,
    this.isSelected,
    this.selectedIcon,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;
  final bool? isSelected;
  final IconData? selectedIcon;

  /// 只用於 [AppIconButtonVariant.standard]；預設跟隨 IconTheme。
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon);
    final selected = selectedIcon == null ? null : Icon(selectedIcon);
    return switch (variant) {
      AppIconButtonVariant.standard => IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          isSelected: isSelected,
          selectedIcon: selected,
          color: color,
          icon: iconWidget,
        ),
      AppIconButtonVariant.filled => IconButton.filled(
          tooltip: tooltip,
          onPressed: onPressed,
          isSelected: isSelected,
          selectedIcon: selected,
          icon: iconWidget,
        ),
      AppIconButtonVariant.tonal => IconButton.filledTonal(
          tooltip: tooltip,
          onPressed: onPressed,
          isSelected: isSelected,
          selectedIcon: selected,
          icon: iconWidget,
        ),
      AppIconButtonVariant.outlined => IconButton.outlined(
          tooltip: tooltip,
          onPressed: onPressed,
          isSelected: isSelected,
          selectedIcon: selected,
          icon: iconWidget,
        ),
    };
  }
}

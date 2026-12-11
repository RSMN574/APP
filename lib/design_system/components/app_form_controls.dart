import 'package:flutter/material.dart';

import '../../core/localization/l10n.dart';
import '../foundations/app_colors.dart';
import '../foundations/app_design_tokens.dart';
import 'app_components.dart';

/// 一般輸入框：主題的 `InputDecorationTheme`（填色、圓角 12、聚焦主色邊框）＋
/// 常用功能：清除按鈕、密碼顯示切換、錯誤圖示。
///
/// 錯誤狀態三重訊號：紅框＋錯誤圖示＋[errorText] 文字（不只靠顏色）。
/// 搜尋請用 [AppSearchField]。
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
    this.enabled = true,
    this.showClear = true,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  /// 密碼欄：顯示「顯示／隱藏密碼」切換鈕。
  final bool obscureText;
  final bool enabled;

  /// 有文字時顯示清除鈕（密碼欄不顯示）。
  final bool showClear;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  TextEditingController? _own;
  late bool _obscured = widget.obscureText;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.appColors;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        Widget? suffix;
        if (widget.obscureText) {
          suffix = IconButton(
            tooltip: _obscured ? l10n.dsShowPassword : l10n.dsHidePassword,
            icon: Icon(_obscured
                ? Icons.visibility_rounded
                : Icons.visibility_off_rounded),
            onPressed: () => setState(() => _obscured = !_obscured),
          );
        } else if (widget.showClear &&
            widget.enabled &&
            value.text.isNotEmpty) {
          suffix = IconButton(
            tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            icon: const Icon(Icons.close_rounded),
            onPressed: () {
              _controller.clear();
              widget.onChanged?.call('');
            },
          );
        } else if (widget.errorText != null) {
          suffix = Icon(Icons.error_rounded, color: c.dangerText);
        }
        return TextField(
          controller: _controller,
          focusNode: widget.focusNode,
          enabled: widget.enabled,
          obscureText: _obscured,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            helperText: widget.helperText,
            helperMaxLines: 3,
            errorText: widget.errorText,
            errorMaxLines: 3,
            prefixIcon:
                widget.prefixIcon == null ? null : Icon(widget.prefixIcon),
            suffixIcon: suffix,
          ),
        );
      },
    );
  }
}

/// 設定列共用版面：圖示容器＋標題／副標＋右側控制項；整列可點。
class _ControlTile extends StatelessWidget {
  const _ControlTile({
    required this.title,
    required this.control,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.iconTone = AppIconTone.primary,
    this.leadingControl = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final AppIconTone iconTone;
  final Widget control;
  final VoidCallback? onTap;

  /// 控制項放在左側（核取方塊、單選鈕）。
  final bool leadingControl;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final enabled = onTap != null;
    final labels = Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium?.copyWith(
              color: enabled ? c.textPrimary : c.textHint,
            ),
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Text(
                subtitle!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: c.textSecondary),
              ),
            ),
        ],
      ),
    );
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: subtitle == null
                ? AppSizes.listItemHeight
                : AppSizes.listItemHeightTwoLine,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                if (leadingControl) ...[
                  control,
                  const SizedBox(width: AppSpacing.xs),
                ],
                if (icon != null) ...[
                  AppIconContainer(
                    tone: iconTone,
                    child: Icon(icon),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                labels,
                if (!leadingControl) ...[
                  const SizedBox(width: AppSpacing.sm),
                  control,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 開關列：整列可點；朗讀為「標題，副標，開關 已開啟」。
class AppSwitchTile extends StatelessWidget {
  const AppSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.iconTone = AppIconTone.primary,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final AppIconTone iconTone;
  final bool value;

  /// null 時停用。
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return _ControlTile(
      title: title,
      subtitle: subtitle,
      icon: icon,
      iconTone: iconTone,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      control: Switch(value: value, onChanged: onChanged),
    );
  }
}

/// 核取方塊列：核取方塊在左側，整列可點。
class AppCheckboxTile extends StatelessWidget {
  const AppCheckboxTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.iconTone = AppIconTone.primary,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final AppIconTone iconTone;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return _ControlTile(
      title: title,
      subtitle: subtitle,
      icon: icon,
      iconTone: iconTone,
      leadingControl: true,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      control: Checkbox(
        value: value,
        onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
      ),
    );
  }
}

/// 單選項目。
@immutable
class AppRadioOption<T> {
  const AppRadioOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.enabled = true,
  });

  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool enabled;
}

/// 單選群組：Material `RadioGroup`（互斥語意）＋整列可點的選項。
class AppRadioGroup<T> extends StatelessWidget {
  const AppRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<AppRadioOption<T>> options;
  final T? value;

  /// null 時整組停用。
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    return RadioGroup<T>(
      groupValue: value,
      onChanged: (v) {
        if (v != null) onChanged?.call(v);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final o in options)
            _ControlTile(
              title: o.label,
              subtitle: o.subtitle,
              icon: o.icon,
              leadingControl: true,
              onTap: (onChanged == null || !o.enabled)
                  ? null
                  : () => onChanged!(o.value),
              control: Radio<T>(
                value: o.value,
                enabled: onChanged != null && o.enabled,
              ),
            ),
        ],
      ),
    );
  }
}

/// 數量步進器（票數、乘客人數）：− 數值 ＋，到達上下限時對應按鈕停用。
///
/// 整組也是可調整的語意節點：螢幕閱讀器可直接上下滑調整。
class AppQuantityStepper extends StatelessWidget {
  const AppQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 9,
    this.label,
  }) : assert(min <= max);

  final int value;
  final ValueChanged<int>? onChanged;
  final int min;
  final int max;

  /// 左側標籤（例如「全票」）；null 時只顯示步進器。
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final canDec = onChanged != null && value > min;
    final canInc = onChanged != null && value < max;
    void dec() => onChanged!(value - 1);
    void inc() => onChanged!(value + 1);

    final stepper = Semantics(
      label: label,
      value: '$value',
      increasedValue: canInc ? '${value + 1}' : null,
      decreasedValue: canDec ? '${value - 1}' : null,
      onIncrease: canInc ? inc : null,
      onDecrease: canDec ? dec : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.outlined(
            tooltip: l10n.dsStepperDecrease,
            onPressed: canDec ? dec : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          ConstrainedBox(
            constraints:
                const BoxConstraints(minWidth: AppSizes.iconContainerSmall),
            child: ExcludeSemantics(
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(
                  color: c.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          IconButton.outlined(
            tooltip: l10n.dsStepperIncrease,
            onPressed: canInc ? inc : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
    if (label == null) return stepper;
    return Row(
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: Text(
              label!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium?.copyWith(color: c.textPrimary),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        stepper,
      ],
    );
  }
}

/// 單選對話框：標題＋[AppRadioGroup]，點選即關閉並回傳所選值（取消回傳 null）。
///
/// 用於排序方式、提醒提前時間這類「選一個就生效」的選單，取代各頁自製的
/// 排序對話框（寫死圓角、字級、各選項不同強調色）與 `SimpleDialog`。
Future<T?> showAppChoiceDialog<T>(
  BuildContext context, {
  required String title,
  required List<AppRadioOption<T>> options,
  T? value,
}) {
  return showDialog<T>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: Text(title),
      children: [
        AppRadioGroup<T>(
          value: value,
          options: options,
          onChanged: (v) => Navigator.of(dialogContext).pop(v),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import '../../core/localization/l10n.dart';
import '../foundations/app_colors.dart';
import '../foundations/app_design_tokens.dart';
import 'app_components.dart';
import 'app_segmented_control.dart';

/// 工具提示：反相底色、圓角 8、說明文字字級；長按（觸控）或滑鼠停留顯示。
///
/// 只放補充說明；必要資訊不能只藏在工具提示裡。
class AppTooltip extends StatelessWidget {
  const AppTooltip({
    super.key,
    required this.message,
    required this.child,
    this.preferBelow,
  });

  final String message;
  final Widget child;
  final bool? preferBelow;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: message,
      preferBelow: preferBelow,
      waitDuration: AppMotion.slow,
      showDuration: AppMotion.snackBar,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs + AppSpacing.xxs,
      ),
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: AppRadius.roundedSm,
      ),
      textStyle: Theme.of(context)
          .textTheme
          .bodySmall
          ?.copyWith(color: scheme.onInverseSurface),
      child: child,
    );
  }
}

/// 分隔線：實線／虛線（票卡撕線）、可帶中央文字（「或」「以下為歷史資料」）、
/// 可縮排對齊列表文字。顏色固定 `AppColors.divider`。
class AppDivider extends StatelessWidget {
  const AppDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.dashed = false,
    this.label,
  });

  /// 與 [AppListTile] 文字對齊的縮排（頁邊距＋圖示容器＋間距）。
  static const double listIndent =
      AppSpacing.pageMargin + AppSizes.iconContainer + AppSpacing.md;

  final double indent;
  final double endIndent;
  final bool dashed;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final Widget line = dashed
        ? SizedBox(
            height: AppSizes.borderWidth,
            width: double.infinity,
            child: CustomPaint(painter: _DashPainter(c.divider)),
          )
        : Container(height: AppSizes.borderWidth, color: c.divider);
    final Widget content = label == null
        ? line
        : Row(
            children: [
              Expanded(child: line),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Text(
                  label!,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: c.textSecondary),
                ),
              ),
              Expanded(child: line),
            ],
          );
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
      child: label == null ? ExcludeSemantics(child: content) : content,
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height;
    const dash = AppSpacing.xs, gap = AppSpacing.xs;
    final y = size.height / 2;
    for (double x = 0; x < size.width; x += dash + gap) {
      final end = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// 頭像：圖片 → 名稱縮寫 → 預設人像圖示，依序回退。
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.name,
    this.image,
    this.size = AppSizes.iconContainer,
    this.semanticsLabel,
  });

  final String? name;
  final ImageProvider? image;
  final double size;

  /// 預設為 [name]。
  final String? semanticsLabel;

  /// 「王小明」→「王」；「Jane Doe」→「JD」；空白 → null。
  static String? initialsOf(String? name) {
    final n = name?.trim() ?? '';
    if (n.isEmpty) return null;
    final latin = RegExp(r'^[A-Za-z]');
    if (!latin.hasMatch(n)) return String.fromCharCode(n.runes.first);
    final parts = n.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final s = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'
        : parts.first.substring(0, parts.first.length >= 2 ? 2 : 1);
    return s.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initials = initialsOf(name);
    final Widget inner;
    if (image != null) {
      inner =
          Image(image: image!, fit: BoxFit.cover, width: size, height: size);
    } else if (initials != null) {
      inner = Padding(
        padding: EdgeInsets.all(size / 5),
        child: FittedBox(
          child: Text(
            initials,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      );
    } else {
      inner = Icon(Icons.person_rounded,
          size: size * 0.6, color: scheme.onPrimaryContainer);
    }
    return Semantics(
      image: true,
      label: semanticsLabel ?? name,
      excludeSemantics: true,
      child: ClipOval(
        child: Container(
          width: size,
          height: size,
          color: scheme.primaryContainer,
          alignment: Alignment.center,
          child: inner,
        ),
      ),
    );
  }
}

/// 步驟進度（訂票、設定精靈）：完成＝實心勾、目前＝主色外框＋粗體、
/// 未到＝灰框（圖示＋框線＋字重三重訊號）。朗讀「第 N 步，共 M 步：名稱」。
class AppProgressSteps extends StatelessWidget {
  const AppProgressSteps({
    super.key,
    required this.steps,
    required this.current,
  });

  final List<String> steps;

  /// 目前步驟（0 起算）；等於 `steps.length` 表示全部完成。
  final int current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final done = current >= steps.length;
    final label = done
        ? l10n.dsStepDone
        : '${l10n.dsStepProgress(current + 1, steps.length)}: ${steps[current]}';

    Widget node(int i) {
      final isDone = i < current;
      final isCurrent = i == current;
      return Container(
        width: AppSizes.iconLg,
        height: AppSizes.iconLg,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDone ? scheme.primary : c.cardBackground,
          border: Border.all(
            color: isDone || isCurrent ? scheme.primary : c.border,
            width: isCurrent
                ? AppSizes.timelineLine
                : AppSizes.borderWidthSelected,
          ),
        ),
        alignment: Alignment.center,
        child: isDone
            ? Icon(Icons.check_rounded,
                size: AppSizes.iconXs, color: scheme.onPrimary)
            : Padding(
                padding: const EdgeInsets.all(AppSpacing.xxs),
                child: FittedBox(
                  child: Text(
                    '${i + 1}',
                    style: text.labelMedium?.copyWith(
                      color: isCurrent ? c.primaryText : c.textSecondary,
                      fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
      );
    }

    Widget connector(bool active, bool visible) => Expanded(
          child: Container(
            height: AppSizes.timelineLine,
            color: visible ? (active ? scheme.primary : c.border) : null,
          ),
        );

    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < steps.length; i++)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      connector(i <= current, i > 0),
                      node(i),
                      connector(i < current, i < steps.length - 1),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                    child: Text(
                      steps[i],
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(
                        color: i == current ? c.textPrimary : c.textSecondary,
                        fontWeight:
                            i == current ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 展開列（常見問題、停靠站分組、票價明細）：Material `ExpansionTile`
/// 套用列表 Token，展開動畫尊重減少動態。
class AppExpansionTile extends StatelessWidget {
  const AppExpansionTile({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.leadingIcon,
    this.leading,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.dense = false,
    this.titleBadge,
    this.details,
  });

  final String title;
  final String? subtitle;

  /// 標題後的狀態膠囊（例如充電接頭「可使用」的 [AppBadge]）；空間不足時換行。
  final Widget? titleBadge;

  /// 標題下方的自訂摘要列（例如樓層、數量膠囊）；顯示在 [subtitle] 之後。
  final Widget? details;

  /// 便利參數：包成小型 [AppIconContainer]。與 [leading] 擇一。
  final IconData? leadingIcon;

  /// 自訂前置元件（例如充電接頭類型色塊）。
  final Widget? leading;

  /// 卡片／底部面板內的巢狀展開：不加左右內距、標題用 titleSmall。
  final bool dense;
  final List<Widget> children;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final titleText = Text(title,
        style: (dense ? text.titleSmall : text.titleMedium)
            ?.copyWith(color: c.textPrimary));
    return ExpansionTile(
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: dense
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.xxs,
            ),
      childrenPadding: dense
          ? const EdgeInsets.only(bottom: AppSpacing.sm)
          : const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              0,
              AppSpacing.pageMargin,
              AppSpacing.md,
            ),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      iconColor: c.primaryText,
      collapsedIconColor: c.textSecondary,
      expansionAnimationStyle: AnimationStyle(
        duration: AppMotion.of(context, AppMotion.normal),
        reverseDuration: AppMotion.of(context, AppMotion.normal),
        curve: AppMotion.standard,
      ),
      leading: leading ??
          (leadingIcon == null
              ? null
              : AppIconContainer(
                  size: AppSizes.iconContainerSmall,
                  child: Icon(leadingIcon, size: AppSizes.iconSm),
                )),
      title: titleBadge == null
          ? titleText
          : Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [titleText, titleBadge!],
            ),
      subtitle: subtitle == null && details == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (subtitle != null)
                  Text(subtitle!,
                      style: text.bodySmall?.copyWith(color: c.textSecondary)),
                if (details != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: details,
                  ),
              ],
            ),
      children: children,
    );
  }
}

/// 查詢時間模式。
enum AppTimeMode { depart, arrive }

/// 日期時間列（時刻表、路線規劃）：前一天／日期時間（點擊開啟選擇器）／後一天，
/// 可選「出發／抵達」切換與「現在」。
class AppDateTimeBar extends StatelessWidget {
  const AppDateTimeBar({
    super.key,
    required this.value,
    required this.onChanged,
    this.showTime = true,
    this.mode,
    this.onModeChanged,
    this.firstDate,
    this.lastDate,
    this.now,
  });

  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final bool showTime;

  /// 與 [onModeChanged] 同時提供時顯示「出發／抵達」切換。
  final AppTimeMode? mode;
  final ValueChanged<AppTimeMode>? onModeChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// 測試注入用；預設 `DateTime.now`。
  final DateTime Function()? now;

  DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _pick(BuildContext context) async {
    final first = firstDate ?? _day(value).subtract(const Duration(days: 365));
    final last = lastDate ?? _day(value).add(const Duration(days: 365));
    final date = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: first,
      lastDate: last,
    );
    if (date == null || !context.mounted) return;
    var result =
        DateTime(date.year, date.month, date.day, value.hour, value.minute);
    if (showTime) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(value),
      );
      if (time == null || !context.mounted) return;
      result =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    }
    onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ml = MaterialLocalizations.of(context);
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final day = _day(value);
    final canPrev = firstDate == null || day.isAfter(_day(firstDate!));
    final canNext = lastDate == null || day.isBefore(_day(lastDate!));
    final dateLabel = ml.formatMediumDate(value);
    final timeLabel = ml.formatTimeOfDay(
      TimeOfDay.fromDateTime(value),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    DateTime shift(int days) => DateTime(
        value.year, value.month, value.day + days, value.hour, value.minute);

    final bar = Row(
      children: [
        IconButton(
          tooltip: l10n.dsPreviousDay,
          onPressed: canPrev ? () => onChanged(shift(-1)) : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Semantics(
            button: true,
            label: showTime ? '$dateLabel $timeLabel' : dateLabel,
            excludeSemantics: true,
            child: InkWell(
              borderRadius: AppRadius.roundedMd,
              onTap: () => _pick(context),
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(minHeight: AppSizes.minTouchTarget),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    children: [
                      Icon(Icons.event_rounded,
                          size: AppSizes.iconSm, color: c.primaryText),
                      Text(dateLabel,
                          style:
                              text.titleSmall?.copyWith(color: c.textPrimary)),
                      if (showTime)
                        Text(timeLabel,
                            style: text.titleSmall?.copyWith(
                              color: c.primaryText,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            )),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.dsNextDay,
          onPressed: canNext ? () => onChanged(shift(1)) : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );

    if (mode == null || onModeChanged == null) return bar;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        bar,
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: AppSegmentedControl<AppTimeMode>(
                compact: true,
                segments: [
                  AppSegment(value: AppTimeMode.depart, label: l10n.dsDepartAt),
                  AppSegment(value: AppTimeMode.arrive, label: l10n.dsArriveBy),
                ],
                selected: mode!,
                onChanged: onModeChanged!,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            TextButton.icon(
              onPressed: () => onChanged((now ?? DateTime.now)()),
              icon: const Icon(Icons.update_rounded, size: AppSizes.iconSm),
              label: Text(l10n.dsNow),
            ),
          ],
        ),
      ],
    );
  }
}

/// 分組列表的一組。
@immutable
class AppListSection {
  const AppListSection({required this.children, this.header, this.footer});

  final String? header;

  /// 組下方的說明文字。
  final String? footer;

  /// 通常是 [AppListTile]、`AppSwitchTile`。
  final List<Widget> children;
}

/// 分組列表（設定頁）：每組為圓角卡片，組內以縮排分隔線相隔，
/// 組標題用 [AppSectionHeader]（`header` 語意）。
class AppGroupedList extends StatelessWidget {
  const AppGroupedList({
    super.key,
    required this.sections,
    this.scrollable = true,
    this.padding = const EdgeInsets.only(bottom: AppSpacing.xxl),
    this.dividerIndent = AppDivider.listIndent,
  });

  final List<AppListSection> sections;

  /// false 時回傳 Column（放在其他捲動容器內）。
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  /// 組內分隔線縮排（相對於卡片左緣）。
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final children = <Widget>[
      for (final s in sections) ...[
        if (s.header != null)
          AppSectionHeader(title: s.header!)
        else
          const SizedBox(height: AppSpacing.md),
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
          child: Material(
            color: c.cardBackground,
            borderRadius: AppRadius.roundedLg,
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < s.children.length; i++) ...[
                  if (i > 0) AppDivider(indent: dividerIndent),
                  s.children[i],
                ],
              ],
            ),
          ),
        ),
        if (s.footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin + AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.pageMargin + AppSpacing.md,
              0,
            ),
            child: Text(s.footer!,
                style: text.bodySmall?.copyWith(color: c.textSecondary)),
          ),
      ],
    ];
    if (!scrollable) {
      return Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
    }
    return ListView(padding: padding, children: children);
  }
}

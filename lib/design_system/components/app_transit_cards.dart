import 'package:flutter/material.dart';

import '../../core/localization/l10n.dart';
import '../../core/transit/arrival_status.dart';
import '../foundations/app_colors.dart';
import '../foundations/app_design_tokens.dart';
import '../foundations/app_tone.dart';
import '../foundations/transit_brand_colors.dart';
import '../foundations/transit_operator.dart';
import 'app_badge.dart';
import 'app_components.dart';
import 'app_data_display.dart';
import 'app_utility_components.dart';
import 'arrival_chip.dart';

// 交通專用部件（Design System v2.1 提案部件 v3）。
//
// 共同規則：
// - 業者色由 [AppTransitOperator] 提供預設值；有官方路線色時一律以 `lineColor`
//   傳入（捷運線色、公車路線色）。
// - 識別色塊上的前景色用 `AppColors.onColor`；識別色當文字／小圖示時用
//   `TransitBrandColors.readableOn`。

/// 業者識別色實心圓＋圖示（卡片標題列用）。
class _OperatorDot extends StatelessWidget {
  const _OperatorDot({required this.operator, this.lineColor});

  final AppTransitOperator operator;
  final Color? lineColor;

  @override
  Widget build(BuildContext context) {
    final color = operator.resolve(lineColor);
    return Container(
      width: AppSizes.iconContainerSmall,
      height: AppSizes.iconContainerSmall,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(operator.icon,
          size: AppSizes.iconSm, color: AppColors.onColor(color)),
    );
  }
}

/// 卡片標題列：識別圓＋標題／副標＋右側內容。
class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.title,
    required this.leading,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        leading,
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium?.copyWith(color: c.textPrimary),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: c.textSecondary),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.xs),
          trailing!,
        ],
      ],
    );
  }
}

/// 站牌卡的一筆到站資料。
@immutable
class AppStopArrival {
  const AppStopArrival({
    required this.route,
    required this.status,
    required this.label,
    this.destination,
    this.lineColor,
    this.semanticsLabel,
  });

  /// 路線號碼／線名。
  final String route;

  /// 往哪裡（可省略）。
  final String? destination;
  final ArrivalStatus status;

  /// 到站文字（「進站中」「5 分」「14:30」）。
  final String label;

  /// 官方路線色；null 時用卡片業者色。
  final Color? lineColor;
  final String? semanticsLabel;
}

/// 站牌卡（附近站點、收藏站牌）：站名、方向／距離、各路線到站時間。
class AppStopCard extends StatelessWidget {
  const AppStopCard({
    super.key,
    required this.name,
    this.operator = AppTransitOperator.bus,
    this.lineColor,
    this.subtitle,
    this.distanceLabel,
    this.arrivals = const [],
    this.trailing,
    this.onTap,
  });

  final String name;
  final AppTransitOperator operator;
  final Color? lineColor;

  /// 方向或站牌代碼（「往 市政府」）。
  final String? subtitle;

  /// 距離（「120 m」「步行 3 分」），由呼叫端依語系格式化。
  final String? distanceLabel;
  final List<AppStopArrival> arrivals;

  /// 右上角動作，通常是 [AppFavoriteButton]。
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final sub = [
      if (subtitle != null) subtitle!,
      if (distanceLabel != null) distanceLabel!,
    ].join(' · ');
    return AppCard(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CardHeader(
            leading: _OperatorDot(operator: operator, lineColor: lineColor),
            title: name,
            subtitle: sub.isEmpty ? null : sub,
            trailing: trailing,
          ),
          if (arrivals.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            const AppDivider(),
            for (final a in arrivals)
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  // 窄螢幕＋大字級時到站膠囊自動換到下一行，不擠壓溢出。
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppRouteBadge(
                            label: a.route,
                            color: operator.resolve(a.lineColor ?? lineColor),
                            dense: true,
                          ),
                          if (a.destination != null) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                a.destination!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium
                                    ?.copyWith(color: c.textSecondary),
                              ),
                            ),
                          ],
                        ],
                      ),
                      ArrivalChip(
                        status: a.status,
                        label: a.label,
                        semanticsLabel: a.semanticsLabel,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// 路線卡（搜尋結果、收藏路線）：路線徽章＋起訖站＋狀態徽章。
class AppRouteCard extends StatelessWidget {
  const AppRouteCard({
    super.key,
    required this.route,
    required this.origin,
    required this.destination,
    this.operator = AppTransitOperator.bus,
    this.lineColor,
    this.subtitle,
    this.badges = const [],
    this.trailing,
    this.onTap,
  });

  final String route;
  final String origin;
  final String destination;
  final AppTransitOperator operator;
  final Color? lineColor;

  /// 業者、營運時間等次要資訊。
  final String? subtitle;

  /// 狀態徽章（[AppBadge]），例如「繞駛」「末班已過」。
  final List<Widget> badges;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final color = operator.resolve(lineColor);
    final titleStyle = text.titleMedium?.copyWith(color: c.textPrimary);
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppRouteBadge(label: route, color: color, icon: operator.icon),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: origin),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs),
                        child: Icon(Icons.arrow_forward_rounded,
                            size: AppSizes.iconXs, color: c.textSecondary),
                      ),
                    ),
                    TextSpan(text: destination),
                  ]),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: c.textSecondary),
                    ),
                  ),
                if (badges.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: badges,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.xs),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// 行程的一段（搭乘一種交通工具）。
@immutable
class AppTripLeg {
  const AppTripLeg({required this.operator, this.label, this.lineColor});

  final AppTransitOperator operator;

  /// 路線號碼、車種（「307」「自強」）；null 時只顯示圖示。
  final String? label;
  final Color? lineColor;
}

/// 行程摘要（路線規劃結果）：出發–抵達時間、總時長、各段交通工具、
/// 轉乘次數與票價。
class AppTripSummary extends StatelessWidget {
  const AppTripSummary({
    super.key,
    required this.departTime,
    required this.arriveTime,
    required this.durationMinutes,
    required this.legs,
    this.transfers,
    this.fare,
    this.note,
    this.onTap,
  });

  /// 已格式化的時間（「08:12」）。
  final String departTime;
  final String arriveTime;
  final int durationMinutes;
  final List<AppTripLeg> legs;

  /// 轉乘次數；null 時以段數 − 1 計。
  final int? transfers;

  /// 已格式化的票價（「NT$45」）。
  final String? fare;

  /// 額外提示（「末班車」「需步行 600 m」）。
  final String? note;
  final VoidCallback? onTap;

  /// 「45 分鐘」「1 小時 5 分」。
  static String formatDuration(AppLocalizations l10n, int minutes) {
    final h = minutes ~/ 60, m = minutes % 60;
    return h > 0
        ? l10n.dsDurationHoursMinutes(h, m)
        : l10n.dsDurationMinutes(m);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final count = transfers ?? (legs.length - 1).clamp(0, 99);
    return AppCard(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: [
              Text(
                '$departTime – $arriveTime',
                style: text.titleLarge?.copyWith(
                  color: c.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                formatDuration(l10n, durationMinutes),
                style: text.titleSmall?.copyWith(color: c.primaryText),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xxs,
            runSpacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < legs.length; i++) ...[
                if (i > 0)
                  Icon(Icons.chevron_right_rounded,
                      size: AppSizes.iconSm, color: c.textHint),
                AppRouteBadge(
                  label: legs[i].label ?? '',
                  icon: legs[i].operator.icon,
                  color: legs[i].operator.resolve(legs[i].lineColor),
                  dense: true,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: [
              Text(l10n.dsTransferCount(count),
                  style: text.bodySmall?.copyWith(color: c.textSecondary)),
              if (fare != null)
                Text(fare!,
                    style: text.bodySmall?.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                    )),
              if (note != null)
                Text(note!,
                    style: text.bodySmall?.copyWith(color: c.warningText)),
            ],
          ),
        ],
      ),
    );
  }
}

/// 時刻表一列（台鐵／高鐵／捷運發車）：時間、車次、終點、月台、準點狀態。
///
/// 狀態三重訊號：[AppBadge]（圖示＋文字＋色調）；停駛時時間加刪除線。
class AppDepartureRow extends StatelessWidget {
  const AppDepartureRow({
    super.key,
    required this.time,
    required this.destination,
    this.trainLabel,
    this.operator = AppTransitOperator.tra,
    this.lineColor,
    this.platform,
    this.delayMinutes,
    this.cancelled = false,
    this.onTap,
  });

  /// 表定時間（「08:12」）。
  final String time;
  final String destination;

  /// 車種／車次（「自強 123」）。
  final String? trainLabel;
  final AppTransitOperator operator;
  final Color? lineColor;
  final String? platform;

  /// null：沒有即時資料（不顯示狀態）；0：準點；> 0：誤點分鐘。
  final int? delayMinutes;
  final bool cancelled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final brand = TransitBrandColors.readableOn(
        operator.resolve(lineColor), c.cardBackground);
    final AppBadge? status = cancelled
        ? AppBadge(label: l10n.dsCancelled, tone: AppTone.danger)
        : switch (delayMinutes) {
            null => null,
            0 => AppBadge(label: l10n.dsOnTime, tone: AppTone.success),
            final m => AppBadge(
                label: l10n.dsDelayMinutes(m),
                tone: AppTone.warning,
                icon: Icons.schedule_rounded),
          };
    final meta = [
      if (trainLabel != null) trainLabel!,
      if (platform != null) l10n.dsPlatform(platform!),
    ];
    return MergeSemantics(
      child: Material(
        color: c.cardBackground,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(minHeight: AppSizes.listItemHeightTwoLine),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Text(
                    time,
                    style: AppTypography.arrivalTimeStyle.copyWith(
                      color: cancelled ? c.textHint : c.textPrimary,
                      decoration: cancelled ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          destination,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium?.copyWith(
                            color: cancelled ? c.textHint : c.textPrimary,
                          ),
                        ),
                        if (meta.isNotEmpty)
                          Row(
                            children: [
                              Icon(operator.icon,
                                  size: AppSizes.iconXs, color: brand),
                              const SizedBox(width: AppSpacing.xs),
                              Flexible(
                                child: Text(
                                  meta.join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall?.copyWith(color: brand),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  if (status != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(child: status),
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

/// 電子票卡（高鐵／台鐵車票、乘車憑證）：業者色票頭＋起訖站時間＋車廂座位。
class AppTicketCard extends StatelessWidget {
  const AppTicketCard({
    super.key,
    required this.operator,
    required this.title,
    required this.origin,
    required this.destination,
    required this.departTime,
    required this.arriveTime,
    this.lineColor,
    this.date,
    this.car,
    this.seat,
    this.platform,
    this.code,
    this.badges = const [],
    this.onTap,
  });

  final AppTransitOperator operator;

  /// 票頭標題（「高鐵 0123 次」）。
  final String title;
  final String origin;
  final String destination;
  final String departTime;
  final String arriveTime;
  final Color? lineColor;

  /// 已格式化的乘車日期。
  final String? date;
  final String? car;
  final String? seat;
  final String? platform;

  /// 條碼／QR Code 區（由呼叫端提供；放在白底區塊）。
  final Widget? code;

  /// 票種等徽章（「全票」「自由座」）。
  final List<Widget> badges;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    // 高鐵橘上黑白字都只有約 4.3:1：放文字的票頭改用加深後的色塊。
    final brand =
        TransitBrandColors.legibleSurface(operator.resolve(lineColor));
    final onBrand = AppColors.onColor(brand);
    final details = [
      if (car != null) l10n.dsTicketCar(car!),
      if (seat != null) l10n.dsTicketSeat(seat!),
      if (platform != null) l10n.dsPlatform(platform!),
    ];

    Widget station(String name, String time, CrossAxisAlignment align) =>
        Column(
          crossAxisAlignment: align,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(time,
                style: text.headlineSmall?.copyWith(
                  color: c.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                )),
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: align == CrossAxisAlignment.end
                  ? TextAlign.end
                  : TextAlign.start,
              style: text.titleSmall?.copyWith(color: c.textSecondary),
            ),
          ],
        );

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: brand,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardPadding,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Icon(operator.icon, size: AppSizes.iconMd, color: onBrand),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(color: onBrand),
                  ),
                ),
                if (date != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Text(date!,
                      style: text.labelMedium?.copyWith(color: onBrand)),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                        child: station(
                            origin, departTime, CrossAxisAlignment.start)),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                      child: Icon(Icons.arrow_forward_rounded,
                          size: AppSizes.iconMd, color: c.textHint),
                    ),
                    Expanded(
                        child: station(
                            destination, arriveTime, CrossAxisAlignment.end)),
                  ],
                ),
                if (details.isNotEmpty || badges.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  const AppDivider(dashed: true),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final d in details)
                        Text(d,
                            style: text.titleSmall
                                ?.copyWith(color: c.textPrimary)),
                      ...badges,
                    ],
                  ),
                ],
                if (code != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Center(child: code!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// YouBike 站點卡：站名、距離／更新時間、可借／可還大號數字（含電輔車）。
///
/// 數量色調：0 → danger、≤ 3 → warning、其他 success（同時有圖示與數字）。
class AppYouBikeStationCard extends StatelessWidget {
  const AppYouBikeStationCard({
    super.key,
    required this.name,
    required this.availableBikes,
    required this.availableDocks,
    this.electricBikes,
    this.distanceLabel,
    this.updatedLabel,
    this.trailing,
    this.onTap,
  });

  final String name;
  final int availableBikes;
  final int availableDocks;

  /// YouBike 2.0E 電輔車數量；null 不顯示。
  final int? electricBikes;
  final String? distanceLabel;

  /// 「1 分鐘前更新」（`commonUpdatedMinutesAgo`）。
  final String? updatedLabel;
  final Widget? trailing;
  final VoidCallback? onTap;

  static AppTone toneFor(int count) => count <= 0
      ? AppTone.danger
      : (count <= 3 ? AppTone.warning : AppTone.success);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sub = [
      if (distanceLabel != null) distanceLabel!,
      if (updatedLabel != null) updatedLabel!,
    ].join(' · ');
    return AppCard(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardHeader(
            leading: const _OperatorDot(operator: AppTransitOperator.youbike),
            title: name,
            subtitle: sub.isEmpty ? null : sub,
            trailing: trailing,
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            container: true,
            label: l10n.dsYouBikeRentReturn(availableBikes, availableDocks),
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppMetricTile(
                    value: '$availableBikes',
                    label: l10n.youbikeAvailableBikes,
                    icon: Icons.pedal_bike_rounded,
                    tone: toneFor(availableBikes),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppMetricTile(
                    value: '$availableDocks',
                    label: l10n.youbikeAvailableDocks,
                    icon: Icons.local_parking_rounded,
                    tone: toneFor(availableDocks),
                  ),
                ),
              ],
            ),
          ),
          if (electricBikes != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppBadge(
              label: l10n.dsElectricBikes(electricBikes!),
              icon: Icons.electric_bike_rounded,
              tone: AppTone.info,
            ),
          ],
        ],
      ),
    );
  }
}

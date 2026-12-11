import 'package:flutter/material.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';

import '../../../../const/app_design_tokens.dart';
import '../../../../const/transit_brand_colors.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/location/distance_format.dart';
import '../../../../core/state/load_state.dart';
import '../../../../core/transit/next_departure.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../services/nearby_departure_service.dart';
import '../state/nearby_departures_view_model.dart';
import 'nearby_station_card.dart';

/// 附近頁「最快」分頁：跨交通工具、扣除步行時間後最快能搭上的班次。
class NearbyFastestSection extends StatelessWidget {
  const NearbyFastestSection({
    super.key,
    required this.viewModel,
    required this.scrollController,
    this.onTap,
  });

  final NearbyDeparturesViewModel viewModel;
  final ScrollController scrollController;
  final void Function(CatchableDeparture item)? onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final l10n = context.l10n;
        final state = viewModel.state;
        final data = state.data;

        final Widget body;
        if (viewModel.hasInvalidLocation) {
          body = _Message(
              text: l10n.nearbyFastestNoLocation,
              icon: Icons.location_off_rounded);
        } else if (data == null &&
            (state.status == ViewState.initial || state.isLoading)) {
          body = const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xxl),
            child: Center(child: AppLoadingIndicator()),
          );
        } else if (data == null && state.hasError) {
          body = Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child:
                AppErrorView(error: state.error!, onRetry: viewModel.refresh),
          );
        } else if (data == null || state.isEmpty) {
          body = _Message(
              text: l10n.nearbyFastestEmpty,
              icon: Icons.directions_walk_rounded);
        } else {
          body = _Results(
            data: data,
            refreshError: state.hasError ? state.error : null,
            onRetry: viewModel.refresh,
            onTap: onTap,
          );
        }

        return RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: ListView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: kNearbyFabClearance),
            children: [
              _Header(updatedAt: state.updatedAt ?? data?.fetchedAt),
              body,
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.updatedAt});

  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final t = updatedAt;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.nearbyFastestTitle,
                    style: text.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              if (t != null)
                Text(
                  l10n.nearbyFastestUpdated(
                      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}'),
                  style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.nearbyFastestHint,
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.data,
    required this.refreshError,
    required this.onRetry,
    required this.onTap,
  });

  final NearbyDepartures data;
  final Object? refreshError;
  final Future<void> Function() onRetry;
  final void Function(CatchableDeparture item)? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        if (refreshError != null)
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
            child: AppErrorView(
                error: refreshError!, onRetry: onRetry, compact: true),
          ),
        if (data.failedModes.isNotEmpty)
          _Notice(
            text: l10n.nearbyFastestPartial(
              data.failedModes.map((m) => modeLabel(l10n, m)).join('、'),
            ),
          ),
        if (data.items.isEmpty)
          _Message(
              text: l10n.nearbyFastestEmpty,
              icon: Icons.directions_walk_rounded)
        else
          for (final item in data.items)
            _DepartureCard(
              item: item,
              now: data.fetchedAt,
              // 目前只有公車有站牌到站詳情可開啟。
              onTap: onTap == null || item.departure.mode != TransitMode.bus
                  ? null
                  : () => onTap!(item),
            ),
      ],
    );
  }
}

/// 交通工具名稱。
String modeLabel(AppLocalizations l10n, TransitMode mode) => switch (mode) {
      TransitMode.bus => l10n.nearbyFastestModeBus,
      TransitMode.metro => l10n.nearbyFastestModeMetro,
      TransitMode.tra => l10n.nearbyFastestModeTra,
      TransitMode.thsr => l10n.nearbyFastestModeThsr,
    };

class _DepartureCard extends StatelessWidget {
  const _DepartureCard({required this.item, required this.now, this.onTap});

  final CatchableDeparture item;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final d = item.departure;
    final (Color brand, IconData icon) = switch (d.mode) {
      TransitMode.bus => (cs.primary, Icons.directions_bus_rounded),
      TransitMode.metro => (
          TransitBrandColors.accentTeal,
          Icons.subway_rounded
        ),
      TransitMode.tra => (TransitBrandColors.tra, Icons.train_rounded),
      TransitMode.thsr => (
          TransitBrandColors.thsr,
          Icons.directions_railway_rounded
        ),
    };
    final accent = TransitBrandColors.readableOn(brand, cs.surfaceContainerLow);
    final minutes = d.minutesFrom(now);
    final headsign = d.headsign(lang);
    final leave = item.leaveWithinMinutes();
    final walkMinutes = (item.walk.inSeconds / 60).ceil();

    return NearbyStationCard(
      accent: accent,
      icon: icon,
      title: headsign.isEmpty
          ? d.lineName(lang)
          : '${d.lineName(lang)}  ${l10n.nearbyFastestToward(headsign)}',
      subtitle: '${modeLabel(l10n, d.mode)} · ${d.stationName(lang)} · '
          '${l10n.nearbyFastestWalk(walkMinutes)}',
      distance: formatDistance(context, item.distanceMeters),
      onTap: onTap,
      footer: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            minutes < 1
                ? l10n.nearbyFastestDue
                : TransitFormat.minutes(
                    l10n, minutes, l10n.nearbyFastestMinutes),
            style: text.titleMedium?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          _Tag(
            text:
                d.isLive ? l10n.nearbyFastestLive : l10n.nearbyFastestScheduled,
            color: d.isLive ? cs.tertiary : cs.onSurfaceVariant,
          ),
          if ((d.delayMinutes ?? 0) > 0)
            _Tag(
                text: l10n.nearbyFastestDelay(d.delayMinutes!),
                color: cs.error),
          Text(
            leave < 1
                ? l10n.nearbyFastestLeaveNow
                : l10n.nearbyFastestLeaveWithin(leave),
            style: text.bodySmall?.copyWith(
              color: leave < 2 ? cs.error : cs.onSurfaceVariant,
              fontWeight: leave < 2 ? FontWeight.w600 : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.roundedFull,
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded,
              size: 16, color: cs.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(text,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, AppSpacing.xxl, AppSpacing.xl, AppSpacing.lg),
      child: Column(
        children: [
          Icon(icon, size: 40, color: cs.onSurfaceVariant),
          const SizedBox(height: AppSpacing.md),
          Text(text,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../const/app_design_tokens.dart';
import '../../../../core/lifecycle/lifecycle_coordinator.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/location/distance_format.dart';
import '../../../../core/state/load_state.dart';
import '../../../../core/widgets/app_custom_bar.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/favorite_station_button.dart';
import '../../../../core/transit/favorite_station_mode.dart';
import '../../../metro/data/model/metro_board_models.dart';
import '../../../metro/data/model/metro_models.dart';
import '../../../metro/data/repositories/metro_station_board_repository.dart';
import '../../../metro/data/services/metro_system_adapter.dart';
import '../../../metro/data/state/metro_nearby_view_model.dart';
import '../../../metro/data/state/metro_station_board_view_model.dart';
import '../../../metro/data/widgets/metro_station_board_section.dart';
import '../../../metro/data/widgets/metro_ui_utils.dart';
import '../state/nearby_metro_view_model.dart';
import 'nearby_station_card.dart';

/// 附近站點頁的捷運清單：依距離排序的車站卡片，每張卡片顯示下一班車。
class NearbyMetroList extends StatelessWidget {
  const NearbyMetroList(
      {super.key,
      required this.viewModel,
      required this.onStationTap,
      required this.onRetry});

  final NearbyMetroViewModel viewModel;
  final void Function(MetroCatalog catalog, NearbyMetroStation station)
      onStationTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final l10n = context.l10n;
        final text = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        Widget message(String s, IconData icon) => Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: AppSizes.iconContainerLarge,
                      height: AppSizes.iconContainerLarge,
                      decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          shape: BoxShape.circle),
                      child: Icon(icon, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(s,
                        textAlign: TextAlign.center,
                        style: text.bodyLarge
                            ?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
            );

        if (viewModel.hasInvalidLocation)
          return message(l10n.metroNearbyPrompt, Icons.location_off_rounded);
        final catalog = viewModel.catalog;
        final state = viewModel.state;
        if (catalog == null) {
          if (viewModel.catalogError != null) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off_rounded,
                      size: AppSizes.iconContainer, color: cs.onSurfaceVariant),
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.metroCatalogLoadFailed,
                      textAlign: TextAlign.center, style: text.bodyLarge),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.tonalIcon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l10n.commonRetry),
                  ),
                ],
              ),
            );
          }
          return const Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Center(child: AppInlineLoading()));
        }
        if (state.status == ViewState.empty)
          return message(l10n.metroNearbyNone, Icons.subway_outlined);
        final stations = state.data ?? const <NearbyMetroStation>[];
        if (stations.isEmpty) {
          return const Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Center(child: AppInlineLoading()));
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            children: [
              for (final s in stations)
                NearbyMetroStationCard(
                  key: ValueKey(s.group.id),
                  catalog: catalog,
                  station: s,
                  onTap: () => onStationTap(catalog, s),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// 單一捷運站卡片：站名、站碼、路線、距離、下一班車（即時或預定，明確標示）。
///
/// 到站資料來自 App 層級共用的 [MetroStationBoardRepository]（與捷運頁同一份快取）。
class NearbyMetroStationCard extends StatelessWidget {
  const NearbyMetroStationCard(
      {super.key,
      required this.catalog,
      required this.station,
      required this.onTap});

  final MetroCatalog catalog;
  final NearbyMetroStation station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MetroStationBoardViewModel>(
      create: (ctx) => MetroStationBoardViewModel(
        repository: ctx.read<MetroStationBoardRepository>(),
        targets: MetroSystemAdapter.targetsFor(catalog, station.group),
        lifecycle: ctx.read<LifecycleCoordinator>(),
        arrivalsOnly: true,
      )..load(),
      child: _CardBody(catalog: catalog, station: station, onTap: onTap),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody(
      {required this.catalog, required this.station, required this.onTap});

  final MetroCatalog catalog;
  final NearbyMetroStation station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final locale = metroLocale(context);
    final group = station.group;
    final lines = [for (final uid in group.lineUids) catalog.lineByUid[uid]]
        .whereType<MetroLine>()
        .toList();
    final name = group.name.resolve(locale);

    final accent = lines.isEmpty ? cs.primary : metroLineColor(lines.first);

    return NearbyStationCard(
      accent: accent,
      icon: Icons.subway_rounded,
      title: name,
      subtitle: group.codes.join(' · '),
      distance: formatDistance(context, station.distanceMeters),
      trailing: _favoriteButton(group),
      onTap: onTap,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lines.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [for (final l in lines) _LineChip(line: l)],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          // 下一班車放在淡色區塊中，與站名資訊分開。
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
              borderRadius: AppRadius.roundedMd,
            ),
            child: const _NextArrivals(),
          ),
        ],
      ),
    );
  }
}

class _LineChip extends StatelessWidget {
  const _LineChip({required this.line});
  final MetroLine line;

  @override
  Widget build(BuildContext context) {
    final color = metroLineColor(line);
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : Colors.black;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 2, vertical: 3),
      decoration:
          BoxDecoration(color: color, borderRadius: AppRadius.roundedFull),
      child: Text(line.name.resolve(metroLocale(context)),
          style:
              Theme.of(context).textTheme.labelSmall?.copyWith(color: onColor)),
    );
  }
}

/// 下一班車摘要：即時資料優先，其次預定時刻（標示「預定」）；都沒有時顯示「暫無即時資訊」。
class _NextArrivals extends StatelessWidget {
  const _NextArrivals();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MetroStationBoardViewModel>();
    final state = vm.state;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final muted = text.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    if (state.status == ViewState.initial ||
        state.status == ViewState.loading) {
      return const Align(
          alignment: Alignment.centerLeft, child: AppInlineLoading(size: 16));
    }
    final boards = state.data;
    if (boards == null) {
      return Text(
          state.hasError ? l10n.metroBoardLoadFailed : l10n.metroNoLiveInfo,
          style: muted);
    }
    final next = MetroNextArrival.pick(boards, DateTime.now());
    if (next.isEmpty) {
      // 沒有即時／時刻表資料時，若官方有班距資料，顯示「依預定班距」的預估等候（不是到站時間）。
      final headway =
          boards.map((b) => b.headway).whereType<MetroHeadway>().firstOrNull;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.metroNoLiveInfo, style: text.bodyMedium),
          if (headway != null)
            Text(metroHeadwayText(l10n, headway), style: muted),
        ],
      );
    }

    final locale = metroLocale(context);
    final first = next.first;
    final updatedAt =
        (first.updatedAt == null ? null : TaiwanTime.from(first.updatedAt!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final a in next)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(
              children: [
                _SourceTag(live: a.isLive),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.nearbyMetroNextTrain(
                      _direction(context, a, locale),
                      a.isLive
                          ? (a.minutes == 0
                              ? l10n.metroBoardArriving
                              : l10n.metroBoardMinutes(a.minutes!))
                          : '${l10n.metroBoardDepartsAt(_hhmm(a.at!))}（${l10n.metroBoardMinutes(a.minutes!)}）',
                    ),
                    style: text.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        if (updatedAt != null)
          Text(
              first.isLive
                  ? l10n.metroBoardLiveUpdatedAt(_hhmm(updatedAt))
                  : l10n.metroBoardFetchedAt(_hhmm(updatedAt)),
              style: muted),
      ],
    );
  }

  static String _direction(
      BuildContext context, MetroNextArrival a, Locale locale) {
    final dest = a.destination.resolve(locale);
    if (dest.isNotEmpty) return context.l10n.metroBoardTowards(dest);
    return a.headSign;
  }
}

class _SourceTag extends StatelessWidget {
  const _SourceTag({required this.live});
  final bool live;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final bg = live ? cs.primaryContainer : cs.surfaceContainerHighest;
    final fg = live ? cs.onPrimaryContainer : cs.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.roundedSm),
      child: Text(live ? l10n.metroLiveTag : l10n.metroScheduledTag,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg)),
    );
  }
}

/// 點擊卡片後的車站詳情：與捷運頁使用同一個 [MetroStationBoardSection]（完整看板）。
///
/// 上方使用 [AppCustomBar]（與公車站牌詳情一致），左側 X 呼叫 [onClose] 回到捷運清單。
class NearbyMetroStationDetail extends StatelessWidget {
  const NearbyMetroStationDetail(
      {super.key, required this.catalog, required this.station, this.onClose});

  final MetroCatalog catalog;
  final NearbyMetroStation station;

  /// 點擊 X 時呼叫；為 null 時不顯示 X。
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final group = station.group;
    final locale = metroLocale(context);
    final lines = [for (final uid in group.lineUids) catalog.lineByUid[uid]]
        .whereType<MetroLine>()
        .toList();
    final accent = lines.isEmpty ? cs.primary : metroLineColor(lines.first);

    return ChangeNotifierProvider<MetroStationBoardViewModel>(
      key: ValueKey(group.id),
      create: (ctx) => MetroStationBoardViewModel(
        repository: ctx.read<MetroStationBoardRepository>(),
        targets: MetroSystemAdapter.targetsFor(catalog, group),
        lifecycle: ctx.read<LifecycleCoordinator>(),
      )..load(),
      child: Column(
        children: [
          AppCustomBar(
            automaticallyImplyLeading: false,
            backgroundColor: Colors.transparent,
            title: group.name.resolve(locale),
            leading: onClose == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded),
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: onClose,
                  ),
            actions: [_favoriteButton(group)],
          ),
          Expanded(
            child: ListView(
              primary: true,
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
              children: [
                Row(
                  children: [
                    NearbyStationBadge(
                        color: accent, icon: Icons.subway_rounded),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(group.codes.join(' · '),
                          style: text.titleSmall
                              ?.copyWith(color: cs.onSurfaceVariant)),
                    ),
                    NearbyDistancePill(
                        text: context.l10n.metroDistanceFromYou(
                            formatDistance(context, station.distanceMeters))),
                  ],
                ),
                if (lines.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [for (final l in lines) _LineChip(line: l)],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                MetroStationBoardSection(catalog: catalog),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// 捷運實體站的收藏按鈕（與捷運站資訊頁相同）。
Widget _favoriteButton(MetroStationGroup group) => FavoriteStationButton(
      mode: FavoriteStationMode.metro,
      stationId: group.id,
      nameZh: group.name.zh ?? group.name.en ?? '',
      nameEn: group.name.en,
    );

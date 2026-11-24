import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../const/app_design_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/location/distance_format.dart';
import '../../../../core/location/location_messages.dart';
import '../../../../core/location/location_models.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/state/load_state.dart';
import '../../../../core/widgets/app_loading.dart';
import '../model/metro_models.dart';
import '../state/metro_nearby_view_model.dart';
import '../state/metro_provider.dart';
import 'metro_station_sheet.dart';
import 'metro_ui_utils.dart';

/// 「附近」分頁：最近的捷運站與附近其他車站（依 GPS 大圓距離）。
class MetroNearbyTab extends StatefulWidget {
  const MetroNearbyTab({super.key});

  @override
  State<MetroNearbyTab> createState() => _MetroNearbyTabState();
}

class _MetroNearbyTabState extends State<MetroNearbyTab> {
  @override
  void initState() {
    super.initState();
    // 進入分頁時定位一次；不在 build 中定位，避免重建時重複取得 GPS。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<MetroNearbyViewModel>();
      if (vm.state.status == ViewState.initial) {
        vm.locate(context.read<MetroProvider>().catalog);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MetroNearbyViewModel>();
    final catalog = context.select<MetroProvider, MetroCatalog?>((p) => p.catalog);
    final l10n = context.l10n;
    final state = vm.state;

    void relocate() => vm.locate(catalog);

    Widget content;
    if (state.status == ViewState.initial || (state.isLoading && !state.hasData)) {
      content = AppPageLoading(message: l10n.locationLocating);
    } else if (state.hasError && !state.hasData) {
      content = _LocationProblem(status: vm.locationStatus, onRetry: relocate);
    } else if (state.isEmpty) {
      content = AppEmptyState(
        message: l10n.metroNearbyNone,
        icon: Icons.location_searching_rounded,
        action: OutlinedButton.icon(
          onPressed: relocate,
          icon: const Icon(Icons.my_location_rounded),
          label: Text(l10n.metroNearbyRelocate),
        ),
      );
    } else {
      final list = state.data ?? const <NearbyMetroStation>[];
      content = ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(l10n.metroNearbyNearest, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (list.isNotEmpty) _StationCard(item: list.first, catalog: catalog, highlight: true),
          if (list.length > 1) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.metroNearbyOthers, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            for (final item in list.skip(1)) _StationCard(item: item, catalog: catalog),
          ],
        ],
      );
    }

    return Column(
      children: [
        AppRefreshLoading(visible: state.isRefreshing),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: state.isLoading || state.isRefreshing ? null : relocate,
              icon: const Icon(Icons.my_location_rounded),
              label: Text(l10n.metroNearbyRelocate),
            ),
          ),
        ),
        Expanded(child: content),
      ],
    );
  }
}

class _StationCard extends StatelessWidget {
  const _StationCard({required this.item, required this.catalog, this.highlight = false});
  final NearbyMetroStation item;
  final MetroCatalog? catalog;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final locale = metroLocale(context);
    final g = item.group;
    final cs = Theme.of(context).colorScheme;
    final lines = [for (final u in g.lineUids) catalog?.lineByUid[u]].whereType<MetroLine>().toList();
    return Card(
      color: highlight ? cs.primaryContainer : null,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        borderRadius: AppRadius.roundedLg,
        onTap: () => showMetroGroupSheet(context, g.id),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(children: [
            Icon(Icons.subway_rounded, color: highlight ? cs.onPrimaryContainer : cs.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(g.name.resolve(locale), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  for (final l in lines) MetroTag(text: metroLineName(l, locale), color: metroLineColor(l)),
                  if (g.codes.isNotEmpty)
                    Text(g.codes.join(' / '), style: Theme.of(context).textTheme.bodySmall),
                ]),
              ]),
            ),
            Text(formatDistance(context, item.distanceMeters), style: Theme.of(context).textTheme.titleSmall),
            const Icon(Icons.chevron_right_rounded),
          ]),
        ),
      ),
    );
  }
}

/// 定位失敗說明（服務關閉、權限、逾時…），永久拒絕時提供開啟設定。
class _LocationProblem extends StatelessWidget {
  const _LocationProblem({required this.status, required this.onRetry});
  final LocationStatus? status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = locationStatusMessage(context, status) ?? l10n.metroNearbyPrompt;
    final forever = status == LocationStatus.permissionDeniedForever || status == LocationStatus.serviceDisabled;
    return AppLoadingError(
      icon: Icons.location_off_rounded,
      message: message,
      retryLabel: forever ? l10n.locationOpenSettings : l10n.metroNearbyRelocate,
      onRetry: forever
          ? () => context.read<LocationService>().openSettings(app: status == LocationStatus.permissionDeniedForever)
          : onRetry,
    );
  }
}

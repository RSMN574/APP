import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/localization/transit_formatters.dart';
import '../../../../core/state/load_state.dart';
import '../../../../design_system/design_system.dart';
import '../model/mileage_history_filter.dart';
import '../model/mileage_trip.dart';
import '../repositories/mileage_history_repository.dart';
import '../state/mileage_history_provider.dart';
import '../widgets/mileage_trip_tile.dart';

/// 里程歷史查詢：依日期範圍與交通類型查詢過去的紀錄，依月份分組，
/// 可刪除單筆或清除整個查詢結果。
class MileageHistoryPage extends StatefulWidget {
  const MileageHistoryPage({super.key});

  @override
  State<MileageHistoryPage> createState() => _MileageHistoryPageState();
}

class _MileageHistoryPageState extends State<MileageHistoryPage> {
  @override
  void initState() {
    super.initState();
    // 延到第一幀之後查詢，避免在 build 期間 notifyListeners。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<MileageHistoryProvider>().search());
    });
  }

  Future<void> _pickPreset(
      MileageHistoryProvider vm, MileageRangePreset preset) async {
    if (preset != MileageRangePreset.custom) {
      await vm.search(vm.filter.withPreset(preset));
      return;
    }
    final now = vm.now();
    final current = vm.filter;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: current.preset == MileageRangePreset.custom
          ? DateTimeRange(start: current.customStart!, end: current.customEnd!)
          : DateTimeRange(
              start: now.subtract(const Duration(days: 29)), end: now),
    );
    if (picked == null || !mounted) return;
    await vm.search(current.withCustomRange(picked.start, picked.end));
  }

  Future<void> _confirmClear(MileageHistoryProvider vm, int count) async {
    final l10n = context.l10n;
    final confirmed = await showAppDialog(
      context,
      title: l10n.mileageHistoryClearTitle(count),
      message: vm.signedIn
          ? '${l10n.mileageHistoryClearMessage}\n${l10n.mileageHistoryClearCloudNote}'
          : l10n.mileageHistoryClearMessage,
      confirmLabel: l10n.mileageHistoryClear,
      cancelLabel: l10n.commonCancel,
      destructive: true,
      icon: Icons.delete_sweep_rounded,
    );
    if (confirmed != true || !mounted) return;
    try {
      final deleted = await vm.clearMatching();
      if (!mounted) return;
      showAppSnackBar(context,
          message: l10n.mileageHistoryCleared(deleted), tone: AppTone.success);
    } on MileageCloudSyncException {
      if (!mounted) return;
      showAppSnackBar(context,
          message: l10n.mileageHistoryCloudDeleteFailed, tone: AppTone.warning);
    } on Exception {
      if (!mounted) return;
      showAppSnackBar(context,
          message: l10n.mileageHistoryDeleteFailed, tone: AppTone.danger);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = context.watch<MileageHistoryProvider>();
    final state = vm.history;
    final trips = state.data;
    final canClear = !vm.busy &&
        trips != null &&
        trips.isNotEmpty &&
        !state.isLoading &&
        !state.hasError;

    return Scaffold(
      appBar: AppCustomBar(
        title: l10n.mileageHistoryTitle,
        actions: [
          AppIconButton(
            icon: Icons.delete_sweep_rounded,
            tooltip: l10n.mileageHistoryClear,
            onPressed: canClear ? () => _confirmClear(vm, trips.length) : null,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: vm.search,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _FilterBar(
                filter: vm.filter,
                onPreset: (p) => _pickPreset(vm, p),
                onKind: (k) =>
                    vm.search(vm.filter.withKinds(k == null ? {} : {k})),
              ),
            ),
            ..._results(context, vm, state),
          ],
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context, MileageHistoryProvider vm,
      LoadState<List<MileageTrip>> state) {
    final trips = state.data;
    if (state.isLoading || (trips == null && !state.hasError)) {
      return const [
        SliverFillRemaining(hasScrollBody: false, child: AppPageLoading())
      ];
    }
    if (trips == null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppErrorView(error: state.error!, onRetry: vm.search),
        ),
      ];
    }
    final l10n = context.l10n;
    final summary = MileageSummary.of(trips);
    return [
      if (state.hasError)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin, vertical: AppSpacing.sm),
            child: AppErrorView(
                error: state.error!, onRetry: vm.search, compact: true),
          ),
        ),
      if (trips.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyState(
            icon: Icons.history_rounded,
            title: l10n.mileageHistoryEmptyTitle,
            message: l10n.mileageHistoryEmptyMessage,
          ),
        )
      else ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin, AppSpacing.sm, AppSpacing.pageMargin, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.mileageHistorySummary(
                  summary.count,
                  TransitFormat.distance(context, summary.totalKm * 1000),
                ),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ),
        for (final group in MileageMonthGroup.group(trips)) ...[
          SliverToBoxAdapter(
            child: AppSectionHeader(
              title: DateFormat.yMMMM(context.intlLocale).format(group.month),
              trailing: Text(
                TransitFormat.distance(context, group.totalKm * 1000),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AppCard(
              margin:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final t in group.trips)
                    MileageTripTile(
                      key: ValueKey('mileage-history-${t.id}'),
                      trip: t,
                      onTap: vm.busy
                          ? null
                          : () => openMileageTrip(context, vm, t),
                    ),
                ],
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
      ],
    ];
  }
}

/// 日期範圍＋交通類型的篩選列。
class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.filter,
    required this.onPreset,
    required this.onKind,
  });

  final MileageHistoryFilter filter;
  final ValueChanged<MileageRangePreset> onPreset;
  final ValueChanged<MileageKind?> onKind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final custom = filter.preset == MileageRangePreset.custom
        ? l10n.mileageHistoryDateRange(
            TransitFormat.shortDate(context, filter.customStart!),
            TransitFormat.shortDate(context, filter.customEnd!),
          )
        : l10n.mileageHistoryRangeCustom;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppChoiceChipBar<MileageRangePreset>(
            selected: filter.preset,
            onSelected: onPreset,
            options: [
              AppSegment(
                  value: MileageRangePreset.last30Days,
                  label: l10n.mileageHistoryRangeLast30Days),
              AppSegment(
                  value: MileageRangePreset.thisYear,
                  label: l10n.mileageHistoryRangeThisYear),
              AppSegment(
                  value: MileageRangePreset.all,
                  label: l10n.mileageHistoryRangeAll),
              AppSegment(
                  value: MileageRangePreset.custom,
                  label: custom,
                  icon: Icons.date_range_rounded),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppChoiceChipBar<MileageKind?>(
            selected: filter.kinds.length == 1 ? filter.kinds.first : null,
            onSelected: onKind,
            options: [
              AppSegment(value: null, label: l10n.mileageHistoryKindAll),
              for (final k in MileageKind.values)
                AppSegment(value: k, label: k.label(context), icon: k.icon),
            ],
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/localization/transit_formatters.dart';
import '../../../../core/state/load_state.dart';
import '../../../../design_system/design_system.dart';
import '../model/achievement.dart';
import '../model/footprint_overview.dart';
import '../state/footprint_provider.dart';
import '../widgets/achievement_tile.dart';

enum FootprintTab { cities, checkIns, achievements }

/// 「我的足跡」：各縣市打卡進度、打卡清單、成就。
class FootprintPage extends StatefulWidget {
  const FootprintPage({super.key, this.initialTab = FootprintTab.cities});

  final FootprintTab initialTab;

  @override
  State<FootprintPage> createState() => _FootprintPageState();
}

class _FootprintPageState extends State<FootprintPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: FootprintTab.values.length,
    vsync: this,
    initialIndex: widget.initialTab.index,
  );

  @override
  void initState() {
    super.initState();
    // 第一次開頁才讀資料庫；延到第一幀之後，避免在 build 期間 notifyListeners。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<FootprintProvider>();
      if (vm.state.status == ViewState.initial) unawaited(vm.load());
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = context.watch<FootprintProvider>();
    final state = vm.state;
    final data = state.data;

    final Widget body;
    if (data != null) {
      body = TabBarView(
        controller: _tabs,
        children: [
          _CitiesTab(overview: data),
          _CheckInsTab(overview: data),
          _AchievementsTab(overview: data),
        ],
      );
    } else if (state.hasError) {
      body = AppErrorView(error: state.error!, onRetry: vm.load);
    } else {
      body = const AppPageLoading();
    }

    return Scaffold(
      appBar: AppCustomBar(
        title: l10n.footprintTitle,
        actions: [
          AppIconButton(
            icon: Icons.tune_rounded,
            tooltip: l10n.footprintSettings,
            onPressed: () => showAppBottomSheet<void>(
              context,
              builder: (_) => ChangeNotifierProvider<FootprintProvider>.value(
                value: vm,
                child: const FootprintSettingsSheet(),
              ),
            ),
          ),
        ],
        bottom: AppTabBar(
          controller: _tabs,
          tabs: [
            AppTabItem(label: l10n.footprintTabCities, icon: Icons.map_rounded),
            AppTabItem(
                label: l10n.footprintTabCheckIns, icon: Icons.place_rounded),
            AppTabItem(
                label: l10n.footprintTabAchievements,
                icon: Icons.emoji_events_rounded),
          ],
        ),
      ),
      body: body,
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => AppEmptyState(
        icon: Icons.travel_explore_rounded,
        title: context.l10n.footprintEmptyTitle,
        message: context.l10n.footprintEmptyMessage,
      );
}

// ───────────────────────────── 縣市 ─────────────────────────────

class _CitiesTab extends StatelessWidget {
  const _CitiesTab({required this.overview});

  final FootprintOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = context.watch<FootprintProvider>();
    final lang = Localizations.localeOf(context).languageCode;
    final syncError = vm.syncError;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.lg,
            AppSpacing.pageMargin,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: AppMetricTile(
                  icon: Icons.place_rounded,
                  label: l10n.footprintStatDistricts,
                  value: '${overview.districtCount}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppMetricTile(
                  icon: Icons.location_city_rounded,
                  label: l10n.footprintStatCities,
                  value: '${overview.cityCount}',
                  unit: '/22',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppMetricTile(
                  icon: Icons.emoji_events_rounded,
                  tone: AppTone.success,
                  label: l10n.footprintStatAchievements,
                  value: '${overview.unlockedCount}',
                  unit: '/${overview.achievements.length}',
                ),
              ),
            ],
          ),
        ),
        if (syncError != null)
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin, vertical: AppSpacing.sm),
            child: AppErrorView(
              error: syncError,
              message: l10n.footprintSyncFailed,
              compact: true,
              onRetry: vm.syncNow,
            ),
          ),
        if (overview.isEmpty)
          const _Empty()
        else
          for (final c in overview.cities)
            AppCard(
              margin: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin, vertical: AppSpacing.xs),
              onTap: () => showAppBottomSheet<void>(
                context,
                builder: (_) => _CityTownsSheet(city: c),
              ),
              child: AppCapacityBar(
                value: c.visited,
                max: c.total,
                label: c.city.displayName(lang),
                valueLabel: l10n.footprintCityProgress(
                    c.visited, c.total, (c.ratio * 100).round()),
                tone: c.complete ? AppTone.success : AppTone.info,
              ),
            ),
      ],
    );
  }
}

class _CityTownsSheet extends StatelessWidget {
  const _CityTownsSheet({required this.city});

  final CityFootprint city;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final unvisited = city.unvisitedTowns;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin, 0, AppSpacing.pageMargin, AppSpacing.xl),
        children: [
          Text(
              city.city
                  .displayName(Localizations.localeOf(context).languageCode),
              style: text.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppCapacityBar(
            value: city.visited,
            max: city.total,
            label: city.complete
                ? l10n.footprintCityComplete
                : l10n.footprintVisitedTowns,
            valueLabel: l10n.footprintCityProgress(
                city.visited, city.total, (city.ratio * 100).round()),
            tone: city.complete ? AppTone.success : AppTone.info,
          ),
          AppSectionHeader(
              title: l10n.footprintVisitedTowns,
              padding: const EdgeInsets.only(
                  top: AppSpacing.lg, bottom: AppSpacing.sm)),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final t in city.visitedTowns)
                AppBadge(label: t.town, tone: AppTone.success),
            ],
          ),
          if (unvisited.isNotEmpty) ...[
            AppSectionHeader(
                title: l10n.footprintUnvisitedTowns,
                padding: const EdgeInsets.only(
                    top: AppSpacing.lg, bottom: AppSpacing.sm)),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final t in unvisited) AppBadge(label: t, showIcon: false),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────────── 打卡 ─────────────────────────────

class _CheckInsTab extends StatelessWidget {
  const _CheckInsTab({required this.overview});

  final FootprintOverview overview;

  @override
  Widget build(BuildContext context) {
    if (overview.isEmpty) return const _Empty();
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final items = overview.recentCheckIns;
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      itemCount: items.length,
      separatorBuilder: (_, __) => const AppDivider(),
      itemBuilder: (context, i) {
        final c = items[i];
        return AppListTile(
          leadingIcon: Icons.place_rounded,
          title: c.town,
          subtitle: l10n.footprintCheckInSubtitle(
            c.taiwanCity?.displayName(lang) ?? c.city,
            TransitFormat.date(context, c.firstVisitedAt),
            c.visitCount,
          ),
        );
      },
    );
  }
}

// ───────────────────────────── 成就 ─────────────────────────────

class _AchievementsTab extends StatelessWidget {
  const _AchievementsTab({required this.overview});

  final FootprintOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unlocked = <AchievementProgress>[];
    final locked = <AchievementProgress>[];
    for (final a in overview.achievements) {
      (a.unlocked ? unlocked : locked).add(a);
    }
    // 進行中：最接近完成的在前。
    locked.sort((a, b) => b.ratio.compareTo(a.ratio));
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (unlocked.isNotEmpty) ...[
          AppSectionHeader(
            title: l10n.footprintAchievementsUnlocked,
            trailing: AppBadge(
                label: '${unlocked.length}',
                tone: AppTone.success,
                showIcon: false),
          ),
          for (final a in unlocked) AchievementTile(progress: a),
        ],
        if (locked.isNotEmpty) ...[
          AppSectionHeader(
            title: l10n.footprintAchievementsInProgress,
            trailing: AppBadge(label: '${locked.length}', showIcon: false),
          ),
          for (final a in locked) AchievementTile(progress: a),
        ],
      ],
    );
  }
}

// ───────────────────────────── 設定 ─────────────────────────────

/// 足跡設定：自動打卡、雲端同步、清除足跡。
class FootprintSettingsSheet extends StatelessWidget {
  const FootprintSettingsSheet({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final l10n = context.l10n;
    final vm = context.read<FootprintProvider>();
    final ok = await showAppDialog(
      context,
      title: l10n.footprintClearConfirmTitle,
      message: l10n.footprintClearConfirmMessage,
      confirmLabel: l10n.footprintClear,
      destructive: true,
      icon: Icons.delete_forever_rounded,
    );
    if (ok != true || !context.mounted) return;
    try {
      await vm.clear();
      if (!context.mounted) return;
      showAppSnackBar(context,
          message: l10n.footprintCleared, tone: AppTone.success);
    } on Exception {
      if (!context.mounted) return;
      showAppSnackBar(context,
          message: l10n.footprintClearFailed, tone: AppTone.danger);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = context.watch<FootprintProvider>();
    final synced = vm.lastSyncedAt;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        children: [
          AppSectionHeader(
              title: l10n.footprintSettings,
              padding: const EdgeInsets.fromLTRB(AppSpacing.pageMargin, 0,
                  AppSpacing.pageMargin, AppSpacing.sm)),
          AppSwitchTile(
            icon: Icons.my_location_rounded,
            title: l10n.footprintAutoCheckIn,
            subtitle: l10n.footprintAutoCheckInHint,
            value: vm.autoCheckIn,
            onChanged: (v) => unawaited(vm.setAutoCheckIn(v)),
          ),
          AppSwitchTile(
            icon: Icons.cloud_sync_rounded,
            title: l10n.footprintCloudSync,
            subtitle: vm.signedIn
                ? l10n.footprintCloudSyncHint
                : l10n.footprintCloudSyncLoginHint,
            value: vm.signedIn && vm.cloudSync,
            onChanged:
                vm.signedIn ? (v) => unawaited(vm.setCloudSync(v)) : null,
          ),
          if (vm.signedIn && vm.cloudSync)
            AppListTile(
              leadingIcon: Icons.sync_rounded,
              title: vm.syncing ? l10n.footprintSyncing : l10n.footprintSyncNow,
              subtitle: synced == null
                  ? null
                  : l10n.footprintLastSynced(
                      TransitFormat.dateTime(context, synced)),
              onTap: vm.syncing ? null : () => unawaited(vm.syncNow()),
            ),
          if (vm.syncError case final error?)
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin, vertical: AppSpacing.sm),
              child: AppErrorView(
                  error: error,
                  message: l10n.footprintSyncFailed,
                  compact: true,
                  onRetry: vm.syncNow),
            ),
          const AppDivider(),
          AppListTile(
            leadingIcon: Icons.delete_outline_rounded,
            iconTone: AppIconTone.danger,
            title: l10n.footprintClear,
            showChevron: false,
            onTap: vm.clearing ? null : () => _confirmClear(context),
          ),
        ],
      ),
    );
  }
}

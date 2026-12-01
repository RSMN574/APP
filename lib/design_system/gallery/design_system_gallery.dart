import 'package:flutter/material.dart';

import '../../core/transit/arrival_status.dart';
import '../design_system.dart';

/// 設計系統元件展示頁（僅 Debug build 註冊路由 `/debug/design-system`）。
///
/// 開發者工具，不是使用者介面，因此範例文字不進 ARB。
/// 右上角可切換淺色／深色預覽，不影響 App 設定。
class DesignSystemGallery extends StatefulWidget {
  const DesignSystemGallery({super.key});

  @override
  State<DesignSystemGallery> createState() => _DesignSystemGalleryState();
}

class _DesignSystemGalleryState extends State<DesignSystemGallery> {
  bool? _dark;

  @override
  Widget build(BuildContext context) {
    final systemDark = Theme.of(context).brightness == Brightness.dark;
    final dark = _dark ?? systemDark;
    return Theme(
      data: dark ? AppThemes.darkTheme : AppThemes.lightTheme,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppCustomBar(
            title: 'Design System',
            actions: [
              IconButton(
                tooltip: dark ? 'Light preview' : 'Dark preview',
                icon: Icon(
                    dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                onPressed: () => setState(() => _dark = !dark),
              ),
            ],
          ),
          body: const _GalleryBody(),
        ),
      ),
    );
  }
}

class _GalleryBody extends StatefulWidget {
  const _GalleryBody();

  @override
  State<_GalleryBody> createState() => _GalleryBodyState();
}

class _GalleryBodyState extends State<_GalleryBody> {
  String _segment = 'routes';
  String _direction = 'out';
  String _filter = 'all';
  bool _bannerVisible = true;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    const page = EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        const AppSectionHeader(title: 'Tone · Banner'),
        Padding(
          padding: page,
          child: Column(children: [
            if (_bannerVisible)
              AppBanner(
                tone: AppTone.warning,
                title: 'Service notice',
                message: 'Line 307 is detouring near Taipei Main Station.',
                actionLabel: 'Details',
                onAction: () {},
                onDismiss: () => setState(() => _bannerVisible = false),
              ),
            gap,
            const AppBanner(
                tone: AppTone.info, message: 'Showing scheduled times.'),
            gap,
            const AppBanner(
                tone: AppTone.success, message: 'Reminder saved.'),
            gap,
            const AppBanner(
                tone: AppTone.danger, message: 'You are offline.'),
          ]),
        ),
        const AppSectionHeader(title: 'Badge · Route badge · Arrival chip'),
        Padding(
          padding: page,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final t in AppTone.values)
                AppBadge(label: t.name, tone: t),
              const AppRouteBadge(label: '307', color: TransitBrandColors.brandBlue),
              const AppRouteBadge(
                  label: 'THSR', color: TransitBrandColors.thsr, icon: Icons.train_rounded),
              const AppRouteBadge(label: 'BL', color: TransitBrandColors.tra, dense: true),
              const AppRouteBadge(label: 'Y', color: TransitBrandColors.youBike, dense: true),
              const ArrivalChip(status: ArrivalStatus.arriving, label: 'Arriving'),
              const ArrivalChip(status: ArrivalStatus.minutes, label: '5 min'),
              const ArrivalChip(status: ArrivalStatus.scheduled, label: '14:30'),
              const ArrivalChip(status: ArrivalStatus.abnormal, label: 'No stop'),
            ],
          ),
        ),
        const AppSectionHeader(title: 'Segmented control · Choice chips'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: AppSegmentedControl<String>(
            segments: const [
              AppSegment(value: 'routes', label: 'Saved routes', icon: Icons.favorite_rounded),
              AppSegment(value: 'stops', label: 'Saved stops', icon: Icons.place_rounded),
              AppSegment(value: 'shuttle', label: 'Shuttle', icon: Icons.airport_shuttle_rounded),
            ],
            selected: _segment,
            onChanged: (v) => setState(() => _segment = v),
          ),
        ),
        gap,
        Padding(
          padding: page,
          child: AppSegmentedControl<String>(
            compact: true,
            segments: const [
              AppSegment(value: 'out', label: 'Outbound'),
              AppSegment(value: 'back', label: 'Inbound'),
            ],
            selected: _direction,
            onChanged: (v) => setState(() => _direction = v),
          ),
        ),
        gap,
        AppChoiceChipBar<String>(
          options: const [
            AppSegment(value: 'all', label: 'All'),
            AppSegment(value: 'city', label: 'City bus', icon: Icons.directions_bus_rounded),
            AppSegment(value: 'inter', label: 'Intercity', icon: Icons.route_rounded),
            AppSegment(value: 'night', label: 'Night', icon: Icons.nightlight_round),
          ],
          selected: _filter,
          onSelected: (v) => setState(() => _filter = v),
        ),
        const AppSectionHeader(title: 'Search · List tile'),
        Padding(
          padding: page,
          child: AppSearchField(controller: _search, hintText: 'Search stops'),
        ),
        gap,
        AppListTile(
          leadingIcon: Icons.directions_bus_rounded,
          title: 'Taipei Main Station',
          subtitle: '12 routes · 120 m',
          onTap: () {},
        ),
        AppListTile(
          leadingIcon: Icons.language_rounded,
          iconTone: AppIconTone.muted,
          title: 'Language',
          selected: true,
          onTap: () {},
        ),
        AppListTile(
          leadingIcon: Icons.notifications_rounded,
          iconTone: AppIconTone.tertiary,
          title: 'Arrival reminders',
          trailing: Switch(value: true, onChanged: (_) {}),
        ),
        const AppSectionHeader(title: 'Info card · Metric · Capacity'),
        const Padding(
          padding: page,
          child: AppInfoCard(
            icon: Icons.pedal_bike_rounded,
            title: 'YouBike · City Hall',
            subtitle: 'Updated 1 min ago',
            action: AppBadge(label: 'Live', tone: AppTone.success),
            child: Column(children: [
              Row(children: [
                Expanded(
                  child: AppMetricTile(
                      value: '12', unit: 'bikes', label: 'Available',
                      icon: Icons.pedal_bike_rounded, tone: AppTone.success),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppMetricTile(
                      value: '3', unit: 'docks', label: 'Return',
                      icon: Icons.local_parking_rounded, tone: AppTone.warning),
                ),
              ]),
              gap,
              AppCapacityBar(value: 12, max: 40, label: 'Bikes'),
              gap,
              AppCapacityBar(value: 2, max: 40, label: 'Empty docks'),
              gap,
              AppCapacityBar(
                  value: 85, max: 100, label: 'Carriage crowding',
                  valueLabel: '85%', lowIsGood: true),
              Divider(height: AppSpacing.xl),
              AppKeyValueRow(
                  icon: Icons.schedule_rounded, label: 'Hours', value: '24 h'),
              AppKeyValueRow(
                  icon: Icons.payments_rounded, label: 'Fare', value: 'NT\$5 / 30 min'),
            ]),
          ),
        ),
        const AppSectionHeader(title: 'Timeline'),
        const AppTimelineTile(
          title: 'Zhongxiao Xinsheng', state: AppTimelineState.passed, isFirst: true),
        const AppTimelineTile(
          title: 'Shandao Temple',
          subtitle: 'Exit 5',
          state: AppTimelineState.current,
          currentSemanticsLabel: 'Current stop: Shandao Temple',
          trailing: ArrivalChip(status: ArrivalStatus.arriving, label: 'Arriving'),
        ),
        const AppTimelineTile(
          title: 'Taipei Main Station',
          trailing: ArrivalChip(status: ArrivalStatus.minutes, label: '4 min'),
          isLast: true,
        ),
        const AppSectionHeader(title: 'Feedback · Dialog · Sheet'),
        Padding(
          padding: page,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton(
                onPressed: () => showAppSnackBar(context,
                    message: 'Added to favourites', tone: AppTone.success,
                    actionLabel: 'Undo', onAction: () {}),
                child: const Text('Snackbar'),
              ),
              OutlinedButton(
                onPressed: () => showAppDialog(context,
                    title: 'Delete favourite?',
                    message: 'This cannot be undone.',
                    confirmLabel: 'Delete',
                    destructive: true),
                child: const Text('Dialog'),
              ),
              TextButton(
                onPressed: () => showAppBottomSheet<void>(context,
                    builder: (_) => const Padding(
                          padding: EdgeInsets.all(AppSpacing.xl),
                          child: AppEmptyState(
                              title: 'No saved stops',
                              message: 'Tap the heart on a stop to save it.'),
                        )),
                child: const Text('Bottom sheet'),
              ),
            ],
          ),
        ),
        const AppSectionHeader(title: 'States'),
        const SizedBox(
          height: 280,
          child: AppEmptyState(
              icon: Icons.search_off_rounded,
              title: 'No results',
              message: 'Try another stop name.'),
        ),
      ],
    );
  }
}

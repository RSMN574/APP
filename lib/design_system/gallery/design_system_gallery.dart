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
            const AppBanner(tone: AppTone.success, message: 'Reminder saved.'),
            gap,
            const AppBanner(tone: AppTone.danger, message: 'You are offline.'),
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
              for (final t in AppTone.values) AppBadge(label: t.name, tone: t),
              const AppRouteBadge(
                  label: '307', color: TransitBrandColors.brandBlue),
              const AppRouteBadge(
                  label: 'THSR',
                  color: TransitBrandColors.thsr,
                  icon: Icons.train_rounded),
              const AppRouteBadge(
                  label: 'BL', color: TransitBrandColors.tra, dense: true),
              const AppRouteBadge(
                  label: 'Y', color: TransitBrandColors.youBike, dense: true),
              const ArrivalChip(
                  status: ArrivalStatus.arriving, label: 'Arriving'),
              const ArrivalChip(status: ArrivalStatus.minutes, label: '5 min'),
              const ArrivalChip(
                  status: ArrivalStatus.scheduled, label: '14:30'),
              const ArrivalChip(
                  status: ArrivalStatus.abnormal, label: 'No stop'),
            ],
          ),
        ),
        const AppSectionHeader(title: 'Segmented control · Choice chips'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: AppSegmentedControl<String>(
            segments: const [
              AppSegment(
                  value: 'routes',
                  label: 'Saved routes',
                  icon: Icons.favorite_rounded),
              AppSegment(
                  value: 'stops',
                  label: 'Saved stops',
                  icon: Icons.place_rounded),
              AppSegment(
                  value: 'shuttle',
                  label: 'Shuttle',
                  icon: Icons.airport_shuttle_rounded),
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
            AppSegment(
                value: 'city',
                label: 'City bus',
                icon: Icons.directions_bus_rounded),
            AppSegment(
                value: 'inter', label: 'Intercity', icon: Icons.route_rounded),
            AppSegment(
                value: 'night', label: 'Night', icon: Icons.nightlight_round),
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
                      value: '12',
                      unit: 'bikes',
                      label: 'Available',
                      icon: Icons.pedal_bike_rounded,
                      tone: AppTone.success),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppMetricTile(
                      value: '3',
                      unit: 'docks',
                      label: 'Return',
                      icon: Icons.local_parking_rounded,
                      tone: AppTone.warning),
                ),
              ]),
              gap,
              AppCapacityBar(value: 12, max: 40, label: 'Bikes'),
              gap,
              AppCapacityBar(value: 2, max: 40, label: 'Empty docks'),
              gap,
              AppCapacityBar(
                  value: 85,
                  max: 100,
                  label: 'Carriage crowding',
                  valueLabel: '85%',
                  lowIsGood: true),
              Divider(height: AppSpacing.xl),
              AppKeyValueRow(
                  icon: Icons.schedule_rounded, label: 'Hours', value: '24 h'),
              AppKeyValueRow(
                  icon: Icons.payments_rounded,
                  label: 'Fare',
                  value: 'NT\$5 / 30 min'),
            ]),
          ),
        ),
        const AppSectionHeader(title: 'Timeline'),
        const AppTimelineTile(
            title: 'Zhongxiao Xinsheng',
            state: AppTimelineState.passed,
            isFirst: true),
        const AppTimelineTile(
          title: 'Shandao Temple',
          subtitle: 'Exit 5',
          state: AppTimelineState.current,
          currentSemanticsLabel: 'Current stop: Shandao Temple',
          trailing:
              ArrivalChip(status: ArrivalStatus.arriving, label: 'Arriving'),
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
                    message: 'Added to favourites',
                    tone: AppTone.success,
                    actionLabel: 'Undo',
                    onAction: () {}),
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
        const _ProposalSections(),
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

/// 提案部件 v3（第三十批）：按鈕與表單、導覽、交通專用、回饋與其他。
class _ProposalSections extends StatefulWidget {
  const _ProposalSections();

  @override
  State<_ProposalSections> createState() => _ProposalSectionsState();
}

class _ProposalSectionsState extends State<_ProposalSections> {
  bool _switch = true;
  bool _check = false;
  String _radio = 'fastest';
  int _tickets = 1;
  int _nav = 0;
  int _page = 1;
  bool _favorite = false;
  bool _toast = true;
  int _step = 1;
  AppTimeMode _mode = AppTimeMode.depart;
  DateTime _when = DateTime(2026, 12, 8, 8, 30);

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    const page = EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── 按鈕與表單 ─────────────────────────────────────
        const AppSectionHeader(title: 'Buttons'),
        Padding(
          padding: page,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(
                  label: 'Plan trip',
                  icon: Icons.route_rounded,
                  onPressed: () {}),
              AppButton(
                  label: 'Remind me',
                  variant: AppButtonVariant.tonal,
                  onPressed: () {}),
              AppButton(
                  label: 'Details',
                  variant: AppButtonVariant.outlined,
                  onPressed: () {}),
              AppButton(
                  label: 'Skip',
                  variant: AppButtonVariant.text,
                  onPressed: () {}),
              AppButton(
                  label: 'Delete',
                  variant: AppButtonVariant.danger,
                  icon: Icons.delete_rounded,
                  onPressed: () {}),
              const AppButton(label: 'Saving', loading: true, onPressed: null),
              AppIconButton(
                  icon: Icons.refresh_rounded,
                  tooltip: 'Refresh',
                  onPressed: () {}),
              AppIconButton(
                  icon: Icons.notifications_none_rounded,
                  selectedIcon: Icons.notifications_active_rounded,
                  tooltip: 'Reminder',
                  variant: AppIconButtonVariant.tonal,
                  isSelected: _switch,
                  onPressed: () => setState(() => _switch = !_switch)),
              AppIconButton(
                  icon: Icons.swap_vert_rounded,
                  tooltip: 'Swap',
                  variant: AppIconButtonVariant.outlined,
                  onPressed: () {}),
              AppIconButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Locate',
                  variant: AppIconButtonVariant.filled,
                  onPressed: () {}),
            ],
          ),
        ),
        gap,
        Padding(
          padding: page,
          child: AppButton(label: 'Buy ticket', expand: true, onPressed: () {}),
        ),
        const AppSectionHeader(title: 'Form controls'),
        const Padding(
          padding: page,
          child: Column(children: [
            AppTextField(
                label: 'Email',
                hint: 'name@example.com',
                prefixIcon: Icons.mail_rounded),
            gap,
            AppTextField(
                label: 'Password',
                obscureText: true,
                helperText: 'At least 8 characters'),
            gap,
            AppTextField(
                label: 'Train number',
                errorText: 'Enter a 1–4 digit train number'),
          ]),
        ),
        AppSwitchTile(
          icon: Icons.notifications_rounded,
          title: 'Arrival reminders',
          subtitle: 'Notify me 3 minutes before the bus arrives',
          value: _switch,
          onChanged: (v) => setState(() => _switch = v),
        ),
        AppCheckboxTile(
          title: 'Wheelchair accessible only',
          value: _check,
          onChanged: (v) => setState(() => _check = v),
        ),
        AppRadioGroup<String>(
          value: _radio,
          onChanged: (v) => setState(() => _radio = v),
          options: const [
            AppRadioOption(
                value: 'fastest', label: 'Fastest', icon: Icons.bolt_rounded),
            AppRadioOption(
                value: 'fewest',
                label: 'Fewest transfers',
                subtitle: 'May take longer'),
            AppRadioOption(
                value: 'walk', label: 'Least walking', enabled: false),
          ],
        ),
        Padding(
          padding: page,
          child: AppQuantityStepper(
            label: 'Adult tickets',
            value: _tickets,
            min: 0,
            max: 6,
            onChanged: (v) => setState(() => _tickets = v),
          ),
        ),
        // ── 導覽 ───────────────────────────────────────────
        const AppSectionHeader(title: 'Navigation'),
        AppNavigationBar(
          selectedIndex: _nav,
          onSelected: (i) => setState(() => _nav = i),
          items: const [
            AppNavigationItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'Home'),
            AppNavigationItem(
                icon: Icons.near_me_outlined,
                selectedIcon: Icons.near_me_rounded,
                label: 'Nearby'),
            AppNavigationItem(
                icon: Icons.notifications_none_rounded,
                selectedIcon: Icons.notifications_rounded,
                label: 'Alerts',
                badgeCount: 3),
            AppNavigationItem(
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                label: 'Profile'),
          ],
        ),
        gap,
        const DefaultTabController(
          length: 3,
          child: AppTabBar(tabs: [
            AppTabItem(label: 'Routes', icon: Icons.route_rounded),
            AppTabItem(label: 'Stops', icon: Icons.place_rounded),
            AppTabItem(label: 'Map', icon: Icons.map_rounded),
          ]),
        ),
        gap,
        Padding(
          padding: page,
          child: AppTransportGrid(entries: [
            AppTransportEntry(
                label: 'Bus', operator: AppTransitOperator.bus, onTap: () {}),
            AppTransportEntry(
                label: 'Metro',
                operator: AppTransitOperator.metro,
                onTap: () {}),
            AppTransportEntry(
                label: 'Railway',
                operator: AppTransitOperator.tra,
                onTap: () {}),
            AppTransportEntry(
                label: 'High Speed Rail',
                operator: AppTransitOperator.thsr,
                onTap: () {}),
            AppTransportEntry(
                label: 'YouBike',
                operator: AppTransitOperator.youbike,
                onTap: () {}),
            AppTransportEntry(
                label: 'Parking',
                icon: Icons.local_parking_rounded,
                onTap: () {}),
          ]),
        ),
        Center(
          child: AppPageIndicator(
            count: 4,
            index: _page,
            onSelected: (i) => setState(() => _page = i),
          ),
        ),
        // ── 交通專用 ───────────────────────────────────────
        const AppSectionHeader(title: 'Transit'),
        Padding(
          padding: page,
          child: Column(children: [
            AppStopCard(
              name: 'Taipei Main Station',
              subtitle: 'To City Hall',
              distanceLabel: '120 m',
              trailing: AppFavoriteButton(
                isFavorite: _favorite,
                onChanged: (v) => setState(() => _favorite = v),
              ),
              onTap: () {},
              arrivals: const [
                AppStopArrival(
                    route: '307',
                    destination: 'Banqiao',
                    status: ArrivalStatus.arriving,
                    label: 'Arriving'),
                AppStopArrival(
                    route: '262',
                    destination: 'Zhonghe',
                    status: ArrivalStatus.minutes,
                    label: '5 min'),
                AppStopArrival(
                    route: 'R30',
                    destination: 'Neihu',
                    status: ArrivalStatus.scheduled,
                    label: '14:30'),
              ],
            ),
            gap,
            AppRouteCard(
              route: 'BL',
              operator: AppTransitOperator.metro,
              origin: 'Dingpu',
              destination: 'Nangang Exhibition Center',
              subtitle: 'Every 4–8 min',
              badges: const [AppBadge(label: 'Detour', tone: AppTone.warning)],
              onTap: () {},
            ),
            gap,
            AppTripSummary(
              departTime: '08:12',
              arriveTime: '09:17',
              durationMinutes: 65,
              fare: 'NT\$45',
              note: 'Last train',
              legs: [
                const AppTripLeg(
                    operator: AppTransitOperator.bus, label: '307'),
                AppTripLeg(
                    operator: AppTransitOperator.metro,
                    label: 'R',
                    lineColor: TransitBrandColors.categorical[4]),
                const AppTripLeg(operator: AppTransitOperator.youbike),
              ],
              onTap: () {},
            ),
          ]),
        ),
        gap,
        AppDepartureRow(
            time: '08:12',
            destination: 'Hualien',
            trainLabel: 'Tze-Chiang 408',
            platform: '2A',
            delayMinutes: 0,
            onTap: () {}),
        const AppDivider(indent: AppSpacing.pageMargin),
        const AppDepartureRow(
            time: '08:20',
            destination: 'Zuoying',
            trainLabel: '0123',
            operator: AppTransitOperator.thsr,
            platform: '1',
            delayMinutes: 12),
        const AppDivider(indent: AppSpacing.pageMargin),
        const AppDepartureRow(
            time: '08:31',
            destination: 'Keelung',
            trainLabel: 'Local 1215',
            cancelled: true),
        gap,
        Padding(
          padding: page,
          child: Column(children: [
            const AppTicketCard(
              operator: AppTransitOperator.thsr,
              title: 'THSR 0123',
              date: 'Dec 8',
              origin: 'Taipei',
              destination: 'Zuoying',
              departTime: '08:20',
              arriveTime: '09:55',
              car: '6',
              seat: '12A',
              badges: [
                AppBadge(label: 'Adult', tone: AppTone.info, showIcon: false)
              ],
            ),
            gap,
            AppYouBikeStationCard(
              name: 'Taipei City Hall Bus Station',
              availableBikes: 2,
              availableDocks: 18,
              electricBikes: 1,
              distanceLabel: '80 m',
              updatedLabel: 'Updated 1 min ago',
              onTap: () {},
            ),
          ]),
        ),
        gap,
        Padding(
          padding: page,
          child: Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              const AppStationMarker(
                  operator: AppTransitOperator.bus, label: 'City Hall'),
              const AppStationMarker(
                  operator: AppTransitOperator.metro,
                  label: 'Taipei 101',
                  selected: true),
              const AppStationMarker(
                  operator: AppTransitOperator.youbike, count: 12),
              AppStationMarker(
                  operator: AppTransitOperator.metro,
                  lineColor: TransitBrandColors.categorical[4]),
            ],
          ),
        ),
        gap,
        if (_toast)
          Padding(
            padding: page,
            child: Align(
              child: AppMapToast(
                message: 'Auto refresh paused',
                icon: Icons.pause_circle_rounded,
                actionLabel: 'Resume',
                onAction: () {},
                onDismiss: () => setState(() => _toast = false),
              ),
            ),
          ),
        // ── 回饋與其他 ─────────────────────────────────────
        const AppSectionHeader(title: 'Tooltip · Divider · Avatar'),
        Padding(
          padding: page,
          child: Row(children: [
            const AppAvatar(name: '王小明'),
            const SizedBox(width: AppSpacing.sm),
            const AppAvatar(name: 'Jane Doe'),
            const SizedBox(width: AppSpacing.sm),
            const AppAvatar(size: AppSizes.iconContainerSmall),
            const Spacer(),
            AppTooltip(
              message: 'Times are estimates from live GPS data.',
              child: Icon(Icons.help_outline_rounded,
                  color: context.appColors.textSecondary),
            ),
          ]),
        ),
        gap,
        const AppDivider(label: 'or'),
        gap,
        const AppDivider(
            dashed: true,
            indent: AppSpacing.pageMargin,
            endIndent: AppSpacing.pageMargin),
        const AppSectionHeader(title: 'Progress steps'),
        Padding(
          padding: page,
          child: AppProgressSteps(
            steps: const ['Train', 'Seats', 'Passengers', 'Pay'],
            current: _step,
          ),
        ),
        Padding(
          padding: page,
          child: Row(children: [
            AppButton(
                label: 'Back',
                variant: AppButtonVariant.text,
                onPressed: _step > 0 ? () => setState(() => _step--) : null),
            const Spacer(),
            AppButton(
                label: 'Next',
                variant: AppButtonVariant.tonal,
                onPressed: _step < 4 ? () => setState(() => _step++) : null),
          ]),
        ),
        const AppSectionHeader(title: 'Expansion · Date time'),
        const AppExpansionTile(
          leadingIcon: Icons.payments_rounded,
          title: 'Fare details',
          subtitle: 'Adult · EasyCard',
          children: [
            AppKeyValueRow(label: 'Base fare', value: 'NT\$15'),
            AppKeyValueRow(label: 'Transfer discount', value: '−NT\$8'),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: AppDateTimeBar(
            value: _when,
            onChanged: (v) => setState(() => _when = v),
            mode: _mode,
            onModeChanged: (m) => setState(() => _mode = m),
          ),
        ),
        const AppSectionHeader(title: 'Grouped list'),
        AppGroupedList(
          scrollable: false,
          padding: EdgeInsets.zero,
          sections: [
            AppListSection(
              header: 'Display',
              footer: 'Applies to maps and timetables.',
              children: [
                AppListTile(
                    leadingIcon: Icons.dark_mode_rounded,
                    title: 'Theme',
                    subtitle: 'System',
                    onTap: () {}),
                AppSwitchTile(
                  icon: Icons.text_increase_rounded,
                  title: 'Large arrival times',
                  value: _check,
                  onChanged: (v) => setState(() => _check = v),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

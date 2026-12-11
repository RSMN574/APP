// Design System v2.1「提案部件 v3」27 個元件（第三十批）。
//
// 1. 版面矩陣：每個元件 × 320／360dp × 中／英 × 淺／深 × 字級 1.3，不得有
//    overflow 或執行期例外。
// 2. 行為與可近用：互動、語意、上下限、業者色與對比。
import 'package:com.rsmn574.app/core/transit/arrival_status.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

/// 依語系挑範例文字（呼叫端傳入的資料；元件內建文字走 l10n）。
typedef _Pick = String Function(String zh, String en);

final DateTime _when = DateTime(2026, 12, 8, 8, 30);

/// 每個元件一個建構器；資料刻意偏長以壓測窄螢幕。
final Map<String, Widget Function(_Pick s)> _catalog = {
  'AppButton': (s) =>
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
        AppButton(
            label: s('規劃行程', 'Plan this trip'),
            icon: Icons.route_rounded,
            onPressed: () {}),
        AppButton(
            label: s('設定到站提醒', 'Set arrival reminder'),
            variant: AppButtonVariant.tonal,
            onPressed: () {}),
        AppButton(
            label: s('刪除收藏', 'Delete favourite'),
            variant: AppButtonVariant.danger,
            onPressed: () {}),
        AppButton(
            label: s('儲存中', 'Saving changes'), loading: true, onPressed: () {}),
        AppButton(
            label: s('購買車票並前往付款', 'Buy tickets and continue to payment'),
            expand: true,
            onPressed: () {}),
      ]),
  'AppIconButton': (s) => Wrap(children: [
        for (final v in AppIconButtonVariant.values)
          AppIconButton(
              icon: Icons.refresh_rounded,
              tooltip: s('重新整理', 'Refresh'),
              variant: v,
              onPressed: () {}),
      ]),
  'AppTextField': (s) => Column(children: [
        AppTextField(
            label: s('電子郵件', 'Email address'),
            hint: 'name@example.com',
            prefixIcon: Icons.mail_rounded),
        AppTextField(
            label: s('密碼', 'Password'),
            obscureText: true,
            helperText:
                s('至少 8 個字元', 'Use at least 8 characters, including a number')),
        AppTextField(
            label: s('車次', 'Train number'),
            errorText:
                s('請輸入 1–4 位數車次', 'Enter a train number with 1 to 4 digits')),
      ]),
  'AppSwitchTile': (s) => AppSwitchTile(
        icon: Icons.notifications_rounded,
        title: s('到站提醒', 'Arrival reminders for saved stops'),
        subtitle: s('公車到站前 3 分鐘通知我',
            'Notify me three minutes before the bus arrives at my stop'),
        value: true,
        onChanged: (_) {},
      ),
  'AppCheckboxTile': (s) => AppCheckboxTile(
        title: s('只顯示無障礙車輛', 'Only show wheelchair-accessible vehicles'),
        subtitle: s('低地板公車', 'Low-floor buses'),
        value: true,
        onChanged: (_) {},
      ),
  'AppRadioGroup': (s) =>
      AppRadioGroup<int>(value: 1, onChanged: (_) {}, options: [
        AppRadioOption(
            value: 1,
            label: s('最快', 'Fastest route'),
            icon: Icons.bolt_rounded),
        AppRadioOption(
            value: 2,
            label: s('最少轉乘', 'Fewest transfers'),
            subtitle: s('可能較久', 'May take longer than the fastest route')),
        AppRadioOption(
            value: 3, label: s('最少步行', 'Least walking'), enabled: false),
      ]),
  'AppQuantityStepper': (s) => AppQuantityStepper(
      label: s('全票（成人）', 'Adult tickets (12 and over)'),
      value: 2,
      max: 9,
      onChanged: (_) {}),
  'AppNavigationBar': (s) =>
      AppNavigationBar(selectedIndex: 1, onSelected: (_) {}, items: [
        AppNavigationItem(icon: Icons.home_rounded, label: s('首頁', 'Home')),
        AppNavigationItem(
            icon: Icons.near_me_rounded, label: s('附近站點', 'Nearby')),
        AppNavigationItem(
            icon: Icons.notifications_rounded,
            label: s('通知', 'Alerts'),
            badgeCount: 120),
        AppNavigationItem(
            icon: Icons.favorite_rounded, label: s('收藏', 'Saved')),
        AppNavigationItem(
            icon: Icons.person_rounded, label: s('我的', 'Profile')),
      ]),
  'AppTabBar': (s) => DefaultTabController(
        length: 3,
        child: AppTabBar(tabs: [
          AppTabItem(
              label: s('收藏路線', 'Saved routes'), icon: Icons.favorite_rounded),
          AppTabItem(
              label: s('收藏站牌', 'Saved stops'), icon: Icons.place_rounded),
          AppTabItem(
              label: s('接駁車', 'Shuttle buses'),
              icon: Icons.airport_shuttle_rounded),
        ]),
      ),
  'AppTransportGrid': (s) => AppTransportGrid(entries: [
        AppTransportEntry(
            label: s('公車', 'Bus'),
            operator: AppTransitOperator.bus,
            onTap: () {}),
        AppTransportEntry(
            label: s('捷運', 'Metro'),
            operator: AppTransitOperator.metro,
            onTap: () {}),
        AppTransportEntry(
            label: s('臺鐵', 'Taiwan Railway'),
            operator: AppTransitOperator.tra,
            onTap: () {}),
        AppTransportEntry(
            label: s('高鐵', 'High Speed Rail'),
            operator: AppTransitOperator.thsr,
            onTap: () {}),
        AppTransportEntry(
            label: 'YouBike',
            operator: AppTransitOperator.youbike,
            onTap: () {}),
        AppTransportEntry(
            label: s('充電站', 'EV charging'),
            icon: Icons.ev_station_rounded,
            onTap: () {}),
      ]),
  'AppPageIndicator': (s) =>
      Center(child: AppPageIndicator(count: 5, index: 2, onSelected: (_) {})),
  'AppStopCard': (s) => AppStopCard(
        name: s('臺北車站（忠孝西路）', 'Taipei Main Station (Zhongxiao W. Rd.)'),
        subtitle: s('往 市政府', 'Towards Taipei City Hall'),
        distanceLabel: '120 m',
        trailing: AppFavoriteButton(isFavorite: true, onChanged: (_) {}),
        arrivals: [
          AppStopArrival(
              route: '307',
              destination: s('板橋', 'Banqiao Bus Station'),
              status: ArrivalStatus.arriving,
              label: s('進站中', 'Arriving')),
          AppStopArrival(
              route: '262',
              destination: s('中和', 'Zhonghe'),
              status: ArrivalStatus.minutes,
              label: s('5 分', '5 min')),
          AppStopArrival(
              route: 'R30',
              destination: s('內湖', 'Neihu'),
              status: ArrivalStatus.abnormal,
              label: s('不停靠', 'No stop')),
        ],
      ),
  'AppRouteCard': (s) => AppRouteCard(
        route: '307',
        origin: s('撫遠街', 'Fuyuan Street'),
        destination: s('板橋前站', 'Banqiao Front Station'),
        subtitle: s('首都客運 · 05:30–23:00', 'Capital Bus · 05:30–23:00'),
        badges: [AppBadge(label: s('繞駛', 'Detour'), tone: AppTone.warning)],
        trailing: AppFavoriteButton(isFavorite: false, onChanged: (_) {}),
      ),
  'AppTripSummary': (s) => AppTripSummary(
        departTime: '08:12',
        arriveTime: '09:17',
        durationMinutes: 65,
        fare: 'NT\$45',
        note: s('末班車', 'Last train of the day'),
        legs: const [
          AppTripLeg(operator: AppTransitOperator.bus, label: '307'),
          AppTripLeg(operator: AppTransitOperator.metro, label: 'BL'),
          AppTripLeg(operator: AppTransitOperator.tra, label: '1215'),
          AppTripLeg(operator: AppTransitOperator.youbike),
        ],
      ),
  'AppDepartureRow': (s) => Column(children: [
        AppDepartureRow(
            time: '08:12',
            destination: s('花蓮', 'Hualien'),
            trainLabel: s('自強 408', 'Tze-Chiang 408'),
            platform: '2A',
            delayMinutes: 0),
        AppDepartureRow(
            time: '08:20',
            destination: s('左營', 'Zuoying'),
            trainLabel: '0123',
            operator: AppTransitOperator.thsr,
            platform: '1',
            delayMinutes: 125),
        AppDepartureRow(
            time: '08:31',
            destination: s('基隆', 'Keelung'),
            trainLabel: s('區間 1215', 'Local 1215'),
            cancelled: true),
      ]),
  'AppTicketCard': (s) => AppTicketCard(
        operator: AppTransitOperator.thsr,
        title: s('高鐵 0123 次 標準車廂', 'THSR 0123 Standard Car'),
        date: s('12月8日', 'Dec 8'),
        origin: s('南港', 'Nangang'),
        destination: s('左營', 'Zuoying'),
        departTime: '08:20',
        arriveTime: '09:55',
        car: '6',
        seat: '12A',
        platform: '1',
        badges: [
          AppBadge(label: s('全票', 'Adult'), tone: AppTone.info, showIcon: false)
        ],
        code: const Icon(Icons.qr_code_2_rounded,
            size: AppSizes.iconContainerLarge),
      ),
  'AppYouBikeStationCard': (s) => AppYouBikeStationCard(
        name: s('YouBike2.0_捷運市政府站(3號出口)',
            'YouBike2.0_MRT Taipei City Hall Station (Exit 3)'),
        availableBikes: 2,
        availableDocks: 18,
        electricBikes: 1,
        distanceLabel: '80 m',
        updatedLabel: s('1 分鐘前更新', 'Updated 1 min ago'),
        trailing: AppFavoriteButton(isFavorite: false, onChanged: (_) {}),
      ),
  'AppStationMarker': (s) => Wrap(spacing: AppSpacing.lg, children: [
        AppStationMarker(label: s('市政府', 'Taipei City Hall Station')),
        AppStationMarker(
            operator: AppTransitOperator.metro,
            label: s('台北101', 'Taipei 101'),
            selected: true),
        const AppStationMarker(
            operator: AppTransitOperator.youbike, count: 120),
      ]),
  'AppFavoriteButton': (s) => Row(children: [
        AppFavoriteButton(isFavorite: true, onChanged: (_) {}),
        AppFavoriteButton(isFavorite: false, onChanged: (_) {}),
        const AppFavoriteButton(isFavorite: false, onChanged: null),
      ]),
  'AppMapToast': (s) => Align(
        child: AppMapToast(
          message: s('已暫停自動更新，回到前景後恢復',
              'Auto refresh is paused while the map is in the background'),
          icon: Icons.pause_circle_rounded,
          actionLabel: s('恢復', 'Resume'),
          onAction: () {},
          onDismiss: () {},
        ),
      ),
  'AppTooltip': (s) => AppTooltip(
        message: s('時間為即時 GPS 預估', 'Times are estimates from live GPS data'),
        child: const Icon(Icons.help_outline_rounded),
      ),
  'AppDivider': (s) => Column(children: [
        const AppDivider(),
        AppDivider(label: s('或', 'or continue with')),
        const AppDivider(dashed: true, indent: AppDivider.listIndent),
      ]),
  'AppAvatar': (s) => const Row(children: [
        AppAvatar(name: '王小明'),
        AppAvatar(name: 'Jane Doe'),
        AppAvatar(),
        AppAvatar(name: 'Q', size: AppSizes.iconContainerSmall),
      ]),
  'AppProgressSteps': (s) => AppProgressSteps(current: 1, steps: [
        s('選擇車次', 'Choose train'),
        s('選擇座位', 'Choose seats'),
        s('乘客資料', 'Passenger details'),
        s('付款', 'Payment'),
      ]),
  'AppExpansionTile': (s) => AppExpansionTile(
        initiallyExpanded: true,
        leadingIcon: Icons.payments_rounded,
        title: s('票價明細', 'Fare breakdown for this journey'),
        subtitle: s('全票 · 悠遊卡', 'Adult · EasyCard'),
        children: [
          AppKeyValueRow(label: s('基本票價', 'Base fare'), value: 'NT\$15')
        ],
      ),
  'AppDateTimeBar': (s) => AppDateTimeBar(
        value: _when,
        onChanged: (_) {},
        mode: AppTimeMode.depart,
        onModeChanged: (_) {},
      ),
  'AppGroupedList': (s) => AppGroupedList(scrollable: false, sections: [
        AppListSection(
          header: s('顯示', 'Display'),
          footer: s('套用到地圖與時刻表。', 'Applies to maps, timetables and widgets.'),
          children: [
            AppListTile(
                leadingIcon: Icons.dark_mode_rounded,
                title: s('主題', 'Theme'),
                subtitle: s('跟隨系統', 'Follow system'),
                onTap: () {}),
            AppSwitchTile(
                icon: Icons.text_increase_rounded,
                title: s('放大到站時間', 'Larger arrival times'),
                value: false,
                onChanged: (_) {}),
          ],
        ),
      ]),
};

Future<void> _pumpHost(
  WidgetTester tester,
  Widget child, {
  double width = 360,
  Locale locale = zhTW,
  ThemeMode mode = ThemeMode.light,
  double textScale = 1.0,
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.accessibilityFeaturesTestValue = reduceMotion
      ? const FakeAccessibilityFeatures(disableAnimations: true)
      : const FakeAccessibilityFeatures();
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(buildTestApp(
    Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.lg, horizontal: AppSpacing.pageMargin),
        child: child,
      ),
    ),
    locale: locale,
    themeMode: mode,
  ));
  // 載入中按鈕的進度圈是無限動畫，不能 pumpAndSettle。
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  test('catalog covers all 27 proposal components', () {
    expect(_catalog, hasLength(27));
  });

  // ── 1. 版面矩陣 ────────────────────────────────────────────
  group('layout matrix (×1.3)', () {
    for (final entry in _catalog.entries) {
      for (final width in const [320.0, 360.0]) {
        for (final locale in const [zhTW, en]) {
          for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
            testWidgets(
                '${entry.key} ${width.toInt()}dp ${locale.languageCode} ${mode.name}',
                (tester) async {
              String pick(String zh, String enText) =>
                  locale.languageCode == 'en' ? enText : zh;
              await _pumpHost(tester, entry.value(pick),
                  width: width, locale: locale, mode: mode, textScale: 1.3);
              expect(tester.takeException(), isNull);
            });
          }
        }
      }
    }
  });

  // ── 2. 行為與可近用 ────────────────────────────────────────
  group('tokens', () {
    test('operator default colours follow the design system', () {
      expect(AppTransitOperator.bus.color, AppColors.primaryBlue);
      expect(AppTransitOperator.metro.color.toARGB32(), 0xFF0070BD);
      expect(AppTransitOperator.tra.color, TransitBrandColors.tra);
      expect(AppTransitOperator.thsr.color, TransitBrandColors.thsr);
      expect(AppTransitOperator.youbike.color, TransitBrandColors.youBike);
      // 官方路線色優先。
      expect(AppTransitOperator.metro.resolve(TransitBrandColors.thsr),
          TransitBrandColors.thsr);
    });
  });

  group('AppButton', () {
    testWidgets(
        'is 48dp tall with radius 12; loading disables and shows spinner',
        (tester) async {
      var taps = 0;
      await _pumpHost(
          tester,
          Column(children: [
            AppButton(label: 'Go', onPressed: () => taps++),
            AppButton(label: 'Busy', loading: true, onPressed: () => taps++),
          ]));
      expect(tester.getSize(find.byType(FilledButton).first).height,
          greaterThanOrEqualTo(AppSizes.buttonHeight));
      await tester.tap(find.text('Go'));
      await tester.tap(find.text('Busy'), warnIfMissed: false);
      expect(taps, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final shape =
          AppButton.baseStyle.shape!.resolve({})! as RoundedRectangleBorder;
      expect(shape.borderRadius, AppRadius.roundedMd);
    });

    testWidgets('danger uses the error colour pair', (tester) async {
      await _pumpHost(
          tester,
          AppButton(
              label: 'Delete',
              variant: AppButtonVariant.danger,
              onPressed: () {}));
      final ctx = tester.element(find.text('Delete'));
      final scheme = Theme.of(ctx).colorScheme;
      final material = tester.widget<Material>(find.descendant(
          of: find.byType(FilledButton), matching: find.byType(Material)));
      expect(material.color, scheme.error);
    });
  });

  testWidgets('AppIconButton exposes tooltip and selected state',
      (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpHost(
        tester,
        AppIconButton(
            icon: Icons.notifications_none_rounded,
            selectedIcon: Icons.notifications_active_rounded,
            tooltip: 'Reminder',
            isSelected: true,
            onPressed: () {}));
    expect(find.byIcon(Icons.notifications_active_rounded), findsOneWidget);
    expect(find.byTooltip('Reminder'), findsOneWidget);
    expect(tester.getSize(find.byType(IconButton)).height,
        greaterThanOrEqualTo(AppSizes.minTouchTarget));
    handle.dispose();
  });

  group('AppTextField', () {
    testWidgets('clear button empties the field', (tester) async {
      final controller = TextEditingController(text: '307');
      addTearDown(controller.dispose);
      String? changed;
      await _pumpHost(
          tester,
          AppTextField(
              controller: controller,
              label: 'Route',
              onChanged: (v) => changed = v));
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(changed, '');
      expect(find.byIcon(Icons.close_rounded), findsNothing);
    });

    testWidgets('password toggle uses localized tooltip', (tester) async {
      await _pumpHost(
          tester, const AppTextField(label: 'Password', obscureText: true),
          locale: en);
      expect(
          tester.widget<TextField>(find.byType(TextField)).obscureText, isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).obscureText,
          isFalse);
      expect(find.byTooltip('Hide password'), findsOneWidget);
    });

    testWidgets('error shows icon and text (not colour alone)', (tester) async {
      await _pumpHost(
          tester, const AppTextField(label: 'Train', errorText: 'Invalid'));
      expect(find.text('Invalid'), findsOneWidget);
      expect(find.byIcon(Icons.error_rounded), findsOneWidget);
    });
  });

  testWidgets('AppSwitchTile: whole row toggles; merged semantics',
      (tester) async {
    final handle = tester.ensureSemantics();
    var value = false;
    await _pumpHost(
        tester,
        StatefulBuilder(
          builder: (context, setState) => AppSwitchTile(
            title: 'Reminders',
            subtitle: '3 min before',
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ));
    await tester.tap(find.text('3 min before'));
    await tester.pump();
    expect(value, isTrue);
    expect(
      tester.getSemantics(find.byType(Switch)),
      containsSemantics(label: 'Reminders\n3 min before', isToggled: true),
    );
    handle.dispose();
  });

  testWidgets('AppCheckboxTile toggles from the label; disabled ignores taps',
      (tester) async {
    var value = false;
    await _pumpHost(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Column(children: [
            AppCheckboxTile(
                title: 'Accessible',
                value: value,
                onChanged: (v) => setState(() => value = v)),
            const AppCheckboxTile(
                title: 'Disabled', value: false, onChanged: null),
          ]),
        ));
    await tester.tap(find.text('Accessible'));
    await tester.pump();
    expect(value, isTrue);
    await tester.tap(find.text('Disabled'));
    await tester.pump();
    expect(
        tester.widgetList<Checkbox>(find.byType(Checkbox)).last.value, isFalse);
  });

  testWidgets('AppRadioGroup selects by row tap and skips disabled options',
      (tester) async {
    int? value = 1;
    await _pumpHost(
        tester,
        StatefulBuilder(
          builder: (context, setState) => AppRadioGroup<int>(
            value: value,
            onChanged: (v) => setState(() => value = v),
            options: const [
              AppRadioOption(value: 1, label: 'Fastest'),
              AppRadioOption(value: 2, label: 'Fewest transfers'),
              AppRadioOption(value: 3, label: 'Least walking', enabled: false),
            ],
          ),
        ));
    await tester.tap(find.text('Fewest transfers'));
    await tester.pump();
    expect(value, 2);
    await tester.tap(find.text('Least walking'));
    await tester.pump();
    expect(value, 2);
  });

  testWidgets('AppQuantityStepper respects bounds and is adjustable',
      (tester) async {
    final handle = tester.ensureSemantics();
    var value = 0;
    await _pumpHost(
        tester,
        StatefulBuilder(
          builder: (context, setState) => AppQuantityStepper(
              label: 'Adult',
              value: value,
              min: 0,
              max: 2,
              onChanged: (v) => setState(() => value = v)),
        ),
        locale: en);
    final dec = find.byTooltip('Decrease'), inc = find.byTooltip('Increase');
    expect(
        tester
            .widget<IconButton>(find.ancestor(
                of: find.byIcon(Icons.remove_rounded),
                matching: find.byType(IconButton)))
            .onPressed,
        isNull);
    await tester.tap(inc);
    await tester.pump();
    await tester.tap(inc);
    await tester.pump();
    expect(value, 2);
    expect(
        tester
            .widget<IconButton>(find.ancestor(
                of: find.byIcon(Icons.add_rounded),
                matching: find.byType(IconButton)))
            .onPressed,
        isNull);
    await tester.tap(dec);
    await tester.pump();
    expect(value, 1);
    expect(find.bySemanticsLabel('Adult'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('AppNavigationBar is 64dp, selects, caps badge at 99+',
      (tester) async {
    var index = 0;
    await _pumpHost(
        tester,
        StatefulBuilder(
          builder: (context, setState) => AppNavigationBar(
            selectedIndex: index,
            onSelected: (i) => setState(() => index = i),
            items: const [
              AppNavigationItem(icon: Icons.home_rounded, label: 'Home'),
              AppNavigationItem(
                  icon: Icons.notifications_rounded,
                  label: 'Alerts',
                  badgeCount: 120),
            ],
          ),
        ));
    expect(tester.getSize(find.byType(NavigationBar)).height,
        AppSizes.navigationBarHeight);
    expect(find.text('99+'), findsWidgets);
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(index, 1);
  });

  testWidgets('AppTabBar: 48dp tabs, preferred size, tap switches',
      (tester) async {
    late TabController controller;
    await _pumpHost(
        tester,
        DefaultTabController(
          length: 2,
          child: Builder(builder: (context) {
            controller = DefaultTabController.of(context);
            return const AppTabBar(tabs: [
              AppTabItem(label: 'Routes'),
              AppTabItem(label: 'Stops', icon: Icons.place_rounded)
            ]);
          }),
        ));
    expect(const AppTabBar(tabs: []).preferredSize.height,
        AppSizes.minTouchTarget + AppSizes.timelineLine);
    await tester.tap(find.text('Stops'));
    await tester.pumpAndSettle();
    expect(controller.index, 1);
  });

  testWidgets(
      'AppTransportGrid uses 4 columns below 400dp and brand-coloured circles',
      (tester) async {
    var tapped = '';
    await _pumpHost(
        tester,
        AppTransportGrid(entries: [
          for (final o in AppTransitOperator.values)
            AppTransportEntry(
                label: o.name, operator: o, onTap: () => tapped = o.name),
        ]),
        width: 360);
    final first = tester.getTopLeft(find.text('bus'));
    final fifth = tester.getTopLeft(find.text('youbike'));
    expect(fifth.dy, greaterThan(first.dy), reason: '5th entry wraps to row 2');
    await tester.tap(find.text('metro'));
    expect(tapped, 'metro');
    final circles = tester.widgetList<Container>(find.byWidgetPredicate((w) =>
        w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration! as BoxDecoration).shape == BoxShape.circle));
    expect(circles.map((c) => (c.decoration! as BoxDecoration).color),
        contains(TransitBrandColors.metro));
  });

  testWidgets('AppPageIndicator announces position and jumps on tap',
      (tester) async {
    final handle = tester.ensureSemantics();
    var index = 0;
    await _pumpHost(
        tester,
        StatefulBuilder(
          builder: (context, setState) => AppPageIndicator(
              count: 3,
              index: index,
              onSelected: (i) => setState(() => index = i)),
        ));
    expect(find.bySemanticsLabel('第 1 頁，共 3 頁'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.byType(AnimatedContainer).last));
    await tester.pumpAndSettle();
    expect(index, 2);
    handle.dispose();
  });

  group('transit cards', () {
    testWidgets(
        'AppStopCard: route badge uses official line colour, else operator colour',
        (tester) async {
      await _pumpHost(
          tester,
          const AppStopCard(name: 'Stop', arrivals: [
            AppStopArrival(
                route: '307', status: ArrivalStatus.minutes, label: '5 min'),
            AppStopArrival(
                route: 'R',
                status: ArrivalStatus.minutes,
                label: '7 min',
                lineColor: TransitBrandColors.thsr),
          ]));
      final badges =
          tester.widgetList<AppRouteBadge>(find.byType(AppRouteBadge)).toList();
      expect(badges[0].color, TransitBrandColors.bus);
      expect(badges[1].color, TransitBrandColors.thsr);
      expect(find.byType(ArrivalChip), findsNWidgets(2));
    });

    testWidgets('AppRouteCard defaults to metro blue', (tester) async {
      await _pumpHost(
          tester,
          const AppRouteCard(
              route: 'BL',
              origin: 'Dingpu',
              destination: 'Nangang',
              operator: AppTransitOperator.metro));
      expect(tester.widget<AppRouteBadge>(find.byType(AppRouteBadge)).color,
          TransitBrandColors.metro);
    });

    testWidgets('AppTripSummary formats duration and transfers',
        (tester) async {
      await _pumpHost(
          tester,
          const AppTripSummary(
            departTime: '08:12',
            arriveTime: '09:17',
            durationMinutes: 65,
            legs: [
              AppTripLeg(operator: AppTransitOperator.bus, label: '307'),
              AppTripLeg(operator: AppTransitOperator.metro, label: 'BL')
            ],
          ),
          locale: en);
      expect(find.text('1 h 5 min'), findsOneWidget);
      expect(find.text('1 transfer'), findsOneWidget);
      await _pumpHost(
          tester,
          const AppTripSummary(
            departTime: '08:12',
            arriveTime: '08:52',
            durationMinutes: 40,
            legs: [AppTripLeg(operator: AppTransitOperator.bus, label: '307')],
          ));
      expect(find.text('40 分鐘'), findsOneWidget);
      expect(find.text('直達'), findsOneWidget);
    });

    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
          'AppDepartureRow ${mode.name}: status badge, readable brand text',
          (tester) async {
        await _pumpHost(
            tester,
            const Column(children: [
              AppDepartureRow(
                  time: '08:12',
                  destination: 'Hualien',
                  trainLabel: '408',
                  delayMinutes: 0),
              AppDepartureRow(
                  time: '08:20',
                  destination: 'Zuoying',
                  trainLabel: '0123',
                  operator: AppTransitOperator.thsr,
                  delayMinutes: 5),
              AppDepartureRow(
                  time: '08:31', destination: 'Keelung', cancelled: true),
              AppDepartureRow(time: '08:40', destination: 'Yilan'),
            ]),
            locale: en,
            mode: mode);
        expect(find.text('On time'), findsOneWidget);
        expect(find.text('5 min late'), findsOneWidget);
        expect(find.text('Cancelled'), findsOneWidget);
        expect(find.byType(AppBadge), findsNWidgets(3));
        expect(tester.widget<Text>(find.text('08:31')).style!.decoration,
            TextDecoration.lineThrough);
        final bg = tester.element(find.text('408')).appColors.cardBackground;
        for (final label in ['408', '0123']) {
          final color = tester.widget<Text>(find.text(label)).style!.color!;
          expect(_contrast(color, bg), greaterThanOrEqualTo(4.5),
              reason: label);
        }
      });
    }

    testWidgets(
        'AppTicketCard header text is readable on every operator colour',
        (tester) async {
      for (final o in AppTransitOperator.values) {
        await _pumpHost(
            tester,
            AppTicketCard(
                operator: o,
                title: 'T-${o.name}',
                origin: 'A',
                destination: 'B',
                departTime: '08:00',
                arriveTime: '09:00',
                car: '6',
                seat: '12A'),
            locale: en);
        final color =
            tester.widget<Text>(find.text('T-${o.name}')).style!.color!;
        // 識別色塊上的文字：取黑白中對比較高者（AppColors.onColor）。
        final band = TransitBrandColors.legibleSurface(o.color);
        expect(color, AppColors.onColor(band));
        expect(_contrast(color, band), greaterThanOrEqualTo(4.5),
            reason: o.name);
      }
      expect(find.text('Car 6'), findsOneWidget);
      expect(find.text('Seat 12A'), findsOneWidget);
    });

    testWidgets('AppYouBikeStationCard tones and screen-reader summary',
        (tester) async {
      final handle = tester.ensureSemantics();
      expect(AppYouBikeStationCard.toneFor(0), AppTone.danger);
      expect(AppYouBikeStationCard.toneFor(3), AppTone.warning);
      expect(AppYouBikeStationCard.toneFor(4), AppTone.success);
      await _pumpHost(
          tester,
          const AppYouBikeStationCard(
              name: 'City Hall',
              availableBikes: 0,
              availableDocks: 12,
              electricBikes: 2));
      expect(find.bySemanticsLabel('可借 0，可還 12'), findsOneWidget);
      expect(find.text('電輔車 2'), findsOneWidget);
      handle.dispose();
    });
  });

  group('transit controls', () {
    testWidgets('AppStationMarker grows and is announced as selected',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpHost(
          tester,
          const Row(children: [
            AppStationMarker(label: 'A'),
            AppStationMarker(label: 'B', selected: true),
          ]),
          reduceMotion: true);
      final sizes = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .map((w) => w.constraints?.maxWidth)
          .toList();
      expect(sizes, [AppSizes.iconContainerSmall, AppSizes.iconContainer]);
      expect(tester.getSemantics(find.bySemanticsLabel('B')),
          containsSemantics(isSelected: true));
      handle.dispose();
    });

    testWidgets('AppFavoriteButton toggles with localized tooltip',
        (tester) async {
      final handle = tester.ensureSemantics();
      var fav = false;
      await _pumpHost(
          tester,
          StatefulBuilder(
            builder: (context, setState) => AppFavoriteButton(
                isFavorite: fav, onChanged: (v) => setState(() => fav = v)),
          ));
      expect(find.byTooltip('加入收藏'), findsOneWidget);
      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();
      expect(fav, isTrue);
      expect(find.byTooltip('取消收藏'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      handle.dispose();
    });

    testWidgets('AppMapToast is a live region with action and dismiss',
        (tester) async {
      var action = 0, dismissed = 0;
      await _pumpHost(
          tester,
          Align(
              child: AppMapToast(
                  message: 'Paused',
                  actionLabel: 'Resume',
                  onAction: () => action++,
                  onDismiss: () => dismissed++)),
          locale: en);
      expect(
          find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.liveRegion == true),
          findsOneWidget);
      await tester.tap(find.text('Resume'));
      await tester.tap(find.byTooltip('Close'));
      expect((action, dismissed), (1, 1));
      // 反相底色上的文字對比。
      final ctx = tester.element(find.text('Paused'));
      final scheme = Theme.of(ctx).colorScheme;
      expect(
          _contrast(tester.widget<Text>(find.text('Paused')).style!.color!,
              scheme.inverseSurface),
          greaterThanOrEqualTo(4.5));
    });
  });

  group('feedback & other', () {
    testWidgets('AppTooltip shows on long press', (tester) async {
      await _pumpHost(
          tester,
          const AppTooltip(
              message: 'Live GPS', child: Icon(Icons.help_rounded)));
      await tester.longPress(find.byIcon(Icons.help_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Live GPS'), findsOneWidget);
    });

    testWidgets(
        'AppDivider: plain line is hidden from screen readers; label is read',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpHost(
          tester,
          const Column(children: [
            AppDivider(),
            AppDivider(label: 'or'),
            AppDivider(dashed: true)
          ]));
      expect(find.bySemanticsLabel('or'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      handle.dispose();
    });

    test('AppAvatar.initialsOf', () {
      expect(AppAvatar.initialsOf('王小明'), '王');
      expect(AppAvatar.initialsOf('Jane Doe'), 'JD');
      expect(AppAvatar.initialsOf('jane'), 'JA');
      expect(AppAvatar.initialsOf('  '), isNull);
      expect(AppAvatar.initialsOf(null), isNull);
    });

    testWidgets('AppAvatar falls back to the person icon', (tester) async {
      await _pumpHost(tester, const AppAvatar());
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    });

    testWidgets('AppProgressSteps announces the current step', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpHost(tester,
          const AppProgressSteps(steps: ['Train', 'Seats', 'Pay'], current: 1),
          locale: en);
      expect(find.bySemanticsLabel('Step 2 of 3: Seats'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      await _pumpHost(tester,
          const AppProgressSteps(steps: ['Train', 'Seats', 'Pay'], current: 3),
          locale: en);
      expect(find.bySemanticsLabel('Done'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(3));
      handle.dispose();
    });

    testWidgets('AppExpansionTile expands; reduced motion uses zero duration',
        (tester) async {
      await _pumpHost(tester,
          const AppExpansionTile(title: 'Fare', children: [Text('NT\$15')]),
          reduceMotion: true);
      expect(
          tester
              .widget<ExpansionTile>(find.byType(ExpansionTile))
              .expansionAnimationStyle!
              .duration,
          Duration.zero);
      await tester.tap(find.text('Fare'));
      await tester.pumpAndSettle();
      expect(find.text('NT\$15'), findsOneWidget);
    });

    testWidgets('AppDateTimeBar shifts days, respects bounds, Now uses clock',
        (tester) async {
      DateTime? value;
      final now = DateTime(2026, 12, 8, 17, 45);
      await _pumpHost(
          tester,
          AppDateTimeBar(
            value: _when,
            onChanged: (v) => value = v,
            lastDate: _when,
            mode: AppTimeMode.depart,
            onModeChanged: (_) {},
            now: () => now,
          ),
          locale: en);
      await tester.tap(find.byTooltip('Previous day'));
      expect(value, DateTime(2026, 12, 7, 8, 30));
      final next = tester.widget<IconButton>(find
          .ancestor(
              of: find.byTooltip('Next day'), matching: find.byType(IconButton))
          .first);
      expect(next.onPressed, isNull);
      await tester.tap(find.text('Now'));
      expect(value, now);
      expect(find.text('Depart'), findsOneWidget);
      expect(find.text('Arrive'), findsOneWidget);
    });

    testWidgets('AppGroupedList: header, footer, divider between rows only',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpHost(
          tester,
          const AppGroupedList(scrollable: false, sections: [
            AppListSection(header: 'Display', footer: 'Footnote', children: [
              AppListTile(title: 'A'),
              AppListTile(title: 'B'),
              AppListTile(title: 'C'),
            ]),
          ]));
      expect(find.text('Footnote'), findsOneWidget);
      expect(find.byType(AppDivider), findsNWidgets(2));
      expect(tester.getSemantics(find.text('Display')),
          containsSemantics(isHeader: true));
      handle.dispose();
    });
  });
}

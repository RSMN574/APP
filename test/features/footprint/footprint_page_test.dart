import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/features/footprint/data/model/achievement.dart';
import 'package:com.rsmn574.app/features/footprint/data/model/footprint_models.dart';
import 'package:com.rsmn574.app/features/footprint/data/pages/footprint_page.dart';
import 'package:com.rsmn574.app/features/footprint/data/repositories/footprint_repository.dart';
import 'package:com.rsmn574.app/features/footprint/data/state/footprint_provider.dart';
import 'package:com.rsmn574.app/features/footprint/data/widgets/footprint_unlock_listener.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';
import 'footprint_test_support.dart';

void main() {
  late MemoryFootprintStore store;
  late FakeFootprintCloud cloud;
  late FootprintRepository repo;
  late FootprintProvider vm;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = MemoryFootprintStore();
    cloud = FakeFootprintCloud();
    repo = FootprintRepository(
        store: store,
        cloud: () => cloud,
        clock: () => DateTime(2026, 12, 9, 8));
    vm = FootprintProvider(repository: repo);
  });

  tearDown(() {
    vm.dispose();
    repo.dispose();
  });

  Future<void> pumpPage(WidgetTester tester,
      {FootprintTab tab = FootprintTab.cities, Locale locale = zhTW}) async {
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<FootprintRepository>.value(value: repo),
        ChangeNotifierProvider<FootprintProvider>.value(value: vm),
      ],
      child: buildTestApp(FootprintPage(initialTab: tab), locale: locale),
    ));
    await tester.pumpAndSettle();
  }

  Finder tab(String label) =>
      find.descendant(of: find.byType(TabBar), matching: find.text(label));

  void seed() {
    for (final c in [
      checkIn('Taichung', '西屯區', at: DateTime(2026, 12, 1), count: 3),
      checkIn('Taichung', '北屯區', at: DateTime(2026, 12, 2)),
      checkIn('Chiayi', '東區', at: DateTime(2026, 11, 1)),
      checkIn('Chiayi', '西區', at: DateTime(2026, 11, 2)),
    ]) {
      store.checkIns[c.key] = c;
    }
    store.days.addAll({'2026-11-01', '2026-11-02', '2026-12-01', '2026-12-02'});
    store.unlocked[AchievementId.firstCheckIn] = DateTime(2026, 11, 1);
    store.unlocked[AchievementId.cityComplete] = DateTime(2026, 11, 2);
  }

  testWidgets('empty footprint shows the empty state on every tab',
      (tester) async {
    await pumpPage(tester);
    expect(find.text('還沒有足跡'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
    await tester.tap(tab('打卡'));
    await tester.pumpAndSettle();
    expect(find.text('還沒有足跡'), findsOneWidget);
    await tester.tap(tab('成就'));
    await tester.pumpAndSettle();
    expect(find.text('進行中'), findsOneWidget);
    expect(find.text('已解鎖'), findsNothing);
  });

  testWidgets(
      'cities tab: per-city districts and ratio, city sheet lists unvisited towns',
      (tester) async {
    seed();
    await pumpPage(tester);
    expect(find.text('臺中市'), findsOneWidget);
    expect(find.text('2/29 區・7%'), findsOneWidget);
    expect(find.text('嘉義市'), findsOneWidget);
    expect(find.text('2/2 區・100%'), findsOneWidget);

    await tester.tap(find.text('臺中市'));
    await tester.pumpAndSettle();
    expect(find.text('尚未到訪'), findsOneWidget);
    expect(find.text('西屯區'), findsOneWidget);
    expect(find.text('大安區'), findsOneWidget, reason: '臺中市大安區尚未到訪');
  });

  testWidgets('check-ins tab lists districts with first visit date and count',
      (tester) async {
    seed();
    await pumpPage(tester, tab: FootprintTab.checkIns);
    expect(find.text('西屯區'), findsOneWidget);
    expect(find.textContaining('3 次'), findsOneWidget);
    expect(find.textContaining('臺中市・首次 2026/12/01'), findsOneWidget);
  });

  testWidgets(
      'achievements tab separates unlocked and in-progress with progress',
      (tester) async {
    seed();
    await pumpPage(tester, tab: FootprintTab.achievements);
    expect(find.text('已解鎖'), findsOneWidget);
    expect(find.text('初來乍到'), findsOneWidget);
    expect(find.text('縣市制霸'), findsOneWidget);
    expect(find.text('進行中'), findsOneWidget);
    await tester.dragUntilVisible(
        find.text('小小旅人'), find.byType(ListView).last, const Offset(0, -200));
    expect(find.text('小小旅人'), findsOneWidget);
    expect(find.text('4 / 10'), findsOneWidget);
  });

  testWidgets('load failure shows AppErrorView and retry recovers',
      (tester) async {
    store.failWith = Exception('disk');
    await pumpPage(tester);
    expect(find.byType(AppErrorView), findsOneWidget);
    store.failWith = null;
    seed();
    await tester.tap(find.text('重試'));
    await tester.pumpAndSettle();
    expect(find.byType(AppErrorView), findsNothing);
    expect(find.text('臺中市'), findsOneWidget);
  });

  testWidgets('clear footprints asks for confirmation and clears',
      (tester) async {
    seed();
    await pumpPage(tester);
    await tester.tap(find.byTooltip('足跡設定'));
    await tester.pumpAndSettle();
    expect(find.text('自動打卡'), findsOneWidget);
    await tester.tap(find.text('清除足跡'));
    await tester.pumpAndSettle();
    expect(find.text('清除所有足跡？'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '清除足跡'));
    await tester.pumpAndSettle();
    expect(store.checkIns, isEmpty);
    expect(find.text('已清除足跡'), findsOneWidget);
    expect(cloud.deletes, 0, reason: '未登入、未開同步時不動雲端');
  });

  testWidgets('cloud sync needs sign-in; on by default after sign-in',
      (tester) async {
    seed();
    await pumpPage(tester);
    await tester.tap(find.byTooltip('足跡設定'));
    await tester.pumpAndSettle();
    expect(find.text('登入後才能同步'), findsOneWidget);
    expect(cloud.uploads, 0);

    vm.attachUser('u1');
    await tester.pumpAndSettle();
    expect(cloud.uploads, 1, reason: '登入後預設同步到 Firestore');
    expect(cloud.data['u1']!.checkIns, hasLength(4));
    expect(find.text('立即同步'), findsOneWidget);

    await tester.tap(find.text('同步到雲端'));
    await tester.pumpAndSettle();
    expect(vm.cloudSync, isFalse);
    expect(find.text('立即同步'), findsNothing);
  });

  testWidgets('sync failure is shown with AppErrorView', (tester) async {
    await pumpPage(tester);
    cloud.fail = true;
    vm.attachUser('u1');
    await vm.setCloudSync(true);
    await tester.pumpAndSettle();
    expect(find.text('足跡同步失敗'), findsOneWidget);
  });

  testWidgets('English UI renders without overflow', (tester) async {
    seed();
    await pumpPage(tester, locale: en);
    expect(find.text('Taichung'), findsOneWidget);
    expect(find.text('2/29 districts · 7%'), findsOneWidget);
    await tester.tap(tab('Achievements'));
    await tester.pumpAndSettle();
    expect(find.text('First Steps'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unlock listener shows a snackbar when an achievement unlocks',
      (tester) async {
    await tester.pumpWidget(Provider<FootprintRepository>.value(
      value: repo,
      child: buildTestApp(
        const FootprintUnlockListener(child: Scaffold(body: SizedBox.expand())),
      ),
    ));
    await repo.recordVisit(const DistrictVisit(city: 'Taichung', town: '西屯區'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('解鎖成就：初來乍到'), findsOneWidget);
    expect(find.text('查看'), findsOneWidget);

    // 已到過的區、同一天：不再提示
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
        .clearSnackBars();
    await tester.pumpAndSettle();
    await repo.recordVisit(const DistrictVisit(city: 'Taichung', town: '西屯區'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('初來乍到'), findsNothing);

    // 新的區（沒有新成就）：顯示打卡成功
    await repo.recordVisit(const DistrictVisit(city: 'Taichung', town: '北屯區'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('打卡成功：臺中市北屯區'), findsOneWidget);
  });
}

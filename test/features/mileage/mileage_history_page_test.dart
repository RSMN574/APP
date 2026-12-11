import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/features/mileage/data/model/mileage_trip.dart';
import 'package:com.rsmn574.app/features/mileage/data/pages/mileage_history_page.dart';
import 'package:com.rsmn574.app/features/mileage/data/repositories/mileage_history_repository.dart';
import 'package:com.rsmn574.app/features/mileage/data/state/mileage_history_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';
import 'mileage_test_support.dart';

void main() {
  late MemoryMileageHistoryStore store;
  late FakeMileageCloud cloud;
  late MileageHistoryProvider vm;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = MemoryMileageHistoryStore();
    cloud = FakeMileageCloud();
    vm = MileageHistoryProvider(
      repository: MileageHistoryRepository(
        store: store,
        cloud: () => cloud,
        clock: () => DateTime(2026, 12, 9, 12),
      ),
    );
  });

  tearDown(() => vm.dispose());

  void seed() => store.upsertAll([
        trip('a', at: DateTime(2026, 12, 1, 8, 5), km: 10, number: '111'),
        trip('b',
            kind: MileageKind.hsr,
            at: DateTime(2026, 11, 20),
            km: 20,
            origin: '台北',
            destination: '左營'),
        trip('c',
            kind: MileageKind.flight,
            at: DateTime(2025, 7, 1),
            km: 300,
            origin: 'TSA',
            destination: 'MZG',
            carrier: '立榮',
            number: 'B7 601'),
      ]);

  Future<void> pumpPage(WidgetTester tester, {Locale locale = zhTW}) async {
    await tester
        .pumpWidget(ChangeNotifierProvider<MileageHistoryProvider>.value(
      value: vm,
      child: buildTestApp(const MileageHistoryPage(), locale: locale),
    ));
    await tester.pumpAndSettle();
  }

  Finder chip(String label) =>
      find.widgetWithText(ChoiceChip, label, skipOffstage: false);

  testWidgets('defaults to the last 30 days, grouped by month with totals',
      (tester) async {
    seed();
    await pumpPage(tester);
    expect(find.text('共 2 筆・30.0 km'), findsOneWidget);
    expect(find.text('臺中 → 新烏日'), findsOneWidget);
    expect(find.text('台北 → 左營'), findsOneWidget);
    expect(find.text('TSA → MZG'), findsNothing);
    expect(find.textContaining('12月'), findsOneWidget);
    expect(find.textContaining('11月'), findsOneWidget);
    expect(find.textContaining('台鐵 · 111 · 2026/12/01'), findsOneWidget);
  });

  testWidgets('range and type chips re-query the database', (tester) async {
    seed();
    await pumpPage(tester);

    await tester.tap(chip('全部'));
    await tester.pumpAndSettle();
    expect(find.text('共 3 筆・330.0 km'), findsOneWidget);
    expect(find.text('TSA → MZG'), findsOneWidget);
    expect(find.textContaining('2025'), findsWidgets);

    await tester.tap(chip('航空'));
    await tester.pumpAndSettle();
    expect(find.text('共 1 筆・300.0 km'), findsOneWidget);
    expect(find.text('臺中 → 新烏日'), findsNothing);

    await tester.tap(chip('今年'));
    await tester.pumpAndSettle();
    expect(find.text('這段期間沒有紀錄'), findsOneWidget, reason: '今年沒有航空紀錄');

    await tester.tap(chip('全部類型'));
    await tester.pumpAndSettle();
    expect(find.text('共 2 筆・30.0 km'), findsOneWidget);
  });

  testWidgets('load failure shows AppErrorView and retry recovers',
      (tester) async {
    seed();
    store.failWith = Exception('db locked');
    await pumpPage(tester);
    expect(find.byType(AppErrorView), findsOneWidget);
    expect(find.textContaining('db locked'), findsNothing, reason: '不顯示原始例外');

    store.failWith = null;
    await tester.tap(find.text('重試'));
    await tester.pumpAndSettle();
    expect(find.byType(AppErrorView), findsNothing);
    expect(find.text('共 2 筆・30.0 km'), findsOneWidget);
  });

  testWidgets('tap a trip → details → confirm delete', (tester) async {
    seed();
    await pumpPage(tester);
    await tester.tap(find.text('台北 → 左營'));
    await tester.pumpAndSettle();
    expect(find.text('高鐵'), findsWidgets);
    expect(find.text('20.0 km'), findsWidgets);

    await tester.tap(find.text('刪除這筆紀錄'));
    await tester.pumpAndSettle();
    expect(find.text('刪除這筆紀錄？'), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, '刪除這筆紀錄')));
    await tester.pumpAndSettle();

    expect(find.text('已刪除紀錄'), findsOneWidget);
    expect(store.trips.keys, isNot(contains('b')));
    expect(find.text('共 1 筆・10.0 km'), findsOneWidget);
  });

  testWidgets('cancelling the confirmation keeps the trip', (tester) async {
    seed();
    await pumpPage(tester);
    await tester.tap(find.text('台北 → 左營'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('刪除這筆紀錄'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(store.trips.keys, contains('b'));
  });

  testWidgets('clear removes every trip matching the current search',
      (tester) async {
    seed();
    await pumpPage(tester);
    await tester.tap(find.byTooltip('清除查詢結果'));
    await tester.pumpAndSettle();
    expect(find.text('清除 2 筆紀錄？'), findsOneWidget);
    expect(find.textContaining('雲端'), findsNothing, reason: '未登入不提雲端');
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, '清除查詢結果')));
    await tester.pumpAndSettle();

    expect(find.text('已清除 2 筆紀錄'), findsOneWidget);
    expect(store.trips.keys, ['c'], reason: '範圍外的紀錄保留');
    expect(find.text('這段期間沒有紀錄'), findsOneWidget);
  });

  testWidgets('clear is disabled when there is nothing to clear',
      (tester) async {
    await pumpPage(tester);
    expect(find.text('這段期間沒有紀錄'), findsOneWidget);
    final button = tester.widget<IconButton>(find.ancestor(
        of: find.byIcon(Icons.delete_sweep_rounded),
        matching: find.byType(IconButton)));
    expect(button.onPressed, isNull);
  });

  testWidgets('signed-in delete that fails in the cloud still deletes locally',
      (tester) async {
    seed();
    vm.attachUser('u1');
    cloud.fail = true;
    await pumpPage(tester);
    await tester.tap(find.byTooltip('清除查詢結果'));
    await tester.pumpAndSettle();
    expect(find.textContaining('雲端上的這些紀錄也會一併刪除'), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, '清除查詢結果')));
    await tester.pumpAndSettle();
    expect(find.text('已從裝置刪除，但雲端同步失敗'), findsOneWidget);
    expect(store.trips.keys, ['c']);
  });

  testWidgets('English UI', (tester) async {
    seed();
    await pumpPage(tester, locale: en);
    expect(find.text('Trip history'), findsOneWidget);
    expect(find.text('2 trips · 30.0 km'), findsOneWidget);
    expect(find.textContaining('December 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

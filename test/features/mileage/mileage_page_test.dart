import 'package:com.rsmn574.app/features/auth/data/repositories/unavailable_auth_repository.dart';
import 'package:com.rsmn574.app/features/auth/data/state/auth_provider.dart';
import 'package:com.rsmn574.app/features/mileage/data/model/mileage_trip.dart';
import 'package:com.rsmn574.app/features/mileage/data/pages/mileage_history_page.dart';
import 'package:com.rsmn574.app/features/mileage/data/pages/mileage_page.dart';
import 'package:com.rsmn574.app/features/mileage/data/repositories/flight_mileage_repository.dart';
import 'package:com.rsmn574.app/features/mileage/data/repositories/mileage_history_repository.dart';
import 'package:com.rsmn574.app/features/mileage/data/repositories/rail_mileage_repository.dart';
import 'package:com.rsmn574.app/features/mileage/data/state/mileage_history_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';
import 'mileage_history_repository_test.dart' show legacy;
import 'mileage_test_support.dart';

// 回歸測試：實機互動爬蟲發現，Firebase 未初始化時開啟里程頁會拋
// `[core/no-app] No Firebase App '[DEFAULT]' has been created`。
// 測試環境本來就沒有初始化 Firebase，正好重現「初始化失敗、登入改走
// UnavailableAuthRepository」的情境。
void main() {
  late MemoryMileageHistoryStore store;
  late MileageHistoryProvider vm;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = MemoryMileageHistoryStore();
    // 預設的雲端（Firestore）只在登入後才建立；未登入時不應碰到 Firebase。
    vm = MileageHistoryProvider(
      repository: MileageHistoryRepository(
          store: store, clock: () => DateTime(2026, 12, 9, 12)),
    );
  });

  tearDown(() => vm.dispose());

  Future<void> pumpPage(WidgetTester tester) async {
    // 頁面是一般 ListView（延遲建立）；給足高度讓最近紀錄與表單都在畫面內。
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              AuthProvider(repository: const UnavailableAuthRepository()),
        ),
        ChangeNotifierProvider<MileageHistoryProvider>.value(value: vm),
      ],
      child: buildTestApp(const MileagePage()),
    ));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final flightTab = find.descendant(
      of: find.byType(SegmentedButton<MileageTab>), matching: find.text('航空'));

  test('repositories can be created without Firebase', () {
    expect(RailMileageRepository.new, returnsNormally);
    expect(FlightMileageRepository.new, returnsNormally);
    expect(MileageHistoryRepository.new, returnsNormally);
  });

  testWidgets(
      'mileage page opens and works locally when Firebase is unavailable',
      (tester) async {
    await pumpPage(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(MileagePage), findsOneWidget);
    expect(find.text('還沒有里程紀錄'), findsOneWidget);
  });

  testWidgets('summary totals every kind; recent list follows the tab',
      (tester) async {
    await store.upsertAll([
      for (var i = 0; i < 7; i++)
        trip('r$i', at: DateTime(2026, 12, 1 + i), km: 10),
      trip('f',
          kind: MileageKind.flight, km: 300, origin: 'TSA', destination: 'KNH'),
    ]);
    await pumpPage(tester);

    expect(find.text('370.0 km'), findsOneWidget, reason: '鐵道＋航空');
    expect(find.text('70.0 km'), findsOneWidget, reason: '台鐵小計');
    expect(find.text('臺中 → 新烏日'), findsNWidgets(5), reason: '主頁只列最近 5 筆');
    expect(find.text('查看全部 8 筆'), findsOneWidget);

    await tester.tap(flightTab);
    await tester.pumpAndSettle();
    expect(find.text('TSA → KNH'), findsOneWidget);
    expect(find.text('臺中 → 新烏日'), findsNothing);
  });

  testWidgets('old SharedPreferences records appear after migration',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      MileageHistoryRepository.legacyPrefsKey: [legacy('1')],
    });
    await pumpPage(tester);
    expect(find.text('18.2 km'), findsWidgets);
    expect(find.text('臺中 → 彰化'), findsOneWidget);
    expect(store.trips.keys, ['1']);
  });

  testWidgets('history button opens the history page', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byTooltip('查詢歷史紀錄'));
    await tester.pumpAndSettle();
    expect(find.byType(MileageHistoryPage), findsOneWidget);
    expect(find.text('歷史查詢'), findsOneWidget);
  });

  testWidgets('flight trips can be saved without signing in', (tester) async {
    await pumpPage(tester);
    await tester.tap(flightTab);
    await tester.pumpAndSettle();
    Future<void> enter(String label, String value) =>
        tester.enterText(find.widgetWithText(TextField, label), value);
    await enter('航空公司', '立榮');
    await enter('航班編號', 'B7 8701');
    await enter('出發機場', 'TSA');
    await enter('抵達機場', 'KNH');
    await enter('飛行里程 (km)', '187.5');
    await tester.tap(find.text('新增航空紀錄'));
    await tester.pumpAndSettle();

    expect(find.text('已新增航空紀錄'), findsOneWidget);
    final saved = store.trips.values.single;
    expect(saved.kind, MileageKind.flight);
    expect(saved.carrier, '立榮');
    expect(saved.distanceKm, 187.5);
  });

  testWidgets('a database failure shows AppErrorView', (tester) async {
    store.failWith = Exception('db');
    await pumpPage(tester);
    expect(find.text('重試'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
  });
}

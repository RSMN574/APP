// 船運：解析（正式回應形狀）、航線清單／詳情、港口地圖、公告、首頁入口、離線。
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/features/ferry/data/model/ferry_models.dart';
import 'package:com.rsmn574.app/core/widgets/map/app_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../interaction/support/app_harness.dart';
import '../../interaction/support/network_isolation.dart';
import '../../interaction/support/platform_fakes.dart';
import '../../interaction/support/scenarios.dart' show pumpFor, pumpUntil;

Future<void> _open(WidgetTester tester) async {
  await launchApp(tester);
  await pumpFor(tester, const Duration(seconds: 1));
  tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed('ferry');
  await pumpUntil(
      tester,
      () => find.text('船運').evaluate().isNotEmpty &&
              find.byType(CircularProgressIndicator).evaluate().isEmpty
          ? true
          : null,
      label: 'ferry page');
  await pumpFor(tester, const Duration(seconds: 1));
}

Future<void> _tab(WidgetTester tester, String label) async {
  await tester.tap(
      find.descendant(of: find.byType(AppTabBar), matching: find.text(label)));
  await pumpFor(tester, const Duration(seconds: 2));
}

void main() {
  group('models', () {
    test('test route is dropped; suspended flagged; unsafe URLs dropped', () {
      expect(
          FerryRoute.fromJson({
            'RouteID': 'X',
            'RouteName': {'Zh_tw': '測試'},
            'StartPortID': 'A',
            'EndPortID': 'B',
          }),
          isNull);
      final r = FerryRoute.fromJson({
        'RouteID': 'R',
        'RouteName': {'Zh_tw': '甲—乙', 'En': 'A-B'},
        'StartPortID': 'A',
        'EndPortID': 'B',
        'ServiceStatus': 0,
        'Operators': [
          {'OperatorID': 'O1'},
          {'Bad': 1},
        ],
        'RouteMapURL': 'ftp://x',
      })!;
      expect(r.inService, isFalse);
      expect(r.operatorIds, ['O1']);
      expect(r.routeMapUrl, isNull);
      expect(r.name.of('en'), 'A-B');
      final o = FerryOperator.fromJson({
        'OperatorID': 'O1',
        'OperatorName': {'Zh_tw': '業者'},
        'OperatorURL': 'javascript:alert(1)',
        'ReservationURL': 'https://ok.example/book',
      })!;
      expect(o.website, isNull);
      expect(o.reservationUrl, 'https://ok.example/book');
    });

    test('port without valid position is dropped', () {
      expect(
          FerryPort.fromJson({
            'PortID': 'P',
            'PortName': '港',
            'PortPosition': {'PositionLat': 0, 'PositionLon': 0},
          }),
          isNull);
    });

    test('catalog puts suspended routes last and finds routes by port', () {
      FerryRoute route(String id, bool on, String a, String b) => FerryRoute(
          id: id,
          name: FerryText(id),
          startPortId: a,
          endPortId: b,
          inService: on);
      final c = FerryCatalog(routes: [
        route('off', false, 'A', 'B'),
        route('on', true, 'B', 'C'),
      ], ports: const [], operators: const []);
      expect(c.routes.map((r) => r.id), ['on', 'off']);
      expect(c.routesAt('B').length, 2);
      expect(c.routesAt('C').single.id, 'on');
    });
  });

  testWidgets('routes: list, no-timetable notice, details with operator',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _open(tester);
        expect(find.text('東港—小琉球'), findsOneWidget);
        expect(find.text('東港漁港 → 小琉球白沙港'), findsOneWidget);
        expect(find.text('東港→小琉球約250元'), findsOneWidget);
        expect(find.text('臺中-平潭'), findsOneWidget);
        expect(find.text('暫停營運'), findsOneWidget);
        expect(find.text('測試'), findsNothing);
        expect(find.text('開放資料沒有船班時刻，出發前請向業者確認班次'), findsOneWidget);
        // 營運中排前面。
        expect(tester.getTopLeft(find.text('東港—小琉球')).dy,
            lessThan(tester.getTopLeft(find.text('臺中-平潭')).dy));

        await tester.enterText(find.byType(TextField), '平潭');
        await pumpFor(tester, const Duration(milliseconds: 500));
        expect(find.text('東港—小琉球'), findsNothing);
        expect(find.text('臺中-平潭'), findsOneWidget);
        await tester.enterText(find.byType(TextField), '');
        await pumpFor(tester, const Duration(milliseconds: 500));

        await tester.tap(find.text('東港—小琉球'));
        await pumpFor(tester, const Duration(seconds: 1));
        expect(find.text('泰富海運股份有限公司'), findsOneWidget);
        expect(find.text('電話 (08)832-5100'), findsOneWidget);
        expect(find.text('訂位'), findsOneWidget);
        expect(find.text('官網'), findsNothing, reason: 'javascript: dropped');
        expect(find.text('泰富1號'), findsOneWidget);
        expect(find.text('航程 8.9 公里'), findsOneWidget);

        await tester.tap(find.text('電話 (08)832-5100'));
        await pumpFor(tester, const Duration(milliseconds: 500));
        final launch = PlatformLog.calls.lastWhere((c) =>
            c.channel.contains('url_launcher') &&
            c.method.startsWith('launch'));
        expect('${launch.arguments}', contains('tel:088325100'));
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('ports: only served ports on the map; notices skip expired',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        await _open(tester);
        await _tab(tester, '港口地圖');
        await pumpUntil(tester,
            () => find.byType(AppMapView).evaluate().isNotEmpty ? true : null,
            label: 'port map');
        // 交給地圖聚合的港口：東港、小琉球、臺中港、平潭；「測試」航線的基隆港不標。
        // （fake 地圖的可見範圍只有鏡頭中心附近，聚合後畫出的點不適合用來數。）
        final ids = tester
            .widget<AppMapView>(find.byType(AppMapView))
            .clusteredMarkers
            .map((m) => m.markerId.value)
            .toSet();
        expect(ids, {'port:TWDNK', 'port:TW001', 'port:TWTXG', 'port:CNFOC'});

        await _tab(tester, '航運公告');
        expect(find.textContaining('均無固定航班航行'), findsOneWidget);
        expect(find.text('已結束的停航公告'), findsNothing);
        expect(find.text('查看公告'), findsOneWidget);
      } finally {
        await shutdownApp(tester);
      }
    });
  });

  testWidgets('offline: error with retry, then recovers', (tester) async {
    await runNetworkIsolated(() async {
      try {
        NetworkLog.offline = true;
        await _open(tester);
        expect(find.text('東港—小琉球'), findsNothing);
        expect(find.text('重試'), findsWidgets);
        NetworkLog.offline = false;
        await tester.tap(find.text('重試').first);
        await pumpUntil(tester,
            () => find.text('東港—小琉球').evaluate().isNotEmpty ? true : null,
            label: 'recovered');
      } finally {
        NetworkLog.offline = false;
        await shutdownApp(tester);
      }
    });
  });
}

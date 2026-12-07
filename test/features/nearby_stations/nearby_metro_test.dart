import 'dart:convert';

import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:com.rsmn574.app/core/state/load_state.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_board_models.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_models.dart';
import 'package:com.rsmn574.app/features/metro/data/repositories/metro_data_repository.dart';
import 'package:com.rsmn574.app/features/metro/data/repositories/metro_station_board_repository.dart';
import 'package:com.rsmn574.app/features/metro/data/services/metro_api_v2.dart';
import 'package:com.rsmn574.app/features/metro/data/services/metro_cache.dart';
import 'package:com.rsmn574.app/features/metro/data/services/metro_system_adapter.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/state/nearby_metro_view_model.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/widgets/nearby_metro_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import '../../core/city/city_auto_detector_test.dart' show FakeLocation;
import '../../helpers/temp_favorites_db.dart';
import '../../helpers/test_app.dart';

// 與正式後端目錄相同的形狀（營運商代碼 NTMCC／MG 與 TDX 不同）。
final Map<String, dynamic> kCatalogJson = {
  'version': 't',
  'systems': [
    {
      'code': 'TMRT',
      'name': {'zh': '台中捷運'},
      'lineUids': ['TMRT-G']
    },
    {
      'code': 'NTMCC',
      'name': {'zh': '新北捷運'},
      'lineUids': ['NTMCC-LB']
    },
    {
      'code': 'MG',
      'name': {'zh': '貓空纜車'},
      'lineUids': ['MG-MK']
    },
  ],
  'lines': [
    {
      'uid': 'TMRT-G',
      'operator': 'TMRT',
      'id': 'G',
      'name': {'zh': '綠線', 'en': 'Green Line'},
      'color': '8CC540',
      'stationUids': ['TMRT-112', 'TMRT-110']
    },
    {
      'uid': 'NTMCC-LB',
      'operator': 'NTMCC',
      'id': 'LB',
      'name': {'zh': '三鶯線'},
      'color': '76A6D8',
      'stationUids': ['NTMCC-LB01']
    },
    {
      'uid': 'MG-MK',
      'operator': 'MG',
      'id': 'MK',
      'name': {'zh': '貓空纜車'},
      'color': '77BC1F',
      'stationUids': ['MG-MK01']
    },
  ],
  'stations': [
    {
      'uid': 'TMRT-112',
      'operator': 'TMRT',
      'code': '112',
      'name': {'zh': '文心森林公園', 'en': 'Wenxin Forest Park'},
      'lat': 24.1450,
      'lon': 120.6480,
      'lineUids': ['TMRT-G'],
      'groupId': 'g:TMRT-112'
    },
    {
      'uid': 'TMRT-110',
      'operator': 'TMRT',
      'code': '110',
      'name': {'zh': '文心崇德'},
      'lat': 24.1720,
      'lon': 120.6850,
      'lineUids': ['TMRT-G'],
      'groupId': 'g:TMRT-110'
    },
    {
      'uid': 'NTMCC-LB01',
      'operator': 'NTMCC',
      'code': 'LB01',
      'name': {'zh': '頂埔'},
      'lat': 24.9600,
      'lon': 121.4190,
      'lineUids': ['NTMCC-LB'],
      'groupId': 'g:NTMCC-LB01'
    },
    {
      'uid': 'MG-MK01',
      'operator': 'MG',
      'code': 'MK01',
      'name': {'zh': '動物園'},
      'lat': 24.9960,
      'lon': 121.5790,
      'lineUids': ['MG-MK'],
      'groupId': 'g:MG-MK01'
    },
  ],
  'groups': [
    {
      'id': 'g:TMRT-112',
      'operator': 'TMRT',
      'name': {'zh': '文心森林公園', 'en': 'Wenxin Forest Park'},
      'lat': 24.1450,
      'lon': 120.6480,
      'stationUids': ['TMRT-112'],
      'codes': ['112'],
      'lineUids': ['TMRT-G']
    },
    {
      'id': 'g:TMRT-110',
      'operator': 'TMRT',
      'name': {'zh': '文心崇德'},
      'lat': 24.1720,
      'lon': 120.6850,
      'stationUids': ['TMRT-110'],
      'codes': ['110'],
      'lineUids': ['TMRT-G']
    },
    {
      'id': 'g:NTMCC-LB01',
      'operator': 'NTMCC',
      'name': {'zh': '頂埔'},
      'lat': 24.9600,
      'lon': 121.4190,
      'stationUids': ['NTMCC-LB01'],
      'codes': ['LB01'],
      'lineUids': ['NTMCC-LB']
    },
    {
      'id': 'g:MG-MK01',
      'operator': 'MG',
      'name': {'zh': '動物園'},
      'lat': 24.9960,
      'lon': 121.5790,
      'stationUids': ['MG-MK01'],
      'codes': ['MK01'],
      'lineUids': ['MG-MK']
    },
  ],
};

MetroCatalog catalog() => MetroCatalog.fromJson(kCatalogJson);

MetroDataRepository repoWith(http.Client client,
        {DateTime Function()? clock}) =>
    MetroDataRepository(
      api: MetroApiV2(client: client, baseUrl: 'https://test'),
      cache: MemoryMetroCache(),
      clock: clock,
    );

MetroLiveArrival live(String dest, int? minutes,
        {int status = 0, String line = 'G', String destId = ''}) =>
    MetroLiveArrival.fromJson({
      'LineID': line,
      'StationID': '112',
      'TripHeadSign': '往$dest',
      'DestinationStationID': destId.isEmpty ? dest : destId,
      'DestinationStationName': {'Zh_tw': dest, 'En': dest},
      'ServiceStatus': status,
      'EstimateTime': minutes,
      'UpdateTime': '2026-11-23T08:00:05+08:00',
    });

MetroStationBoard board(
        {List<MetroLiveArrival> liveList = const [],
        List<MetroUpcomingDeparture> scheduled = const []}) =>
    MetroStationBoard(
      system: 'TMRT',
      stationId: '112',
      source: liveList.isNotEmpty
          ? MetroArrivalSource.live
          : (scheduled.isNotEmpty
              ? MetroArrivalSource.scheduled
              : MetroArrivalSource.none),
      fetchedAt: DateTime(2026, 11, 23, 8, 0, 10),
      live: liveList,
      scheduled: scheduled,
      liveSupported: true,
      timetableSupported: true,
    );

class FakeBoards implements MetroStationBoardRepository {
  FakeBoards(this.result);
  MetroStationBoard Function(String system, String stationId) result;
  final calls = <String>[];
  final arrivalsOnlyFlags = <bool>[];

  @override
  Future<MetroStationBoard> load({
    required String system,
    required String stationId,
    Set<String> lineIds = const {},
    bool forceLive = false,
    bool arrivalsOnly = false,
  }) async {
    calls.add('$system/$stationId');
    arrivalsOnlyFlags.add(arrivalsOnly);
    return result(system, stationId);
  }
}

void main() {
  useTempFavoritesDb();

  group('MetroSystemAdapter（後端目錄 → TDX RailSystem，依 OAS 列舉）', () {
    test('NTMCC → NTMC, MG → TRTCMG, others unchanged', () {
      expect(MetroSystemAdapter.tdxRailSystem('NTMCC'), 'NTMC');
      expect(MetroSystemAdapter.tdxRailSystem('MG'), 'TRTCMG');
      for (final same in [
        'TRTC',
        'KRTC',
        'TYMC',
        'TMRT',
        'KLRT',
        'NTDLRT',
        'NTALRT'
      ]) {
        expect(MetroSystemAdapter.tdxRailSystem(same), same);
      }
    });

    test('targets use TDX system codes, station codes and TDX line ids', () {
      final c = catalog();
      final t = MetroSystemAdapter.targetsFor(c, c.groupById['g:NTMCC-LB01']!);
      expect(t, hasLength(1));
      expect(t.single.system, 'NTMC');
      expect(t.single.stationId, 'LB01');
      expect(t.single.lineIds, {'LB'});
      expect(
          MetroSystemAdapter.targetsFor(c, c.groupById['g:MG-MK01']!)
              .single
              .system,
          'TRTCMG');
    });
  });

  group('MetroNextArrival.pick（官方欄位優先，不推算）', () {
    final now = DateTime(2026, 11, 23, 8, 0);

    test('live: nearest per direction, sorted, uses EstimateTime as-is', () {
      final next = MetroNextArrival.pick([
        board(liveList: [live('北屯總站', 7), live('北屯總站', 3), live('高鐵臺中站', 5)])
      ], now);
      expect(next.map((n) => n.minutes), [3, 5]);
      expect(next.every((n) => n.isLive), isTrue);
      expect(next.first.destination.zh, '北屯總站');
    });

    test(
        'live entries without EstimateTime or with abnormal status are skipped',
        () {
      final next = MetroNextArrival.pick([
        board(liveList: [live('北屯總站', null), live('高鐵臺中站', 4, status: 3)])
      ], now);
      expect(next, isEmpty,
          reason: 'no fabricated time when the official field is null');
    });

    test('scheduled only when there is no live data, labelled scheduled', () {
      final next = MetroNextArrival.pick([
        board(scheduled: [
          MetroUpcomingDeparture(
            lineId: 'G',
            destinationName: const LocalizedText(zh: '北屯總站'),
            at: DateTime(2026, 11, 23, 8, 6),
            direction: 0,
          ),
        ]),
      ], now);
      expect(next.single.isLive, isFalse);
      expect(next.single.minutes, 6);
      expect(next.single.at, DateTime(2026, 11, 23, 8, 6));
    });

    test('live data wins over scheduled; nothing → empty', () {
      final b = board(liveList: [
        live('北屯總站', 2)
      ], scheduled: [
        MetroUpcomingDeparture(
            lineId: 'G',
            destinationName: const LocalizedText(zh: '高鐵臺中站'),
            at: DateTime(2026, 11, 23, 8, 1),
            direction: 1),
      ]);
      expect(MetroNextArrival.pick([b], now).single.isLive, isTrue);
      expect(MetroNextArrival.pick([board()], now), isEmpty);
    });
  });

  group('MetroDataRepository catalog sharing', () {
    test(
        'second load within TTL is served from memory (one request for both pages)',
        () async {
      var calls = 0;
      var t = DateTime(2026, 11, 23, 8);
      final repo = repoWith(MockClient((_) async {
        calls++;
        return http.Response(jsonEncode(kCatalogJson), 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }), clock: () => t);
      await Future.wait([repo.loadCatalog(), repo.loadCatalog()]);
      await repo.loadCatalog();
      expect(calls, 1);
      t = t.add(const Duration(minutes: 11));
      await repo.loadCatalog();
      expect(calls, 2, reason: 'memory copy expires after 10 minutes');
      await repo.loadCatalog(refresh: true);
      expect(calls, 3, reason: 'manual refresh skips the memory copy');
    });
  });

  group('NearbyMetroViewModel', () {
    NearbyMetroViewModel vm(http.Client client) => NearbyMetroViewModel(
        repository: repoWith(client), location: FakeLocation());

    test('ranks catalog stations by real distance from the page location',
        () async {
      final v = vm(MockClient((_) async => http.Response(
          jsonEncode(kCatalogJson), 200,
          headers: {'content-type': 'application/json; charset=utf-8'})));
      await v.update(24.1460, 120.6490); // 文心森林公園旁
      final list = v.state.data!;
      expect(list.first.group.id, 'g:TMRT-112');
      expect(list.first.distanceMeters, lessThan(200));
      expect(list.map((s) => s.group.id), isNot(contains('g:NTMCC-LB01')),
          reason: '20 km limit');
      expect(v.markerResults.first.id, 'g:TMRT-112');
    });

    test('invalid (0,0) location does not request anything', () async {
      var calls = 0;
      final v = vm(MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      }));
      await v.update(0, 0);
      expect(v.hasInvalidLocation, isTrue);
      expect(calls, 0);
    });

    test(
        'catalog failure is surfaced as an error (not an empty list) and can retry',
        () async {
      var fail = true;
      final v = vm(MockClient((_) async => fail
          ? http.Response('oops', 503)
          : http.Response(jsonEncode(kCatalogJson), 200,
              headers: {'content-type': 'application/json; charset=utf-8'})));
      await v.update(24.1460, 120.6490);
      expect(v.state.status, ViewState.error);
      expect(v.catalogError, isNotNull);
      fail = false;
      await v.update(24.1460, 120.6490, refresh: true);
      expect(v.state.status, ViewState.success);
    });
  });

  group('NearbyMetroList widget', () {
    Future<NearbyMetroViewModel> pump(WidgetTester tester, FakeBoards boards,
        {ThemeMode mode = ThemeMode.light,
        Locale locale = zhTW,
        bool fail = false}) async {
      final v = NearbyMetroViewModel(
        repository: repoWith(MockClient((_) async => fail
            ? http.Response('oops', 500)
            : http.Response(jsonEncode(kCatalogJson), 200,
                headers: {'content-type': 'application/json; charset=utf-8'}))),
        location: FakeLocation(),
      );
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<MetroStationBoardRepository>.value(value: boards),
          Provider<LifecycleCoordinator>(
              create: (_) => LifecycleCoordinator(listen: false),
              dispose: (_, c) => c.dispose()),
        ],
        child: buildTestApp(
          Scaffold(
            body: SingleChildScrollView(
              child: NearbyMetroList(
                  viewModel: v, onStationTap: (_, __) {}, onRetry: () {}),
            ),
          ),
          themeMode: mode,
          locale: locale,
        ),
      ));
      await tester.runAsync(() => v.update(24.1460, 120.6490));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      return v;
    }

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
          'live arrival card: name, code, line, distance, live tag, minutes, update time ($mode)',
          (tester) async {
        final boards =
            FakeBoards((s, id) => board(liveList: [live('北屯總站', 3)]));
        final v = await pump(tester, boards, mode: mode);
        expect(find.text('文心森林公園'), findsOneWidget);
        expect(find.text('112'), findsOneWidget);
        expect(find.text('綠線'), findsWidgets);
        expect(find.textContaining('公尺'), findsWidgets);
        expect(find.text('即時'), findsWidgets);
        expect(find.textContaining('往 北屯總站'), findsWidgets);
        expect(find.textContaining('3 分鐘'), findsWidgets);
        expect(find.textContaining('即時資訊更新於'), findsWidgets);
        expect(boards.arrivalsOnlyFlags, everyElement(isTrue),
            reason: 'cards only fetch arrival data');
        expect(tester.takeException(), isNull);
        v.dispose();
      });
    }

    testWidgets('no live and no timetable → 暫無即時資訊, never a fabricated time',
        (tester) async {
      final v = await pump(tester, FakeBoards((s, id) => board()));
      expect(find.text('暫無即時資訊'), findsWidgets);
      expect(find.textContaining('分鐘'), findsNothing);
      v.dispose();
    });

    testWidgets(
        'Taichung (no LiveBoard / StationTimeTable in OAS) → 暫無即時資訊 + official headway',
        (tester) async {
      final v = await pump(
        tester,
        FakeBoards((s, id) => MetroStationBoard(
              system: 'TMRT',
              stationId: '112',
              source: MetroArrivalSource.none,
              fetchedAt: DateTime(2026, 11, 23, 8),
              headway: const MetroHeadway(
                  start: '06:00',
                  end: '24:00',
                  minMinutes: 6,
                  maxMinutes: 10,
                  peak: '0'),
            )),
      );
      expect(find.text('暫無即時資訊'), findsWidgets);
      expect(find.text('預估等候 6–10 分鐘（依預定班距）'), findsWidgets);
      expect(find.text('即時'), findsNothing);
      v.dispose();
    });

    testWidgets(
        'equal min/max headway shows a single value, not "20–20" (device regression)',
        (tester) async {
      final v = await pump(
        tester,
        FakeBoards((s, id) => MetroStationBoard(
              system: 'TMRT',
              stationId: '112',
              source: MetroArrivalSource.none,
              fetchedAt: DateTime(2026, 11, 23, 23),
              headway: const MetroHeadway(
                  start: '00:00',
                  end: '23:59',
                  minMinutes: 20,
                  maxMinutes: 20,
                  peak: '0'),
            )),
      );
      expect(find.text('預估等候 20 分鐘（依預定班距）'), findsWidgets);
      expect(find.textContaining('20–20'), findsNothing);
      v.dispose();
    });

    testWidgets('timetable only → 預定 tag with departure time', (tester) async {
      final v = await pump(
        tester,
        FakeBoards((s, id) => board(scheduled: [
              MetroUpcomingDeparture(
                lineId: 'G',
                destinationName: const LocalizedText(zh: '北屯總站'),
                at: DateTime.now().add(const Duration(minutes: 8)),
                direction: 0,
              ),
            ])),
      );
      expect(find.text('預定'), findsWidgets);
      expect(find.text('即時'), findsNothing);
      expect(find.textContaining('發車'), findsWidgets);
      v.dispose();
    });

    testWidgets('catalog failure shows an error with retry (English)',
        (tester) async {
      final v = await pump(tester, FakeBoards((s, id) => board()),
          fail: true, locale: en);
      expect(find.text("Couldn't load metro stations"), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      v.dispose();
    });

    testWidgets('large text scale on a small phone does not overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320 * 2, 568 * 2);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      final v = await pump(
          tester,
          FakeBoards((s, id) =>
              board(liveList: [live('北屯總站', 3), live('高鐵臺中站', 12)])));
      expect(tester.takeException(), isNull);
      v.dispose();
    });
    testWidgets(
        'station detail: AppCustomBar shows the station name and X calls onClose',
        (tester) async {
      final boards = FakeBoards((s, id) => board(liveList: [live('北屯總站', 3)]));
      final v = await pump(tester, boards);
      final catalog = v.catalog!;
      final station = v.state.data!.first;
      var closed = 0;
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<MetroStationBoardRepository>.value(value: boards),
          Provider<LifecycleCoordinator>(
              create: (_) => LifecycleCoordinator(listen: false),
              dispose: (_, c) => c.dispose()),
        ],
        child: buildTestApp(
          Scaffold(
              body: NearbyMetroStationDetail(
                  catalog: catalog, station: station, onClose: () => closed++)),
          locale: zhTW,
        ),
      ));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(
          find.descendant(
              of: find.byType(AppBar), matching: find.text('文心森林公園')),
          findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(closed, 1);
      expect(tester.takeException(), isNull);
      v.dispose();
    });
  });
}

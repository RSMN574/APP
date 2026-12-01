import 'package:com.rsmn574.app/core/location/location_service.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_board_models.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_models.dart';
import 'package:com.rsmn574.app/features/metro/data/repositories/metro_station_board_repository.dart';
import 'package:com.rsmn574.app/features/metro/data/state/metro_nearby_view_model.dart';
import 'package:com.rsmn574.app/features/metro/data/state/metro_provider.dart';
import 'package:com.rsmn574.app/features/metro/data/state/metro_station_board_view_model.dart';
import 'package:com.rsmn574.app/features/metro/data/widgets/metro_nearby_tab.dart';
import 'package:com.rsmn574.app/features/metro/data/widgets/metro_station_board_section.dart';
import 'package:com.rsmn574.app/features/startup/data/state/startup_provider.dart';
import 'package:com.rsmn574.app/features/startup/data/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/city/city_auto_detector_test.dart' show FakeLocation;
import '../../helpers/test_app.dart';

class _BoardRepo implements MetroStationBoardRepository {
  _BoardRepo(this.board);
  MetroStationBoard board;
  @override
  Future<MetroStationBoard> load({required String system, required String stationId, Set<String> lineIds = const {}, bool forceLive = false, bool arrivalsOnly = false}) async =>
      board;
}

MetroLiveArrival _live(String dest, int? minutes, {int status = 0}) => MetroLiveArrival.fromJson({
      'LineID': 'BL', 'StationID': 'BL12', 'TripHeadSign': '往$dest',
      'DestinationStationName': {'Zh_tw': dest}, 'ServiceStatus': status, 'EstimateTime': minutes,
      'UpdateTime': '2026-11-23T08:00:05+08:00',
    });

MetroCatalog _catalog() => MetroCatalog.fromJson({
      'version': 't',
      'systems': [{'code': 'TMRT', 'name': {'zh': '台中捷運'}, 'lineUids': ['TMRT-G']}],
      'lines': [{'uid': 'TMRT-G', 'operator': 'TMRT', 'id': 'G', 'name': {'zh': '綠線'}, 'color': '8CC540', 'stationUids': ['A', 'B']}],
      'stations': [
        {'uid': 'A', 'operator': 'TMRT', 'code': '112', 'name': {'zh': '文心森林公園'}, 'lat': 24.1450, 'lon': 120.6480, 'lineUids': ['TMRT-G'], 'groupId': 'GA'},
        {'uid': 'B', 'operator': 'TMRT', 'code': '110', 'name': {'zh': '文心崇德'}, 'lat': 24.1720, 'lon': 120.6850, 'lineUids': ['TMRT-G'], 'groupId': 'GB'},
      ],
      'groups': [
        {'id': 'GA', 'operator': 'TMRT', 'name': {'zh': '文心森林公園'}, 'lat': 24.1450, 'lon': 120.6480, 'stationUids': ['A'], 'codes': ['112'], 'lineUids': ['TMRT-G']},
        {'id': 'GB', 'operator': 'TMRT', 'name': {'zh': '文心崇德'}, 'lat': 24.1720, 'lon': 120.6850, 'stationUids': ['B'], 'codes': ['110'], 'lineUids': ['TMRT-G']},
      ],
    });

Future<MetroStationBoardViewModel> _pumpBoard(WidgetTester tester, MetroStationBoard board, {ThemeMode mode = ThemeMode.light}) async {
  final vm = MetroStationBoardViewModel(
    repository: _BoardRepo(board),
    targets: [MetroBoardTarget(system: board.system, stationId: board.stationId)],
  );
  await tester.pumpWidget(buildTestApp(
    ChangeNotifierProvider.value(
      value: vm,
      child: Scaffold(body: SingleChildScrollView(child: MetroStationBoardSection(catalog: _catalog()))),
    ),
    themeMode: mode,
  ));
  await vm.load();
  await tester.pump();
  return vm;
}

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('live board: labelled live, minutes, arriving, update time ($mode)', (tester) async {
      final vm = await _pumpBoard(
        tester,
        MetroStationBoard(
          system: 'TRTC', stationId: 'BL12', source: MetroArrivalSource.live, fetchedAt: DateTime(2026), liveSupported: true,
          live: [_live('南港展覽館', 3), _live('頂埔', 0), _live('亞東醫院', null, status: 3)],
        ),
        mode: mode,
      );
      expect(find.text('即時到站'), findsOneWidget);
      expect(find.text('3 分鐘'), findsOneWidget);
      expect(find.text('即將進站'), findsOneWidget);
      expect(find.text('末班車已過'), findsOneWidget);
      expect(find.textContaining('即時資訊更新於'), findsOneWidget);
      expect(find.textContaining('預定時刻'), findsNothing);
      expect(vm.isAutoRefreshing, isTrue, reason: 'live data refreshes every 30 s');
      // 自動刷新計時器在 ViewModel dispose 時停止（離開車站詳情時）。
      vm.dispose();
      expect(vm.isAutoRefreshing, isFalse);
    });
  }

  testWidgets('scheduled board is never labelled live', (tester) async {
    final now = DateTime.now();
    (await _pumpBoard(
      tester,
      MetroStationBoard(
        system: 'TRTC', stationId: 'BL12', source: MetroArrivalSource.scheduled, fetchedAt: now, liveSupported: true,
        scheduled: [MetroUpcomingDeparture(lineId: 'BL', destinationName: const LocalizedText(zh: '頂埔'), at: now.add(const Duration(minutes: 5)), direction: 1)],
        headway: const MetroHeadway(start: '06:00', end: '24:00', minMinutes: 4, maxMinutes: 8, peak: '0'),
      ),
    ))
        .dispose();
    expect(find.text('預定時刻（非即時資料）'), findsOneWidget);
    expect(find.text('暫無即時資料'), findsOneWidget);
    expect(find.text('即時到站'), findsNothing);
    expect(find.textContaining('往 頂埔'), findsOneWidget);
    expect(find.text('預估等候 4–8 分鐘（依預定班距）'), findsOneWidget);
  });

  testWidgets('TMRT: says live is not provided, shows first/last and exits', (tester) async {
    (await _pumpBoard(
      tester,
      MetroStationBoard(
        system: 'TMRT', stationId: '110', source: MetroArrivalSource.none, fetchedAt: DateTime(2026),
        firstLast: [
          MetroFirstLast.fromJson({'LineID': 'G', 'StationID': '110', 'DestinationStationName': {'Zh_tw': '高鐵臺中站'},
            'FirstTrainTime': '06:00', 'LastTrainTime': '23:59', 'ServiceDay': {'Monday': true}}),
        ],
        exits: [
          MetroExit.fromJson({'ExitID': '1', 'ExitName': {'Zh_tw': '1號出口'}, 'LocationDescription': '文心路', 'Stair': true, 'Escalator': 1, 'Elevator': true}),
        ],
      ),
    ))
        .dispose();
    expect(find.text('此系統未提供即時到站資料'), findsOneWidget);
    expect(find.textContaining('首班 06:00'), findsOneWidget);
    expect(find.text('1號出口'), findsOneWidget);
    expect(find.textContaining('電梯'), findsOneWidget);
  });

  testWidgets('Nearby tab: nearest card, distance, relocate re-queries GPS', (tester) async {
    final loc = FakeLocation();
    final metro = MetroProvider();
    // 以測試目錄取代網路載入。
    metro.debugSetCatalog(_catalog());
    final nearby = MetroNearbyViewModel(location: loc);
    await tester.pumpWidget(buildTestApp(MultiProvider(
      providers: [
        Provider<LocationService>.value(value: loc),
        ChangeNotifierProvider.value(value: metro),
        ChangeNotifierProvider.value(value: nearby),
      ],
      child: const Scaffold(body: MetroNearbyTab()),
    )));
    await tester.pump();
    await tester.pump();
    expect(loc.calls, 1, reason: 'located once when the tab opens');
    expect(find.text('最近的捷運站'), findsOneWidget);
    expect(find.text('文心森林公園'), findsOneWidget);
    expect(find.textContaining('公里'), findsWidgets);
    await tester.tap(find.text('重新定位'));
    await tester.pump();
    await tester.pump();
    expect(loc.calls, 2);
    nearby.dispose();
  });

  group('Splash timing', () {
    test('splash stays until the entrance animation has finished', () async {
      SharedPreferences.setMockInitialValues({'onboarding_completed': true});
      final p = StartupProvider(minimumSplashDuration: SplashPage.minimumVisible);
      final sw = Stopwatch()..start();
      await p.load();
      expect(sw.elapsed, greaterThanOrEqualTo(SplashPage.entranceDuration));
      expect(SplashPage.minimumVisible, greaterThan(SplashPage.entranceDuration));
      expect(p.isLoading, isFalse);
      expect(p.shouldShowOnboarding, isFalse);
    });

    testWidgets('SplashPage renders in light and dark without overflow', (tester) async {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(buildTestApp(const SplashPage(), themeMode: mode));
        await tester.pump(SplashPage.entranceDuration);
        expect(find.text('台灣通'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}

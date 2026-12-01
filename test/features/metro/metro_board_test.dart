import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:com.rsmn574.app/core/location/location_models.dart';
import 'package:com.rsmn574.app/core/state/load_state.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_board_models.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_models.dart';
import 'package:com.rsmn574.app/features/metro/data/repositories/metro_station_board_repository.dart';
import 'package:com.rsmn574.app/features/metro/data/services/metro_schedule_calculator.dart';
import 'package:com.rsmn574.app/features/metro/data/services/metro_tdx_service.dart';
import 'package:com.rsmn574.app/features/metro/data/state/metro_nearby_view_model.dart';
import 'package:com.rsmn574.app/features/metro/data/state/metro_station_board_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/city/city_auto_detector_test.dart' show FakeLocation;

Map<String, Object?> _name(String zh, [String? en]) => {'Zh_tw': zh, if (en != null) 'En': en};
Map<String, Object?> _days({bool weekend = true}) => {
      'Monday': true, 'Tuesday': true, 'Wednesday': true, 'Thursday': true, 'Friday': true,
      'Saturday': weekend, 'Sunday': weekend, 'NationalHolidays': weekend,
    };

Map<String, dynamic> _timetable(List<String> times, {String dest = '南港展覽館', bool weekend = true, String line = 'BL'}) => {
      'LineID': line, 'StationID': 'BL12', 'Direction': 0, 'DestinationStaionID': 'BL23',
      'DestinationStationName': _name(dest), 'ServiceDay': _days(weekend: weekend),
      'Timetables': [
        for (var i = 0; i < times.length; i++) {'Sequence': i + 1, 'TrainNo': '', 'ArrivalTime': times[i], 'DepartureTime': times[i]}
      ],
    };

/// 可控的假 Service：計數各端點呼叫、可指定失敗。
class FakeMetroService extends MetroTdxService {
  FakeMetroService() : super(client: null);
  final calls = <String, int>{};
  Set<String> failing = {};
  List<MetroLiveArrival> live = [];

  Future<List<T>> _do<T>(String name, List<T> value) async {
    calls.update(name, (v) => v + 1, ifAbsent: () => 1);
    if (failing.contains(name)) throw Exception('$name down');
    return value;
  }

  @override
  Future<List<MetroLiveArrival>> liveBoard(String system, String stationId) => _do('live', live);
  @override
  Future<List<MetroStationTimetable>> stationTimetable(String system, String stationId) =>
      _do('tt', [MetroStationTimetable.fromJson(_timetable(['08:00', '08:06', '08:12', '08:18']))]);
  @override
  Future<List<MetroFirstLast>> firstLast(String system, String stationId) => _do('fl', [
        MetroFirstLast.fromJson({
          'LineID': 'BL', 'StationID': stationId, 'DestinationStationName': _name('頂埔'),
          'FirstTrainTime': '06:00', 'LastTrainTime': '00:05', 'ServiceDay': _days(),
        })
      ]);
  @override
  Future<List<MetroExit>> exits(String system, String stationId) => _do('exit', [
        MetroExit.fromJson({'ExitID': '1', 'ExitName': _name('1號出口'), 'LocationDescription': '', 'Stair': true, 'Escalator': 0, 'Elevator': true,
          'ExitPosition': {'PositionLat': 25.0, 'PositionLon': 121.5}})
      ]);
  @override
  Future<List<MetroFrequency>> frequency(String system) => _do('freq', [
        MetroFrequency.fromJson({
          'LineID': 'BL', 'RouteID': 'BL-1', 'ServiceDay': _days(),
          'Headways': [
            {'PeakFlag': '1', 'StartTime': '07:00', 'EndTime': '09:00', 'MinHeadwayMins': 3, 'MaxHeadwayMins': 6},
            {'PeakFlag': '0', 'StartTime': '09:00', 'EndTime': '23:00', 'MinHeadwayMins': 6, 'MaxHeadwayMins': 10},
          ],
        })
      ]);
}

class _FlakyRepo implements MetroStationBoardRepository {
  bool fail = false;
  @override
  Future<MetroStationBoard> load({required String system, required String stationId, Set<String> lineIds = const {}, bool forceLive = false, bool arrivalsOnly = false}) async {
    if (fail) throw const MetroBoardUnavailable(['down']);
    return MetroStationBoard(system: system, stationId: stationId, source: MetroArrivalSource.scheduled, fetchedAt: DateTime(2026),
        scheduled: [MetroUpcomingDeparture(lineId: 'BL', destinationName: const LocalizedText(zh: '頂埔'), at: DateTime(2026), direction: 0)]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OAS model parsing', () {
    test('LiveBoard: typo field, nullable EstimateTime, ServiceStatus codes', () {
      final a = MetroLiveArrival.fromJson({
        'LineID': 'BL', 'LineName': _name('板南線', 'Bannan Line'), 'StationID': 'BL12',
        'TripHeadSign': '往頂埔', 'DestinationStaionID': 'BL01', // 只有 OAS 拼錯的欄位
        'DestinationStationName': _name('頂埔', 'Dingpu'),
        'ServiceStatus': 3, 'EstimateTime': null, 'UpdateTime': '2026-11-23T08:00:05+08:00',
      });
      expect(a.destinationId, 'BL01');
      expect(a.estimateMinutes, isNull);
      expect(a.status, MetroServiceStatus.lastTrainPassed);
      expect(a.destinationName.en, 'Dingpu');
      expect(a.updatedAt, isNotNull);
      expect(MetroServiceStatus.fromCode(99), MetroServiceStatus.unknown);
    });

    test('StationExit facilities and position', () {
      final e = MetroExit.fromJson({
        'ExitID': 'M1', 'ExitName': _name('M1出口'), 'LocationDescription': '忠孝西路', 'Stair': false,
        'Escalator': 2, 'Elevator': true, 'ExitPosition': {'PositionLat': 25.0466, 'PositionLon': 121.5173},
      });
      expect(e.hasElevator, isTrue);
      expect(e.escalators, 2);
      expect(e.latitude, 25.0466);
    });

    test('missing optional fields do not throw', () {
      expect(() => MetroStationTimetable.fromJson({'LineID': 'G'}), returnsNormally);
      expect(MetroFrequency.fromJson({'LineID': 'G'}).headways, isEmpty);
    });
  });

  group('MetroScheduleCalculator', () {
    const calc = MetroScheduleCalculator();

    test('next departures per destination, only future trains', () {
      final t = MetroStationTimetable.fromJson(_timetable(['08:00', '08:06', '08:12', '08:18', '08:24']));
      final up = calc.upcoming([t], DateTime(2026, 11, 23, 8, 7), perDestination: 2); // 週一
      expect(up.map((d) => '${d.at.hour}:${d.at.minute}'), ['8:12', '8:18']);
    });

    test('00:30 belongs to the previous service day', () {
      final t = MetroStationTimetable.fromJson(_timetable(['23:50', '00:10', '00:30']));
      final up = calc.upcoming([t], DateTime(2026, 11, 24, 0, 5)); // 週二凌晨 → 週一營運日
      expect(up.map((d) => d.at), [DateTime(2026, 11, 24, 0, 10), DateTime(2026, 11, 24, 0, 30)]);
    });

    test('weekday-only timetable is not used on Sunday', () {
      final t = MetroStationTimetable.fromJson(_timetable(['10:00'], weekend: false));
      expect(calc.upcoming([t], DateTime(2026, 11, 22, 9)), isEmpty); // 2026-11-22 週日
      expect(calc.upcoming([t], DateTime(2026, 11, 23, 9)), hasLength(1));
    });

    test('current headway picks the window containing now for the station lines', () {
      final f = MetroFrequency.fromJson({
        'LineID': 'BL', 'RouteID': 'BL-1', 'ServiceDay': _days(),
        'Headways': [
          {'PeakFlag': '1', 'StartTime': '07:00', 'EndTime': '09:00', 'MinHeadwayMins': 3, 'MaxHeadwayMins': 6},
        ],
      });
      expect(calc.currentHeadway([f], {'BL'}, DateTime(2026, 11, 23, 8))!.minMinutes, 3);
      expect(calc.currentHeadway([f], {'BL'}, DateTime(2026, 11, 23, 10)), isNull);
      expect(calc.currentHeadway([f], {'R'}, DateTime(2026, 11, 23, 8)), isNull);
    });

    test('whole-day window 00:00–23:59 applies during the day (regression)', () {
      final f = MetroFrequency.fromJson({
        'LineID': 'G', 'RouteID': 'G-1', 'ServiceDay': _days(),
        'Headways': [
          {'PeakFlag': '0', 'StartTime': '00:00', 'EndTime': '23:59', 'MinHeadwayMins': 6, 'MaxHeadwayMins': 10},
        ],
      });
      expect(calc.currentHeadway([f], {'G'}, DateTime(2026, 11, 23, 19, 14))!.minMinutes, 6);
      expect(calc.currentHeadway([f], {'G'}, DateTime(2026, 11, 23, 8))!.maxMinutes, 10);
      // 午夜後到營運日分界前（末班車仍在行駛）也適用；先前此區間會漏掉班距（測試在 00:08 失敗發現）。
      expect(calc.currentHeadway([f], {'G'}, DateTime(2026, 11, 24, 0, 8))!.minMinutes, 6);
      expect(calc.currentHeadway([f], {'G'}, DateTime(2026, 11, 24, 3, 59))!.minMinutes, 6);
      expect(calc.currentHeadway([f], {'G'}, DateTime(2026, 11, 23, 23, 59, 30))!.minMinutes, 6);
    });

    test('late-night window 23:00–01:00 still spans midnight', () {
      final f = MetroFrequency.fromJson({
        'LineID': 'G', 'RouteID': 'G-1', 'ServiceDay': _days(),
        'Headways': [
          {'PeakFlag': '0', 'StartTime': '23:00', 'EndTime': '01:00', 'MinHeadwayMins': 10, 'MaxHeadwayMins': 15},
        ],
      });
      expect(calc.currentHeadway([f], {'G'}, DateTime(2026, 11, 24, 0, 30))!.minMinutes, 10);
      expect(calc.currentHeadway([f], {'G'}, DateTime(2026, 11, 23, 22)), isNull);
    });
  });

  group('TdxMetroStationBoardRepository', () {
    late FakeMetroService service;
    late TdxMetroStationBoardRepository repo;
    setUp(() {
      service = FakeMetroService();
      repo = TdxMetroStationBoardRepository(service: service, clock: () => DateTime(2026, 11, 23, 8, 1));
    });

    test('TMRT has no LiveBoard/StationTimeTable per OAS: not requested', () async {
      final b = await repo.load(system: 'TMRT', stationId: '110', lineIds: {'G'});
      expect(service.calls['live'], isNull);
      expect(service.calls['tt'], isNull);
      expect(b.liveSupported, isFalse);
      expect(b.source, MetroArrivalSource.none);
      expect(b.firstLast, isNotEmpty);
      expect(b.exits, isNotEmpty);
    });

    test('no live rows → scheduled source, never labelled live', () async {
      final b = await repo.load(system: 'TRTC', stationId: 'BL12', lineIds: {'BL'});
      expect(b.source, MetroArrivalSource.scheduled);
      expect(b.scheduled.first.at, DateTime(2026, 11, 23, 8, 6));
      expect(b.headway!.minMinutes, 3);
    });

    test('live failure falls back to the timetable and records a partial error', () async {
      service.failing = {'live'};
      final b = await repo.load(system: 'TRTC', stationId: 'BL12');
      expect(b.source, MetroArrivalSource.scheduled);
      expect(b.partialErrors.single, startsWith('LiveBoard'));
    });

    test('everything failing throws', () async {
      service.failing = {'live', 'tt', 'fl', 'exit', 'freq'};
      expect(repo.load(system: 'TRTC', stationId: 'BL12'), throwsA(isA<MetroBoardUnavailable>()));
    });

    test('static data is cached; live refresh can be forced', () async {
      service.live = [
        MetroLiveArrival.fromJson({'LineID': 'BL', 'StationID': 'BL12', 'ServiceStatus': 0, 'EstimateTime': 2})
      ];
      await repo.load(system: 'TRTC', stationId: 'BL12');
      final b = await repo.load(system: 'TRTC', stationId: 'BL12');
      expect(b.source, MetroArrivalSource.live);
      expect(service.calls['tt'], 1);
      expect(service.calls['live'], 1);
      await repo.load(system: 'TRTC', stationId: 'BL12', forceLive: true);
      expect(service.calls['live'], 2);
      expect(service.calls['tt'], 1);
    });
  });

  group('MetroStationBoardViewModel', () {
    test('loading → success; refresh keeps data as refreshing; error keeps previous', () async {
      final service = FakeMetroService();
      final repo = TdxMetroStationBoardRepository(service: service);
      final vm = MetroStationBoardViewModel(
        repository: repo,
        targets: const [MetroBoardTarget(system: 'TRTC', stationId: 'BL12', lineIds: {'BL'})],
      );
      final seen = <ViewState>[];
      vm.addListener(() => seen.add(vm.state.status));
      await vm.load();
      expect(seen, [ViewState.loading, ViewState.success]);

      seen.clear();
      await vm.load(refresh: true);
      expect(seen.first, ViewState.refreshing);
      expect(vm.state.status, ViewState.success);

      vm.dispose();
    });

    test('a failed refresh keeps the last good boards', () async {
      final repo = _FlakyRepo();
      final vm = MetroStationBoardViewModel(
        repository: repo,
        targets: const [MetroBoardTarget(system: 'TRTC', stationId: 'BL12')],
      );
      await vm.load();
      expect(vm.state.status, ViewState.success);
      repo.fail = true;
      await vm.load(refresh: true);
      expect(vm.state.hasError, isTrue);
      expect(vm.state.data, isNotNull, reason: 'last good data is kept');
      vm.dispose();
    });

    test('static data stays served from cache when only live fails', () async {
      final service = FakeMetroService();
      final vm = MetroStationBoardViewModel(
        repository: TdxMetroStationBoardRepository(service: service),
        targets: const [MetroBoardTarget(system: 'TRTC', stationId: 'BL12')],
      );
      await vm.load();
      service.failing = {'live', 'tt', 'fl', 'exit', 'freq'};
      await vm.load(refresh: true);
      expect(vm.state.status, ViewState.success, reason: '6h cache covers the outage');
      expect(vm.state.data!.single.partialErrors.single, startsWith('LiveBoard'));
      vm.dispose();
    });

    test('registers with the lifecycle coordinator and unregisters on dispose', () async {
      final coordinator = LifecycleCoordinator(listen: false);
      final vm = MetroStationBoardViewModel(
        repository: TdxMetroStationBoardRepository(service: FakeMetroService()),
        targets: const [MetroBoardTarget(system: 'TRTC', stationId: 'BL12')],
        lifecycle: coordinator,
      );
      expect(coordinator.participantCount, 1);
      vm.dispose();
      expect(coordinator.participantCount, 0);
    });

    test('live data starts auto refresh; background stops it', () async {
      final service = FakeMetroService()
        ..live = [MetroLiveArrival.fromJson({'LineID': 'BL', 'StationID': 'BL12', 'ServiceStatus': 0, 'EstimateTime': 2})];
      final coordinator = LifecycleCoordinator(listen: false);
      final vm = MetroStationBoardViewModel(
        repository: TdxMetroStationBoardRepository(service: service),
        targets: const [MetroBoardTarget(system: 'TRTC', stationId: 'BL12')],
        lifecycle: coordinator,
      );
      await vm.load();
      expect(vm.isAutoRefreshing, isTrue);
      coordinator.handleStateChange(AppLifecycleState.paused);
      expect(vm.isAutoRefreshing, isFalse);
      coordinator.handleStateChange(AppLifecycleState.resumed);
      expect(vm.isAutoRefreshing, isTrue);
      vm.dispose();
    });
  });

  group('MetroNearbyViewModel', () {
    MetroCatalog catalog() => MetroCatalog.fromJson({
          'version': 't',
          'systems': [
            {'code': 'TMRT', 'name': {'zh': '台中捷運'}, 'lineUids': ['TMRT-G']}
          ],
          'lines': [
            {'uid': 'TMRT-G', 'operator': 'TMRT', 'id': 'G', 'name': {'zh': '綠線'}, 'stationUids': ['A', 'B', 'C']}
          ],
          'stations': [
            for (final (uid, lat, lon) in [('A', 24.1450, 120.6480), ('B', 24.1720, 120.6850), ('C', 25.0478, 121.5170)])
              {'uid': uid, 'operator': 'TMRT', 'code': uid, 'name': {'zh': '站$uid'}, 'lat': lat, 'lon': lon, 'lineUids': ['TMRT-G'], 'groupId': 'G$uid'}
          ],
          'groups': [
            for (final (uid, lat, lon) in [('A', 24.1450, 120.6480), ('B', 24.1720, 120.6850), ('C', 25.0478, 121.5170)])
              {'id': 'G$uid', 'operator': 'TMRT', 'name': {'zh': '站$uid'}, 'lat': lat, 'lon': lon, 'stationUids': [uid], 'codes': [uid], 'lineUids': ['TMRT-G']}
          ],
        });

    test('ranks by great-circle distance and drops far stations', () async {
      final vm = MetroNearbyViewModel(location: FakeLocation()); // 台中市政府附近
      await vm.locate(catalog());
      final list = vm.state.data!;
      expect(list.map((e) => e.group.id), ['GA', 'GB'], reason: 'Taipei (C) is beyond 20 km');
      expect(list.first.distanceMeters, inInclusiveRange(1800, 2000));
      expect(vm.nearest!.group.id, 'GA');
    });

    test('permission denied becomes an error state with the status', () async {
      final loc = FakeLocation()..next = const LocationResult(LocationStatus.permissionDenied);
      final vm = MetroNearbyViewModel(location: loc);
      await vm.locate(catalog());
      expect(vm.state.hasError, isTrue);
      expect(vm.locationStatus, LocationStatus.permissionDenied);
    });

    test('relocating with existing results shows refreshing, not a blank page', () async {
      final vm = MetroNearbyViewModel(location: FakeLocation());
      await vm.locate(catalog());
      final seen = <ViewState>[];
      vm.addListener(() => seen.add(vm.state.status));
      await vm.locate(catalog());
      expect(seen.first, ViewState.refreshing);
    });
  });
}

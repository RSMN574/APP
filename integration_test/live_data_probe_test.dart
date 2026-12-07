// 正式資料來源探針（實機用，不在預設測試內）。
//
// 目的：確認每個資料來源在「正式後端／TDX」下真的回傳資料（App 已不直連 MySQL），
// 找出「UI 有元件但沒有資料」的真正故障層。每個來源只呼叫一次。
//
// 執行（需要正式的 dart_defines.json，輸出不含 Token 或連線資訊）：
//   flutter test integration_test/live_data_probe_test.dart -d <device> \
//     --dart-define-from-file=dart_defines.json --dart-define=LIVE_PROBE=true
//
// 每一列輸出：PROBE|名稱|ok/empty/error|筆數|毫秒|樣本或錯誤分類
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/location/district_lookup_service.dart';
import 'package:com.rsmn574.app/features/airport/data/repositories/airport_repository.dart';
import 'package:com.rsmn574.app/features/bus/data/repositories/bus_repository.dart';
import 'package:com.rsmn574.app/features/bus/data/repositories/bus_schedule_repository.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_route_service.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_station_service.dart';
import 'package:com.rsmn574.app/features/bus/data/services/get_bus_time.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/repositories/ev_station_repository.dart';
import 'package:com.rsmn574.app/features/metro/data/repositories/metro_data_repository.dart';
import 'package:com.rsmn574.app/features/metro/data/repositories/metro_station_board_repository.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/model/nearby_station_result.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/repositories/nearby_stations_repository.dart';
import 'package:com.rsmn574.app/features/parking/data/repositories/parking_repository.dart';
import 'package:com.rsmn574.app/features/railway/data/repositories/railway_repository.dart';
import 'package:com.rsmn574.app/features/railway/data/services/thsr/thsr_station_service.dart';
import 'package:com.rsmn574.app/features/railway/data/services/tra/tra_station_service.dart';
import 'package:com.rsmn574.app/features/traffic/data/repositories/traffic_repository.dart';
import 'package:com.rsmn574.app/features/transit_alerts/data/repositories/transit_alert_repository.dart';
import 'package:com.rsmn574.app/features/weather/data/repositories/weather_repository.dart';
import 'package:com.rsmn574.app/features/youbike/data/repositories/bike_repository.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';

const _enabled = bool.fromEnvironment('LIVE_PROBE');

// 臺中市政府附近（手機實際所在城市）；臺北車站附近用於有 LiveBoard 的捷運。
const _txgLat = 24.1618, _txgLon = 120.6469;

int _count(Object? v) => switch (v) {
      List l => l.length,
      Map m => m.length,
      Iterable i => i.length,
      null => 0,
      _ => 1,
    };

String _sample(Object? v) {
  Object? first = v;
  if (v is List && v.isNotEmpty) first = v.first;
  final s = '$first'.replaceAll('\n', ' ');
  return AppErrorHandler.sanitize(
      s.length > 140 ? '${s.substring(0, 140)}…' : s);
}

Future<Object?> _probe(String name, Future<Object?> Function() run,
    {int Function(Object?)? count}) async {
  final sw = Stopwatch()..start();
  try {
    final v = await run().timeout(const Duration(seconds: 25));
    final n = (count ?? _count)(v);
    debugPrint(
        'PROBE|$name|${n == 0 ? 'empty' : 'ok'}|$n|${sw.elapsedMilliseconds}|${_sample(v)}');
    return v;
  } catch (e) {
    final cat = AppErrorHandler.classify(e).name;
    final msg = AppErrorHandler.sanitize('$e'.split('\n').first);
    debugPrint(
        'PROBE|$name|error|0|${sw.elapsedMilliseconds}|$cat ${msg.length > 160 ? msg.substring(0, 160) : msg}');
    return null;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  debugPrint = debugPrintSynchronously;

  testWidgets('live data probe', (tester) async {
    final l10n = lookupAppLocalizations(const Locale('zh'));
    final today = DateTime.now();
    final ymd = DateFormat('yyyy-MM-dd').format(today);

    // ── 公車 ──
    const bus = BusRepository();
    final routes =
        await _probe('bus.routes(Taichung)', () => bus.fetchRoutes('Taichung'));
    String? routeId;
    if (routes is List && routes.isNotEmpty) {
      final r300 = routes.cast<dynamic>().firstWhere(
          (r) => '${r.routeZh}' == '300',
          orElse: () => routes.first);
      routeId = '${r300.routeID}';
      debugPrint('PROBE|bus.route.pick|ok|1|0|${r300.routeZh} id=$routeId');
    }
    await _probe('bus.routeWithStops(300)',
        () => bus.fetchRouteWithStops(routeName: '300', city: 'Taichung'));
    if (routeId != null) {
      await _probe(
          'bus.eta(300)', () => fetchBusTime('300', 'Taichung', routeId!));
      await _probe('bus.position(300)',
          () => fetchBusRealtimePosition('300', 'Taichung', routeId!));
    }
    await _probe('bus.schedule(300)', () async {
      final r = await BusScheduleRepository()
          .load(city: 'Taichung', routeName: '300', routeId: routeId);
      return r;
    }, count: (v) => v == null ? 0 : 1);
    await _probe('bus.stopInfo(臺中市政府)',
        () => bus.loadStopInfo(stopName: '臺中市政府', city: 'Taichung', l10n: l10n),
        count: (v) => v == null ? 0 : 1);

    // ── 附近站點 ──
    const nearby = NearbyStationsRepository();
    await _probe(
        'nearby.bus',
        () =>
            nearby.fetchNearbyStations(latitude: _txgLat, longitude: _txgLon));
    await _probe(
        'nearby.train',
        () => nearby.fetchNearbyStations(
            latitude: _txgLat,
            longitude: _txgLon,
            type: NearbyStationType.train));
    await _probe('district(TXG)', () async {
      final d = await TdxDistrictLookupService()
          .lookup(latitude: _txgLat, longitude: _txgLon);
      return d?.cityCode;
    });

    // ── 捷運 ──
    final metro = MetroDataRepository();
    await _probe('metro.catalog',
        () async => (await metro.loadCatalog()).catalog.groups);
    final board = TdxMetroStationBoardRepository();
    await _probe('metro.board(TRTC BL12 台北車站)', () async {
      final b =
          await board.load(system: 'TRTC', stationId: 'BL12', lineIds: {'BL'});
      return '${b.source} live=${b.live.length} sched=${b.scheduled.length} headway=${b.headway != null} firstLast=${b.firstLast.length}';
    });
    await _probe('metro.board(TMRT G10)', () async {
      final b =
          await board.load(system: 'TMRT', stationId: 'G10', lineIds: {'G'});
      return '${b.source} live=${b.live.length} headway=${b.headway != null} firstLast=${b.firstLast.length}';
    });
    await _probe('metro.board(KRTC R11)', () async {
      final b =
          await board.load(system: 'KRTC', stationId: 'R11', lineIds: {'R'});
      return '${b.source} live=${b.live.length} sched=${b.scheduled.length}';
    });

    // ── YouBike ──
    const bike = BikeRepository();
    final stations = await _probe(
        'youbike.stations(Taichung)', () => bike.fetchStations('Taichung'));
    await _probe(
        'youbike.stations(Taipei)', () => bike.fetchStations('Taipei'));
    if (stations is List && stations.isNotEmpty) {
      final s = stations.first;
      await _probe('youbike.availability',
          () => bike.fetchAvailability('Taichung', '${s.stationID}'),
          count: (v) => v == null ? 0 : 1);
    }

    // ── 台鐵／高鐵 ──
    const rail = RailwayRepository();
    await _probe(
        'tra.station(1000 台北)', () => rail.trainStation('1000', today));
    final od = await _probe(
        'tra.od(1000→3300)',
        () => rail.traOdTimetable(
            fromStationId: '1000', toStationId: '3300', date: today));
    await _probe('tra.train(152)', () => rail.traTrain(152, today));
    await _probe('hsr.od(0990→1040)', () => rail.hsrRoute('0990', '1040', ymd));
    if (od is Map)
      debugPrint('PROBE|tra.od.keys|ok|${od.length}|0|${od.keys.join(',')}');

    // ── 其他 ──
    await _probe('airport.info', () => const AirportRepository().airportInfo());
    await _probe('airport.arrivals(TPE)',
        () => const AirportRepository().arrivals('TPE'));
    await _probe('parking(Taichung)',
        () => const ParkingRepository().liveStatus('Taichung'));
    await _probe(
        'ev.stations', () => const EvStationRepository().stations('Taichung'));
    await _probe(
        'traffic.freeway', () => const TrafficRepository().freewayRoadEvents());
    await _probe('alerts',
        () async => (await TransitAlertRepository().fetchAlerts()).alerts);
    // ── 後端唯讀端點（取代 MySQL 直連，server docs/phase1_mysql_endpoints.md） ──
    await _probe('backend.bus.names(Taichung)',
        () => const BusRouteService().fetchRouteNames('Taichung'));
    await _probe(
        'backend.bus.withStops(300)',
        () => const BusRouteService()
            .fetchRouteWithStops(routeName: '300', city: 'Taichung'));
    await _probe(
        'backend.bus.stationSearch(市政府)',
        () => const BusStationService().searchStopNames(
            city: 'Taichung', keyword: '市政府', languageCode: 'zh'));
    await _probe('backend.tra.stations',
        () => const TraStationService().fetchStations());
    await _probe('backend.hsr.stations',
        () => const ThsrStationService().fetchStations());
    await _probe('backend.parking.offstreet(Taichung)',
        () => const ParkingRepository().offStreetCarParks('Taichung'));
    await _probe(
        'weather(臺中市)', () => const WeatherRepository().fetchRaw('臺中市'),
        count: (v) => v == null ? 0 : 1);
  }, skip: !_enabled, timeout: const Timeout(Duration(minutes: 10)));
}

// 第二期：App 不再直連 MySQL，改呼叫後端唯讀端點（server docs/phase1_mysql_endpoints.md）。
// 鎖定三件事：
//   1. 後端回應（mysql2 形狀：JSON 欄位是物件、int 是數字）能被既有的解析程式讀懂；
//   2. 失敗一律拋出（不可回傳 [] 被誤判為「沒有資料」）；404 只在規格定義的地方代表「查無資料」；
//   3. 沒有任何請求走 MySQL socket。
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/error/error_mapper.dart';
import 'package:com.rsmn574.app/database/get_data.dart';
import 'package:com.rsmn574.app/database/rail_station_store.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_route_service.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_station_service.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/repositories/ev_station_repository.dart';
import 'package:com.rsmn574.app/features/parking/data/repositories/parking_repository.dart';
import 'package:com.rsmn574.app/features/railway/data/services/thsr/thsr_station_service.dart';
import 'package:com.rsmn574.app/features/railway/data/services/tra/tra_station_service.dart';
import 'package:com.rsmn574.app/features/youbike/data/repositories/bike_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../interaction/support/network_isolation.dart';
import '../interaction/support/platform_fakes.dart';

Future<Object?> _errorOf(Future<Object?> Function() body) async {
  try {
    await runNetworkIsolated(body);
  } catch (e) {
    return e;
  }
  return null;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await PlatformFakes.install(onboardingCompleted: true, prefs: const {});
  });
  setUp(() async {
    NetworkLog.blockedSockets.clear();
    // 臺鐵／高鐵車站會寫入 SQLite；清空後才會走網路（測試失敗時的錯誤傳遞）。
    await RailStationStore.instance.clear();
  });
  tearDown(() {
    NetworkLog.offline = false;
    NetworkLog.serverError = false;
    expect(NetworkLog.blockedSockets, isEmpty,
        reason: 'no MySQL socket connections');
  });

  group('success: backend rows parse like the old MySQL rows', () {
    test('bus route names', () async {
      final names = await runNetworkIsolated(
          () => const BusRouteService().fetchRouteNames('Taichung'));
      expect(names.map((r) => r['route']), containsAll(['300', '301', '紅1']));
      expect(names.first['id'], '300');
    });

    test('route with stops keeps {route, stops[].Stops as JSON string}',
        () async {
      final data = await runNetworkIsolated(() => const BusRouteService()
          .fetchRouteWithStops(routeName: '300', city: 'Taichung'));
      expect((data['route'] as Map)['RouteID'], '300');
      final stops = data['stops'] as List;
      expect(stops, hasLength(2));
      expect((stops.first as Map)['Stops'], isA<String>());
    });

    test('route stops update the history \$top (sum)', () async {
      final rows = await runNetworkIsolated(
          () => getBusStopOfRoute(routeId: '300', city: 'Taichung'));
      expect(rows.single['Direction'], '0');
      expect(sum, 6);
    });

    test('bus routes by id and by city', () async {
      final route = await runNetworkIsolated(() => const BusRouteService()
          .fetchRouteById(city: 'Taichung', routeId: '300'));
      expect(route.routeID, '300');
      final routes =
          await runNetworkIsolated(() => getBusRoute(city: 'Taichung'));
      expect(routes, hasLength(3));
    });

    test('stop name search (Taichung, TaiwanTrip)', () async {
      const service = BusStationService();
      final names = await runNetworkIsolated(() => service.searchStopNames(
          city: 'Taichung', keyword: '市', languageCode: 'zh'));
      expect(names, contains('市政府'));
      final trip = await runNetworkIsolated(
          () => service.searchTaiwanTripStopNames('烏來'));
      expect(trip, ['烏來']);
    });

    test('TRA / HSR stations (HSR name is a text column → string)', () async {
      final tra = await runNetworkIsolated(
          () => const TraStationService().fetchStations());
      expect((tra.first['StationName'] as Map)['Zh_tw'], '臺北');
      final hsr = await runNetworkIsolated(
          () => const ThsrStationService().fetchStations());
      expect((hsr[1]['StationName'] as Map)['Zh_tw'], '台中');
    });

    test('nearest TRA stations and facility', () async {
      final near =
          await runNetworkIsolated(() => getNearTrainStation(24.14, 120.68));
      expect((near.first as Map)['StationID'], '3300');
      // 後端 facility 是巢狀形狀（StationName 物件），不是舊 MySQL 的 StationNameZh_tw。
      final facility =
          await runNetworkIsolated(() => fetchTrainStationFacility('1000'));
      expect(facility!.name(isEnglish: false), '臺北');
      expect(facility.stationClass, '0');
      expect(facility.maps, isNotEmpty);
      expect(await runNetworkIsolated(() => fetchTrainStationFacility('9999')),
          isNull);
    });

    test('YouBike stations', () async {
      final stations = await runNetworkIsolated(
          () => const BikeRepository().fetchStations('Taichung'));
      expect(stations, hasLength(3));
      expect(stations.first.stationName.zhTw, startsWith('YouBike2.0_市政府站'));
      expect(stations.first.bikesCapacity, 20);
    });
  });

  group('"not found" vs "failed"', () {
    test(
        'route detail for a city outside the whitelist → null without a request',
        () async {
      final mark = NetworkLog.length;
      expect(
          await runNetworkIsolated(() => const BusRouteService()
              .fetchRouteDetail(
                  cityId: 'Nowhere', routeName: '300', jsonField: 'Zh_tw')),
          isNull);
      expect(NetworkLog.since(mark), isEmpty);
    });
    for (final (name, call) in <(String, Future<Object?> Function())>[
      (
        'bus route names',
        () => const BusRouteService().fetchRouteNames('Taichung')
      ),
      (
        'stop search',
        () => const BusStationService()
            .searchStopNames(city: 'Taichung', keyword: '市', languageCode: 'zh')
      ),
      ('TRA stations', () => const TraStationService().fetchStations()),
      (
        'YouBike stations',
        () => const BikeRepository().fetchStations('Taichung')
      ),
      (
        'parking',
        () => const ParkingRepository().offStreetCarParks('Taichung')
      ),
      ('EV stations', () => const EvStationRepository().stations('Taichung')),
    ]) {
      test('$name: offline throws a network error instead of []', () async {
        NetworkLog.offline = true;
        final error = await _errorOf(call);
        expect(error, isNotNull);
        expect(ErrorMapper.map(error!).code, AppErrorCategory.network);
      });

      test('$name: 500 throws a server error instead of []', () async {
        NetworkLog.serverError = true;
        final error = await _errorOf(call);
        expect(error, isNotNull);
        expect(ErrorMapper.map(error!).code, AppErrorCategory.server);
      });
    }
  });
}

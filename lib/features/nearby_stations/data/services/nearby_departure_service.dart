import 'dart:async';
import 'dart:convert';

import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/location/geo_distance.dart';
import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/database/get_data.dart'
    show fetchTraStationRows;

import '../../../bus/data/model/bus_station_model.dart';
import '../../../bus/data/services/bus_departure_adapter.dart';
import '../../../bus/data/services/get_station_info.dart';
import '../../../metro/data/model/metro_board_models.dart';
import '../../../metro/data/model/metro_models.dart';
import '../../../metro/data/repositories/metro_data_repository.dart';
import '../../../metro/data/repositories/metro_station_board_repository.dart';
import '../../../metro/data/services/metro_departure_adapter.dart';
import '../../../metro/data/services/metro_system_adapter.dart';
import '../../../railway/data/services/rail_departure_adapter.dart';
import '../../../railway/data/services/thsr/thsr_schedule_service.dart';
import '../../../railway/data/services/thsr/thsr_station_service.dart';
import '../../../railway/data/services/tra/tra_liveboard_service.dart';
import 'nearby_station_service.dart';

/// 附近「最快能搭上」的結果。
class NearbyDepartures {
  const NearbyDepartures({
    required this.items,
    required this.failedModes,
    required this.fetchedAt,
  });

  /// 已依「最快能搭上」排序。
  final List<CatchableDeparture> items;

  /// 有附近站點、但下一班資料取得失敗的交通工具（畫面需提示「部分資料無法取得」）。
  final Set<TransitMode> failedModes;

  final DateTime fetchedAt;
}

/// 「最快能搭上」需要的資料來源；預設實作接既有 Service，測試可替換。
abstract interface class NearbyDepartureSources {
  Future<List<BusStationInfo>> nearbyBusStations(double lat, double lon);
  Future<List<Map<String, dynamic>>> busEstimates(
      List<String> stationIds, String tdxCity);
  Future<Map<String, Map<String, dynamic>>> busRoutesByNames(
      Iterable<String> names, String tdxCity);
  Future<MetroCatalog> metroCatalog();
  Future<MetroStationBoard> metroBoard(MetroBoardTarget target);
  Future<List<Map<String, dynamic>>> traStations();
  Future<List<Map<String, dynamic>>> traDepartures(String stationId);
  Future<List<Map<String, dynamic>>> thsrStations();
  Future<List<Map<String, dynamic>>> thsrTimetable(
      String stationId, String date);
}

class DefaultNearbyDepartureSources implements NearbyDepartureSources {
  DefaultNearbyDepartureSources({
    required MetroDataRepository metroData,
    required MetroStationBoardRepository metroBoards,
  })  : _metroData = metroData,
        _metroBoards = metroBoards;

  final MetroDataRepository _metroData;
  final MetroStationBoardRepository _metroBoards;
  static const _nearby = NearbyStationService();

  @override
  Future<List<BusStationInfo>> nearbyBusStations(double lat, double lon) =>
      _nearby.fetchNearbyBusStations(lat, lon);

  @override
  Future<List<Map<String, dynamic>>> busEstimates(
          List<String> stationIds, String tdxCity) =>
      fetchStationInfo(stationIds, tdxCity);

  @override
  Future<Map<String, Map<String, dynamic>>> busRoutesByNames(
          Iterable<String> names, String tdxCity) =>
      _nearby.fetchRoutesByNames(names, tdxCity);

  @override
  Future<MetroCatalog> metroCatalog() async =>
      (await _metroData.loadCatalog()).catalog;

  @override
  Future<MetroStationBoard> metroBoard(MetroBoardTarget target) =>
      _metroBoards.load(
        system: target.system,
        stationId: target.stationId,
        lineIds: target.lineIds,
        arrivalsOnly: true,
      );

  @override
  Future<List<Map<String, dynamic>>> traStations() => fetchTraStationRows();

  @override
  Future<List<Map<String, dynamic>>> traDepartures(String stationId) =>
      const TraLiveboardService().fetchStationDepartures(stationId);

  @override
  Future<List<Map<String, dynamic>>> thsrStations() =>
      const ThsrStationService().fetchStations();

  @override
  Future<List<Map<String, dynamic>>> thsrTimetable(
          String stationId, String date) =>
      const ThsrScheduleService().fetchStationTimetable(stationId, date);
}

/// 附近站點 → 各交通工具下一班 → 「最快能搭上」排序。
///
/// 每種交通工具獨立取得：某一種失敗時其他照常顯示，並記在 [NearbyDepartures.failedModes]；
/// 有附近站點的交通工具全部失敗時才拋出例外（不回傳空結果，避免被誤認為「附近沒有車」）。
class NearbyDepartureService {
  NearbyDepartureService(
    this._sources, {
    this.ranker = const CatchableRanker(),
    this.busStationLimit = 4,
    this.metroStationLimit = 2,
    this.railStationLimit = 1,
    this.limit = 20,
  });

  final NearbyDepartureSources _sources;
  final CatchableRanker ranker;
  final int busStationLimit;
  final int metroStationLimit;
  final int railStationLimit;
  final int limit;

  Future<NearbyDepartures> load({
    required double latitude,
    required double longitude,
    required DateTime now,
  }) async {
    final distances = <String, double>{};
    final departures = <NextDeparture>[];
    final failed = <TransitMode>{};
    final errors = <(Object, StackTrace)>[];
    var attempted = 0;

    Future<void> run(TransitMode mode, Future<bool> Function() body) async {
      try {
        if (await body()) attempted++;
      } on Exception catch (e, st) {
        attempted++;
        failed.add(mode);
        errors.add((e, st));
        unawaited(AppErrorHandler.recordNonFatal(e, st,
            feature: 'nearby_fastest', reason: mode.name));
      }
    }

    String key(TransitMode mode, String stationId) => '${mode.name}|$stationId';
    double within(double lat2, double lon2) =>
        GeoDistance.meters(latitude, longitude, lat2, lon2);

    await Future.wait([
      run(TransitMode.bus, () async {
        final stations = (await _sources.nearbyBusStations(latitude, longitude))
            .map((s) => (s, within(s.positionLat, s.positionLon)))
            .where((e) =>
                e.$2 <= ranker.maxWalkDistanceMeters &&
                e.$1.stationID.isNotEmpty)
            .toList()
          ..sort((a, b) => a.$2.compareTo(b.$2));
        final nearest = stations.take(busStationLimit).toList();
        if (nearest.isEmpty) return false;
        final byCity = <String, List<(BusStationInfo, double)>>{};
        for (final e in nearest) {
          final city = TaiwanCity.tryParse(e.$1.locationCityCode)?.tdxCityName;
          if (city == null) continue;
          (byCity[city] ??= []).add(e);
        }
        if (byCity.isEmpty) return false;
        for (final entry in byCity.entries) {
          final infoById = {for (final e in entry.value) e.$1.stationID: e};
          final rows =
              await _sources.busEstimates(infoById.keys.toList(), entry.key);
          final routeNames = {
            for (final r in rows)
              BusDepartureAdapter.routeNameZh(r['RouteName']),
          }..remove('');
          // 終點站只是補充資訊：查不到時仍顯示班次（fetchRoutesByNames 本身已記錄錯誤）。
          final routes = await _sources.busRoutesByNames(routeNames, entry.key);
          for (final MapEntry(key: id, value: info) in infoById.entries) {
            distances[key(TransitMode.bus, id)] = info.$2;
            departures.addAll(BusDepartureAdapter.fromEstimates(
              rows.where((r) => '${r['StationID']}' == id),
              stationNameZh: info.$1.stationNameZh,
              stationNameEn: info.$1.stationNameEn,
              now: now,
              headsignOf: (route, direction) =>
                  _busHeadsign(routes[route], direction),
            ));
          }
        }
        return true;
      }),
      run(TransitMode.metro, () async {
        final catalog = await _sources.metroCatalog();
        final groups = [
          for (final g in catalog.groups)
            if (g.hasPosition) (g, within(g.lat!, g.lon!)),
        ].where((e) => e.$2 <= ranker.maxWalkDistanceMeters).toList()
          ..sort((a, b) => a.$2.compareTo(b.$2));
        final nearest = groups.take(metroStationLimit).toList();
        if (nearest.isEmpty) return false;
        var anyBoard = false;
        Object? lastError;
        StackTrace? lastStack;
        for (final (group, distance) in nearest) {
          final boards = <MetroStationBoard>[];
          for (final target in MetroSystemAdapter.targetsFor(catalog, group)) {
            try {
              boards.add(await _sources.metroBoard(target));
            } on Exception catch (e, st) {
              lastError = e;
              lastStack = st;
            }
          }
          if (boards.isEmpty) continue;
          anyBoard = true;
          distances[key(TransitMode.metro, group.id)] = distance;
          departures.addAll(MetroDepartureAdapter.fromArrivals(
            MetroNextArrival.pick(boards, now, maxDirections: 8),
            group: group,
            catalog: catalog,
            now: now,
          ));
        }
        if (!anyBoard && lastError != null) {
          Error.throwWithStackTrace(lastError, lastStack!);
        }
        return true;
      }),
      run(TransitMode.tra, () async {
        final nearest = _nearestRail(await _sources.traStations(), within);
        if (nearest.isEmpty) return false;
        for (final (id, distance) in nearest) {
          final rows = await _sources.traDepartures(id);
          distances[key(TransitMode.tra, id)] = distance;
          departures.addAll(RailDepartureAdapter.fromTraLiveBoard(
            rows.map((r) => {...r, 'StationID': r['StationID'] ?? id}),
            now: now,
          ));
        }
        return true;
      }),
      run(TransitMode.thsr, () async {
        final nearest = _nearestRail(await _sources.thsrStations(), within);
        if (nearest.isEmpty) return false;
        final date = '${now.year.toString().padLeft(4, '0')}-'
            '${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        for (final (id, distance) in nearest) {
          final rows = await _sources.thsrTimetable(id, date);
          distances[key(TransitMode.thsr, id)] = distance;
          departures.addAll(RailDepartureAdapter.fromThsrStationTimetable(
            rows.map((r) => {...r, 'StationID': r['StationID'] ?? id}),
            now: now,
          ));
        }
        return true;
      }),
    ]);

    if (attempted > 0 && failed.length == attempted) {
      final (error, stack) = errors.first;
      Error.throwWithStackTrace(error, stack);
    }

    return NearbyDepartures(
      items: ranker.rank(
        departures,
        distanceOf: (d) => distances[key(d.mode, d.stationId)],
        now: now,
        limit: limit,
      ),
      failedModes: failed,
      fetchedAt: now,
    );
  }

  /// 臺鐵／高鐵車站資料列（`StationPosition` 可能是物件或 JSON 字串）→ 步行可達的最近車站。
  List<(String, double)> _nearestRail(
    List<Map<String, dynamic>> rows,
    double Function(double lat, double lon) distanceTo,
  ) {
    final result = <(String, double)>[];
    for (final row in rows) {
      final id = '${row['StationID'] ?? ''}';
      if (id.isEmpty) continue;
      var pos = row['StationPosition'];
      if (pos is String) {
        try {
          pos = json.decode(pos);
        } on FormatException {
          continue;
        }
      }
      if (pos is! Map) continue;
      final lat = (pos['PositionLat'] as num?)?.toDouble();
      final lon = (pos['PositionLon'] as num?)?.toDouble();
      if (lat == null || lon == null) continue;
      final d = distanceTo(lat, lon);
      if (d <= ranker.maxWalkDistanceMeters) result.add((id, d));
    }
    result.sort((a, b) => a.$2.compareTo(b.$2));
    return result.take(railStationLimit).toList();
  }

  /// 去程（0）往終點站、返程（1）往起點站。
  static (String, String)? _busHeadsign(
      Map<String, dynamic>? route, int? direction) {
    if (route == null || direction == null) return null;
    final prefix = direction == 1 ? 'DepartureStopName' : 'DestinationStopName';
    final zh = '${route['${prefix}Zh'] ?? ''}';
    final en = '${route['${prefix}En'] ?? ''}';
    if (zh.isEmpty && en.isEmpty) return null;
    return (zh, en);
  }
}

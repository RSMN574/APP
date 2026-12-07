import 'dart:async';

import 'package:com.rsmn574.app/core/cache/api_cache.dart';
import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/transit/favorite_station_mode.dart';
import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/database/get_data.dart' show GetBusStopInfo;
import 'package:com.rsmn574.app/database/sql/favorite_feature.dart';

import '../../../bus/data/services/bus_departure_adapter.dart';
import '../../../bus/data/services/get_station_info.dart';
import '../../../metro/data/model/metro_board_models.dart';
import '../../../metro/data/repositories/metro_data_repository.dart';
import '../../../metro/data/repositories/metro_station_board_repository.dart';
import '../../../metro/data/services/metro_departure_adapter.dart';
import '../../../metro/data/services/metro_system_adapter.dart';
import '../../../nearby_stations/data/services/nearby_station_service.dart';
import '../../../railway/data/services/rail_departure_adapter.dart';
import '../../../railway/data/services/thsr/thsr_schedule_service.dart';
import '../../../railway/data/services/tra/tra_liveboard_service.dart';
import '../model/widget_launch_link.dart';

/// 一個收藏站牌（公車）或收藏車站（捷運／臺鐵）接下來的班次（已依到站時間排序）。
class FavoriteStopDepartures {
  const FavoriteStopDepartures({
    required this.stopName,
    required this.city,
    required this.departures,
    this.failed = false,
    this.mode = TransitMode.bus,
    this.stationId = '',
    this.stopNameEn = '',
  });

  /// 顯示用名稱（中文）。
  final String stopName;
  final String stopNameEn;

  /// 公車：收藏時記錄的城市（TDX 名稱，例如 `Taichung`）；捷運／臺鐵為空字串。
  final String city;

  final TransitMode mode;

  /// 捷運：實體站群組 ID；臺鐵：StationID；公車為空字串。
  final String stationId;
  final List<NextDeparture> departures;

  /// 這一站的到站資料取得失敗（其他站照常顯示）。
  final bool failed;

  String name(String languageCode) =>
      languageCode == 'en' && stopNameEn.isNotEmpty ? stopNameEn : stopName;

  /// 點小工具上這一站時要開啟的畫面。
  WidgetLaunchLink get link => switch (mode) {
        TransitMode.metro => MetroStationLink(groupId: stationId),
        TransitMode.tra => TraStationLink(
            stationId: stationId,
            stationName: stopName,
            stationNameEn: stopNameEn),
        TransitMode.thsr => HsrStationLink(
            stationId: stationId,
            stationName: stopName,
            stationNameEn: stopNameEn),
        TransitMode.bus => BusStopLink(
            stopName: stopName,
            city: TaiwanCity.tryParse(city)?.tdxCityName ?? city,
          ),
      };

  FavoriteStopDepartures withDepartures(List<NextDeparture> departures,
          {bool failed = false}) =>
      FavoriteStopDepartures(
        stopName: stopName,
        stopNameEn: stopNameEn,
        city: city,
        mode: mode,
        stationId: stationId,
        departures: departures,
        failed: failed,
      );
}

/// 收藏站牌小工具需要的資料來源；預設實作接既有資料層，測試可替換。
abstract interface class FavoriteStopSources {
  /// 收藏站牌（`stopName`、`city`、`created_at`），依收藏時間新到舊。
  Future<List<Map<String, dynamic>>> favoriteStops();

  /// 站名 → 同名站位的 StationID。
  Future<List<String>> stationIds(String stopName);

  Future<List<Map<String, dynamic>>> busEstimates(
      List<String> stationIds, String tdxCity);

  Future<Map<String, Map<String, dynamic>>> busRoutesByNames(
      Iterable<String> names, String tdxCity);

  /// 收藏的捷運／臺鐵車站（`mode`、`stationId`、`nameZh`、`nameEn`、`created_at`）。
  Future<List<Map<String, dynamic>>> favoriteStations();

  /// 捷運實體站（群組 ID）接下來的班次。
  Future<List<NextDeparture>> metroDepartures(String groupId, DateTime now);

  /// 臺鐵車站接下來的班次（即時看板）。
  Future<List<NextDeparture>> traDepartures(String stationId, DateTime now);

  /// 高鐵車站接下來的班次（當日站別時刻表）。
  Future<List<NextDeparture>> thsrDepartures(String stationId, DateTime now);
}

class DefaultFavoriteStopSources implements FavoriteStopSources {
  const DefaultFavoriteStopSources();

  static const _nearby = NearbyStationService();

  @override
  Future<List<Map<String, dynamic>>> favoriteStops() =>
      FavoriteService().getFavoriteStops();

  @override
  Future<List<String>> stationIds(String stopName) async => [
        for (final row in await GetBusStopInfo(stopName: stopName, city: ''))
          if ('${row['StationID'] ?? ''}'.isNotEmpty) '${row['StationID']}',
      ];

  @override
  Future<List<Map<String, dynamic>>> busEstimates(
          List<String> stationIds, String tdxCity) =>
      fetchStationInfo(stationIds, tdxCity);

  @override
  Future<Map<String, Map<String, dynamic>>> busRoutesByNames(
          Iterable<String> names, String tdxCity) =>
      _nearby.fetchRoutesByNames(names, tdxCity);

  @override
  Future<List<Map<String, dynamic>>> favoriteStations() =>
      FavoriteService().getFavoriteStations();

  @override
  Future<List<NextDeparture>> metroDepartures(
      String groupId, DateTime now) async {
    // 背景 isolate 沒有 App 的 Provider：自行建立捷運資料層（同樣有檔案快取）。
    final catalog =
        (await MetroDataRepository(cache: FileApiCache()).loadCatalog())
            .catalog;
    final group = catalog.groupById[groupId];
    if (group == null) return const [];
    final boardRepo = TdxMetroStationBoardRepository();
    final boards = <MetroStationBoard>[];
    Object? lastError;
    StackTrace? lastStack;
    for (final target in MetroSystemAdapter.targetsFor(catalog, group)) {
      try {
        boards.add(await boardRepo.load(
          system: target.system,
          stationId: target.stationId,
          lineIds: target.lineIds,
          arrivalsOnly: true,
        ));
      } on Exception catch (e, st) {
        lastError = e;
        lastStack = st;
      }
    }
    if (boards.isEmpty && lastError != null) {
      Error.throwWithStackTrace(lastError, lastStack!);
    }
    return MetroDepartureAdapter.fromBoards(
      boards,
      group: group,
      catalog: catalog,
      now: now,
    );
  }

  @override
  Future<List<NextDeparture>> traDepartures(
      String stationId, DateTime now) async {
    final rows =
        await const TraLiveboardService().fetchStationDepartures(stationId);
    return RailDepartureAdapter.fromTraLiveBoard(
      rows.map((r) => {...r, 'StationID': r['StationID'] ?? stationId}),
      now: now,
    );
  }

  @override
  Future<List<NextDeparture>> thsrDepartures(
      String stationId, DateTime now) async {
    final rows = await const ThsrScheduleService()
        .fetchStationTimetable(stationId, _isoDate(now));
    return RailDepartureAdapter.fromThsrStationTimetable(
      rows.map((r) => {...r, 'StationID': r['StationID'] ?? stationId}),
      now: now,
    );
  }

  static String _isoDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// 收藏站牌與收藏車站 → 每站接下來最早的幾班（每條路線每個方向一班）。
///
/// 單一站失敗時標記 [FavoriteStopDepartures.failed]，其他照常；
/// 全部都失敗才拋出例外（不回傳空結果，避免小工具顯示成「沒有班次」）。
class FavoriteStopDepartureService {
  const FavoriteStopDepartureService(
    this._sources, {
    // 小工具放到最大時可顯示 4 站 × 4 班；實際顯示量由原生端依大小決定。
    this.maxStops = 4,
    this.perStop = 4,
    this.rateLimitBackoff = const Duration(seconds: 2),
  });

  final FavoriteStopSources _sources;
  final int maxStops;
  final int perStop;

  /// TDX 回 429（請求過於頻繁）時，等這麼久後重試該站一次。
  final Duration rateLimitBackoff;

  Future<List<FavoriteStopDepartures>> load({required DateTime now}) async {
    // 公車站牌與捷運／臺鐵車站依收藏時間（新到舊）合併，取前 [maxStops] 個。
    final entries = <(int, FavoriteStopDepartures)>[
      for (final row in await _sources.favoriteStops())
        if ('${row['stopName'] ?? ''}'.trim().isNotEmpty)
          (_createdAt(row), _describeBus(row)),
      for (final row in await _sources.favoriteStations())
        if ('${row['stationId'] ?? ''}'.trim().isNotEmpty &&
            FavoriteStationMode.parse(row['mode']) != null)
          (_createdAt(row), _describeStation(row)),
    ];
    // 穩定排序：同一秒收藏的維持原本順序（各自已是新到舊）。
    final indexed = entries.asMap().entries.toList()
      ..sort((a, b) {
        final c = b.value.$1.compareTo(a.value.$1);
        return c != 0 ? c : a.key.compareTo(b.key);
      });
    final picked = [for (final e in indexed.take(maxStops)) e.value.$2];
    if (picked.isEmpty) return const [];

    final results = <FavoriteStopDepartures>[];
    final errors = <(Object, StackTrace)>[];
    for (final stop in picked) {
      try {
        results.add(stop.withDepartures(await _loadWithRetry(stop, now)));
      } on Exception catch (e, st) {
        errors.add((e, st));
        unawaited(AppErrorHandler.recordNonFatal(e, st,
            feature: 'home_widget', reason: 'favorite_stop'));
        results.add(stop.withDepartures(const [], failed: true));
      }
    }
    if (errors.length == picked.length) {
      final (error, stack) = errors.first;
      Error.throwWithStackTrace(error, stack);
    }
    return results;
  }

  static FavoriteStopDepartures _describeBus(Map<String, dynamic> row) =>
      FavoriteStopDepartures(
        stopName: '${row['stopName']}'.trim(),
        city: '${row['city'] ?? ''}'.trim(),
        departures: const [],
      );

  static FavoriteStopDepartures _describeStation(Map<String, dynamic> row) =>
      FavoriteStopDepartures(
        stopName: '${row['nameZh'] ?? ''}'.trim(),
        stopNameEn: '${row['nameEn'] ?? ''}'.trim(),
        city: '',
        mode: FavoriteStationMode.parse(row['mode'])!,
        stationId: '${row['stationId']}'.trim(),
        departures: const [],
      );

  /// `created_at`（秒）；沒有時視為最舊。
  static int _createdAt(Map<String, dynamic> row) {
    final v = row['created_at'];
    return v is int ? v : int.tryParse('${v ?? ''}') ?? 0;
  }

  /// 依到站時間排序、同路線同方向只留最早一班、最多 [perStop] 班。
  List<NextDeparture> _limit(List<NextDeparture> departures) {
    final sorted = [...departures]
      ..sort((a, b) => a.departAt.compareTo(b.departAt));
    final seen = <String>{};
    final result = <NextDeparture>[];
    for (final d in sorted) {
      if (!seen.add('${d.lineId}|${d.direction ?? d.headsignZh}')) continue;
      result.add(d);
      if (result.length >= perStop) break;
    }
    return result;
  }

  Future<List<NextDeparture>> _loadOne(
          FavoriteStopDepartures stop, DateTime now) async =>
      switch (stop.mode) {
        TransitMode.bus => await _loadStop(stop.stopName, stop.city, now),
        TransitMode.metro =>
          _limit(await _sources.metroDepartures(stop.stationId, now)),
        TransitMode.tra =>
          _limit(await _sources.traDepartures(stop.stationId, now)),
        TransitMode.thsr =>
          _limit(await _sources.thsrDepartures(stop.stationId, now)),
      };

  /// 被 TDX 限流（429）時稍等再試一次；其他錯誤直接拋出。
  Future<List<NextDeparture>> _loadWithRetry(
      FavoriteStopDepartures stop, DateTime now) async {
    try {
      return await _loadOne(stop, now);
    } on Exception catch (e) {
      if (AppErrorHandler.classify(e) != AppErrorCategory.rateLimited) rethrow;
      await Future<void>.delayed(rateLimitBackoff);
      return _loadOne(stop, now);
    }
  }

  Future<List<NextDeparture>> _loadStop(
      String name, String city, DateTime now) async {
    final tdxCity = TaiwanCity.tryParse(city)?.tdxCityName ?? city;
    final ids = await _sources.stationIds(name);
    if (ids.isEmpty) return const [];
    final rows = await _sources.busEstimates(ids, tdxCity);
    final routeNames = {
      for (final r in rows) BusDepartureAdapter.routeNameZh(r['RouteName']),
    }..remove('');
    final routes = routeNames.isEmpty
        ? const <String, Map<String, dynamic>>{}
        : await _sources.busRoutesByNames(routeNames, tdxCity);
    // 同站名的多個站位可能重複列出同一路線同一方向：只留最早一班。
    return _limit(BusDepartureAdapter.fromEstimates(
      rows,
      stationNameZh: name,
      stationNameEn: name,
      now: now,
      headsignOf: (route, direction) =>
          BusDepartureAdapter.headsignFromRoute(routes[route], direction),
    ));
  }
}

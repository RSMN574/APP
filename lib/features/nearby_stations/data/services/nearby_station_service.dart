import 'dart:convert';

import 'package:com.rsmn574.app/core/location/geo_distance.dart';
import '../../../railway/data/services/thsr/thsr_station_service.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/app_error_handler.dart';

import '../../../../database/get_data.dart';
import '../../../bus/data/services/bus_route_service.dart';
import '../../../bus/data/services/get_bus_time.dart';
import '../../../bus/data/services/get_station_info.dart';
import 'package:com.rsmn574.app/models/bus_route.dart';
import '../../../bus/data/model/bus_station_model.dart';

/// 附近站點資料來源：公車 / 臺鐵附近站點，以及公車站牌詳細資料。
///
/// 捷運不在這裡：附近捷運站由 NearbyMetroViewModel 透過捷運功能的共用資料層取得。
///
/// 只負責呼叫既有資料來源，不依賴 BuildContext、Provider 或地圖 SDK。
class NearbyStationService {
  const NearbyStationService();

  // ── 附近站點 ─────────────────────────────────────────

  Future<List<BusStationInfo>> fetchNearbyBusStations(
    double latitude,
    double longitude,
  ) {
    return getNearStation(Uri.encodeComponent('$latitude,$longitude'));
  }

  Future<List<dynamic>> fetchNearbyTrainStations(
    double latitude,
    double longitude,
  ) {
    return getNearTrainStation(latitude, longitude);
  }

  /// 附近高鐵站：依直線距離排序，[maxDistanceKm] 公里內最多 [count] 站；
  /// 每筆加上 `distance`（公里）。失敗時拋出。
  Future<List<Map<String, dynamic>>> fetchNearbyHsrStations(
    double latitude,
    double longitude, {
    double maxDistanceKm = 60,
    int count = 3,
  }) async {
    final stations = await const ThsrStationService().fetchStations();
    final withDistance = <Map<String, dynamic>>[];
    for (final station in stations) {
      final raw = station['StationPosition'];
      final pos = raw is String && raw.isNotEmpty ? json.decode(raw) : raw;
      if (pos is! Map) continue;
      final lat = pos['PositionLat'], lon = pos['PositionLon'];
      if (lat is! num || lon is! num) continue;
      final km = GeoDistance.meters(
              latitude, longitude, lat.toDouble(), lon.toDouble()) /
          1000;
      if (km <= maxDistanceKm) withDistance.add({...station, 'distance': km});
    }
    withDistance.sort(
        (a, b) => (a['distance'] as double).compareTo(b['distance'] as double));
    return withDistance.take(count).toList();
  }

  // ── 公車站牌詳細資料 ─────────────────────────────────

  /// 依站名取得同一站牌群組的站位資料（含各方向 StationID）。
  Future<List<Map<String, dynamic>>> fetchBusStopGroup(
    String stopName,
    String city,
  ) async {
    return await GetBusStopInfo(stopName: stopName, city: city);
  }

  /// 依站位 ID 取得途經路線的預估到站資料。
  Future<List<Map<String, dynamic>>> fetchStationArrivals(
    List<String> stationIds,
    String city,
  ) async {
    return List<Map<String, dynamic>>.from(
      await fetchStationInfo(stationIds, city),
    );
  }

  /// 以路線名稱（Zh_tw）批次取得路線基本資料，回傳 `路線名稱 → 路線資料`。
  Future<Map<String, Map<String, dynamic>>> fetchRoutesByNames(
    Iterable<String> routeNames,
    String city,
  ) async {
    final names = routeNames.where((n) => n.isNotEmpty).toSet();
    final cache = <String, Map<String, dynamic>>{};
    if (names.isEmpty) return cache;

    // 路線補全資料：批次查詢失敗時維持原本行為（沒有補全資訊，站牌到站仍可顯示）。
    try {
      final results = await const BusRouteService()
          .fetchRoutesByNames(names: names, city: city);
      for (final result in results) {
        final name = _routeNameZh(result['RouteName']);
        if (name != null && name.isNotEmpty) cache[name] = result;
      }
    } catch (e) {
      debugPrint('NearbyStationService.fetchRoutesByNames failed: '
          '${AppErrorHandler.sanitize('$e')}');
    }
    return cache;
  }

  /// 依 RouteID 取得單一路線。
  Future<BusRoute> fetchRouteById({
    required String city,
    required String routeId,
  }) async {
    final raw = await getBusRouteWithId(city: city, routeId: routeId);
    return BusRoute.fromJson(raw);
  }

  // ── helpers ──────────────────────────────────────────

  static String? _routeNameZh(dynamic field) {
    if (field is Map) return field['Zh_tw'] as String?;
    if (field is String) {
      try {
        final parsed = json.decode(field) as Map<String, dynamic>;
        return parsed['Zh_tw'] as String?;
      } catch (_) {
        return field;
      }
    }
    return null;
  }
}

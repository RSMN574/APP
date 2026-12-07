import 'dart:async';
import 'dart:convert';

import 'package:com.rsmn574.app/models/bus_route.dart';

import '../core/network/backend_client.dart';
import '../core/utils/convert.dart';
import 'tdx_api_client.dart';
import 'rail_station_store.dart';

// 第二期：App 不再直連 MySQL，原本的查詢改呼叫後端唯讀端點
// （規格見 server 專案 docs/phase1_mysql_endpoints.md）。

List jsonData = [];

/// 歷史動態 API 的 `$top`：最近一次 [getBusStopOfRoute] 的總站數。
int? sum = 0;

String busCurrentCity = 'Taichung';

BackendClient get _backend => BackendClient.instance;

/// 依 RouteID 取得單一路線（`GET /api/bus/:routeId?city=`）；查無資料回傳空 Map。
Future<Map<String, dynamic>> getBusRouteWithId({
  required String city,
  required String routeId,
}) async {
  if (routeId.isEmpty) return {};
  final body = await _backend.getJsonOrNull(
    'api/bus/${Uri.encodeComponent(routeId)}',
    query: {'city': city},
  );
  if (body == null) return {};
  if (body is! Map) throw const FormatException('Unexpected bus route body');
  return Map<String, dynamic>.from(body);
}

/// 縣市的全部路線（`GET /api/bus?city=`，city 可為 all／InterCity）。
Future<List<BusRoute>> getBusRoute({
  required String city,
}) async {
  final body = await _backend.getJson('api/bus', query: {'city': city});
  if (body is! List) throw const FormatException('Unexpected bus routes body');
  return [
    for (final row in body)
      if (row is Map) BusRoute.fromJson(Map<String, dynamic>.from(row)),
  ];
}

/// 路線站序（`GET /api/bus/:routeId/stops?city=`）。
///
/// 資料列與原本 MySQL 直連相同（欄位皆為字串，`Stops` 是 JSON 字串）。
Future<List<Map<String, dynamic>>> getBusStopOfRoute({
  required String routeId,
  required String city,
}) async {
  final rows = await _backend.getRows(
    'api/bus/${Uri.encodeComponent(routeId)}/stops',
    query: {'city': city},
  );

  jsonData = List.of(rows);
  // QA B08：sum 是歷史動態 API 的 $top，必須每條路線重新計算。
  var total = 0;
  for (final row in rows) {
    try {
      final stops = json.decode(row['Stops'] ?? '[]');
      if (stops is List) total += stops.length;
    } on FormatException {
      // 單一子路線的站序格式錯誤時略過，不影響其他子路線。
    }
  }
  sum = total;
  return rows;
}

/// 依站名取得 StationID 與座標（`GET /api/bus/stations/info?name=`）。
///
/// 與原本相同，沒有依縣市過濾（同名站牌會回傳所有縣市）；[city] 保留給呼叫端相容。
Future<List<Map<String, dynamic>>> GetBusStopInfo({
  required String stopName,
  required String city,
}) async {
  if (stopName.trim().isEmpty) return [];
  final rows = await _backend.getRows(
    'api/bus/stations/info',
    query: {'name': stopName},
  );
  jsonData = rows;
  return rows;
}

Future<dynamic> fetchByUrl(String url, {dynamic other}) async {
  if (url.isEmpty) {
    throw const FormatException('TDX URL cannot be empty');
  }

  final uri = Uri.parse(url);
  if (uri.host != 'tdx.transportdata.tw') {
    throw ArgumentError('Only TDX URLs are supported');
  }

  return TdxApiClient().get(uri.path, queryParams: uri.queryParameters);
}

/// 車站設施（`GET /api/rail/tra/stations/:id/facility`）。
///
/// 後端分開回傳 `{facility, station}`；這裡維持原本「設施列在前、車站列在後」的單一陣列。
Future<List<Map<String, dynamic>>> fetchTrainStationFacility(
    String stationID) async {
  final body = await _backend.getJson(
    'api/rail/tra/stations/${Uri.encodeComponent(stationID)}/facility',
  );
  if (body is! Map) throw const FormatException('Unexpected facility body');
  return [
    ...BackendClient.legacyRows(body['facility'] ?? const []),
    ...BackendClient.legacyRows(body['station'] ?? const []),
  ];
}

/// 臺鐵全部車站：讀 SQLite（BootstrapService 啟動時由 `GET /api/rail/tra/stations` 下載）；
/// 本地沒有資料時才即時下載，失敗拋出。
Future<List<Map<String, dynamic>>> fetchTraStationRows() =>
    RailStationStore.instance.stations(RailStationStore.tra);

/// 距離最近的臺鐵車站（依直線距離排序，最多 [count] 站）。
Future<List> getNearTrainStation(double latitude, double longitude,
    {double maxDistanceInKm = 30.0, int count = 5}) async {
  final stations = await fetchTraStationRows();

  final withDistance = <Map<String, dynamic>>[];
  for (final station in stations) {
    final rawPosition = station['StationPosition'];
    if (rawPosition == null) continue;
    final pos = json.decode(rawPosition);
    final distance = calculateApproxDistance(
          latitude,
          longitude,
          (pos['PositionLat'] as num).toDouble(),
          (pos['PositionLon'] as num).toDouble(),
        ) /
        1000;
    if (distance <= maxDistanceInKm) {
      withDistance.add({...station, 'distance': distance});
    }
  }

  withDistance.sort(
      (a, b) => (a['distance'] as double).compareTo(b['distance'] as double));
  return withDistance.take(count).toList();
}

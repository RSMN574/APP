import 'package:com.rsmn574.app/core/network/request_cache.dart';
import 'package:com.rsmn574.app/database/tdx_api_client.dart';

import '../model/taiwan_trip_route.dart';

/// 台灣好行（TDX `Tourism/Bus/*/TaiwanTrip`，經後端代理；後端 TTL 規則已涵蓋
/// Route／StopOfRoute／Shape（靜態）與 EstimatedTimeOfArrival（即時）。
///
/// 失敗一律拋出，不回傳空清單。
class TaiwanTripService {
  const TaiwanTripService({TdxApiClient? client}) : _client = client;

  final TdxApiClient? _client;

  static const _base = '/api/basic/v2/Tourism/Bus';
  static final RequestCache _static =
      RequestCache(ttl: const Duration(minutes: 30), maxEntries: 40);

  TdxApiClient get _tdx => _client ?? TdxApiClient();

  Future<List<dynamic>> _list(String path, Map<String, String> query) async {
    final body = await _tdx.get(path, queryParams: {
      ...query,
      r'$format': 'JSON',
    });
    if (body is! List) throw const FormatException('Unexpected TDX body');
    return body;
  }

  static Map<String, String> _byRoute(String routeUid) =>
      {r'$filter': "RouteUID eq '${routeUid.replaceAll("'", "''")}'"};

  /// 全部台灣好行路線（約 90 條），依 RouteUID 去重。
  Future<List<TaiwanTripRoute>> fetchRoutes() =>
      _static.get('routes', () async {
        final rows = await _list('$_base/Route/TaiwanTrip', const {});
        final seen = <String>{};
        return [
          for (final row in rows.whereType<Map>())
            if (seen.add(row['RouteUID']?.toString() ?? ''))
              TaiwanTripRoute.fromJson(Map<String, dynamic>.from(row)),
        ];
      });

  /// 路線站序（依方向）。
  Future<TaiwanTripRouteStops> fetchStops(String routeUid) =>
      _static.get('stops:$routeUid', () async {
        final rows =
            await _list('$_base/StopOfRoute/TaiwanTrip', _byRoute(routeUid));
        return TaiwanTripRouteStops.fromJson(rows);
      });

  /// 路線線型（WKT），沒有資料時為空清單。
  Future<List<String>> fetchShapes(String routeUid) =>
      _static.get('shape:$routeUid', () async {
        final rows = await _list('$_base/Shape/TaiwanTrip', _byRoute(routeUid));
        return [
          for (final row in rows.whereType<Map>())
            if ((row['Geometry']?.toString() ?? '').isNotEmpty)
              row['Geometry'].toString(),
        ];
      });

  /// 預估到站（即時，不在 App 端快取）：`(StopUID, Direction)` → 原始資料列。
  Future<Map<(String, int), Map<String, dynamic>>> fetchEta(
      String routeUid) async {
    final rows = await _list(
        '$_base/EstimatedTimeOfArrival/TaiwanTrip', _byRoute(routeUid));
    final out = <(String, int), Map<String, dynamic>>{};
    for (final row in rows.whereType<Map>()) {
      final key = (
        row['StopUID']?.toString() ?? '',
        row['Direction'] is int ? row['Direction'] as int : 0,
      );
      final current = out[key];
      final est = row['EstimateTime'];
      // 同站同方向多筆（多個 SubRoute）時取最快到站者。
      if (current == null ||
          (est is num &&
              (current['EstimateTime'] is! num ||
                  est < (current['EstimateTime'] as num)))) {
        out[key] = Map<String, dynamic>.from(row);
      }
    }
    return out;
  }
}

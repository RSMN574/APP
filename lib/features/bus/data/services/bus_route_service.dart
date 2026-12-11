import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'dart:convert';
import 'dart:math';

import 'package:com.rsmn574.app/database/get_data.dart';

import 'package:com.rsmn574.app/models/bus_route.dart';

import '../../../../core/network/backend_client.dart';

/// 公車路線資料服務（後端 `/api/bus/*`）。
///
/// 只負責遠端路線資料的取得與整理，不依賴 BuildContext、Provider 或 SQLite。
/// UI 層請透過 BusProvider → BusRepository 使用。
class BusRouteService {
  const BusRouteService();

  /// 公車模組支援的城市 id 白名單（用於表名防護）。
  static final Set<String> allowedCityIds = {
    for (final c in TaiwanCity.supporting(CityTransportType.bus)) c.tdxCityName,
    'InterCity',
  };

  /// 取得指定縣市的遠端路線。
  Future<List<BusRoute>> fetchRoutes(String city) async {
    return await getBusRoute(city: city);
  }

  /// 取得遠端原始路線資料（不轉型），給仍使用 Map 結構的頁面使用。
  Future<dynamic> fetchRawRoutes(String city) async {
    return await getBusRoute(city: city);
  }

  /// 依 RouteID 取得單一路線（回傳可直接交給 `BusRoute.fromJson` 的 Map）。
  Future<BusRoute> fetchRouteById({
    required String city,
    required String routeId,
  }) async {
    final raw = await getBusRouteWithId(city: city, routeId: routeId);
    return BusRoute.fromJson(raw);
  }

  /// 取得路線的站序資料。
  Future<List<Map<String, dynamic>>> fetchRouteStops({
    required String city,
    required String routeId,
  }) async {
    return await getBusStopOfRoute(city: city, routeId: routeId);
  }

  /// 取得單一路線詳細資料（給 BusTime 導航用）；查無資料回傳 null。
  Future<Map<String, dynamic>?> fetchRouteDetail({
    required String cityId,
    required String routeName,
    required String jsonField, // 'Zh_tw' 或 'En'
  }) async {
    if (!allowedCityIds.contains(cityId) || routeName.trim().isEmpty) {
      return null;
    }
    return _backend.getRowOrNull('api/bus/lookup', query: {
      'name': routeName,
      'city': cityId,
      'lang': jsonField == 'En' ? 'en' : 'zh',
    });
  }

  /// 取得縣市的路線名稱（Zh_tw）與 RouteID，給路線規劃選單使用。
  Future<List<Map<String, dynamic>>> fetchRouteNames(String city) async {
    final result =
        await _backend.getRows('api/bus/names', query: {'city': city});

    final routes = <Map<String, dynamic>>[];
    for (final row in result) {
      routes.add({
        'route': json.decode(row['RouteName'])['Zh_tw'],
        'id': row['RouteID'],
      });
    }
    return routes;
  }

  /// 取得指定城市路線基本資訊與兩個方向的站序（路線規劃用）。
  ///
  /// 查無路線時拋出 notFound（後端 404），不再是 RangeError。
  Future<Map<String, dynamic>> fetchRouteWithStops({
    required String routeName,
    required String city,
  }) async {
    final body = await _backend.getJson('api/bus/with-stops', query: {
      'name': routeName,
      'city': city,
    });
    if (body is! Map || body['route'] is! Map) {
      throw const FormatException('Unexpected with-stops body');
    }
    return {
      'route': BackendClient.legacyRow(body['route'] as Map),
      'stops': BackendClient.legacyRows(body['stops'] ?? const []),
    };
  }

  /// 以路線名稱批次查詢路線資料（站牌資訊補全用）。
  ///
  /// [names] 為 Zh_tw 路線名稱；[city] 為空或 `all` 時不限縣市。
  Future<List<Map<String, dynamic>>> fetchRoutesByNames({
    required Iterable<String> names,
    required String city,
  }) async {
    final nameList =
        names.map((n) => n.trim()).where((n) => n.isNotEmpty).toSet().toList();
    if (nameList.isEmpty) return const [];

    final rows = <Map<String, dynamic>>[];
    // 後端每次最多 100 個名稱。
    for (var i = 0; i < nameList.length; i += _maxNamesPerRequest) {
      final chunk =
          nameList.sublist(i, min(i + _maxNamesPerRequest, nameList.length));
      rows.addAll(await _backend.getRows('api/bus/by-names', query: {
        'name': chunk,
        'city': city.isEmpty ? 'all' : city,
      }));
    }
    return rows;
  }

  /// 以單一路線名稱查詢路線資料（批次查詢失敗時的 fallback）；查無資料回傳 null。
  Future<Map<String, dynamic>?> fetchRouteByName({
    required String name,
    required String city,
  }) async {
    if (name.trim().isEmpty) return null;
    return _backend.getRowOrNull('api/bus/lookup', query: {
      'name': name,
      'city': city.isEmpty ? 'all' : city,
    });
  }

  /// 國道/台灣好行路線詳細資料（TaiwanTrip）；查無資料回傳空陣列。
  Future<List<dynamic>> fetchTaiwanTripRouteDetail(String routeName) async {
    if (routeName.trim().isEmpty) return const [];
    return _backend
        .getRows('api/bus/taiwantrip/routes', query: {'name': routeName});
  }

  static const _maxNamesPerRequest = 100;

  BackendClient get _backend => BackendClient.instance;
}

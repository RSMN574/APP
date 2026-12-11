import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/core/location/geo_distance.dart';
import 'package:com.rsmn574.app/core/network/request_cache.dart';
import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'package:com.rsmn574.app/models/bike.dart';

/// 某座標附近的一個 YouBike 站（含即時車位；即時資料缺漏時 [availability] 為 null）。
class NearbyBike {
  const NearbyBike({
    required this.station,
    required this.distanceMeters,
    this.availability,
  });

  final YouBikeStation station;
  final BikeAvailability? availability;
  final double distanceMeters;

  /// TDX City（`Taichung`），由 AuthorityID（`TXG`）換算；查即時車位用。
  String get city =>
      TaiwanCity.tryParse(station.authorityID)?.tdxCityName ?? '';

  double get lat => station.stationPosition.positionLat;
  double get lng => station.stationPosition.positionLon;
}

/// 跨交通轉乘：查詢某個點（公車站、捷運站…）附近的 YouBike。
///
/// 使用 TDX 進階 API `Bike/Station/NearBy` 與 `Bike/Availability/NearBy`
/// （不需要先知道縣市，跨縣市交界也正確），兩個請求並行後以 StationUID 合併。
class NearbyBikeService {
  const NearbyBikeService({TdxApiClient? client}) : _client = client;

  final TdxApiClient? _client;

  /// 即時車位 20 秒更新；同一個點短時間內重複開頁只打一次。
  static final RequestCache _cache =
      RequestCache(ttl: const Duration(seconds: 20), maxEntries: 20);

  /// 依距離排序、最多 [limit] 筆。失敗一律拋出；附近沒有站回傳空清單。
  Future<List<NearbyBike>> near(
    double lat,
    double lng, {
    int radiusMeters = 300,
    int limit = 5,
  }) {
    if (!lat.isFinite || !lng.isFinite || (lat == 0 && lng == 0)) {
      return Future.error(ArgumentError('Invalid position'));
    }
    final key = '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)},'
        '$radiusMeters';
    return _cache.get(key, () async {
      final client = _client ?? TdxApiClient();
      final query = {
        r'$spatialFilter': 'nearby($lat,$lng,$radiusMeters)',
        r'$format': 'JSON',
      };
      final results = await Future.wait([
        client.get('/api/advanced/v2/Bike/Station/NearBy', queryParams: query),
        client.get('/api/advanced/v2/Bike/Availability/NearBy',
            queryParams: query),
      ]);
      return merge(results[0], results[1], lat, lng, limit: limit);
    });
  }

  /// 合併站點與即時車位（純函式，方便測試）。
  static List<NearbyBike> merge(
    Object? stations,
    Object? availability,
    double lat,
    double lng, {
    int limit = 5,
  }) {
    if (stations is! List || availability is! List) {
      throw const FormatException('Unexpected NearBy body');
    }
    final byUid = <String, BikeAvailability>{
      for (final row in availability.whereType<Map>())
        if (row['StationUID'] != null)
          row['StationUID'].toString():
              BikeAvailability.fromJson(Map<String, dynamic>.from(row)),
    };
    final out = [
      for (final row in stations.whereType<Map>())
        () {
          final station =
              YouBikeStation.fromJson(Map<String, dynamic>.from(row));
          return NearbyBike(
            station: station,
            availability: byUid[station.stationUID],
            distanceMeters: GeoDistance.meters(
                lat,
                lng,
                station.stationPosition.positionLat,
                station.stationPosition.positionLon),
          );
        }(),
    ]..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return out.take(limit).toList(growable: false);
  }
}

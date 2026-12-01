import 'package:com.rsmn574.app/core/network/backend_client.dart';

import '../services/get_park.dart';

/// 停車場資料入口：整合後端靜態停車場資料與 TDX 即時剩餘車位。
class ParkingRepository {
  const ParkingRepository();

  Future<List<dynamic>> liveStatus(String city) => fetchParkLiveStatus(city);

  /// 指定縣市的路外停車場靜態資料（`GET /api/parking/offstreet`）。
  ///
  /// 後端依「一般、國道、臺鐵、高鐵」順序合併四個來源，與原本相同。
  /// 該縣市沒有停車場資料表時後端回 404，視為沒有資料。
  Future<List<Map<String, dynamic>>> offStreetCarParks(String city) async {
    final body = await BackendClient.instance
        .getJsonOrNull('api/parking/offstreet', query: {'city': city});
    if (body == null) return const [];
    return BackendClient.legacyRows(body);
  }
}

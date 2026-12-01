import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:com.rsmn574.app/database/get_data.dart';

import '../../../../core/network/backend_client.dart';
import 'bus_route_service.dart';

/// 站牌資料服務（後端 `/api/bus/stations/*`）。
class BusStationService {
  const BusStationService();

  /// 站牌名稱搜尋（`GET /api/bus/stations/search`，後端參數化並跳脫 LIKE）。
  Future<List<String>> searchStopNames({
    required String city,
    required String keyword,
    required String languageCode,
  }) async {
    final q = keyword.trim();
    if (q.isEmpty || !BusRouteService.allowedCityIds.contains(city)) {
      return const [];
    }
    final rawData = await BackendClient.instance.getRows(
      'api/bus/stations/search',
      query: {'city': city, 'q': _limit(q)},
    );
    return _collectStopNames(rawData, keyword, languageCode);
  }

  /// 國道/台灣好行（TaiwanTrip）站牌名稱搜尋。
  Future<List<String>> searchTaiwanTripStopNames(String keyword) async {
    final q = keyword.trim();
    if (q.isEmpty) return const [];
    final rawData = await BackendClient.instance.getRows(
      'api/bus/taiwantrip/stations/search',
      query: {'q': _limit(q)},
    );
    return _collectStopNames(rawData, keyword, 'zh');
  }

  /// 依站牌名稱取得站位資訊（含 StationID）。
  Future<List<dynamic>> fetchStopInfo({
    required String stopName,
    required String city,
  }) async {
    return await GetBusStopInfo(stopName: stopName, city: city);
  }

  List<String> _collectStopNames(
    List<dynamic> rawData,
    String keyword,
    String languageCode,
  ) {
    final seen = <String>{};
    final out = <String>[];
    for (final item in rawData) {
      try {
        final decoded = json.decode(item['StationName'] as String);
        final name = (languageCode == 'en'
            ? decoded['En']
            : decoded['Zh_tw']) as String?;
        if (name == null || name.isEmpty) continue;
        if (seen.add(name)) out.add(name);
      } catch (e) {
        debugPrint('invalid StationName json: $e');
      }
    }
    out.sort((a, b) {
      if (a == keyword) return -1;
      if (b == keyword) return 1;
      return a.compareTo(b);
    });
    return out;
  }

  /// 後端的搜尋關鍵字最多 50 字。
  static String _limit(String q) => q.length > 50 ? q.substring(0, 50) : q;
}

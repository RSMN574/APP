import 'dart:convert';

import 'package:com.rsmn574.app/database/rail_station_store.dart';

/// 高鐵（THSR）車站服務：車站清單。
class ThsrStationService {
  const ThsrStationService();

  /// 取得全部高鐵車站（供車站選擇）。讀 SQLite（BootstrapService 啟動時由
  /// `GET /api/rail/hsr/stations` 下載）；本地沒有資料時才即時下載，失敗拋出。
  Future<List<Map<String, dynamic>>> fetchStations() async {
    final stationData =
        await RailStationStore.instance.stations(RailStationStore.hsr);

    return stationData.map<Map<String, dynamic>>((item) {
      final stationName = json.decode(item["StationName"]);
      return {
        'StationName': {
          'Zh_tw': stationName['Zh_tw'],
          'En': stationName['En'],
        },
        'StationID': item['StationID'],
        'StationPosition': item['StationPosition'],
        'URL': item['URL']
      };
    }).toList();
  }
}

/// 一次載入的完整結果。
class BusStopInfoResult {
  final List<String> stationIds;
  final Map<String, List<Map<String, dynamic>>> stopsByStation;
  final DateTime fetchedAt;

  /// 各站位座標（StationID → (lat, lng)），給「附近轉乘」查詢 YouBike 用。
  final Map<String, (double, double)> stationPositions;

  const BusStopInfoResult({
    required this.stationIds,
    required this.stopsByStation,
    required this.fetchedAt,
    this.stationPositions = const {},
  });

  bool get isEmpty => stationIds.isEmpty || stopsByStation.isEmpty;

  bool get hasLiveData {
    for (final list in stopsByStation.values) {
      for (final s in list) {
        if (s['hasLiveData'] == true) return true;
      }
    }
    return false;
  }
}

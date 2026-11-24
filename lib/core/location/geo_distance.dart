import 'dart:math' as math;

/// 地球表面兩點的大圓距離（Haversine）。
///
/// 經緯度不是平面座標：緯度 1 度約 111 km，經度 1 度在台灣約 101–103 km，
/// 直接用座標差比大小會讓東西向距離被高估，因此一律用這個函式計算。
class GeoDistance {
  const GeoDistance._();

  /// WGS84 平均半徑（公尺）。
  static const double earthRadiusMeters = 6371008.8;

  static double meters(double lat1, double lon1, double lat2, double lon2) {
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * math.pow(math.sin(dLon / 2), 2);
    return 2 * earthRadiusMeters * math.asin(math.min(1, math.sqrt(a)));
  }

  static double _rad(double deg) => deg * math.pi / 180;
}

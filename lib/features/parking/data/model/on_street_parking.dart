/// 路邊停車（TDX `Parking/OnStreet`）。
///
/// 涵蓋（2026-12-11 實測）：路段資料 11 縣市（臺北 2397、高雄 1198、桃園 997、
/// 臺中 866…）；即時空位只有 8 縣市（臺北、新北、桃園、臺中、臺南、高雄、屏東、
/// 花蓮），且不一定涵蓋所有路段——沒有即時資料的路段只顯示費率。
library;

class OnStreetSegment {
  const OnStreetSegment({
    required this.id,
    required this.name,
    this.lat,
    this.lon,
    this.description,
    this.fare,
  });

  final String id;
  final String name;
  final double? lat;
  final double? lon;

  /// 例如「國光路(忠明南路~建成路)」。
  final String? description;

  /// 例如「每日收費; 20元/時；大型車加倍」。
  final String? fare;

  bool get hasPosition => lat != null && lon != null;

  static String? _text(Object? v) {
    if (v is Map) v = v['Zh_tw'] ?? v['En'];
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }

  static double? _coord(Object? v, double min, double max) {
    if (v is! num) return null;
    final d = v.toDouble();
    return d >= min && d <= max ? d : null;
  }

  /// 沒有 ID 的資料回傳 null（無法和即時空位對應）。
  static OnStreetSegment? fromJson(Map<String, dynamic> json) {
    final id = _text(json['ParkingSegmentID']);
    if (id == null) return null;
    final pos = json['ParkingSegmentPosition'];
    final lat = pos is Map ? _coord(pos['PositionLat'], 21, 27) : null;
    final lon = pos is Map ? _coord(pos['PositionLon'], 118, 123) : null;
    final hasBoth = lat != null && lon != null;
    return OnStreetSegment(
      id: id,
      name: _text(json['ParkingSegmentName']) ?? id,
      lat: hasBoth ? lat : null,
      lon: hasBoth ? lon : null,
      description: _text(json['Description']),
      fare: _text(json['FareDescription']),
    );
  }
}

class OnStreetAvailability {
  const OnStreetAvailability({
    required this.id,
    required this.total,
    required this.available,
    this.collectedAt,
  });

  final String id;
  final int total;
  final int available;
  final DateTime? collectedAt;

  /// 總格數 ≤ 0 或空位為負的資料不可信，回傳 null。
  static OnStreetAvailability? fromJson(Map<String, dynamic> json) {
    final id = json['ParkingSegmentID'];
    final total = json['TotalSpaces'];
    final available = json['AvailableSpaces'];
    if (id is! String || id.isEmpty) return null;
    if (total is! num || available is! num) return null;
    if (total <= 0 || available < 0) return null;
    return OnStreetAvailability(
      id: id,
      total: total.toInt(),
      // 來源偶有空位大於總數，顯示時不超過總數。
      available: available > total ? total.toInt() : available.toInt(),
      collectedAt: DateTime.tryParse('${json['DataCollectTime'] ?? ''}'),
    );
  }
}

/// 路段＋（可能沒有的）即時空位。
class OnStreetSpot {
  const OnStreetSpot(this.segment, this.availability);
  final OnStreetSegment segment;
  final OnStreetAvailability? availability;

  bool get hasVacancy => (availability?.available ?? 0) > 0;
}

/// 以路段 ID 對上即時空位。
List<OnStreetSpot> joinOnStreet(
  List<OnStreetSegment> segments,
  List<OnStreetAvailability> availability,
) {
  final byId = {for (final a in availability) a.id: a};
  return [for (final s in segments) OnStreetSpot(s, byId[s.id])];
}

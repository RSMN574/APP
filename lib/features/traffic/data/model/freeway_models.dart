// 國道資料模型（TDX，欄位依 2026-12-11 經後端代理取得的正式回應）：
// - 路段 `v2/Road/Traffic/Section/Freeway` → Sections
// - 路段即時 `v2/Road/Traffic/Live/Freeway` → LiveTraffics（TravelTime 秒、TravelSpeed km/h）
// - CMS 設置點 `v2/Road/Traffic/CMS/Freeway` → CMSs；即時訊息 `.../Live/CMS/Freeway` → CMSLives
// - 即時事件 `v1/Traffic/RoadEvent/LiveEvent/Freeway` → LiveEvents（Positions 為 WKT POINT）

/// 「33K+100」→ 33.1（公里）。格式不符時回 null。
double? parseFreewayMileKm(Object? value) {
  final m =
      RegExp(r'^\s*(\d+)\s*[Kk]\s*\+\s*(\d+)\s*$').firstMatch('${value ?? ''}');
  if (m == null) return null;
  return int.parse(m.group(1)!) + int.parse(m.group(2)!) / 1000;
}

/// WKT「POINT(121.436746 25.068622)」→ (lat, lng)。格式不符時回 null。
({double lat, double lng})? parseWktPoint(Object? value) {
  final m =
      RegExp(r'POINT\s*\(\s*(-?[\d.]+)\s+(-?[\d.]+)\s*\)', caseSensitive: false)
          .firstMatch('${value ?? ''}');
  if (m == null) return null;
  final lng = double.tryParse(m.group(1)!);
  final lat = double.tryParse(m.group(2)!);
  if (lat == null || lng == null || lat.abs() > 90 || lng.abs() > 180)
    return null;
  return (lat: lat, lng: lng);
}

double? _toDouble(Object? v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
int? _toInt(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
String _str(Object? v) => v == null ? '' : '$v';
DateTime? _time(Object? v) => DateTime.tryParse(_str(v));

/// 國道代碼的行車方向（TDX RoadDirection：N／S／E／W）。
enum FreewayDirection {
  north('N'),
  south('S'),
  east('E'),
  west('W');

  const FreewayDirection(this.code);
  final String code;

  static FreewayDirection? fromCode(Object? code) {
    for (final d in values) {
      if (d.code == '$code'.toUpperCase()) return d;
    }
    return null;
  }

  /// 里程數遞減的方向（北向、西向）：依行車順序列出路段時要反轉。
  bool get kmDecreasing => this == north || this == west;
}

/// 道路（RoadID＋名稱），用於選擇國道。
class FreewayRoad {
  const FreewayRoad(this.id, this.name);
  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is FreewayRoad && other.id == id && other.name == name;
  @override
  int get hashCode => Object.hash(id, name);
}

/// 路段（靜態）。
class FreewaySection {
  const FreewaySection({
    required this.id,
    required this.road,
    required this.direction,
    required this.start,
    required this.end,
    this.startKm,
    this.endKm,
    this.lengthKm,
    this.speedLimit,
  });

  factory FreewaySection.fromJson(Map<String, dynamic> j) {
    final section = j['RoadSection'];
    final mile = j['SectionMile'];
    return FreewaySection(
      id: _str(j['SectionID']),
      road: FreewayRoad(_str(j['RoadID']), _str(j['RoadName'])),
      direction: FreewayDirection.fromCode(j['RoadDirection']),
      start: section is Map ? _str(section['Start']) : '',
      end: section is Map ? _str(section['End']) : '',
      startKm: mile is Map ? parseFreewayMileKm(mile['StartKM']) : null,
      endKm: mile is Map ? parseFreewayMileKm(mile['EndKM']) : null,
      lengthKm: _toDouble(j['SectionLength']),
      speedLimit: _toInt(j['SpeedLimit']),
    );
  }

  final String id;
  final FreewayRoad road;
  final FreewayDirection? direction;
  final String start;
  final String end;
  final double? startKm;
  final double? endKm;
  final double? lengthKm;
  final int? speedLimit;
}

/// 壅塞程度。TDX 的 CongestionLevel 定義無法在此確認，改由車速自行分級
/// （≥70 順暢、40–69 車多、<40 壅塞；車速無效為未知），畫面上的說明也依此分級。
enum FreewayCongestion {
  smooth,
  heavy,
  congested,
  unknown;

  static FreewayCongestion fromSpeed(int? kmh) {
    if (kmh == null || kmh <= 0) return unknown;
    if (kmh >= 70) return smooth;
    if (kmh >= 40) return heavy;
    return congested;
  }
}

/// 路段即時車速（路段＋即時資料）。
class FreewaySectionSpeed {
  const FreewaySectionSpeed({
    required this.section,
    this.speedKmh,
    this.travelTime,
    this.collectedAt,
  });

  final FreewaySection section;
  final int? speedKmh;
  final Duration? travelTime;
  final DateTime? collectedAt;

  FreewayCongestion get congestion => FreewayCongestion.fromSpeed(speedKmh);
}

/// 即時路段資料（未併入路段前）。
class FreewayLiveTraffic {
  const FreewayLiveTraffic(
      this.sectionId, this.speedKmh, this.travelTime, this.collectedAt);

  factory FreewayLiveTraffic.fromJson(Map<String, dynamic> j) {
    final speed = _toInt(j['TravelSpeed']);
    final seconds = _toInt(j['TravelTime']);
    return FreewayLiveTraffic(
      _str(j['SectionID']),
      speed != null && speed > 0 ? speed : null,
      seconds != null && seconds > 0 ? Duration(seconds: seconds) : null,
      _time(j['DataCollectTime']),
    );
  }

  final String sectionId;
  final int? speedKmh;
  final Duration? travelTime;
  final DateTime? collectedAt;
}

/// CMS（資訊可變標誌）設置點。
class FreewayCms {
  const FreewayCms({
    required this.id,
    required this.road,
    required this.direction,
    required this.lat,
    required this.lng,
    this.mileKm,
    this.start = '',
    this.end = '',
  });

  /// 座標無效時回 null（不放上地圖、不參與距離排序）。
  static FreewayCms? fromJson(Map<String, dynamic> j) {
    final lat = _toDouble(j['PositionLat']);
    final lng = _toDouble(j['PositionLon']);
    final id = _str(j['CMSID']);
    if (id.isEmpty || lat == null || lng == null || lat == 0 || lng == 0)
      return null;
    final section = j['RoadSection'];
    return FreewayCms(
      id: id,
      road: FreewayRoad(_str(j['RoadID']), _str(j['RoadName'])),
      direction: FreewayDirection.fromCode(j['RoadDirection']),
      lat: lat,
      lng: lng,
      mileKm: parseFreewayMileKm(j['LocationMile']),
      start: section is Map ? _str(section['Start']) : '',
      end: section is Map ? _str(section['End']) : '',
    );
  }

  final String id;
  final FreewayRoad road;
  final FreewayDirection? direction;
  final double lat;
  final double lng;
  final double? mileKm;
  final String start;
  final String end;
}

/// CMS 目前顯示的訊息。
class FreewayCmsMessage {
  const FreewayCmsMessage(
      {required this.cms, required this.lines, this.collectedAt});

  final FreewayCms cms;

  /// 依優先序（Priority 小者在前）排列的訊息文字；多個空白壓成一個。
  final List<String> lines;
  final DateTime? collectedAt;

  static List<String> linesFromLive(Map<String, dynamic> j) {
    final raw = j['Messages'];
    if (raw is! List) return const [];
    final msgs = [
      for (final m in raw)
        if (m is Map && _str(m['Text']).trim().isNotEmpty)
          (
            priority: _toInt(m['Priority']) ?? 999,
            text: _str(m['Text']).trim().replaceAll(RegExp(r'\s+'), ' ')
          ),
    ]..sort((a, b) => a.priority.compareTo(b.priority));
    return [for (final m in msgs) m.text];
  }
}

/// 國道即時事件（地圖與距離排序用；[raw] 保留原始欄位給詳細頁）。
class FreewayEvent {
  const FreewayEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.description,
    required this.raw,
    this.lat,
    this.lng,
    this.road = '',
    this.direction = '',
  });

  factory FreewayEvent.fromJson(Map<String, dynamic> j) {
    final point = parseWktPoint(j['Positions']);
    final loc = j['Location'];
    final fx = loc is Map ? loc['FreeExpressHighway'] : null;
    return FreewayEvent(
      id: _str(j['EventID']),
      title: _str(j['EventTitle']),
      type: _toInt(j['EventType']),
      description: _str(j['Description']),
      raw: j,
      lat: point?.lat,
      lng: point?.lng,
      road: fx is Map ? _str(fx['Road'] ?? fx['RoadName']) : '',
      direction: fx is Map ? _str(fx['Direction']) : '',
    );
  }

  final String id;
  final String title;

  /// TDX EventType（正式資料：1 交通事故、2 施工、3 壅塞、5 天候；以 [title] 顯示名稱）。
  final int? type;
  final String description;
  final Map<String, dynamic> raw;
  final double? lat;
  final double? lng;
  final String road;
  final String direction;

  bool get hasPosition => lat != null && lng != null;
}

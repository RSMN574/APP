import 'dart:math' as math;

/// 自行車道（TDX `v2/Cycling/Shape/City/{City}`）。
///
/// 2026-12-11 實測：Geometry 皆為 WKT `MULTILINESTRING`、`EncodedPolyline` 為空；
/// 最大的高雄 254 條、836 段、16,431 點，以 40 公尺抽稀後約 1.1 萬點。
class CyclingRoute {
  const CyclingRoute({
    required this.name,
    required this.lines,
    this.town,
    this.start,
    this.end,
    this.lengthMeters,
  });

  final String name;
  final String? town;
  final String? start;
  final String? end;
  final double? lengthMeters;

  /// 每段折線的 (緯度, 經度)。
  final List<List<(double, double)>> lines;

  /// 所有點的外框；沒有點時為 null。
  ({double south, double west, double north, double east})? get bounds {
    double? s, w, n, e;
    for (final line in lines) {
      for (final (lat, lon) in line) {
        s = s == null ? lat : math.min(s, lat);
        n = n == null ? lat : math.max(n, lat);
        w = w == null ? lon : math.min(w, lon);
        e = e == null ? lon : math.max(e, lon);
      }
    }
    if (s == null) return null;
    return (south: s, west: w!, north: n!, east: e!);
  }

  static String? _text(Object? v) {
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }

  /// 沒有名稱或沒有可畫的線段時回傳 null。
  static CyclingRoute? fromJson(Map<String, dynamic> json,
      {double minSpacingMeters = 40}) {
    final name = _text(json['RouteName']);
    if (name == null) return null;
    final lines = parseWktLines(_text(json['Geometry']) ?? '')
        .map((l) => thinLine(l, minSpacingMeters))
        .where((l) => l.length >= 2)
        .toList();
    if (lines.isEmpty) return null;
    final length = json['CyclingLength'];
    return CyclingRoute(
      name: name,
      town: _text(json['Town']),
      start: _text(json['RoadSectionStart']),
      end: _text(json['RoadSectionEnd']),
      lengthMeters: length is num && length > 0 ? length.toDouble() : null,
      lines: lines,
    );
  }
}

/// WKT `LINESTRING` / `MULTILINESTRING`（經度 緯度）→ 每段 (緯度, 經度)。
/// 不合理的座標（不在臺灣附近）整點略過。
List<List<(double, double)>> parseWktLines(String wkt) {
  final result = <List<(double, double)>>[];
  for (final m in RegExp(r'\(([^()]+)\)').allMatches(wkt)) {
    final line = <(double, double)>[];
    for (final pair in m.group(1)!.split(',')) {
      final parts = pair.trim().split(RegExp(r'\s+'));
      if (parts.length < 2) continue;
      final lon = double.tryParse(parts[0]);
      final lat = double.tryParse(parts[1]);
      if (lat == null || lon == null) continue;
      if (lat < 21 || lat > 27 || lon < 118 || lon > 123) continue;
      line.add((lat, lon));
    }
    if (line.isNotEmpty) result.add(line);
  }
  return result;
}

/// 抽稀：與上一個保留點距離小於 [minMeters] 的點略過，但一定保留終點。
List<(double, double)> thinLine(List<(double, double)> line, double minMeters) {
  if (line.length <= 2 || minMeters <= 0) return line;
  final kept = <(double, double)>[line.first];
  for (var i = 1; i < line.length - 1; i++) {
    final (lat, lon) = line[i];
    final (lastLat, lastLon) = kept.last;
    final dy = (lat - lastLat) * 111000;
    final dx = (lon - lastLon) * 111000 * math.cos(lat * math.pi / 180);
    if (math.sqrt(dx * dx + dy * dy) >= minMeters) kept.add(line[i]);
  }
  kept.add(line.last);
  return kept;
}

/// 在背景 isolate 解析（最大城市回應約 620 KB）。
List<CyclingRoute> parseCyclingRoutes(List<Object?> body) => [
      for (final e in body)
        if (e is Map)
          if (CyclingRoute.fromJson(Map<String, dynamic>.from(e)) case final r?)
            r,
    ];

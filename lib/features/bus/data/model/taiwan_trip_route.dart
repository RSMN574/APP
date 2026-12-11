/// 台灣好行路線（TDX `Tourism/Bus/Route/TaiwanTrip`）。
///
/// TDX 的 RouteName 多半只是路線編號，旅客認得的是 `TaiwanTripName`
/// （例如「臺中時尚城中城線」），存在 SubRoutes 裡。
class TaiwanTripRoute {
  const TaiwanTripRoute({
    required this.routeUid,
    required this.routeId,
    required this.nameZh,
    required this.nameEn,
    required this.headsignZh,
    required this.headsignEn,
    required this.city,
    required this.cityCode,
    required this.operatorsZh,
    required this.operatorsEn,
    this.routeMapImageUrl,
  });

  final String routeUid;
  final String routeId;
  final String nameZh;
  final String nameEn;
  final String headsignZh;
  final String headsignEn;

  /// TDX City（`Taichung`）；公路總局路線為空字串（CityCode `THB`）。
  final String city;
  final String cityCode;
  final List<String> operatorsZh;
  final List<String> operatorsEn;
  final String? routeMapImageUrl;

  String name(bool english) => english && nameEn.isNotEmpty ? nameEn : nameZh;
  String headsign(bool english) =>
      english && headsignEn.isNotEmpty ? headsignEn : headsignZh;
  String operators(bool english) =>
      (english && operatorsEn.isNotEmpty ? operatorsEn : operatorsZh)
          .join(english ? ', ' : '、');

  /// 搜尋：路線名、編號、起訖、業者（不分大小寫）。
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [
      nameZh,
      nameEn,
      routeId,
      headsignZh,
      headsignEn,
      ...operatorsZh,
    ].any((s) => s.toLowerCase().contains(q));
  }

  static String _text(Object? map, String key) =>
      map is Map ? (map[key]?.toString() ?? '') : '';

  /// TDX 名稱含 HTML 實體（例如 `&amp;`）。
  static String _clean(String s) => s
      .replaceAll('&amp;', '&')
      .replaceAll('&#39;', "'")
      .replaceAll('&quot;', '"')
      .trim();

  /// 一條 RouteUID 對應一筆（SubRoutes 取第一個有 TaiwanTripName 者）。
  factory TaiwanTripRoute.fromJson(Map<String, dynamic> json) {
    final subs = (json['SubRoutes'] as List?)?.whereType<Map>().toList() ??
        const <Map>[];
    final sub = subs.firstWhere(
      (s) => _text(s['TaiwanTripName'], 'Zh_tw').isNotEmpty,
      orElse: () => subs.isEmpty ? const {} : subs.first,
    );
    final ops = (json['Operators'] as List?)?.whereType<Map>() ?? const [];
    final routeName = json['RouteName'];
    final nameZh = _clean(_text(sub['TaiwanTripName'], 'Zh_tw'));
    return TaiwanTripRoute(
      routeUid: json['RouteUID']?.toString() ?? '',
      routeId: json['RouteID']?.toString() ?? '',
      nameZh: nameZh.isNotEmpty ? nameZh : _clean(_text(routeName, 'Zh_tw')),
      nameEn: _clean(_text(sub['TaiwanTripName'], 'En')),
      headsignZh: _clean(sub['Headsign']?.toString() ??
          '${json['DepartureStopNameZh'] ?? ''} - '
              '${json['DestinationStopNameZh'] ?? ''}'),
      headsignEn: _clean(sub['HeadsignEn']?.toString() ?? ''),
      city: json['City']?.toString() ?? '',
      cityCode: json['CityCode']?.toString() ??
          (json['RouteUID']?.toString() ?? '').replaceAll(RegExp(r'\d.*'), ''),
      operatorsZh: [
        for (final o in ops)
          if (_text(o['OperatorName'], 'Zh_tw').isNotEmpty)
            _text(o['OperatorName'], 'Zh_tw'),
      ],
      operatorsEn: [
        for (final o in ops)
          if (_text(o['OperatorName'], 'En').isNotEmpty)
            _text(o['OperatorName'], 'En'),
      ],
      routeMapImageUrl: (json['RouteMapImageUrl']?.toString() ?? '').isEmpty
          ? null
          : json['RouteMapImageUrl'].toString(),
    );
  }
}

/// 台灣好行某方向的一個站（含預估到站原始資料，交給 `BusStopTimeFormatter`）。
class TaiwanTripStop {
  const TaiwanTripStop({
    required this.stopUid,
    required this.nameZh,
    required this.nameEn,
    required this.sequence,
    required this.lat,
    required this.lng,
  });

  final String stopUid;
  final String nameZh;
  final String nameEn;
  final int sequence;
  final double lat;
  final double lng;

  String name(bool english) => english && nameEn.isNotEmpty ? nameEn : nameZh;
}

/// 一條台灣好行路線的站序（依方向）。
class TaiwanTripRouteStops {
  const TaiwanTripRouteStops(this.byDirection);

  /// Direction（0 去程、1 返程、2 迴圈）→ 依 StopSequence 排序的站。
  final Map<int, List<TaiwanTripStop>> byDirection;

  factory TaiwanTripRouteStops.fromJson(List<dynamic> rows) {
    final out = <int, List<TaiwanTripStop>>{};
    for (final row in rows.whereType<Map>()) {
      final dir = row['Direction'] is int ? row['Direction'] as int : 0;
      // 同方向可能有多個 SubRoute：保留站數最多的一組。
      final stops = [
        for (final s in (row['Stops'] as List? ?? const []).whereType<Map>())
          TaiwanTripStop(
            stopUid: s['StopUID']?.toString() ?? '',
            nameZh: TaiwanTripRoute._text(s['StopName'], 'Zh_tw'),
            nameEn: TaiwanTripRoute._text(s['StopName'], 'En'),
            sequence: s['StopSequence'] is int ? s['StopSequence'] as int : 0,
            lat: (s['StopPosition']?['PositionLat'] as num?)?.toDouble() ?? 0,
            lng: (s['StopPosition']?['PositionLon'] as num?)?.toDouble() ?? 0,
          ),
      ]..sort((a, b) => a.sequence.compareTo(b.sequence));
      if (stops.length > (out[dir]?.length ?? 0)) out[dir] = stops;
    }
    return TaiwanTripRouteStops(
        Map.fromEntries(out.entries.toList()..sort((a, b) => a.key - b.key)));
  }
}

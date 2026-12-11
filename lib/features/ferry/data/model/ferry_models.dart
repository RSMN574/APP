/// 國內航運（TDX `v3/Ship`，航港局資料）。
///
/// 2026-12-11 實測：航線 40、港口 75、業者 102、公告數則；
/// `GeneralSchedule`（船班時刻）是空陣列、即時動態端點 404，所以 App 不提供時刻表，
/// 改提供業者電話與訂位連結。`RouteType` 定義未確認，不顯示。
library;

/// 多語名稱：`{Zh_tw, En}` 或字串。
class FerryText {
  const FerryText(this.zh, [this.en]);
  final String zh;
  final String? en;

  String of(String languageCode) =>
      languageCode == 'en' && en != null ? en! : zh;

  static FerryText? parse(Object? v) {
    if (v is String) {
      final t = v.trim();
      return t.isEmpty ? null : FerryText(t);
    }
    if (v is Map) {
      final zh = v['Zh_tw'], en = v['En'];
      final zhText = zh is String && zh.trim().isNotEmpty ? zh.trim() : null;
      final enText = en is String && en.trim().isNotEmpty ? en.trim() : null;
      if (zhText == null && enText == null) return null;
      return FerryText(zhText ?? enText!, enText);
    }
    return null;
  }
}

String? _str(Object? v) {
  if (v is! String) return null;
  final t = v.trim();
  return t.isEmpty ? null : t;
}

/// 只接受 http/https，避免資料中的其他 scheme 被開啟。
String? _url(Object? v) {
  final s = _str(v);
  final uri = s == null ? null : Uri.tryParse(s);
  if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) {
    return null;
  }
  return uri.host.isEmpty ? null : uri.toString();
}

class FerryPort {
  const FerryPort({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    this.city,
  });

  final String id;
  final FerryText name;
  final double lat;
  final double lon;
  final String? city;

  static FerryPort? fromJson(Map<String, dynamic> json) {
    final id = _str(json['PortID']);
    final name = FerryText.parse(json['PortName']);
    final pos = json['PortPosition'];
    final lat = pos is Map ? pos['PositionLat'] : null;
    final lon = pos is Map ? pos['PositionLon'] : null;
    if (id == null || name == null || lat is! num || lon is! num) return null;
    // 含兩岸航線的對岸港口：範圍放寬到東亞，排除 0/0 等無效座標。
    if (lat < 15 || lat > 35 || lon < 110 || lon > 130) return null;
    return FerryPort(
      id: id,
      name: name,
      lat: lat.toDouble(),
      lon: lon.toDouble(),
      city: _str(json['City']),
    );
  }
}

class FerryOperator {
  const FerryOperator({
    required this.id,
    required this.name,
    this.phone,
    this.reservationPhone,
    this.website,
    this.reservationUrl,
    this.fareUrl,
  });

  final String id;
  final FerryText name;
  final String? phone;
  final String? reservationPhone;
  final String? website;
  final String? reservationUrl;
  final String? fareUrl;

  static FerryOperator? fromJson(Map<String, dynamic> json) {
    final id = _str(json['OperatorID']);
    final name = FerryText.parse(json['OperatorName']);
    if (id == null || name == null) return null;
    return FerryOperator(
      id: id,
      name: name,
      phone: _str(json['OperatorPhone']),
      reservationPhone: _str(json['ReservationPhone']),
      website: _url(json['OperatorURL']),
      reservationUrl: _url(json['ReservationURL']),
      fareUrl: _url(json['FareURL']),
    );
  }
}

class FerryRoute {
  const FerryRoute({
    required this.id,
    required this.name,
    required this.startPortId,
    required this.endPortId,
    required this.inService,
    this.description,
    this.price,
    this.operatorIds = const [],
    this.vessels = const [],
    this.routeMapUrl,
    this.distanceKm,
  });

  final String id;
  final FerryText name;
  final String startPortId;
  final String endPortId;

  /// `ServiceStatus` 1；0 為暫停營運（停航期間欄位多已過期，不採用）。
  final bool inService;
  final String? description;
  final FerryText? price;
  final List<String> operatorIds;
  final List<FerryText> vessels;
  final String? routeMapUrl;
  final double? distanceKm;

  bool touches(String portId) => startPortId == portId || endPortId == portId;

  /// 資料中的測試航線（例如名稱為「測試」）回傳 null。
  static FerryRoute? fromJson(Map<String, dynamic> json) {
    final id = _str(json['RouteID']);
    final name = FerryText.parse(json['RouteName']);
    final start = _str(json['StartPortID']);
    final end = _str(json['EndPortID']);
    if (id == null || name == null || start == null || end == null) {
      return null;
    }
    if (name.zh == '測試') return null;
    final ops = json['Operators'];
    final vessels = json['Vessels'];
    final distance = json['RouteDistance'];
    return FerryRoute(
      id: id,
      name: name,
      startPortId: start,
      endPortId: end,
      inService: json['ServiceStatus'] == 1,
      description: _str(json['Description']),
      price: FerryText.parse(json['TicketPriceDescription']),
      operatorIds: [
        if (ops is List)
          for (final o in ops)
            if (o is Map)
              if (_str(o['OperatorID']) case final id?) id,
      ],
      vessels: [
        if (vessels is List)
          for (final v in vessels)
            if (v is Map)
              if (FerryText.parse(v['VesselName']) case final n?) n,
      ],
      routeMapUrl: _url(json['RouteMapURL']),
      distanceKm: distance is num && distance > 0 ? distance.toDouble() : null,
    );
  }
}

class FerryNews {
  const FerryNews({
    required this.id,
    required this.title,
    this.description,
    this.department,
    this.url,
    this.start,
    this.end,
  });

  final String id;
  final String title;
  final String? description;
  final String? department;
  final String? url;
  final DateTime? start;
  final DateTime? end;

  bool isExpired(DateTime now) => end != null && end!.isBefore(now);

  static FerryNews? fromJson(Map<String, dynamic> json) {
    final id = _str(json['NewsID']);
    final title = _str(json['Title']);
    if (id == null || title == null) return null;
    final description = _str(json['Description']);
    return FerryNews(
      id: id,
      title: title,
      description: description == title ? null : description,
      department: _str(json['Department']),
      url: _url(json['NewsURL']),
      start: DateTime.tryParse('${json['StartTime'] ?? ''}'),
      end: DateTime.tryParse('${json['EndTime'] ?? ''}'),
    );
  }
}

/// 航線、港口、業者三份靜態資料一起使用。
class FerryCatalog {
  FerryCatalog({
    required List<FerryRoute> routes,
    required List<FerryPort> ports,
    required List<FerryOperator> operators,
  })  : routes = [
          // 營運中在前；同狀態維持 TDX 原順序。
          ...routes.where((r) => r.inService),
          ...routes.where((r) => !r.inService),
        ],
        portsById = {for (final p in ports) p.id: p},
        operatorsById = {for (final o in operators) o.id: o};

  final List<FerryRoute> routes;
  final Map<String, FerryPort> portsById;
  final Map<String, FerryOperator> operatorsById;

  /// 有航線經過的港口（地圖只標這些）。
  List<FerryPort> get servedPorts {
    final ids = {
      for (final r in routes) ...[r.startPortId, r.endPortId]
    };
    return [
      for (final id in ids)
        if (portsById[id] case final p?) p,
    ];
  }

  List<FerryRoute> routesAt(String portId) => [
        for (final r in routes)
          if (r.touches(portId)) r
      ];

  List<FerryOperator> operatorsOf(FerryRoute route) => [
        for (final id in route.operatorIds)
          if (operatorsById[id] case final o?) o,
      ];
}

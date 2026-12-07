/// 桌面小工具點擊後要開啟的 App 畫面。
///
/// 連結由 Flutter 寫進小工具資料（payload），原生端只負責把它設成點擊後的 Intent data；
/// App 收到後用 [WidgetLaunchLink.parse] 還原成目標畫面。格式：
///
/// - `taiwantransit://widget/bus-stop?name=臺中二中&city=Taichung`
/// - `taiwantransit://widget/metro-station?id=TRTC:BL12`
/// - `taiwantransit://widget/tra-station?id=1000&name=臺北&en=Taipei`
/// - `taiwantransit://widget/hsr-station?id=1000&name=台北&en=Taipei`
/// - `taiwantransit://widget/nearby`
sealed class WidgetLaunchLink {
  const WidgetLaunchLink();

  static const scheme = 'taiwantransit';
  static const host = 'widget';

  Uri toUri();

  /// 無法辨識（例如舊版連結、更新按鈕的 URI）時回傳 null：只開啟 App，不導頁。
  static WidgetLaunchLink? parse(Uri? uri) {
    if (uri == null || uri.scheme != scheme || uri.host != host) return null;
    final q = uri.queryParameters;
    switch (uri.path) {
      case '/bus-stop':
        final name = q['name']?.trim() ?? '';
        final city = q['city']?.trim() ?? '';
        if (name.isEmpty || city.isEmpty) return null;
        return BusStopLink(stopName: name, city: city);
      case '/metro-station':
        final id = q['id']?.trim() ?? '';
        return id.isEmpty ? null : MetroStationLink(groupId: id);
      case '/tra-station':
        final id = q['id']?.trim() ?? '';
        if (id.isEmpty) return null;
        return TraStationLink(
            stationId: id,
            stationName: q['name']?.trim() ?? '',
            stationNameEn: q['en']?.trim() ?? '');
      case '/hsr-station':
        final id = q['id']?.trim() ?? '';
        if (id.isEmpty) return null;
        return HsrStationLink(
            stationId: id,
            stationName: q['name']?.trim() ?? '',
            stationNameEn: q['en']?.trim() ?? '');
      case '/nearby':
        return const NearbyLink();
    }
    return null;
  }

  static Uri _station(String path, String id, String name, String nameEn) =>
      _build(path, {
        'id': id,
        if (name.isNotEmpty) 'name': name,
        if (nameEn.isNotEmpty) 'en': nameEn,
      });

  static Uri _build(String path, [Map<String, String>? query]) => Uri(
        scheme: scheme,
        host: host,
        path: path,
        queryParameters: query == null || query.isEmpty ? null : query,
      );
}

/// 公車站牌到站詳情。
class BusStopLink extends WidgetLaunchLink {
  const BusStopLink({required this.stopName, required this.city});

  final String stopName;

  /// TDX 城市名稱（例如 `Taichung`）。
  final String city;

  @override
  Uri toUri() =>
      WidgetLaunchLink._build('/bus-stop', {'name': stopName, 'city': city});

  @override
  bool operator ==(Object other) =>
      other is BusStopLink && other.stopName == stopName && other.city == city;

  @override
  int get hashCode => Object.hash(stopName, city);
}

/// 捷運實體站（站群組 ID）。
class MetroStationLink extends WidgetLaunchLink {
  const MetroStationLink({required this.groupId});

  final String groupId;

  @override
  Uri toUri() => WidgetLaunchLink._build('/metro-station', {'id': groupId});

  @override
  bool operator ==(Object other) =>
      other is MetroStationLink && other.groupId == groupId;

  @override
  int get hashCode => groupId.hashCode;
}

/// 臺鐵車站。
class TraStationLink extends WidgetLaunchLink {
  const TraStationLink(
      {required this.stationId,
      this.stationName = '',
      this.stationNameEn = ''});

  final String stationId;
  final String stationName;
  final String stationNameEn;

  @override
  Uri toUri() => WidgetLaunchLink._station(
      '/tra-station', stationId, stationName, stationNameEn);

  @override
  bool operator ==(Object other) =>
      other is TraStationLink &&
      other.stationId == stationId &&
      other.stationName == stationName &&
      other.stationNameEn == stationNameEn;

  @override
  int get hashCode => Object.hash(stationId, stationName, stationNameEn);
}

/// 高鐵車站。
class HsrStationLink extends WidgetLaunchLink {
  const HsrStationLink(
      {required this.stationId,
      this.stationName = '',
      this.stationNameEn = ''});

  final String stationId;
  final String stationName;
  final String stationNameEn;

  @override
  Uri toUri() => WidgetLaunchLink._station(
      '/hsr-station', stationId, stationName, stationNameEn);

  @override
  bool operator ==(Object other) =>
      other is HsrStationLink &&
      other.stationId == stationId &&
      other.stationName == stationName &&
      other.stationNameEn == stationNameEn;

  @override
  int get hashCode => Object.hash('hsr', stationId, stationName, stationNameEn);
}

/// 附近站點（「最快」分頁）。
class NearbyLink extends WidgetLaunchLink {
  const NearbyLink();

  @override
  Uri toUri() => WidgetLaunchLink._build('/nearby');

  @override
  bool operator ==(Object other) => other is NearbyLink;

  @override
  int get hashCode => 0;
}

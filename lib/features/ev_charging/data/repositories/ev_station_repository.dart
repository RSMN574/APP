import 'package:flutter/foundation.dart';
import 'package:com.rsmn574.app/database/tdx_api_client.dart';

/// 充電站資料入口：依縣市向 TDX 取得充電站、充電槍與即時槍況。
///
/// 先前靜態資料來自後端 MySQL（只有臺中 91 站），即時槍況的網址也寫死臺中；
/// 改用 TDX 後涵蓋連江以外的 21 縣市（見 `TaiwanCity` 的 `CityTransportType.evCharging`）。
///
/// 充電站資料轉成畫面既有使用的扁平欄位（與原本 MySQL 資料列相同的鍵名），
/// 並加上 [cityKey] 記錄所屬縣市，供詳情頁查充電槍與即時狀態。
/// 失敗一律拋出（不回傳空清單）。
class EvStationRepository {
  const EvStationRepository({TdxApiClient Function()? client})
      : _client = client;

  final TdxApiClient Function()? _client;

  /// 充電站資料列中記錄 TDX 縣市名稱的鍵。
  static const cityKey = '_tdxCity';

  static const _base = '/api/basic/v1/EV';

  TdxApiClient get _tdx => (_client ?? TdxApiClient.new)();

  Future<List<Map<String, dynamic>>> _list(String path, String key,
      {String? filter}) async {
    final body = await _tdx.get(path, queryParams: {
      if (filter != null) r'$filter': filter,
      r'$format': 'JSON',
    });
    if (body is! Map)
      throw FormatException('TDX EV: unexpected body for $path');
    final list = body[key];
    if (list is! List) return const [];
    return [
      for (final e in list)
        if (e is Map) Map<String, dynamic>.from(e),
    ];
  }

  static String _station(String id) =>
      "StationID eq '${id.replaceAll("'", "''")}'";

  /// 該縣市所有充電站（扁平欄位）。
  Future<List<Map<String, dynamic>>> stations(String tdxCity) async => [
        for (final s in await _list('$_base/Station/City/$tdxCity', 'Stations'))
          if (flatten(s, tdxCity) case final row?) row,
      ];

  /// 指定充電站的充電槍（含 Connectors、ChargingRate、Floor）。
  Future<List<Map<String, dynamic>>> chargingPoints(
          String tdxCity, String stationId) =>
      _list('$_base/ChargingPoint/City/$tdxCity', 'ChargingPoints',
          filter: _station(stationId));

  /// 指定充電站各充電槍的即時狀態。
  Future<List<dynamic>> connectorLiveStatus(String tdxCity, String stationId) =>
      _list('$_base/ConnectorLiveStatus/City/$tdxCity', 'LiveStatuses',
          filter: _station(stationId));

  /// 整個縣市各充電站目前的空槍數（一次請求；地圖標記著色與「只看有空槍」用）。
  ///
  /// 沒有即時資料的充電站不在結果中（約一～兩成，畫面顯示為「無即時資訊」）。
  Future<Map<String, EvAvailability>> cityAvailability(String tdxCity) async =>
      EvAvailability.summarize(await _list(
          '$_base/ConnectorLiveStatus/City/$tdxCity', 'LiveStatuses'));

  /// TDX 充電站 → 畫面使用的扁平欄位。沒有 ID 或座標的資料略過（回傳 null）。
  static Map<String, dynamic>? flatten(Map<String, dynamic> s, String tdxCity) {
    final id = '${s['StationID'] ?? ''}'.trim();
    final lat = s['PositionLat'], lon = s['PositionLon'];
    if (id.isEmpty || lat is! num || lon is! num || (lat == 0 && lon == 0)) {
      return null;
    }
    final name = s['StationName'] is Map ? s['StationName'] as Map : const {};
    final location = s['Location'] is Map ? s['Location'] as Map : const {};
    final address =
        location['Address'] is Map ? location['Address'] as Map : const {};
    final connectors = s['Connectors'] is List ? s['Connectors'] as List : [];
    String text(Object? v) => v == null ? '' : '$v';
    return {
      'StationID': id,
      'StationNameZh_tw': text(name['Zh_tw']),
      'StationNameEn': text(name['En']),
      'Description': text(s['Description']),
      'OperatorID': text(s['OperatorID']),
      // 畫面以 double.parse 讀座標（沿用 MySQL 的字串欄位）。
      'PositionLat': '$lat',
      'PositionLon': '$lon',
      'Spaces': s['Spaces'],
      'ChargingPoints': s['ChargingPoints'],
      'ServiceTime': text(s['ServiceTime']),
      'ParkingRate': text(s['ParkingRate']),
      'ChargingRate': text(s['ChargingRate']),
      'Floors': text(s['Floors']),
      'Telephone': text(s['Telephone']),
      'LocationCityRoadCity': text(address['City']),
      'LocationCityRoadTown': text(address['Town']),
      'LocationCityRoadRoad': [
        address['Road'],
        address['Lane'],
        address['No'],
      ].whereType<Object>().map((e) => '$e').join(),
      for (var i = 0; i < connectors.length && i < 4; i++)
        if (connectors[i] is Map) ...{
          'Connectors${i}Type': (connectors[i] as Map)['Type'],
          'Connectors${i}Power': (connectors[i] as Map)['Power'],
          'Connectors${i}Quantity': (connectors[i] as Map)['Quantity'],
        },
      cityKey: tdxCity,
    };
  }
}

/// 一個充電站目前各狀態的充電槍數（TDX ConnectorStatus：1 空閒、2 充電中、3 故障／維修）。
@immutable
class EvAvailability {
  const EvAvailability(
      {this.available = 0, this.charging = 0, this.offline = 0});

  final int available;
  final int charging;
  final int offline;

  int get total => available + charging + offline;

  /// 有即時資料的槍全部故障，或沒有任何可用狀態。
  bool get allOffline => total > 0 && available == 0 && charging == 0;

  /// 依 StationID 彙總即時槍況；未知狀態碼不計入。
  static Map<String, EvAvailability> summarize(
      Iterable<Map<String, dynamic>> liveStatuses) {
    final counts = <String, List<int>>{};
    for (final s in liveStatuses) {
      final id = '${s['StationID'] ?? ''}'.trim();
      final status = switch (s['ConnectorStatus']) {
        final num n => n.toInt(),
        final String t => int.tryParse(t),
        _ => null,
      };
      if (id.isEmpty || status == null || status < 1 || status > 3) continue;
      (counts[id] ??= [0, 0, 0])[status - 1]++;
    }
    return {
      for (final MapEntry(:key, :value) in counts.entries)
        key: EvAvailability(
            available: value[0], charging: value[1], offline: value[2]),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is EvAvailability &&
      other.available == available &&
      other.charging == charging &&
      other.offline == offline;

  @override
  int get hashCode => Object.hash(available, charging, offline);

  @override
  String toString() => 'EvAvailability($available/$charging/$offline)';
}

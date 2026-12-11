import 'dart:convert';

import 'package:com.rsmn574.app/core/error/app_exception.dart';
import 'package:com.rsmn574.app/core/network/backend_client.dart';

/// 臺鐵車站平面圖（TDX `FacilityMapURLs[]`）。
class TraFacilityMap {
  const TraFacilityMap(
      {required this.nameZh, required this.nameEn, required this.url});

  final String nameZh;
  final String nameEn;
  final String url;

  String name({required bool isEnglish}) => _pick(nameZh, nameEn, isEnglish);
}

/// 臺鐵車站資訊頁的資料：`GET /api/rail/tra/stations/:id/facility` 的
/// `{facility: [...], station: [...]}`。
///
/// 後端（mysql2）回傳的 facility 是 TDX v3 StationFacility 的巢狀形狀：
/// `StationName` 是 `{Zh_tw, En}` 物件、`FacilityMapURLs`／`Elevators` 是陣列。
/// 舊 MySQL 直連時代的攤平欄位（`StationNameZh_tw`、`FacilityMapURLs0MapURL`）
/// 已不存在，讀那些欄位會讓站名永遠落到「未知車站」。
class TraStationFacility {
  const TraStationFacility({
    required this.stationId,
    required this.nameZh,
    required this.nameEn,
    this.address,
    this.phone,
    this.stationClass,
    this.maps = const [],
    this.elevators = const [],
  });

  final String stationId;
  final String nameZh;
  final String nameEn;
  final String? address;
  final String? phone;
  final String? stationClass;
  final List<TraFacilityMap> maps;
  final List<String> elevators;

  /// 依語系取站名；兩種語言都沒有時回傳空字串（由畫面決定顯示什麼）。
  String name({required bool isEnglish}) => _pick(nameZh, nameEn, isEnglish);

  /// 解析後端回應。`station` 為空代表查無此站 → 回傳 null；
  /// 形狀不符（不是物件、清單或站名格式錯誤）拋出 [BackendException]，不默默回傳空資料。
  static TraStationFacility? fromBackend(Object? body) {
    if (body is! Map) throw const BackendException(ErrorCode.parse);
    final stations = _list(body['station']);
    final facilities = _list(body['facility']);
    if (stations.isEmpty) return null;
    final station = _map(stations.first);
    final facility = facilities.isEmpty ? const {} : _map(facilities.first);

    // 站名以車站主檔為準，主檔缺少時才用設施資料的站名。
    final stationName = _nameMap(station['StationName']);
    final facilityName = _nameMap(facility['StationName']);
    String name(String key) {
      final primary = _text(stationName[key]);
      return primary.isNotEmpty ? primary : _text(facilityName[key]);
    }

    return TraStationFacility(
      stationId: _text(station['StationID']),
      nameZh: name('Zh_tw'),
      nameEn: name('En'),
      address: _optional(station['StationAddress']),
      phone: _optional(station['StationPhone']),
      stationClass: _optional(station['StationClass']),
      maps: [
        for (final raw in _list(facility['FacilityMapURLs']))
          if (raw is Map && _text(raw['MapURL']).isNotEmpty)
            TraFacilityMap(
              nameZh: _text(_nameMap(raw['MapName'])['Zh_tw']),
              nameEn: _text(_nameMap(raw['MapName'])['En']),
              url: _text(raw['MapURL']),
            ),
      ],
      elevators: [
        for (final raw in _list(facility['Elevators']))
          if (raw is Map && _text(raw['Description']).isNotEmpty)
            _text(raw['Description']),
      ],
    );
  }

  /// JSON 欄位可能是物件／陣列（mysql2 的 JSON 型別），也可能是 JSON 字串（text 欄位）。
  static Object? _decoded(Object? value) {
    if (value is! String) return value;
    final trimmed = value.trim();
    if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) return value;
    try {
      return jsonDecode(trimmed);
    } on FormatException {
      throw const BackendException(ErrorCode.parse);
    }
  }

  static List<Object?> _list(Object? value) {
    final decoded = _decoded(value);
    if (decoded == null) return const [];
    if (decoded is List) return decoded;
    throw const BackendException(ErrorCode.parse);
  }

  static Map<dynamic, dynamic> _map(Object? value) {
    final decoded = _decoded(value);
    if (decoded is Map) return decoded;
    throw const BackendException(ErrorCode.parse);
  }

  static Map<dynamic, dynamic> _nameMap(Object? value) {
    final decoded = _decoded(value);
    if (decoded == null) return const {};
    if (decoded is Map) return decoded;
    throw const BackendException(ErrorCode.parse);
  }

  static String _text(Object? value) => value?.toString().trim() ?? '';

  static String? _optional(Object? value) {
    final text = _text(value);
    return text.isEmpty ? null : text;
  }
}

String _pick(String zh, String en, bool isEnglish) {
  final preferred = isEnglish ? en : zh;
  return preferred.isNotEmpty ? preferred : (isEnglish ? zh : en);
}

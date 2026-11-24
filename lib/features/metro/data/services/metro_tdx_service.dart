import '../../../../database/tdx_api_client.dart';
import '../model/metro_board_models.dart';

/// 各 TDX 捷運 API 支援的軌道系統（照 OAS 的 `RailSystem` path 參數列舉）。
/// 不支援的系統不發請求，UI 會明確標示「此系統未提供」。
class MetroTdxCapabilities {
  const MetroTdxCapabilities._();

  static const liveBoard = {'TRTC', 'KRTC', 'TYMC', 'KLRT', 'NTMC', 'NTALRT', 'NTDLRT'};
  static const stationTimeTable = {'TRTC', 'KRTC', 'TYMC', 'KLRT', 'NTDLRT', 'NTALRT', 'NTMC'};
  static const firstLastTimetable = {'TRTC', 'KRTC', 'TYMC', 'KLRT', 'TMRT', 'NTMC', 'TRTCMG'};
  static const stationExit = {'TRTC', 'KRTC', 'TYMC', 'TRTCMG', 'TMRT', 'NTMC'};
  static const frequency = {'TRTC', 'TYMC', 'TMRT', 'NTMC', 'KRTC'};
}

/// TDX 捷運 API（無狀態；快取由 Repository 負責）。
/// 授權：OAS 全域 security `TDX`，由 [TdxApiClient] 帶 Token。
class MetroTdxService {
  MetroTdxService({TdxApiClient? client}) : _client = client ?? TdxApiClient();

  final TdxApiClient _client;

  static const _base = '/api/basic/v2/Rail/Metro';

  Future<List<Map<String, dynamic>>> _list(String path, {String? filter}) async {
    final data = await _client.get(path, queryParams: {
      if (filter != null) r'$filter': filter,
      r'$format': 'JSON',
    });
    if (data is! List) return const [];
    return [for (final e in data) if (e is Map) Map<String, dynamic>.from(e)];
  }

  static String _station(String id) => "StationID eq '${id.replaceAll("'", "''")}'";

  Future<List<MetroLiveArrival>> liveBoard(String system, String stationId) async =>
      [for (final j in await _list('$_base/LiveBoard/$system', filter: _station(stationId))) MetroLiveArrival.fromJson(j)];

  Future<List<MetroStationTimetable>> stationTimetable(String system, String stationId) async => [
        for (final j in await _list('$_base/StationTimeTable/$system', filter: _station(stationId)))
          MetroStationTimetable.fromJson(j)
      ];

  Future<List<MetroFirstLast>> firstLast(String system, String stationId) async =>
      [for (final j in await _list('$_base/FirstLastTimetable/$system', filter: _station(stationId))) MetroFirstLast.fromJson(j)];

  Future<List<MetroExit>> exits(String system, String stationId) async =>
      [for (final j in await _list('$_base/StationExit/$system', filter: _station(stationId))) MetroExit.fromJson(j)];

  /// 整個系統的班距（資料量小、變動少，由 Repository 長時間快取）。
  Future<List<MetroFrequency>> frequency(String system) async =>
      [for (final j in await _list('$_base/Frequency/$system')) MetroFrequency.fromJson(j)];
}

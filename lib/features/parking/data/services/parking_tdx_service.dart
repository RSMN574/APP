import 'package:com.rsmn574.app/database/tdx_api_client.dart';

import '../model/on_street_parking.dart';

/// 依縣市向 TDX 取得路外停車場（靜態資料與即時剩餘車位）。
///
/// 資料涵蓋（2026-12-03 實測）：靜態資料 21 縣市（新北 0 筆），即時車位 13 縣市；
/// 臺鐵、高鐵車站停車場是全國一份清單，依 `City` 欄位篩出該縣市。
///
/// 失敗一律拋出（不回傳空清單），讓畫面能分辨「查無資料」與「載入失敗」。
class ParkingTdxService {
  ParkingTdxService({TdxApiClient? client})
      : _client = client ?? TdxApiClient();

  final TdxApiClient _client;

  static const _base = '/api/basic/v1/Parking/OffStreet';

  Future<List<Map<String, dynamic>>> _list(String path, String key) async {
    final body = await _client.get(path, queryParams: {r'$format': 'JSON'});
    if (body is! Map) {
      throw FormatException('TDX parking: unexpected body for $path');
    }
    final list = body[key];
    if (list is! List) return const [];
    return [
      for (final e in list)
        if (e is Map) Map<String, dynamic>.from(e),
    ];
  }

  /// 該縣市的停車場：縣市資料＋位於該縣市的臺鐵、高鐵車站停車場（以 CarParkID 去重）。
  ///
  /// 縣市資料失敗時拋出；車站停車場只是補充，失敗時略過。
  Future<List<Map<String, dynamic>>> carParks(String tdxCity) async {
    final city = await _list('$_base/CarPark/City/$tdxCity', 'CarParks');
    final rail = <Map<String, dynamic>>[];
    for (final op in const ['TRA', 'THSR']) {
      try {
        rail.addAll((await _list('$_base/CarPark/Rail/Station/$op', 'CarParks'))
            .where((p) => p['City'] == tdxCity));
      } on Exception {
        // 車站停車場只是補充資料：取不到時仍顯示縣市停車場。
      }
    }
    final seen = <String>{};
    return [
      for (final p in [...city, ...rail])
        if (seen.add('${p['CarParkID']}')) p,
    ];
  }

  /// 該縣市（含車站停車場）的即時剩餘車位。縣市沒有即時資料時回傳空清單。
  ///
  /// 三個來源都失敗才拋出。
  Future<List<Map<String, dynamic>>> availability(String tdxCity) async {
    final result = <Map<String, dynamic>>[];
    Object? error;
    StackTrace? stack;
    var ok = 0;
    for (final path in [
      '$_base/ParkingAvailability/City/$tdxCity',
      '$_base/ParkingAvailability/Rail/Station/TRA',
      '$_base/ParkingAvailability/Rail/Station/THSR',
    ]) {
      try {
        result.addAll(await _list(path, 'ParkingAvailabilities'));
        ok++;
      } on Exception catch (e, st) {
        error ??= e;
        stack ??= st;
      }
    }
    if (ok == 0 && error != null) Error.throwWithStackTrace(error, stack!);
    return result;
  }

  static const _onStreet = '/api/basic/v1/Parking/OnStreet';

  /// 路邊停車路段。縣市沒有提供時為空清單；失敗時拋出。
  Future<List<OnStreetSegment>> onStreetSegments(String tdxCity) async => [
        for (final e in await _list(
          '$_onStreet/ParkingSegment/City/$tdxCity',
          'ParkingSegments',
        ))
          if (OnStreetSegment.fromJson(e) case final s?) s,
      ];

  /// 路邊停車即時空位。縣市沒有即時資料時為空清單；失敗時拋出。
  Future<List<OnStreetAvailability>> onStreetAvailability(
    String tdxCity,
  ) async =>
      [
        for (final e in await _list(
          '$_onStreet/ParkingSegmentAvailability/City/$tdxCity',
          'CurbParkingSegmentAvailabilities',
        ))
          if (OnStreetAvailability.fromJson(e) case final a?) a,
      ];
}

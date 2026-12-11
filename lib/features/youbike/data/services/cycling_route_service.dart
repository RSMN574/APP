import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/core/network/request_cache.dart';
import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../model/cycling_route.dart';

/// 自行車道路線。
///
/// - 實測新竹市 TDX 回 HTTP 400、連江縣回空陣列：都視為「此縣市沒有自行車道資料」。
/// - 其他非 200 拋出；解析在背景 isolate 進行。
/// - 靜態資料：同一 App 期間共用 6 小時快取（離開頁面再回來不重抓）。
class CyclingRouteService {
  CyclingRouteService({TdxApiClient? client})
      : _client = client ?? TdxApiClient();

  final TdxApiClient _client;

  static final RequestCache _cache =
      RequestCache(ttl: const Duration(hours: 6), maxEntries: 4);

  @visibleForTesting
  static void clearCache() => _cache.invalidate();

  Future<List<CyclingRoute>> routes(String tdxCity, {bool force = false}) =>
      _cache.get('cycling:$tdxCity', () => _fetch(tdxCity), force: force);

  Future<List<CyclingRoute>> _fetch(String tdxCity) async {
    if (!RegExp(r'^[A-Za-z]{2,20}$').hasMatch(tdxCity)) {
      throw FormatException('Invalid city: $tdxCity');
    }
    final http.Response response;
    try {
      response = await _client.getResponse(Uri.https(
          'tdx.transportdata.tw',
          '/api/basic/v2/Cycling/Shape/City/$tdxCity',
          const {r'$format': 'JSON'}));
    } on TdxHttpException catch (e) {
      if (e.statusCode == 400) return const [];
      rethrow;
    }
    if (response.statusCode == 400) return const [];
    if (response.statusCode != 200) {
      throw HttpException('TDX cycling shape error: ${response.statusCode}');
    }
    final bytes = response.bodyBytes;
    // 大城市約 620 KB：解碼＋解析移到背景 isolate；小資料直接處理。
    return bytes.length >= 64 * 1024
        ? compute(decodeCyclingRoutes, bytes)
        : decodeCyclingRoutes(bytes);
  }
}

/// UTF-8 JSON → 路線（可在背景 isolate 執行）。
List<CyclingRoute> decodeCyclingRoutes(List<int> bytes) {
  final body = jsonDecode(utf8.decode(bytes));
  if (body is! List) {
    throw const FormatException('TDX cycling shape: expected a list');
  }
  return parseCyclingRoutes(body);
}

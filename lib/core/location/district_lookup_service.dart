import 'dart:convert';

import '../../database/tdx_api_client.dart';
import '../error/app_exception.dart';
import 'location_models.dart';

/// 座標 → 行政區（縣市／鄉鎮）。
///
/// 回傳 null 代表「該座標不在任何行政區」（例如海上）；
/// 查詢失敗（離線、伺服器錯誤）一律拋出，呼叫端才能區分兩者。
abstract interface class DistrictLookupService {
  Future<DistrictInfo?> lookup(
      {required double latitude, required double longitude});
}

/// TDX 進階 API「GeoLocating/District」：以官方行政區界（polygon）判斷座標所在縣市，
/// 不是用經緯度大小粗略推估，城市邊界附近也能正確判斷。
///
/// 實際回應（2026-12-09 經後端代理實測）：
/// `[{"City":"Taipei","CityName":"臺北市","TownCode":"63000020","TownName":"信義區"}]`
class TdxDistrictLookupService implements DistrictLookupService {
  TdxDistrictLookupService({TdxApiClient? client})
      : _client = client ?? TdxApiClient();

  final TdxApiClient _client;

  @override
  Future<DistrictInfo?> lookup(
      {required double latitude, required double longitude}) async {
    final url = Uri.parse(
      'https://tdx.transportdata.tw/api/advanced/V3/Map/GeoLocating/District'
      '/LocationX/$longitude/LocationY/$latitude?\$format=JSON',
    );
    final response =
        await _client.getRaw(url).timeout(const Duration(seconds: 6));
    if (response.statusCode != 200) {
      throw AppException(ErrorCode.server,
          cause: 'GeoLocating HTTP ${response.statusCode}',
          feature: 'location');
    }
    try {
      return parse(jsonDecode(response.body));
    } on FormatException catch (e, st) {
      throw AppException(ErrorCode.parse,
          cause: e, stackTrace: st, feature: 'location');
    }
  }

  /// 解析 GeoLocating 回應；空陣列（不在任何行政區）回傳 null。
  /// 舊欄位 `District`／`Town` 仍接受（測試 fixture 與舊版回應）。
  static DistrictInfo? parse(Object? data) {
    if (data is! List) {
      throw const FormatException('GeoLocating: expected a JSON array');
    }
    if (data.isEmpty) return null;
    final item = data.first;
    if (item is! Map) {
      throw const FormatException('GeoLocating: expected an object');
    }
    String field(List<String> keys) {
      for (final k in keys) {
        final v = item[k];
        if (v != null && '$v'.trim().isNotEmpty) return '$v'.trim();
      }
      return '';
    }

    final city = field(const ['City']);
    if (city.isEmpty) return null;
    return DistrictInfo(
      cityCode: city,
      cityName: field(const ['CityName']),
      district: field(const ['TownName', 'District', 'Town']),
      townCode: field(const ['TownCode']),
    );
  }
}

/// 在任一 [DistrictLookupService] 外加「同一點不要重複查詢」：
/// - 座標四捨五入到約 100 公尺的格子，同格子在 [ttl] 內直接回傳上次結果；
/// - 同格子同時多個請求（城市偵測與足跡打卡同時拿到同一個定位）只發一次；
/// - 失敗不快取（下次仍會重試）。
class CachedDistrictLookupService implements DistrictLookupService {
  CachedDistrictLookupService(
    this._inner, {
    this.ttl = const Duration(minutes: 30),
    this.maxEntries = 64,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final DistrictLookupService _inner;
  final Duration ttl;
  final int maxEntries;
  final DateTime Function() _clock;

  final _cache = <String, ({DateTime at, DistrictInfo? info})>{};
  final _inFlight = <String, Future<DistrictInfo?>>{};

  /// 約 100 公尺（緯度 0.001° ≈ 111 m）。
  static String cellKey(double latitude, double longitude) =>
      '${latitude.toStringAsFixed(3)},${longitude.toStringAsFixed(3)}';

  @override
  Future<DistrictInfo?> lookup(
      {required double latitude, required double longitude}) {
    final key = cellKey(latitude, longitude);
    final hit = _cache[key];
    if (hit != null && _clock().difference(hit.at) < ttl) {
      return Future.value(hit.info);
    }
    final pending = _inFlight[key];
    if (pending != null) return pending;
    final future =
        _inner.lookup(latitude: latitude, longitude: longitude).then((info) {
      _cache.remove(key);
      _cache[key] = (at: _clock(), info: info);
      while (_cache.length > maxEntries) {
        _cache.remove(_cache.keys.first);
      }
      return info;
    }).whenComplete(() {
      // 不可寫成 `=> _inFlight.remove(key)`：remove 會回傳這個 Future 本身，
      // whenComplete 會等它完成而形成自我等待（死結）。
      _inFlight.remove(key);
    });
    _inFlight[key] = future;
    return future;
  }
}

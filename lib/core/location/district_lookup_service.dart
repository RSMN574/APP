import 'dart:convert';

import '../../database/tdx_api_client.dart';
import 'location_models.dart';

/// 座標 → 行政區（縣市／鄉鎮）。
abstract interface class DistrictLookupService {
  Future<DistrictInfo?> lookup({required double latitude, required double longitude});
}

/// TDX 進階 API「GeoLocating/District」：以官方行政區界（polygon）判斷座標所在縣市，
/// 不是用經緯度大小粗略推估，城市邊界附近也能正確判斷。
class TdxDistrictLookupService implements DistrictLookupService {
  TdxDistrictLookupService({TdxApiClient? client}) : _client = client ?? TdxApiClient();

  final TdxApiClient _client;

  @override
  Future<DistrictInfo?> lookup({required double latitude, required double longitude}) async {
    final url = Uri.parse(
      'https://tdx.transportdata.tw/api/advanced/V3/Map/GeoLocating/District'
      '/LocationX/$longitude/LocationY/$latitude?\$format=JSON',
    );
    final response = await _client.getRaw(url).timeout(const Duration(seconds: 6));
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body);
    if (data is! List || data.isEmpty || data.first is! Map) return null;
    final item = data.first as Map;
    final city = '${item['City'] ?? ''}';
    if (city.isEmpty) return null;
    return DistrictInfo(cityCode: city, district: '${item['District'] ?? ''}');
  }
}

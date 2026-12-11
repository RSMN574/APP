import 'package:com.rsmn574.app/core/network/request_cache.dart';
import 'package:com.rsmn574.app/database/tdx_api_client.dart';

import '../model/bus_fare_summary.dart';

/// 各縣市市區公車票價概況（TDX `Bus/RouteFare/City/{City}`，經後端代理）。
///
/// 只取 `RouteID,FarePricingType,IsFreeBus,SectionFares`：里程／區間計費的
/// OD 票價表很大（高雄完整資料約 35 MB），票價說明頁不需要。
class BusFareService {
  const BusFareService({TdxApiClient? client}) : _client = client;

  final TdxApiClient? _client;

  /// TDX 不受理 RouteFare 查詢的縣市（2026-12-09 實測回 400）。
  /// 這些縣市直接顯示「未提供票價資料」，不送出注定失敗的請求。
  static const unsupportedCities = {'Keelung', 'Tainan', 'LienchiangCounty'};

  /// 票價資料屬靜態資料（後端快取 6 小時）；App 端只合併同時的請求並短暫快取。
  static final RequestCache _cache =
      RequestCache(ttl: const Duration(minutes: 30), maxEntries: 30);

  /// 失敗一律拋出（不回傳空資料）；不支援的縣市回傳 [BusFareSummary.unavailable]。
  Future<BusFareSummary> fetchSummary(String city) {
    if (city.isEmpty ||
        city == 'InterCity' ||
        unsupportedCities.contains(city)) {
      return Future.value(BusFareSummary.unavailable);
    }
    return _cache.get('fare:$city', () async {
      final body = await (_client ?? TdxApiClient()).get(
        '/api/basic/v2/Bus/RouteFare/City/$city',
        queryParams: const {
          r'$select': 'RouteID,FarePricingType,IsFreeBus,SectionFares',
          r'$format': 'JSON',
        },
      );
      if (body is! List) {
        throw const FormatException('Unexpected RouteFare body');
      }
      return BusFareSummary.fromRouteFares(body);
    });
  }
}

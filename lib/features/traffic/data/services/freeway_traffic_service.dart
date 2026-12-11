import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/database/tdx_api_client.dart';

import '../model/freeway_models.dart';

/// 國道路段、即時車速、CMS 資料（TDX，經後端代理）。失敗一律拋出，不回傳空清單。
class FreewayTrafficService {
  FreewayTrafficService({TdxApiClient? client})
      : _client = client ?? TdxApiClient();

  final TdxApiClient _client;
  static const _base = 'https://tdx.transportdata.tw/api/basic/v2/Road/Traffic';

  Future<List<Map<String, dynamic>>> _list(String url, String key) async {
    final response = await _client
        .getRaw(Uri.parse(url), headers: {'accept': 'application/json'});
    if (response.statusCode != 200) {
      throw HttpException('HTTP error! status: ${response.statusCode}');
    }
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    final list = body is Map ? body[key] : null;
    if (list is! List) throw FormatException('Missing $key');
    return [
      for (final e in list)
        if (e is Map) Map<String, dynamic>.from(e)
    ];
  }

  Future<List<FreewaySection>> sections() async => [
        for (final j
            in await _list('$_base/Section/Freeway?%24format=JSON', 'Sections'))
          FreewaySection.fromJson(j),
      ];

  Future<List<FreewayLiveTraffic>> liveTraffic() async => [
        for (final j in await _list(
            '$_base/Live/Freeway?%24format=JSON', 'LiveTraffics'))
          FreewayLiveTraffic.fromJson(j),
      ];

  Future<List<FreewayCms>> cmsSites() async => [
        for (final j
            in await _list('$_base/CMS/Freeway?%24format=JSON', 'CMSs'))
          if (FreewayCms.fromJson(j) case final cms?) cms,
      ];

  /// CMSID → 目前訊息（依優先序）與資料時間。
  Future<Map<String, ({List<String> lines, DateTime? collectedAt})>>
      cmsLive() async => {
            for (final j in await _list(
                '$_base/Live/CMS/Freeway?%24format=JSON', 'CMSLives'))
              '${j['CMSID']}': (
                lines: FreewayCmsMessage.linesFromLive(j),
                collectedAt: DateTime.tryParse('${j['DataCollectTime'] ?? ''}'),
              ),
          };
}

import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/database/tdx_api_client.dart';

import '../../model/rail_fare.dart';

/// 鐵路站間票價。只查單一起訖（臺鐵全表約 643 MB，不可整包下載）。
///
/// 失敗一律拋出；查無票價回傳空清單。
class RailFareService {
  RailFareService({TdxApiClient? client}) : _client = client ?? TdxApiClient();

  final TdxApiClient _client;

  static const _base = 'https://tdx.transportdata.tw/api/basic';

  Future<List<RailFare>> thsr(String fromId, String toId) async =>
      parseThsrFares(await _get(
          '$_base/v2/Rail/THSR/ODFare/${_id(fromId)}/to/${_id(toId)}'));

  Future<List<RailFare>> tra(String fromId, String toId) async => parseTraFares(
      await _get('$_base/v3/Rail/TRA/ODFare/${_id(fromId)}/to/${_id(toId)}'));

  static String _id(String id) {
    if (!RegExp(r'^[0-9A-Za-z]{1,10}$').hasMatch(id)) {
      throw FormatException('Invalid station id: $id');
    }
    return id;
  }

  Future<Object?> _get(String url) async {
    final response = await _client.getRaw(Uri.parse('$url?%24format=JSON'),
        headers: {
          'accept': 'application/json'
        }).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw HttpException('TDX ODFare error: ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}

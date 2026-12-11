import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'dart:convert';
import 'dart:io';
import 'package:com.rsmn574.app/core/logging/dev_log.dart';

Future<List<dynamic>> fetchFreewayRoadEvent() async {
  String url =
      "https://tdx.transportdata.tw/api/basic/v1/Traffic/RoadEvent/LiveEvent/Freeway?%24top=30&%24format=JSON";

  try {
    // 发起 GET 请求
    final response = await TdxApiClient().getRaw(
      Uri.parse(url),
      headers: {
        'accept': 'application/json',
      },
    );

    // 检查响应状态
    if (response.statusCode != 200) {
      throw HttpException('HTTP error! status: ${response.statusCode}');
    }

    // 解析 JSON 数据
    final jsonData = jsonDecode(response.body)["LiveEvents"] as List<dynamic>;

    return jsonData;
  } catch (e) {
    devLog('Error occurred: $e');
    // 失敗必須讓 UI 顯示錯誤與重試，不可回傳空清單（會被誤判成「沒有事件」）。
    rethrow;
  }
}

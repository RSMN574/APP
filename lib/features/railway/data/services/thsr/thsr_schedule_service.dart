import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:com.rsmn574.app/database/tdx_api_client.dart';

/// 高鐵（THSR）時刻表服務：指定日期、起訖站之站間時刻表。
class ThsrScheduleService {
  const ThsrScheduleService();

  /// 取得指定 [date]（yyyy-MM-dd）、起訖站間的時刻表；失敗時回傳空清單。
  Future<List<dynamic>> fetchOdTimetable(
    dynamic departureId,
    dynamic destinationId,
    dynamic date,
  ) async {
    final url =
        "https://tdx.transportdata.tw/api/basic/v2/Rail/THSR/DailyTimetable/OD/$departureId/to/$destinationId/$date?%24format=JSON";

    try {
      final response = await TdxApiClient().getRaw(
        Uri.parse(url),
        headers: {'accept': 'application/json'},
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw HttpException('HTTP error! status: ${response.statusCode}');
      }

      final List<dynamic> jsonData = jsonDecode(response.body);
      return jsonData;
    } catch (e) {
      debugPrint('ThsrScheduleService.fetchOdTimetable error: $e');
    }
    return [];
  }

  /// 指定車站、日期（yyyy-MM-dd）的當日站別時刻表，供「下一班」使用。
  ///
  /// 失敗時拋出例外（不回傳空清單）。
  Future<List<Map<String, dynamic>>> fetchStationTimetable(
    String stationId,
    String date,
  ) async {
    final url =
        'https://tdx.transportdata.tw/api/basic/v2/Rail/THSR/DailyTimetable/Station/$stationId/$date?%24format=JSON';
    final response = await TdxApiClient().getRaw(
      Uri.parse(url),
      headers: {'accept': 'application/json'},
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw HttpException('TDX THSR station timetable error: ${response.statusCode}');
    }
    final data = jsonDecode(response.body);
    if (data is! List) {
      throw const FormatException('TDX THSR station timetable: unexpected body');
    }
    return [for (final e in data) if (e is Map) Map<String, dynamic>.from(e)];
  }
}

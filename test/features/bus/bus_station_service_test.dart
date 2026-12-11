import 'dart:convert';

import 'package:com.rsmn574.app/core/network/backend_client.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_station_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// 後端（mysql2）會把 JSON 欄位 `StationName` 解析成物件；舊的直連 MySQL 則回傳字串。
/// 站名搜尋兩種形狀都要能讀，否則所有結果會被靜默丟棄，畫面顯示「找不到站牌」。
void main() {
  late List<Uri> requests;

  void serve(Object body) {
    requests = [];
    BackendClient.debugReplaceInstance(BackendClient(
      baseUrl: 'https://backend.test',
      clientFactory: () => MockClient((request) async {
        requests.add(request.url);
        return http.Response(
          jsonEncode(body),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    ));
  }

  tearDown(() => BackendClient.debugReplaceInstance(null));

  const service = BusStationService();

  test('searchStopNames reads StationName objects (mysql2 shape)', () async {
    serve([
      {
        'StationName': {'Zh_tw': '市政府(市府)', 'En': 'City Hall'}
      },
      {
        'StationName': {'Zh_tw': '市政府', 'En': 'City Hall Station'}
      },
    ]);

    final zh = await service.searchStopNames(
      city: 'Taipei',
      keyword: '市政府',
      languageCode: 'zh',
    );

    expect(zh, ['市政府', '市政府(市府)']);
    expect(requests.single.path, '/api/bus/stations/search');
    expect(requests.single.queryParameters, {'city': 'Taipei', 'q': '市政府'});
  });

  test('searchStopNames picks English names when requested', () async {
    serve([
      {
        'StationName': {'Zh_tw': '市政府', 'En': 'City Hall'}
      },
    ]);

    final en = await service.searchStopNames(
      city: 'Taipei',
      keyword: 'City',
      languageCode: 'en',
    );

    expect(en, ['City Hall']);
  });

  test('searchStopNames still accepts JSON-string StationName (legacy shape)',
      () async {
    serve([
      {
        'StationName': jsonEncode({'Zh_tw': '逢甲大學', 'En': 'Feng Chia'})
      },
    ]);

    final zh = await service.searchStopNames(
      city: 'Taichung',
      keyword: '逢甲',
      languageCode: 'zh',
    );

    expect(zh, ['逢甲大學']);
  });

  test('searchTaiwanTripStopNames reads StationName objects', () async {
    serve([
      {
        'StationName': {'Zh_tw': '台中海洋館', 'En': 'Taichung Aquarium'}
      },
      {
        'StationName': {'Zh_tw': '台中車站', 'En': 'Taichung Station'}
      },
    ]);

    final names = await service.searchTaiwanTripStopNames('台中');

    expect(names, ['台中海洋館', '台中車站']);
    expect(requests.single.path, '/api/bus/taiwantrip/stations/search');
  });

  test('rows without a usable StationName are skipped, not fatal', () async {
    serve([
      {'StationName': null},
      {'StationName': 'not json'},
      {
        'StationName': {'Zh_tw': '', 'En': ''}
      },
      {
        'StationName': {'Zh_tw': '臺中車站'}
      },
    ]);

    final zh = await service.searchStopNames(
      city: 'Taichung',
      keyword: '臺中',
      languageCode: 'zh',
    );

    expect(zh, ['臺中車站']);
  });
}

import 'package:com.rsmn574.app/core/error/app_exception.dart';
import 'package:com.rsmn574.app/core/network/backend_client.dart';
import 'package:com.rsmn574.app/features/railway/data/model/tra_station_facility.dart';
import 'package:flutter_test/flutter_test.dart';

/// 正式後端 `GET /api/rail/tra/stations/1000/facility`（2026-12-09 實測，節錄）。
Map<String, Object?> liveBody() => {
      'facility': [
        {
          'StationID': '1000',
          'StationName': {
            'En': 'Taipei',
            'Ja': '台北',
            'Kr': '타이베이',
            'Zh_tw': '臺北'
          },
          'Elevators': [
            {'Description': '8 車 (往 1F 大廳)、10 車 (往地下3樓)'}
          ],
          'FacilityMapURLs': [
            {
              'MapURL': 'https://www.trc.com.tw/tra-tip-web/tip/img/a',
              'MapName': {'En': '', 'Zh_tw': '地下3樓平面圖'},
              'FloorLevel': '',
            },
            {
              'MapURL': 'https://www.trc.com.tw/tra-tip-web/tip/img/b',
              'MapName': {'En': '', 'Zh_tw': '1F平面圖'},
              'FloorLevel': '',
            },
          ],
          'Toilets': [],
        }
      ],
      'station': [
        {
          'StationID': '1000',
          'StationName': {
            'En': 'Taipei',
            'Ja': null,
            'Ko': null,
            'Zh_tw': '臺北'
          },
          'StationClass': '0',
          'StationPhone': '02-23713558',
          'StationAddress': '100230臺北市中正區黎明里北平西路 3 號',
        }
      ],
    };

void main() {
  test('正式後端的巢狀形狀：站名、地址、等級、平面圖、電梯', () {
    final f = TraStationFacility.fromBackend(liveBody())!;
    expect(f.name(isEnglish: false), '臺北');
    expect(f.name(isEnglish: true), 'Taipei');
    expect(f.stationId, '1000');
    expect(f.stationClass, '0');
    expect(f.phone, '02-23713558');
    expect(f.address, startsWith('100230'));
    expect(f.maps.map((m) => m.name(isEnglish: false)), ['地下3樓平面圖', '1F平面圖']);
    // 英文名稱為空時退回中文，不會出現空白標題。
    expect(f.maps.first.name(isEnglish: true), '地下3樓平面圖');
    expect(f.elevators, ['8 車 (往 1F 大廳)、10 車 (往地下3樓)']);
  });

  test('legacyRow 形狀（JSON 欄位為字串）也能解析', () {
    final body = liveBody();
    final legacy = {
      'facility': BackendClient.legacyRows(body['facility']),
      'station': BackendClient.legacyRows(body['station']),
    };
    final f = TraStationFacility.fromBackend(legacy)!;
    expect(f.name(isEnglish: false), '臺北');
    expect(f.maps, hasLength(2));
    expect(f.elevators, hasLength(1));
  });

  test('沒有設施資料時仍以車站主檔顯示站名', () {
    final body = liveBody()..['facility'] = [];
    final f = TraStationFacility.fromBackend(body)!;
    expect(f.name(isEnglish: false), '臺北');
    expect(f.maps, isEmpty);
    expect(f.elevators, isEmpty);
  });

  test('查無此站（station 為空）→ null，與載入失敗區分', () {
    expect(TraStationFacility.fromBackend({'facility': [], 'station': []}),
        isNull);
  });

  test('格式不符 → 拋出 parse 錯誤，不回傳空資料', () {
    Matcher parseError() => throwsA(isA<BackendException>()
        .having((e) => e.errorCode, 'errorCode', ErrorCode.parse));
    expect(() => TraStationFacility.fromBackend([]), parseError());
    expect(() => TraStationFacility.fromBackend({'station': 'oops'}),
        parseError());
    expect(
        () => TraStationFacility.fromBackend({
              'station': [
                {'StationID': '1000', 'StationName': '{broken'}
              ]
            }),
        parseError());
  });
}

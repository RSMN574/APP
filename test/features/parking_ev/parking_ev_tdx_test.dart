import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/repositories/ev_station_repository.dart';
import 'package:com.rsmn574.app/features/parking/data/services/parking_tdx_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// 依路徑回應的假 TDX；[failing] 中的路徑片段回 500。
TdxApiClient fakeTdx(Map<String, Object> routes,
    {Set<String> failing = const {}, List<Uri>? log}) {
  return TdxApiClient(
    rateLimitBackoff: Duration.zero,
    clientFactory: () => MockClient((request) async {
      log?.add(request.url);
      final path = request.url.path;
      if (failing.any(path.contains)) return http.Response('boom', 500);
      for (final MapEntry(:key, :value) in routes.entries) {
        if (path.endsWith(key)) {
          return http.Response(jsonEncode(value), 200,
              headers: {'content-type': 'application/json; charset=utf-8'});
        }
      }
      return http.Response('not found', 404);
    }),
  );
}

Map<String, Object> carPark(String id, {String? city}) => {
      'CarParkID': id,
      'CarParkName': {'Zh_tw': '停車場$id'},
      'CarParkPosition': {'PositionLat': 22.99, 'PositionLon': 120.2},
      if (city != null) 'City': city,
    };

void main() {
  group('ParkingTdxService', () {
    test('縣市停車場＋位於該縣市的臺鐵、高鐵車站停車場，依 ID 去重', () async {
      final service = ParkingTdxService(
          client: fakeTdx({
        '/CarPark/City/Tainan': {
          'CarParks': [carPark('A'), carPark('B')]
        },
        '/CarPark/Rail/Station/TRA': {
          'CarParks': [
            carPark('TRA1', city: 'Tainan'),
            carPark('TRA2', city: 'Taichung'),
            carPark('A', city: 'Tainan'),
          ]
        },
        '/CarPark/Rail/Station/THSR': {
          'CarParks': [carPark('HSR1', city: 'Tainan')]
        },
      }));
      final parks = await service.carParks('Tainan');
      expect(parks.map((p) => p['CarParkID']), ['A', 'B', 'TRA1', 'HSR1']);
    });

    test('縣市資料失敗 → 拋出；車站停車場失敗 → 略過', () async {
      final cityDown =
          ParkingTdxService(client: fakeTdx({}, failing: {'/CarPark/City/'}));
      expect(cityDown.carParks('Tainan'), throwsA(isA<HttpException>()));

      final railDown = ParkingTdxService(
          client: fakeTdx({
        '/CarPark/City/Tainan': {
          'CarParks': [carPark('A')]
        },
      }, failing: {
        '/Rail/'
      }));
      expect((await railDown.carParks('Tainan')).single['CarParkID'], 'A');
    });

    test('即時車位：縣市沒有資料時為空；三個來源全部失敗才拋出', () async {
      final partial = ParkingTdxService(
          client: fakeTdx({
        '/ParkingAvailability/City/Tainan': {'ParkingAvailabilities': []},
        '/ParkingAvailability/Rail/Station/TRA': {
          'ParkingAvailabilities': [
            {'CarParkID': 'TRA1', 'AvailableSpaces': 3}
          ]
        },
      }, failing: {
        '/THSR'
      }));
      expect(
          (await partial.availability('Tainan')).single['CarParkID'], 'TRA1');

      final down = ParkingTdxService(
          client: fakeTdx({}, failing: {'/ParkingAvailability/'}));
      expect(down.availability('Tainan'), throwsA(isA<HttpException>()));
    });
  });

  group('EvStationRepository', () {
    final tainanStation = {
      'StationID': '90807408-SCSD03553',
      'StationName': {'Zh_tw': 'Times台南民族路一段停車場'},
      'PositionLat': 22.993627,
      'PositionLon': 120.215803,
      'Connectors': [
        {'Type': 6, 'Power': 1, 'Quantity': 1}
      ],
      'ParkingRate': '平日20元/時',
      'ChargingRate': '計度/固定/8元每度',
      'Location': {
        'Address': {'City': '臺南市', 'Town': '東區', 'Road': '民族路一段', 'Lane': '17巷'}
      },
    };

    test('TDX 充電站轉成畫面使用的扁平欄位，並記錄所屬縣市', () {
      final row = EvStationRepository.flatten(tainanStation, 'Tainan')!;
      expect(row['StationNameZh_tw'], 'Times台南民族路一段停車場');
      expect(row['PositionLat'], '22.993627');
      expect(double.parse(row['PositionLon'] as String), 120.215803);
      expect(row['LocationCityRoadCity'], '臺南市');
      expect(row['LocationCityRoadTown'], '東區');
      expect(row['LocationCityRoadRoad'], '民族路一段17巷');
      expect(row['Connectors0Type'], 6);
      expect(row[EvStationRepository.cityKey], 'Tainan');
    });

    test('沒有座標或 ID 的資料略過', () {
      expect(
          EvStationRepository.flatten(
              {...tainanStation, 'PositionLat': null}, 'Tainan'),
          isNull);
      expect(
          EvStationRepository.flatten(
              {...tainanStation, 'StationID': ''}, 'Tainan'),
          isNull);
    });

    test('依縣市查詢：站點、充電槍與即時槍況都帶 StationID 篩選；失敗拋出', () async {
      final log = <Uri>[];
      final repo = EvStationRepository(
          client: () => fakeTdx({
                '/EV/Station/City/Tainan': {
                  'Stations': [tainanStation]
                },
                '/EV/ChargingPoint/City/Tainan': {
                  'ChargingPoints': [
                    {'ChargingPointID': 'P1', 'Floor': '1'}
                  ]
                },
                '/EV/ConnectorLiveStatus/City/Tainan': {
                  'LiveStatuses': [
                    {'ConnectorType': 6, 'ConnectorStatus': 1}
                  ]
                },
              }, log: log));
      expect((await repo.stations('Tainan')).single['StationID'],
          '90807408-SCSD03553');
      expect((await repo.chargingPoints('Tainan', "a'b")).single['Floor'], '1');
      expect(await repo.connectorLiveStatus('Tainan', 'S1'), hasLength(1));
      expect(log[1].queryParameters[r'$filter'], "StationID eq 'a''b'",
          reason: '單引號跳脫，避免 OData 注入');

      final down =
          EvStationRepository(client: () => fakeTdx({}, failing: {'/EV/'}));
      expect(down.stations('Tainan'), throwsA(isA<HttpException>()));
    });
  });

  group('EvAvailability', () {
    test('依站彙總：1 空閒、2 充電中、3 故障；未知狀態與缺 ID 略過', () {
      final summary = EvAvailability.summarize([
        {'StationID': 'S1', 'ConnectorStatus': 1},
        {'StationID': 'S1', 'ConnectorStatus': 2},
        {'StationID': 'S1', 'ConnectorStatus': '1'},
        {'StationID': 'S2', 'ConnectorStatus': 3},
        {'StationID': 'S2', 'ConnectorStatus': 9},
        {'StationID': '', 'ConnectorStatus': 1},
        {'StationID': 'S3', 'ConnectorStatus': null},
      ]);
      expect(summary, {
        'S1': const EvAvailability(available: 2, charging: 1),
        'S2': const EvAvailability(offline: 1),
      });
      expect(summary['S1']!.total, 3);
      expect(summary['S2']!.allOffline, isTrue);
      expect(const EvAvailability(charging: 2).allOffline, isFalse);
    });

    test('整個縣市一次請求（不帶 StationID 篩選）；失敗拋出', () async {
      final log = <Uri>[];
      final repo = EvStationRepository(
          client: () => fakeTdx({
                '/EV/ConnectorLiveStatus/City/Kaohsiung': {
                  'LiveStatuses': [
                    {'StationID': 'K1', 'ConnectorStatus': 1},
                    {'StationID': 'K1', 'ConnectorStatus': 2},
                  ]
                },
              }, log: log));
      expect(await repo.cityAvailability('Kaohsiung'),
          {'K1': const EvAvailability(available: 1, charging: 1)});
      expect(log.single.queryParameters.containsKey(r'$filter'), isFalse);

      final down =
          EvStationRepository(client: () => fakeTdx({}, failing: {'/EV/'}));
      expect(down.cityAvailability('Kaohsiung'), throwsA(isA<HttpException>()));
    });
  });
}

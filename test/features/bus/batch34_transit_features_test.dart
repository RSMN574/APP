import 'dart:convert';

import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'package:com.rsmn574.app/features/bus/data/model/bus_fare_summary.dart';
import 'package:com.rsmn574.app/features/bus/data/model/taiwan_trip_route.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_fare_service.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_stop_info_service.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_stop_time_formatter.dart';
import 'package:com.rsmn574.app/features/bus/data/services/taiwan_trip_service.dart';
import 'package:com.rsmn574.app/features/youbike/data/services/nearby_bike_service.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// 第三十四批：分鐘進位、票價說明、跨交通轉乘、台灣好行的資料層。
void main() {
  final zh = lookupAppLocalizations(const Locale('zh'));
  final en = lookupAppLocalizations(const Locale('en'));

  TdxApiClient client(List<Uri> seen, Object Function(Uri) body) =>
      TdxApiClient(
        baseUrl: 'https://svc.test',
        clientFactory: () => MockClient((req) async {
          seen.add(req.url);
          return http.Response.bytes(
              utf8.encode(jsonEncode(body(req.url))), 200,
              headers: {'content-type': 'application/json; charset=utf-8'});
        }),
      );

  group('TransitFormat.minutes：滿 60 分進位成小時', () {
    test('中文', () {
      expect(TransitFormat.minutes(zh, 59), zh.unitMinutes(59));
      expect(TransitFormat.minutes(zh, 60), zh.unitHours(1));
      expect(TransitFormat.minutes(zh, 75), zh.unitHoursMinutes(1, 15));
      expect(TransitFormat.minutes(zh, 75), contains('小時'));
      expect(TransitFormat.minutes(zh, -3), zh.unitMinutes(0));
    });
    test('自訂未滿 60 分的字串（高鐵「N 分」）', () {
      expect(TransitFormat.minutes(zh, 42, zh.hsrStationMinutes),
          zh.hsrStationMinutes(42));
      expect(TransitFormat.minutes(zh, 125, zh.hsrStationMinutes),
          zh.unitHoursMinutes(2, 5));
      expect(TransitFormat.minutes(en, 90), en.unitHoursMinutes(1, 30));
    });
  });

  group('BusStopTimeFormatter：EstimateTime 超過 60 分', () {
    final now = DateTime(2026, 12, 9, 8);
    test('顯示小時並帶出排序用分鐘數', () {
      final a = BusStopTimeFormatter.format(
          stopTime: {'EstimateTime': 75 * 60}, l10n: zh, now: now);
      expect(a.displayTime, zh.unitHoursMinutes(1, 15));
      expect(a.etaMinutes, 75);
      expect(a.status, ArrivalStatus.minutes);
    });
    test('即將進站為 0、無資料為 null', () {
      expect(
          BusStopTimeFormatter.format(
                  stopTime: {'EstimateTime': 20}, l10n: zh, now: now)
              .etaMinutes,
          0);
      expect(
          BusStopTimeFormatter.format(stopTime: {}, l10n: zh, now: now)
              .etaMinutes,
          isNull);
    });
  });

  group('BusStopInfoService.stationPositionsOf', () {
    test('物件與 JSON 字串都能解析，0,0 與缺值略過', () {
      final p = BusStopInfoService.stationPositionsOf([
        {
          'StationID': 'A',
          'StationPosition': {'PositionLat': 24.1, 'PositionLon': 120.6}
        },
        {
          'StationID': 'B',
          'StationPosition': '{"PositionLat":25.0,"PositionLon":121.5}'
        },
        {
          'StationID': 'C',
          'StationPosition': {'PositionLat': 0, 'PositionLon': 0}
        },
        {'StationID': 'D'},
      ]);
      expect(p, {'A': (24.1, 120.6), 'B': (25.0, 121.5)});
    });
  });

  group('BusFareSummary', () {
    Map<String, Object> section(int cash, int etk, int stu, int senior,
            {int free = 0}) =>
        {
          'FarePricingType': 0,
          'IsFreeBus': free,
          'SectionFares': [
            {
              'Fares': [
                {'TicketType': 1, 'FareClass': 1, 'Price': cash},
                {'TicketType': 3, 'FareClass': 1, 'Price': etk},
                {'TicketType': 3, 'FareClass': 2, 'Price': stu},
                {'TicketType': 3, 'FareClass': 4, 'Price': senior},
              ]
            }
          ],
        };

    test('段次票價取眾數，免費路線不計入票價', () {
      final s = BusFareSummary.fromRouteFares([
        section(15, 15, 12, 8),
        section(15, 15, 12, 8),
        section(30, 30, 24, 16),
        section(0, 0, 0, 0, free: 1),
        {'FarePricingType': 1, 'IsFreeBus': 0},
      ]);
      expect(s.routeCount, 5);
      expect(s.freeRoutes, 1);
      expect(s.pricing, {BusFarePricing.section: 4, BusFarePricing.mileage: 1});
      expect(s.dominant, BusFarePricing.section);
      expect((s.cashAdult, s.eTicketAdult, s.eTicketStudent, s.eTicketSenior),
          (15, 15, 12, 8));
    });

    test('里程計費城市沒有一段票價', () {
      final s = BusFareSummary.fromRouteFares([
        {'FarePricingType': 1, 'IsFreeBus': 0},
      ]);
      expect(s.hasData, isTrue);
      expect(s.hasSectionFares, isFalse);
      expect(s.dominant, BusFarePricing.mileage);
    });
  });

  group('BusFareService', () {
    test('TDX 不受理的縣市與公路客運不送請求', () async {
      final seen = <Uri>[];
      final svc = BusFareService(client: client(seen, (_) => []));
      for (final c in ['Keelung', 'Tainan', 'LienchiangCounty', 'InterCity']) {
        expect((await svc.fetchSummary(c)).hasData, isFalse);
      }
      expect(seen, isEmpty);
    });

    test('只取必要欄位，經後端代理', () async {
      final seen = <Uri>[];
      final svc = BusFareService(
          client: client(
              seen,
              (_) => [
                    {'FarePricingType': 2, 'IsFreeBus': 0}
                  ]));
      final s = await svc.fetchSummary('YunlinCounty');
      expect(s.dominant, BusFarePricing.stage);
      expect(seen.single.path,
          '/api/tdx/basic/v2/Bus/RouteFare/City/YunlinCounty');
      expect(seen.single.queryParameters[r'$select'],
          'RouteID,FarePricingType,IsFreeBus,SectionFares');
    });

    test('失敗拋出，不回傳空資料', () async {
      final svc = BusFareService(
        client: TdxApiClient(
          baseUrl: 'https://svc.test',
          clientFactory: () =>
              MockClient((_) async => http.Response('down', 500)),
        ),
      );
      await expectLater(svc.fetchSummary('ChiayiCounty'), throwsException);
    });
  });

  group('NearbyBikeService.merge', () {
    test('依距離排序、以 StationUID 合併即時車位、限制筆數', () {
      Map<String, Object> st(String uid, double lat, double lng) => {
            'StationUID': uid,
            'StationID': uid.substring(3),
            'AuthorityID': 'TXG',
            'StationName': {'Zh_tw': uid, 'En': uid},
            'StationPosition': {'PositionLat': lat, 'PositionLon': lng},
          };
      final out = NearbyBikeService.merge(
        [
          st('TXGfar', 24.140, 120.690),
          st('TXGnear', 24.1373, 120.6870),
          st('TXGmid', 24.138, 120.688),
        ],
        [
          {
            'StationUID': 'TXGnear',
            'AvailableRentBikes': 5,
            'AvailableReturnBikes': 7,
            'AvailableRentBikesDetail': {'GeneralBikes': 4, 'ElectricBikes': 1}
          },
        ],
        24.1372,
        120.6869,
        limit: 2,
      );
      expect(out.map((b) => b.station.stationUID), ['TXGnear', 'TXGmid']);
      expect(out.first.availability!.availableRentBikes, 5);
      expect(out.first.availability!.electricBikes, 1);
      expect(out[1].availability, isNull);
      expect(out.first.city, 'Taichung');
      expect(out.first.distanceMeters, lessThan(out[1].distanceMeters));
    });

    test('回應格式錯誤時拋出', () {
      expect(() => NearbyBikeService.merge({}, [], 0, 0),
          throwsA(isA<FormatException>()));
    });
  });

  group('台灣好行', () {
    final routeJson = {
      'RouteUID': 'KIN84',
      'RouteID': '84',
      'RouteName': {'Zh_tw': '84'},
      'Operators': [
        {
          'OperatorName': {'Zh_tw': '金門縣公車處', 'En': 'Kinmen Bus'}
        }
      ],
      'SubRoutes': [
        {
          'TaiwanTripName': {
            'Zh_tw': 'D線-榕園太湖線',
            'En': 'D Route - Banyan Park &amp; Taihu Lake'
          },
          'Headsign': '金城車站 - 太湖',
        }
      ],
      'City': 'KinmenCounty',
      'CityCode': 'KIN',
      'RouteMapImageUrl': 'https://example.test/map.png',
    };

    test('路線名稱取 TaiwanTripName 並解開 HTML 實體', () {
      final r = TaiwanTripRoute.fromJson(routeJson);
      expect(r.name(false), 'D線-榕園太湖線');
      expect(r.name(true), 'D Route - Banyan Park & Taihu Lake');
      expect(r.operators(false), '金門縣公車處');
      expect(r.matches('太湖'), isTrue);
      expect(r.matches('金門縣公車'), isTrue);
      expect(r.matches('阿里山'), isFalse);
    });

    test('站序依方向分組、依 StopSequence 排序，同方向取站數多者', () {
      Map<String, Object> stop(String uid, int seq) => {
            'StopUID': uid,
            'StopName': {'Zh_tw': uid},
            'StopSequence': seq,
            'StopPosition': {'PositionLat': 24.4, 'PositionLon': 118.3},
          };
      final s = TaiwanTripRouteStops.fromJson([
        {
          'Direction': 0,
          'Stops': [stop('b', 2), stop('a', 1)]
        },
        {
          'Direction': 0,
          'Stops': [stop('x', 1)]
        },
        {
          'Direction': 1,
          'Stops': [stop('c', 1)]
        },
      ]);
      expect(s.byDirection.keys, [0, 1]);
      expect(s.byDirection[0]!.map((e) => e.stopUid), ['a', 'b']);
    });

    test('預估到站：同站同方向取最快一筆，篩選條件帶 RouteUID', () async {
      final seen = <Uri>[];
      final svc = TaiwanTripService(
        client: client(
            seen,
            (_) => [
                  {'StopUID': 's1', 'Direction': 0, 'EstimateTime': 900},
                  {'StopUID': 's1', 'Direction': 0, 'EstimateTime': 300},
                  {'StopUID': 's1', 'Direction': 1, 'NextBusTime': 'x'},
                ]),
      );
      final eta = await svc.fetchEta('KIN84');
      expect(eta[('s1', 0)]!['EstimateTime'], 300);
      expect(eta.containsKey(('s1', 1)), isTrue);
      expect(seen.single.path,
          '/api/tdx/basic/v2/Tourism/Bus/EstimatedTimeOfArrival/TaiwanTrip');
      expect(seen.single.queryParameters[r'$filter'], "RouteUID eq 'KIN84'");
    });
  });
}

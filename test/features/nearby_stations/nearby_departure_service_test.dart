import 'dart:io';

import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/features/bus/data/model/bus_station_model.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_board_models.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_models.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/services/nearby_departure_service.dart';
import 'package:flutter_test/flutter_test.dart';

const lat = 25.0478;
const lon = 121.5170;

class FakeSources implements NearbyDepartureSources {
  bool busFails = false;
  bool traFails = false;
  bool metroFails = false;
  List<BusStationInfo> bus = [
    BusStationInfo.fromMap({
      'StationID': 'B1',
      'StationName': {'Zh_tw': '臺北車站', 'En': 'Taipei Main Sta.'},
      'StationPosition': {
        'PositionLat': lat + 0.0005,
        'PositionLon': lon
      }, // 約 55 m
      'LocationCityCode': 'TPE',
    }),
    BusStationInfo.fromMap({
      'StationID': 'FAR',
      'StationName': {'Zh_tw': '遠方', 'En': 'Far'},
      'StationPosition': {
        'PositionLat': lat + 0.05,
        'PositionLon': lon
      }, // 約 5.5 km
      'LocationCityCode': 'TPE',
    }),
  ];
  final requestedBusStations = <String>[];
  final now = DateTime(2026, 12, 1, 8, 0);

  @override
  Future<List<BusStationInfo>> nearbyBusStations(
          double lat, double lon) async =>
      bus;

  @override
  Future<List<Map<String, dynamic>>> busEstimates(
      List<String> ids, String city) async {
    if (busFails) throw const HttpException('bus down');
    requestedBusStations.addAll(ids);
    expect(city, 'Taipei');
    return [
      {
        'StationID': 'B1',
        'RouteID': '307',
        'RouteName': {'Zh_tw': '307', 'En': '307'},
        'Direction': 0,
        'EstimateTime': 600
      },
    ];
  }

  @override
  Future<Map<String, Map<String, dynamic>>> busRoutesByNames(
          Iterable<String> names, String city) async =>
      {
        '307': {
          'DestinationStopNameZh': '板橋',
          'DestinationStopNameEn': 'Banqiao'
        },
      };

  @override
  Future<MetroCatalog> metroCatalog() async => MetroCatalog(
        version: 't',
        systems: const [],
        lines: const [],
        stations: const [
          MetroStation(
            uid: 'TRTC:R10',
            operator: 'TRTC',
            code: 'R10',
            name: LocalizedText(zh: '台北車站', en: 'Taipei Main Station'),
            lat: lat,
            lon: lon + 0.002, // 約 200 m
            address: null,
            lineUids: [],
          ),
        ],
        links: const [],
      );

  @override
  Future<MetroStationBoard> metroBoard(MetroBoardTarget target) async {
    if (metroFails) throw const HttpException('metro down');
    return MetroStationBoard(
      system: target.system,
      stationId: target.stationId,
      source: MetroArrivalSource.scheduled,
      scheduled: [
        MetroUpcomingDeparture(
          lineId: 'R',
          destinationName: const LocalizedText(zh: '淡水', en: 'Tamsui'),
          at: now.add(const Duration(minutes: 6)),
          direction: 0,
        ),
      ],
      fetchedAt: now,
    );
  }

  @override
  Future<List<Map<String, dynamic>>> traStations() async => [
        {
          'StationID': '1000',
          'StationPosition': '{"PositionLat": $lat, "PositionLon": $lon}',
        },
      ];

  @override
  Future<List<Map<String, dynamic>>> traDepartures(String id) async {
    if (traFails) throw const HttpException('tra down');
    return [
      {'TrainNo': '123', 'ScheduledDepartureTime': '08:30:00', 'DelayTime': 0},
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> thsrStations() async => const [];

  @override
  Future<List<Map<String, dynamic>>> thsrTimetable(
          String id, String date) async =>
      fail('不應查詢：附近沒有高鐵站');
}

void main() {
  late FakeSources sources;
  setUp(() => sources = FakeSources());

  test('跨交通工具依最快能搭上排序，只查詢步行可達的站', () async {
    final result = await NearbyDepartureService(sources)
        .load(latitude: lat, longitude: lon, now: sources.now);
    expect(result.failedModes, isEmpty);
    expect(
      result.items.map((c) => (c.departure.mode, c.departure.lineId)),
      [
        (TransitMode.metro, 'R'),
        (TransitMode.bus, '307'),
        (TransitMode.tra, '123')
      ],
    );
    expect(sources.requestedBusStations, ['B1']);
    final bus = result.items[1].departure;
    expect(bus.headsignZh, '板橋');
    expect(bus.stationNameZh, '臺北車站');
    expect(result.items[1].distanceMeters, closeTo(55, 5));
  });

  test('部分交通工具失敗：其他照常顯示並標示失敗', () async {
    sources.traFails = true;
    final result = await NearbyDepartureService(sources)
        .load(latitude: lat, longitude: lon, now: sources.now);
    expect(result.failedModes, {TransitMode.tra});
    expect(result.items.map((c) => c.departure.mode),
        isNot(contains(TransitMode.tra)));
    expect(result.items, isNotEmpty);
  });

  test('有附近站點的交通工具全部失敗 → 拋出例外，而非回傳空結果', () async {
    sources
      ..busFails = true
      ..traFails = true
      ..metroFails = true;
    expect(
      NearbyDepartureService(sources)
          .load(latitude: lat, longitude: lon, now: sources.now),
      throwsA(isA<HttpException>()),
    );
  });

  test('附近完全沒有站點 → 空結果（不是錯誤）', () async {
    final result = await NearbyDepartureService(sources)
        .load(latitude: 23.5, longitude: 120.9, now: sources.now);
    expect(result.items, isEmpty);
    expect(result.failedModes, isEmpty);
  });
}

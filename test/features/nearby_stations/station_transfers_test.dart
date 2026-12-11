// 轉乘建議：公車站牌合併與排序、車站座標解析、三段各自載入／失敗／空狀態。
import 'package:com.rsmn574.app/features/bus/data/model/bus_station_model.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/widgets/station_transfers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

BusStationInfo _station(
        String name, double lat, double lon, List<String> routes) =>
    BusStationInfo.fromMap({
      'StationName': {'Zh_tw': name, 'En': '$name EN'},
      'StationPosition': {'PositionLat': lat, 'PositionLon': lon},
      'Stops': [
        for (final r in routes)
          {
            'StopUID': 'S$r',
            'StopID': r,
            'StopName': {'Zh_tw': name},
            'RouteUID': 'R$r',
            'RouteID': r,
            'RouteName': {'Zh_tw': r, 'En': '$r EN'},
          },
      ],
    });

Widget _sheet({
  TransferLoader? metro,
  TransferLoader? bus,
}) =>
    buildTestApp(Scaffold(
      body: SingleChildScrollView(
        child: StationTransfers(
          lat: 24.1369,
          lng: 120.6852,
          metroLoader: metro ?? (_, __) async => const [],
          busLoader: bus ?? (_, __) async => const [],
          bikeLoader: (_, __) async => const [],
        ),
      ),
    ));

void main() {
  group('busTransfersFrom', () {
    test('merges same-name stops, dedupes routes, sorts by distance', () {
      final stops = busTransfersFrom([
        _station('臺中車站', 24.1372, 120.6855, ['300', '301']),
        _station('臺中車站', 24.1370, 120.6853, ['300', '33']),
        _station('遠站', 24.1400, 120.6900, ['9']),
        _station('', 24.1370, 120.6853, ['1']),
      ], 24.1369, 120.6852);
      expect(stops.map((s) => s.name), ['臺中車站', '遠站']);
      expect(stops.first.lines, ['300', '301', '33']);
      expect(stops.first.distanceMeters, lessThan(20));
    });

    test('english names and limit', () {
      final stops = busTransfersFrom([
        for (var i = 0; i < 6; i++)
          _station('站$i', 24.1369 + i * 0.001, 120.6852, ['1']),
      ], 24.1369, 120.6852, english: true);
      expect(stops, hasLength(4));
      expect(stops.first.name, '站0 EN');
      expect(stops.first.lines, ['1 EN']);
    });
  });

  group('railStationPosition', () {
    test('reads JSON-string and object positions', () {
      final rows = [
        {
          'StationID': '1000',
          'StationPosition': '{"PositionLat":25.04,"PositionLon":121.51}'
        },
        {
          'StationID': '2',
          'StationPosition': {'PositionLat': 24.1, 'PositionLon': 120.6}
        },
        {'StationID': '3', 'StationPosition': 'not json'},
        {
          'StationID': '4',
          'StationPosition': {'PositionLat': 0, 'PositionLon': 0}
        },
      ];
      expect(railStationPosition(rows, '1000'), (25.04, 121.51));
      expect(railStationPosition(rows, '2'), (24.1, 120.6));
      expect(railStationPosition(rows, '3'), isNull);
      expect(railStationPosition(rows, '4'), isNull);
      expect(railStationPosition(rows, '999'), isNull);
    });
  });

  testWidgets('shows metro and bus sections sorted, with route names',
      (tester) async {
    await tester.pumpWidget(_sheet(
      metro: (_, __) async => const [
        TransferStop(name: '臺中車站', distanceMeters: 120, lines: ['綠線']),
      ],
      bus: (_, __) async => const [
        TransferStop(
            name: '臺中車站(建國路)',
            distanceMeters: 80,
            lines: ['1', '2', '3', '4', '5', '6', '7', '8']),
      ],
    ));
    await tester.pumpAndSettle();
    expect(find.text('轉乘建議'), findsOneWidget);
    expect(find.text('臺中車站'), findsOneWidget);
    expect(find.text('綠線'), findsOneWidget);
    expect(find.text('臺中車站(建國路)'), findsOneWidget);
    expect(find.text('1、2、3、4、5、6 等 8 條路線'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty sections say what is missing, not an error',
      (tester) async {
    await tester.pumpWidget(_sheet());
    await tester.pumpAndSettle();
    expect(find.text('800 公尺內沒有捷運站'), findsOneWidget);
    expect(find.text('400 公尺內沒有公車站牌'), findsOneWidget);
    expect(find.text('重試'), findsNothing);
  });

  testWidgets('one failing source shows a retry without hiding the others',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(_sheet(
      metro: (_, __) async {
        calls++;
        if (calls == 1) throw Exception('offline');
        return const [TransferStop(name: '臺中車站', distanceMeters: 120)];
      },
      bus: (_, __) async =>
          const [TransferStop(name: '公車站', distanceMeters: 50)],
    ));
    await tester.pumpAndSettle();
    expect(find.text('公車站'), findsOneWidget);
    expect(find.text('重試'), findsOneWidget);
    await tester.tap(find.text('重試'));
    await tester.pumpAndSettle();
    expect(find.text('臺中車站'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('button without a station position shows a message',
      (tester) async {
    await tester.pumpWidget(buildTestApp(Scaffold(
      appBar: AppBar(actions: [
        StationTransfersButton(locate: () async => null),
      ]),
    )));
    await tester.tap(find.byTooltip('轉乘建議'));
    await tester.pumpAndSettle();
    expect(find.text('找不到這個車站的位置'), findsOneWidget);
  });
}

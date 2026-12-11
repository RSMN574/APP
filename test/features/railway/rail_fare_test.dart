// 高鐵／臺鐵站間票價：解析（正式回應形狀）、失敗拋出、票價列 UI。
import 'dart:convert';

import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'package:com.rsmn574.app/features/railway/data/model/rail_fare.dart';
import 'package:com.rsmn574.app/features/railway/data/services/common/rail_fare_service.dart';
import 'package:com.rsmn574.app/features/railway/data/widgets/rail_fare_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../helpers/test_app.dart';

Map<String, Object?> _traRow(
        int type, int dir, double km, int adult, int child) =>
    {
      'Direction': dir,
      'TrainType': type,
      'TravelDistance': km,
      'Fares': [
        {'TicketType': 1, 'FareClass': 1, 'CabinClass': 1, 'Price': adult},
        {'TicketType': 1, 'FareClass': 3, 'CabinClass': 1, 'Price': child},
        {'TicketType': 1, 'FareClass': 4, 'CabinClass': 1, 'Price': child},
      ],
    };

class _FakeClient extends TdxApiClient {
  _FakeClient(this.status, this.body);
  final int status;
  final Object? body;
  final urls = <Uri>[];

  @override
  Future<http.Response> getRaw(Uri uri,
      {Map<String, String>? headers, Future<void>? abortTrigger}) async {
    urls.add(uri);
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
  }
}

void main() {
  group('parseTraFares', () {
    test('groups train types by fare tier and uses the shorter direction', () {
      final fares = parseTraFares({
        'ODFares': [
          _traRow(4, 0, 711.3, 1345, 673), // 繞環島：不可被採用
          _traRow(1, 1, 164.6, 500, 250),
          _traRow(11, 1, 164.6, 500, 250),
          _traRow(4, 1, 164.6, 386, 193),
          _traRow(6, 1, 164.6, 322, 161),
          _traRow(10, 1, 164.6, 322, 161),
          _traRow(7, 1, 164.6, 174, 87), // 意義未確認：略過
          _traRow(99, 1, 164.6, 1, 1), // 未知車種：略過
        ],
      });
      expect(fares, const [
        RailFare(kind: RailFareKind.traTzeChiang, adult: 500, concession: 250),
        RailFare(kind: RailFareKind.traChuKuang, adult: 386, concession: 193),
        RailFare(kind: RailFareKind.traLocal, adult: 322, concession: 161),
      ]);
    });

    test('empty ODFares is "no fare", malformed body throws', () {
      expect(parseTraFares({'ODFares': <Object?>[]}), isEmpty);
      expect(() => parseTraFares(<Object?>[]), throwsFormatException);
      expect(() => parseTraFares({'Foo': 1}), throwsFormatException);
    });
  });

  group('parseThsrFares', () {
    final body = [
      {
        'Fares': [
          {'TicketType': 1, 'FareClass': 1, 'CabinClass': 1, 'Price': 1530},
          {'TicketType': 1, 'FareClass': 1, 'CabinClass': 2, 'Price': 2500},
          {'TicketType': 1, 'FareClass': 1, 'CabinClass': 3, 'Price': 1480},
          {'TicketType': 1, 'FareClass': 9, 'CabinClass': 1, 'Price': 765},
          {'TicketType': 1, 'FareClass': 9, 'CabinClass': 2, 'Price': 1250},
          {'TicketType': 1, 'FareClass': 9, 'CabinClass': 3, 'Price': 740},
          // 團體票（95 折）不可蓋過單程全票。
          {'TicketType': 8, 'FareClass': 1, 'CabinClass': 1, 'Price': 1450},
        ],
      },
    ];

    test('maps cabins with adult and concession prices', () {
      expect(parseThsrFares(body), const [
        RailFare(kind: RailFareKind.thsrStandard, adult: 1530, concession: 765),
        RailFare(
            kind: RailFareKind.thsrBusiness, adult: 2500, concession: 1250),
        RailFare(
            kind: RailFareKind.thsrNonReserved, adult: 1480, concession: 740),
      ]);
    });

    test('empty list is "no fare", malformed body throws', () {
      expect(parseThsrFares(<Object?>[]), isEmpty);
      expect(() => parseThsrFares({'Fares': 1}), throwsFormatException);
      expect(() => parseThsrFares([{}]), throwsFormatException);
    });
  });

  group('RailFareService', () {
    test('queries one OD pair (never the 643 MB full TRA table)', () async {
      final client = _FakeClient(200, {'ODFares': <Object?>[]});
      await RailFareService(client: client).tra('1000', '3300');
      expect(client.urls.single.path,
          '/api/basic/v3/Rail/TRA/ODFare/1000/to/3300');
    });

    test('HTTP failure throws instead of returning an empty list', () async {
      final client = _FakeClient(500, {'message': 'error'});
      expect(RailFareService(client: client).thsr('0990', '1070'),
          throwsA(isA<Exception>()));
    });

    test('rejects station ids that would change the request path', () {
      final client = _FakeClient(200, <Object?>[]);
      expect(RailFareService(client: client).thsr('0990/../x', '1070'),
          throwsFormatException);
      expect(client.urls, isEmpty);
    });
  });

  group('RailFareStrip', () {
    Future<void> pump(WidgetTester tester,
        Future<List<RailFare>> Function({bool force}) load) async {
      await tester.pumpWidget(buildTestApp(
          Scaffold(body: Column(children: [RailFareStrip(load: load)]))));
      await tester.pumpAndSettle();
    }

    testWidgets('shows fares with concession prices', (tester) async {
      await pump(
          tester,
          ({bool force = false}) async => const [
                RailFare(
                    kind: RailFareKind.traTzeChiang,
                    adult: 500,
                    concession: 250),
                RailFare(kind: RailFareKind.traLocal, adult: 322),
              ]);
      expect(find.text('單程票價'), findsOneWidget);
      expect(
          find.textContaining('自強 500 元', findRichText: true), findsOneWidget);
      expect(find.textContaining('（優待 250 元）', findRichText: true),
          findsOneWidget);
      expect(find.textContaining('區間／復興 322 元', findRichText: true),
          findsOneWidget);
      expect(find.text('優待票：孩童、敬老、愛心'), findsOneWidget);
    });

    testWidgets('no fare data is distinguishable from a failure',
        (tester) async {
      await pump(tester, ({bool force = false}) async => const []);
      expect(find.text('查無這段行程的票價'), findsOneWidget);
    });

    testWidgets('failure shows a retry that bypasses the cache',
        (tester) async {
      final forced = <bool>[];
      var fail = true;
      await pump(tester, ({bool force = false}) async {
        forced.add(force);
        if (fail) throw Exception('offline');
        return const [RailFare(kind: RailFareKind.thsrStandard, adult: 1530)];
      });
      expect(find.text('查無這段行程的票價'), findsNothing);
      final retry = find.byWidgetPredicate((w) => w is ButtonStyleButton);
      expect(retry, findsWidgets);
      fail = false;
      await tester.tap(retry.first);
      await tester.pumpAndSettle();
      expect(forced, [false, true]);
      expect(find.textContaining('標準車廂 1530 元', findRichText: true),
          findsOneWidget);
    });
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/error/error_mapper.dart';
import 'package:com.rsmn574.app/core/network/backend_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object? body, int status, {Map<String, String>? headers}) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {
      'content-type': 'application/json; charset=utf-8',
      ...?headers,
    });

BackendClient _client(
  Future<http.Response> Function(http.Request) handler, {
  String baseUrl = 'https://backend.test',
}) {
  final mock = MockClient(handler);
  return BackendClient(clientFactory: () => mock, baseUrl: baseUrl);
}

void main() {
  group('uri', () {
    test('keeps the base path and encodes repeated query parameters', () {
      final client = _client((_) async => _json([], 200),
          baseUrl: 'https://backend.test/app');
      final uri = client.uri('api/bus/by-names', {
        'name': ['300', '紅1'],
        'city': 'Taichung',
        'skip': null,
      });
      expect(uri.path, '/app/api/bus/by-names');
      expect(uri.queryParametersAll['name'], ['300', '紅1']);
      expect(uri.queryParameters['city'], 'Taichung');
      expect(uri.queryParameters.containsKey('skip'), isFalse);
    });

    test('empty base URL yields a relative path (test fixtures match on it)',
        () {
      final client = _client((_) async => _json([], 200), baseUrl: '');
      expect(client.uri('api/bike/stations', {'city': 'TXG'}).toString(),
          'api/bike/stations?city=TXG');
    });
  });

  group('legacyRow (same shape as mysql_client row.assoc())', () {
    test(
        'JSON columns become JSON strings, numbers become strings, null stays null',
        () {
      final row = BackendClient.legacyRow({
        'RouteName': {'Zh_tw': '300', 'En': '300'},
        'Stops': [
          {'StopID': '1'}
        ],
        'Direction': 0,
        'PositionLat': '24.1',
        'Note': null,
      });
      expect(row['RouteName'], isA<String>());
      expect(jsonDecode(row['RouteName'] as String),
          {'Zh_tw': '300', 'En': '300'});
      expect(jsonDecode(row['Stops'] as String), [
        {'StopID': '1'}
      ]);
      expect(row['Direction'], '0');
      expect(row['PositionLat'], '24.1');
      expect(row['Note'], isNull);
    });

    test('a non-list body is a parse error, not "no data"', () {
      expect(
        () => BackendClient.legacyRows({'error': 'x'}),
        throwsA(isA<BackendException>()
            .having((e) => e.errorCode, 'code', AppErrorCategory.parse)),
      );
    });
  });

  group('errors are thrown, never returned as empty data', () {
    for (final (status, code) in [
      (404, AppErrorCategory.notFound),
      (429, AppErrorCategory.rateLimited),
      (503, AppErrorCategory.server),
      (500, AppErrorCategory.server),
      (400, AppErrorCategory.unknown),
    ]) {
      test('$status → $code', () async {
        final client = _client((_) async => _json({'error': 'x'}, status));
        await expectLater(
          client.getRows('api/ev/stations'),
          throwsA(isA<BackendException>()
              .having((e) => e.statusCode, 'status', status)
              .having((e) => ErrorMapper.map(e).code, 'mapped', code)),
        );
      });
    }

    test('offline → network error', () async {
      final client =
          _client((_) async => throw const SocketException('offline'));
      await expectLater(
        client.getJson('api/ev/stations'),
        throwsA(isA<BackendException>()
            .having((e) => e.errorCode, 'code', AppErrorCategory.network)),
      );
    });

    test('invalid JSON → parse error', () async {
      final client = _client((_) async => http.Response('<html>', 200));
      await expectLater(
        client.getJson('api/ev/stations'),
        throwsA(isA<BackendException>()
            .having((e) => e.errorCode, 'code', AppErrorCategory.parse)),
      );
    });

    test('exception text has no URL or response body', () async {
      final client =
          _client((_) async => _json({'error': 'secret detail'}, 503));
      try {
        await client.getJson('api/bus/names', query: {'city': 'Taichung'});
        fail('should throw');
      } on BackendException catch (e) {
        expect(e.toString(), isNot(contains('backend.test')));
        expect(e.toString(), isNot(contains('secret')));
      }
    });
  });

  group('404 as "not found"', () {
    test('getRowOrNull returns null on 404', () async {
      final client =
          _client((_) async => _json({'error': 'Route not found'}, 404));
      expect(await client.getRowOrNull('api/bus/lookup', query: {'name': 'x'}),
          isNull);
    });

    test('getRowOrNull still throws on 503', () async {
      final client = _client((_) async => _json({'error': 'x'}, 503));
      await expectLater(
          client.getRowOrNull('api/bus/lookup', query: {'name': 'x'}),
          throwsA(isA<BackendException>()));
    });
  });

  group('ETag', () {
    test('sends If-None-Match and reuses the cached body on 304', () async {
      final seen = <String?>[];
      final client = _client((req) async {
        seen.add(req.headers['If-None-Match']);
        if (req.headers['If-None-Match'] == 'W/"v1"') {
          return http.Response('', 304);
        }
        return _json(
            [
              {'StationID': '1'}
            ],
            200,
            headers: {'etag': 'W/"v1"'});
      });

      final first =
          await client.getRows('api/bike/stations', query: {'city': 'TXG'});
      final second =
          await client.getRows('api/bike/stations', query: {'city': 'TXG'});

      expect(seen, [null, 'W/"v1"']);
      expect(first, second);
      expect(second.single['StationID'], '1');
    });

    test('304 without a cached body is an error', () async {
      final client = _client((_) async => http.Response('', 304));
      await expectLater(
          client.getJson('api/ev/stations'), throwsA(isA<BackendException>()));
    });
  });
}

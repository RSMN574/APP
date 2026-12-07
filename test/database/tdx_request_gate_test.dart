import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'package:com.rsmn574.app/database/tdx_request_gate.dart';

/// TDX 網址；測試用的短路徑補上 `/api/basic/v2` 前綴（TdxApiClient 只接受 TDX API 網址）。
Uri _uri(String path) => Uri.https('tdx.transportdata.tw',
    path.startsWith('/api/') ? path : '/api/basic/v2$path');

/// 經後端代理後的路徑最後一段（`api/tdx/basic/v2/first` → `/first`）。
String _tail(Uri url) => '/${url.pathSegments.last}';

void main() {
  group('TdxRequestGate', () {
    test('caps concurrent requests and releases waiters in FIFO order',
        () async {
      final gate = TdxRequestGate(maxConcurrent: 2);
      final order = <int>[];
      await gate.acquire();
      await gate.acquire();
      expect(gate.active, 2);

      final third = gate.acquire().then((_) => order.add(3));
      final fourth = gate.acquire().then((_) => order.add(4));
      await Future<void>.delayed(Duration.zero);
      expect(gate.waiting, 2);
      expect(order, isEmpty);

      gate.release();
      await third;
      expect(order, [3]);
      expect(gate.active, 2);

      gate.release();
      await fourth;
      expect(order, [3, 4]);
    });

    test('cool-down holds new requests until it expires', () async {
      final gate = TdxRequestGate(maxConcurrent: 4);
      gate.coolDown(const Duration(milliseconds: 60));
      var started = false;
      final pending = gate.acquire().then((_) => started = true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(started, isFalse);
      await pending;
      expect(started, isTrue);
      gate.release();
    });

    test('abort while queued removes the waiter and throws', () async {
      final gate = TdxRequestGate(maxConcurrent: 1);
      await gate.acquire();
      final abort = Completer<void>();
      final queued = gate.acquire(
        abortTrigger: abort.future,
        onAbort: () => const TdxRequestCancelledException(),
      );
      abort.complete();
      await expectLater(queued, throwsA(isA<TdxRequestCancelledException>()));
      expect(gate.waiting, 0);
      gate.release();
      expect(gate.active, 0);
    });
  });

  group('TdxApiClient concurrency', () {
    test('never exceeds the gate limit across many client instances', () async {
      final gate = TdxRequestGate(maxConcurrent: 3);
      var inFlight = 0;
      var peak = 0;
      http.Client factory() => MockClient((_) async {
            inFlight++;
            if (inFlight > peak) peak = inFlight;
            await Future<void>.delayed(const Duration(milliseconds: 10));
            inFlight--;
            return http.Response(jsonEncode([]), 200);
          });

      // 模擬各 service 即建即用的 TdxApiClient()：共用同一個閘門。
      await Future.wait([
        for (var i = 0; i < 10; i++)
          TdxApiClient(
            clientFactory: factory,
            gate: gate,
          ).getRaw(
              _uri('/api/basic/v2/Bus/EstimatedTimeOfArrival/City/Taipei')),
      ]);

      expect(peak, 3);
      expect(gate.active, 0);
    });

    test('slot is released when the request fails', () async {
      final gate = TdxRequestGate(maxConcurrent: 1);
      final api = TdxApiClient(
        clientFactory: () =>
            MockClient((_) async => http.Response('boom', 500)),
        gate: gate,
      );
      await expectLater(api.getRaw(_uri('/a')), throwsA(isA<HttpException>()));
      expect(gate.active, 0);
    });
  });

  group('TdxApiClient 429 retry', () {
    TdxApiClient client(
      List<http.Response> responses,
      List<DateTime> calls, {
      TdxRequestGate? gate,
    }) {
      var i = 0;
      return TdxApiClient(
        clientFactory: () => MockClient((_) async {
          calls.add(DateTime.now());
          return responses[i++];
        }),
        gate: gate ?? TdxRequestGate(),
        rateLimitBackoff: const Duration(milliseconds: 40),
        maxRetryAfter: const Duration(seconds: 2),
      );
    }

    test('retries once after the default backoff and succeeds', () async {
      final calls = <DateTime>[];
      final api = client([
        http.Response('Too Many Requests', 429),
        http.Response(jsonEncode({'ok': true}), 200),
      ], calls);

      final response = await api.getRaw(_uri('/a'));

      expect(response.statusCode, 200);
      expect(calls, hasLength(2));
      expect(calls[1].difference(calls[0]),
          greaterThanOrEqualTo(const Duration(milliseconds: 35)));
    });

    test('honours Retry-After seconds', () async {
      final calls = <DateTime>[];
      final api = client([
        http.Response('', 429, headers: {'retry-after': '1'}),
        http.Response('[]', 200),
      ], calls);

      await api.getRaw(_uri('/a'));

      expect(calls, hasLength(2));
      expect(calls[1].difference(calls[0]),
          greaterThanOrEqualTo(const Duration(milliseconds: 900)));
    });

    test('second 429 is thrown (failure must propagate, not become empty data)',
        () async {
      final calls = <DateTime>[];
      final api = client([
        http.Response('limit', 429),
        http.Response('limit', 429),
      ], calls);

      await expectLater(
        api.getRaw(_uri('/a')),
        throwsA(isA<HttpException>()
            .having((e) => e.message, 'message', contains('429'))),
      );
      expect(calls, hasLength(2));
    });

    test('Retry-After longer than the cap is thrown without retry', () async {
      final calls = <DateTime>[];
      final api = client([
        http.Response('', 429, headers: {'retry-after': '60'}),
      ], calls);

      await expectLater(api.getRaw(_uri('/a')), throwsA(isA<HttpException>()));
      expect(calls, hasLength(1));
    });

    test('a 429 cools down other queued requests on the same gate', () async {
      final gate = TdxRequestGate(maxConcurrent: 1);
      final calls = <String>[];
      final times = <String, DateTime>{};
      var limited = false;
      http.Client factory() => MockClient((req) async {
            final path = _tail(req.url);
            calls.add(path);
            times[path] ??= DateTime.now();
            if (path == '/first' && !limited) {
              limited = true;
              return http.Response('', 429);
            }
            return http.Response('[]', 200);
          });
      TdxApiClient api() => TdxApiClient(
            clientFactory: factory,
            gate: gate,
            rateLimitBackoff: const Duration(milliseconds: 80),
          );

      final start = DateTime.now();
      final first = api().getRaw(_uri('/first'));
      final second = api().getRaw(_uri('/second'));
      await Future.wait([first, second]);

      // /second 原本排在 /first 之後，必須等冷卻結束才送出。
      expect(calls, ['/first', '/second', '/first']);
      expect(times['/second']!.difference(start),
          greaterThanOrEqualTo(const Duration(milliseconds: 70)));
      expect(gate.active, 0);
    });
  });
}

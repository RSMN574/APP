// 上架稽核 §5.2 網路異常矩陣：兩個資料入口（自家後端 BackendClient、TDX 代理 TdxApiClient）
// 對 401／403／404／429／500／逾時／DNS 失敗／JSON 格式錯誤，都必須「拋出」並對應到
// 固定的 ErrorCode，畫面文字（ErrorMapper.message）不得含網址或回應內容。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/error/error_mapper.dart';
import 'package:com.rsmn574.app/core/network/backend_client.dart';
import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'package:com.rsmn574.app/database/tdx_request_gate.dart';
import 'package:com.rsmn574.app/l10n/app_localizations_zh.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Handler = Future<http.Response> Function(http.Request);

const _secret = 'SECRET_BODY_backend.internal';

http.Response _status(int code) =>
    http.Response.bytes(utf8.encode('{"error":"$_secret"}'), code,
        headers: {'content-type': 'application/json'});

final _cases = <(String, _Handler, AppErrorCategory)>[
  ('HTTP 401', (_) async => _status(401), AppErrorCategory.auth),
  ('HTTP 403', (_) async => _status(403), AppErrorCategory.auth),
  ('HTTP 404', (_) async => _status(404), AppErrorCategory.notFound),
  // 429 不帶 Retry-After 超過上限的情況：TDX 會重試一次後仍拋出。
  ('HTTP 429', (_) async => _status(429), AppErrorCategory.rateLimited),
  ('HTTP 500', (_) async => _status(500), AppErrorCategory.server),
  (
    'DNS failure',
    (_) async =>
        throw const SocketException('Failed host lookup: backend.internal'),
    AppErrorCategory.network
  ),
  (
    'timeout',
    (_) => Completer<http.Response>().future, // 永遠不回應
    AppErrorCategory.timeout
  ),
  (
    'malformed JSON',
    (_) async => http.Response('<html>$_secret', 200,
        headers: {'content-type': 'application/json'}),
    AppErrorCategory.parse
  ),
];

void _expectSafeMessage(Object error) {
  final text = ErrorMapper.message(AppLocalizationsZh(), error);
  expect(text, isNotEmpty);
  expect(text, isNot(contains('http')));
  expect(text, isNot(contains('backend.internal')));
  expect(text, isNot(contains(_secret)));
}

void main() {
  group('BackendClient', () {
    for (final (name, handler, code) in _cases) {
      test('$name → $code (thrown, never empty data)', () async {
        final client = BackendClient(
          clientFactory: () => MockClient(handler),
          baseUrl: 'https://backend.internal',
          timeout: const Duration(milliseconds: 50),
        );
        Object? error;
        try {
          await client.getRows('api/bike/stations', query: {'city': 'TXG'});
        } on Exception catch (e) {
          error = e;
        }
        expect(error, isNotNull, reason: 'must throw');
        expect(ErrorMapper.map(error!).code, code);
        _expectSafeMessage(error);
      });
    }
  });

  group('TdxApiClient (backend proxy)', () {
    for (final (name, handler, code) in _cases) {
      test('$name → $code (thrown, never empty data)', () async {
        final client = TdxApiClient(
          clientFactory: () => MockClient(handler),
          baseUrl: 'https://backend.internal',
          timeout: const Duration(milliseconds: 50),
          gate: TdxRequestGate(),
          rateLimitBackoff: Duration.zero,
        );
        Object? error;
        try {
          await client.get('/api/basic/v2/Bus/Route/City/Taichung',
              queryParams: {r'$format': 'JSON'});
        } on Exception catch (e) {
          error = e;
        }
        expect(error, isNotNull, reason: 'must throw');
        expect(ErrorMapper.map(error!).code, code);
        _expectSafeMessage(error);
      });
    }
  });

  // Final Release Audit：錯誤經 AppErrorHandler 記錄後轉成的 Analytics 事件。
  // HTTP 錯誤 → api_error（帶狀態碼）；DNS／逾時 → network_error；
  // 200 但內容壞掉 → data_load_failed（不可誤記成 status_code=200 的 api_error）。
  group('analytics error events', () {
    setUpAll(TestWidgetsFlutterBinding.ensureInitialized);
    setUp(() => SharedPreferences.setMockInitialValues({}));
    const expected = {
      'HTTP 401': ('api_error', 401),
      'HTTP 403': ('api_error', 403),
      'HTTP 404': ('api_error', 404),
      'HTTP 429': ('api_error', 429),
      'HTTP 500': ('api_error', 500),
      'DNS failure': ('network_error', null),
      'timeout': ('network_error', null),
      'malformed JSON': ('data_load_failed', null),
    };
    final clients = <String, Future<void> Function(_Handler)>{
      'backend': (h) => BackendClient(
            clientFactory: () => MockClient(h),
            baseUrl: 'https://backend.internal',
            timeout: const Duration(milliseconds: 50),
          ).getRows('api/bike/stations', query: {'city': 'TXG'}),
      'tdx': (h) => TdxApiClient(
            clientFactory: () => MockClient(h),
            baseUrl: 'https://backend.internal',
            timeout: const Duration(milliseconds: 50),
            gate: TdxRequestGate(),
            rateLimitBackoff: Duration.zero,
          ).get('/api/basic/v2/Bus/Route/City/Taichung',
              queryParams: {r'$format': 'JSON'}),
    };
    for (final MapEntry(key: clientName, value: call) in clients.entries) {
      for (final (name, handler, _) in _cases) {
        test('$clientName $name → ${expected[name]!.$1}', () async {
          AppErrorHandler.reset();
          final sink = _RecordingSink();
          final analytics = AnalyticsService(sink: sink, debugBuild: false);
          await analytics.initialize();
          addTearDown(() => AppErrorHandler.onErrorRecorded = null);
          try {
            await call(handler);
            fail('must throw');
          } on Exception catch (e, st) {
            await AppErrorHandler.recordNonFatal(e, st, feature: 'probe');
          }
          await pumpEventQueue();
          final (event, status) = expected[name]!;
          expect(sink.events.map((e) => e.$1), [event]);
          final params = sink.events.single.$2;
          expect(params['status_code'], status);
          expect(params.values.join(' '), isNot(contains('backend.internal')));
          expect(params.values.join(' '), isNot(contains(_secret)));
        });
      }
    }
  });
}

class _RecordingSink implements AnalyticsSink {
  final events = <(String, Map<String, Object>)>[];
  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) async =>
      events.add((name, parameters));
  @override
  Future<void> logScreenView(String screenName) async {}
  @override
  Future<void> logAppOpen() async {}
  @override
  Future<void> setCollectionEnabled(bool enabled) async {}
}

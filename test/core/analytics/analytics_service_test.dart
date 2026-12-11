// 統一 Analytics 服務（lib/core/analytics/）：開關、Debug／Release、隱私清理、
// 去重、錯誤事件節流、錯誤分類轉事件、畫面名稱、城市代碼。
import 'dart:async';

import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Call {
  _Call(this.name, this.params);
  final String name;
  final Map<String, Object> params;
  @override
  String toString() => '$name $params';
}

class FakeSink implements AnalyticsSink {
  final calls = <_Call>[];
  final collection = <bool>[];
  bool throwOnLog = false;

  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) async {
    if (throwOnLog) throw StateErrorException();
    calls.add(_Call(name, parameters));
  }

  @override
  Future<void> logScreenView(String screenName) async =>
      calls.add(_Call('screen_view', {'screen_name': screenName}));

  @override
  Future<void> logAppOpen() async => calls.add(_Call('app_open', const {}));

  @override
  Future<void> setCollectionEnabled(bool enabled) async =>
      collection.add(enabled);
}

class StateErrorException implements Exception {}

void main() {
  late FakeSink sink;
  late DateTime now;

  AnalyticsService build(
          {bool debugBuild = false, bool debugOverride = false}) =>
      AnalyticsService(
        sink: sink,
        clock: () => now,
        debugBuild: debugBuild,
        debugCollectionOverride: debugOverride,
      );

  setUp(() {
    sink = FakeSink();
    now = DateTime(2026, 12, 11, 9);
    SharedPreferences.setMockInitialValues({});
    AppErrorHandler.reset();
    AppErrorHandler.onErrorRecorded = null;
  });

  tearDown(() => AppErrorHandler.onErrorRecorded = null);

  group('event catalogue', () {
    test('names are snake_case, <= 40 chars, no reserved prefixes', () {
      for (final e in AnalyticsEvents.all) {
        expect(e, matches(RegExp(r'^[a-z][a-z0-9_]{0,39}$')), reason: e);
        expect(
            e.startsWith('firebase_') ||
                e.startsWith('google_') ||
                e.startsWith('ga_'),
            isFalse,
            reason: e);
      }
    });

    test('spec events are all registered', () {
      for (final e in const [
        'app_update',
        'app_error',
        'feature_used',
        'bus_search',
        'bus_route_view',
        'bus_stop_view',
        'youbike_search',
        'youbike_station_view',
        'mrt_search',
        'route_search',
        'timetable_view',
        'map_interaction',
        'location_request',
        'city_selected',
        'search',
        'search_result',
        'search_empty',
        'api_error',
        'network_error',
        'data_load_failed',
        'permission_result',
      ]) {
        expect(AnalyticsEvents.all, contains(e));
      }
    });
  });

  group('privacy', () {
    test('blocked keys, free text, coordinates, urls and doubles are dropped',
        () {
      final out = AnalyticsParams.sanitize({
        'feature_name': 'nearby_metro',
        'city_code': 'TXG',
        'status_code': 500,
        'lat': 24.1477,
        'Longitude': '120.6736',
        'email': 'a@b.co',
        'note': 'user a@b.co',
        'where': '24.147712,120.673612',
        'api_name': 'https://tdx.transportdata.tw/api/x',
        'search_term': '300',
        'keyword': 'abc',
        'label': '臺中車站',
        'speed': 3.5,
        'token': 'abc',
        'Authorization': 'Bearer x',
        'flag': true,
      });
      expect(out, {
        'feature_name': 'nearby_metro',
        'city_code': 'TXG',
        'status_code': 500
      });
    });

    test('city codes come from TaiwanCity; unknown values are not sent raw',
        () {
      expect(AnalyticsParams.cityCodeOf('Taichung'), 'TXG');
      expect(AnalyticsParams.cityCodeOf('臺中市'), 'TXG');
      expect(AnalyticsParams.cityCodeOf('TPE'), 'TPE');
      expect(AnalyticsParams.cityCodeOf('all'), 'unknown');
      expect(AnalyticsParams.cityCodeOf(null), 'unknown');
    });

    test('codes are normalised and bounded', () {
      expect(AnalyticsParams.code('/auth/login'), 'auth_login');
      expect(AnalyticsParams.code('Bus Page'), 'bus_page');
      expect(AnalyticsParams.code('站牌'), 'other');
      expect(AnalyticsParams.code('permissionDenied'), 'permission_denied');
      expect(AnalyticsParams.code('TXG'), 'txg');
      expect(AnalyticsParams.code('x' * 60).length, 40);
    });

    test('search never sends the search text', () async {
      final s = build();
      await s.logSearch(
          searchType: 'bus_route', resultCount: 0, city: 'Taichung');
      expect(sink.calls.map((c) => c.name), ['search', 'search_empty']);
      for (final c in sink.calls) {
        expect(c.params.keys,
            everyElement(isIn(['search_type', 'city_code', 'result_bucket'])));
      }
      expect(sink.calls.last.params['result_bucket'], '0');
    });
  });

  group('collection toggle', () {
    test('release: enabled by default and applied on initialize', () async {
      final s = build();
      await s.initialize();
      expect(s.isCollecting, isTrue);
      expect(sink.collection, [true]);
      await s.logFeatureUsage('bus_page');
      expect(sink.calls.single.name, 'feature_used');
    });

    test('turned off: no custom events, screen views or app_open, persisted',
        () async {
      final s = build();
      await s.initialize();
      await s.setAnalyticsCollectionEnabled(false);
      expect(sink.collection.last, isFalse);

      await s.logFeatureUsage('bus_page');
      await s.logScreenView('home');
      await s.logAppOpen();
      await s.logSearch(searchType: 'bus_route', resultCount: 3);
      await s.logApiError(apiName: 'bus', statusCode: 500);
      await s.logLocationRequest('success');
      expect(sink.calls, isEmpty);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(AnalyticsService.prefsKey), isFalse);

      // 下次啟動仍為關閉。
      final next = build();
      await next.initialize();
      expect(next.isCollecting, isFalse);
      expect(next.userEnabled.value, isFalse);
      await next.logFeatureUsage('bus_page');
      expect(sink.calls, isEmpty);
    });

    test('debug build does not collect unless ANALYTICS_DEBUG is set',
        () async {
      final debug = build(debugBuild: true);
      await debug.initialize();
      expect(debug.isCollecting, isFalse);
      expect(sink.collection, [false]);
      await debug.logFeatureUsage('bus_page');
      expect(sink.calls, isEmpty);

      final verify = build(debugBuild: true, debugOverride: true);
      await verify.initialize();
      expect(verify.isCollecting, isTrue);
      await verify.logFeatureUsage('bus_page');
      expect(sink.calls, hasLength(1));
    });
  });

  group('dedupe and throttling', () {
    test('identical events within 1 s are sent once', () async {
      final s = build();
      await s.logFeatureUsage('bus_page');
      await s.logFeatureUsage('bus_page');
      expect(sink.calls, hasLength(1));
      now = now.add(const Duration(seconds: 2));
      await s.logFeatureUsage('bus_page');
      expect(sink.calls, hasLength(2));
    });

    test('same screen twice in a row is one screen_view', () async {
      final s = build();
      await s.logScreenView('home');
      await s.logScreenView('home');
      await s.logScreenView('nearby');
      // 中間換過畫面就不是重複，即使在 1 秒內。
      await s.logScreenView('home');
      expect(sink.calls.map((c) => c.params['screen_name']),
          ['home', 'nearby', 'home']);
    });

    test('error bursts: one per source per minute, at most 10 per minute',
        () async {
      final s = build();
      for (var i = 0; i < 50; i++) {
        await s.logApiError(apiName: 'bus_routes', statusCode: 500);
      }
      expect(sink.calls, hasLength(1));

      for (var i = 0; i < 30; i++) {
        await s.logApiError(apiName: 'api_$i', statusCode: 500);
      }
      expect(sink.calls, hasLength(AnalyticsService.maxErrorEventsPerMinute));

      now = now.add(const Duration(minutes: 1));
      await s.logApiError(apiName: 'bus_routes', statusCode: 500);
      expect(
          sink.calls, hasLength(AnalyticsService.maxErrorEventsPerMinute + 1));
    });

    test('location results are sent once per 5 minutes per result', () async {
      final s = build();
      for (var i = 0; i < 5; i++) {
        await s.logLocationRequest('success');
        now = now.add(const Duration(seconds: 30));
      }
      await s.logLocationRequest('timeout');
      expect(sink.calls.map((c) => c.params['result']), ['success', 'timeout']);
    });
  });

  group('error events from AppErrorHandler', () {
    test('network, http and other failures map to their events', () async {
      final s = build();
      await s.initialize();
      sink.calls.clear();

      await AppErrorHandler.recordNonFatal(TimeoutException('slow'), null,
          feature: 'nearby');
      await AppErrorHandler.recordNonFatal(
          Exception('TDX API error: 503'), null,
          feature: 'parking');
      await AppErrorHandler.recordNonFatal(
          const FormatException('bad json'), null,
          feature: 'ferry');
      await pumpEventQueue();

      expect(sink.calls.map((c) => c.name),
          ['network_error', 'api_error', 'data_load_failed']);
      expect(sink.calls[0].params,
          {'error_type': 'timeout', 'feature_name': 'nearby'});
      expect(sink.calls[1].params,
          {'api_name': 'parking', 'status_code': 503, 'error_type': 'server'});
      expect(sink.calls[2].params,
          {'feature_name': 'ferry', 'error_type': 'parse'});
    });

    test('a failing sink never throws into the app', () async {
      final s = build();
      sink.throwOnLog = true;
      await s.logFeatureUsage('bus_page');
      await s.logApiError(apiName: 'x', statusCode: 500);
    });
  });

  group('screen names', () {
    Route<void> page(String? name) => MaterialPageRoute<void>(
        settings: RouteSettings(name: name), builder: (_) => const SizedBox());

    test('named routes become codes; debug and anonymous routes are skipped',
        () {
      expect(AnalyticsRouteObserver.screenNameFor(page('/')), 'home');
      expect(AnalyticsRouteObserver.screenNameFor(page('bus')), 'bus');
      expect(AnalyticsRouteObserver.screenNameFor(page('/auth/login')),
          'auth_login');
      expect(AnalyticsRouteObserver.screenNameFor(page('/debug/diagnostics')),
          isNull);
      expect(AnalyticsRouteObserver.screenNameFor(page('test')), isNull);
      expect(AnalyticsRouteObserver.screenNameFor(page(null)), isNull);
      expect(
          AnalyticsRouteObserver.screenNameFor(RawDialogRoute<void>(
              pageBuilder: (_, __, ___) => const SizedBox(),
              settings: const RouteSettings(name: 'dialog'))),
          isNull);
    });

    testWidgets('unnamed page routes use the page widget type', (tester) async {
      final s = build();
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(MaterialApp(
        navigatorKey: key,
        navigatorObservers: [AnalyticsRouteObserver(service: s)],
        home: const SizedBox(),
      ));
      key.currentState!
          .push(MaterialPageRoute<void>(builder: (_) => const BusTimeLike()));
      await tester.pumpAndSettle();
      key.currentState!.push(MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('x'))));
      await tester.pumpAndSettle();
      // 對話框不記錄。
      showDialog<void>(
          context: key.currentContext!, builder: (_) => const Text('d'));
      await tester.pumpAndSettle();
      expect(sink.calls.map((c) => c.params['screen_name']),
          ['home', 'bus_time_like', 'scaffold']);
    });

    testWidgets('observer logs pushes and pops', (tester) async {
      final s = build();
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(MaterialApp(
        navigatorKey: key,
        navigatorObservers: [AnalyticsRouteObserver(service: s)],
        routes: {'/': (_) => const SizedBox(), 'bus': (_) => const SizedBox()},
      ));
      key.currentState!.pushNamed('bus');
      await tester.pumpAndSettle();
      now = now.add(const Duration(seconds: 2));
      key.currentState!.pop();
      await tester.pumpAndSettle();
      expect(sink.calls.map((c) => c.params['screen_name']),
          ['home', 'bus', 'home']);
    });
  });
}

class BusTimeLike extends StatelessWidget {
  const BusTimeLike({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox();
}

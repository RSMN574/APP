import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/model/nearby_fastest_widget_payload.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/services/favorite_stop_departure_service.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/services/favorite_stops_widget_sync.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/services/last_location_store.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/services/nearby_fastest_widget_sync.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/state/home_widgets_controller.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/services/nearby_departure_service.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final now = DateTime(2026, 12, 2, 8, 0);
final location = LastLocation(
    latitude: 24.15,
    longitude: 120.68,
    at: now.subtract(const Duration(minutes: 3)));

CatchableDeparture item(TransitMode mode, String line, int minutes,
    {DepartureSource source = DepartureSource.live}) {
  const ranker = CatchableRanker();
  final walk = ranker.walkTime(140); // 3.5 分鐘
  final at = now.add(Duration(minutes: minutes));
  return CatchableDeparture(
    departure: NextDeparture(
      mode: mode,
      source: source,
      stationId: 'S',
      stationNameZh: '臺中二中',
      stationNameEn: 'Taichung 2nd High',
      lineId: line,
      lineNameZh: line,
      lineNameEn: line,
      headsignZh: '火車站',
      headsignEn: 'Station',
      departAt: at,
    ),
    distanceMeters: 140,
    walk: walk,
    slack: at.difference(now.add(walk)),
  );
}

class StubService extends NearbyDepartureService {
  StubService() : super(_NoSources());
  Object? error;
  NearbyDepartures? result;
  final calls = <(double, double)>[];

  @override
  Future<NearbyDepartures> load(
      {required double latitude,
      required double longitude,
      required DateTime now}) async {
    calls.add((latitude, longitude));
    if (error != null) throw error!;
    return result!;
  }
}

class _NoSources implements NearbyDepartureSources {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class MemoryLocations implements LastLocationStore {
  LastLocation? value;
  final saved = <LastLocation>[];

  @override
  Future<LastLocation?> load() async => value;

  @override
  Future<void> save(LastLocation location) async {
    value = location;
    saved.add(location);
  }
}

class FakeGateway implements HomeWidgetGateway {
  final installed = <String>{};
  final store = <String, String>{};
  final redrawn = <String>[];
  List<DateTime> scheduled = [];

  @override
  Future<bool> hasInstalled(String providerClass) async =>
      installed.contains(providerClass);
  @override
  Future<String?> read(String key) async => store[key];
  @override
  Future<void> save(String key, String value) async => store[key] = value;
  @override
  Future<void> redraw(String providerClass) async => redrawn.add(providerClass);
  @override
  Future<void> scheduleRedraws(
          String providerClass, List<DateTime> times) async =>
      scheduled = times;
}

void main() {
  late AppLocalizations zh;
  late StubService service;
  late MemoryLocations locations;
  late FakeGateway gateway;

  setUp(() {
    zh = lookupAppLocalizations(const Locale('zh'));
    service = StubService();
    locations = MemoryLocations();
    gateway = FakeGateway()
      ..installed.add(NearbyFastestWidgetSync.providerClass);
  });

  NearbyFastestWidgetSync sync() => NearbyFastestWidgetSync(
        service: () => service,
        locations: locations,
        gateway: gateway,
        l10nLoader: () async => (zh, 'zh'),
        clock: () => now,
      );

  Map<String, dynamic> stored() =>
      jsonDecode(gateway.store[NearbyFastestWidgetSync.payloadKey]!)
          as Map<String, dynamic>;

  group('NearbyFastestWidgetPayload', () {
    test('列出交通工具、站名、步行、最晚出門時間；部分失敗有提示', () {
      final result = NearbyDepartures(
        items: [
          item(TransitMode.bus, '307', 6),
          item(TransitMode.tra, '自強 123', 20,
              source: DepartureSource.scheduled),
        ],
        failedModes: {TransitMode.metro},
        fetchedAt: now,
      );
      final json = jsonDecode(NearbyFastestWidgetPayload.build(
          result: result,
          location: location,
          l10n: zh,
          languageCode: 'zh',
          now: now));
      expect(json['state'], 'ok');
      expect(json['locationAt'], location.at.millisecondsSinceEpoch);
      expect(json['link'], 'taiwantransit://widget/nearby');
      expect(json['notice'], '部分資料暫時無法取得：捷運');
      final row = json['rows'][0] as Map<String, dynamic>;
      expect(row['line'], '307');
      expect(row['head'], '往 火車站');
      expect(row['sub'], '公車 · 臺中二中 · 步行約 4 分');
      expect(
          row['leaveBy'],
          now
              .add(const Duration(minutes: 6))
              .subtract(const CatchableRanker().walkTime(140))
              .millisecondsSinceEpoch);
      expect(json['rows'][1]['live'], isFalse);
      expect(json['labels']['location'], '位置 {time}');
    });

    test('重繪時間是每班的最晚出門時間', () {
      final result = NearbyDepartures(items: [
        item(TransitMode.bus, 'a', 10),
        item(TransitMode.bus, 'b', 5)
      ], failedModes: const {}, fetchedAt: now);
      final times = NearbyFastestWidgetPayload.redrawTimes(result, now: now);
      final walk = const CatchableRanker().walkTime(140);
      expect(times, [
        now.add(const Duration(minutes: 5)).subtract(walk),
        now.add(const Duration(minutes: 10)).subtract(walk)
      ]);
    });
  });

  group('NearbyFastestWidgetSync', () {
    test('沒有最後位置 → noLocation，不查詢', () async {
      await sync().syncIfInstalled();
      expect(stored()['state'], 'noLocation');
      expect(service.calls, isEmpty);
    });

    test('用最後位置查詢並排程重繪', () async {
      locations.value = location;
      service.result = NearbyDepartures(
          items: [item(TransitMode.bus, '307', 6)],
          failedModes: const {},
          fetchedAt: now);
      await sync().syncIfInstalled();
      expect(service.calls.single, (24.15, 120.68));
      expect(stored()['state'], 'ok');
      expect(gateway.redrawn, [NearbyFastestWidgetSync.providerClass]);
      expect(gateway.scheduled, hasLength(1));
    });

    test('失敗 → 保留上次班次並標示 error', () async {
      locations.value = location;
      service.result = NearbyDepartures(
          items: [item(TransitMode.bus, '307', 6)],
          failedModes: const {},
          fetchedAt: now);
      final s = sync();
      await s.refresh();
      service.error = const HttpException('down');
      await s.refresh();
      expect(stored()['state'], 'error');
      expect(stored()['rows'], hasLength(1));
      expect(stored()['locationAt'], location.at.millisecondsSinceEpoch);
    });

    test('桌面沒有這個小工具 → 不查詢', () async {
      gateway.installed.clear();
      locations.value = location;
      await sync().syncIfInstalled();
      expect(service.calls, isEmpty);
      expect(gateway.store, isEmpty);
    });
  });

  group('HomeWidgetsController', () {
    test('新位置移動夠遠或夠久才記錄，記錄後同步「附近最快」', () async {
      SharedPreferences.setMockInitialValues({});
      var clock = now;
      final position = ValueNotifier<(double, double)>((24.15, 120.68));
      service.result = NearbyDepartures(
          items: const [], failedModes: const {}, fetchedAt: now);
      final controller = HomeWidgetsController(
        favorites: FavoriteStopsWidgetSync(
          service: const FavoriteStopDepartureService(_NoFavorites()),
          gateway: gateway,
          l10nLoader: () async => (zh, 'zh'),
        ),
        nearby: sync(),
        locations: locations,
        locationChanges: position,
        readLocation: () =>
            (latitude: position.value.$1, longitude: position.value.$2),
        clock: () => clock,
        registerCallback: false,
      );

      await controller.start();
      expect(locations.saved, hasLength(1));
      expect(service.calls, hasLength(1));

      // 移動約 55 m、1 分鐘：不記錄。
      clock = now.add(const Duration(minutes: 1));
      position.value = (24.1505, 120.68);
      await Future<void>.delayed(Duration.zero);
      expect(locations.saved, hasLength(1));

      // 移動約 330 m：記錄並同步。
      position.value = (24.153, 120.68);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(locations.saved, hasLength(2));
      expect(service.calls, hasLength(2));

      // 無效座標 (0,0) 不記錄。
      clock = now.add(const Duration(hours: 1));
      position.value = (0, 0);
      await Future<void>.delayed(Duration.zero);
      expect(locations.saved, hasLength(2));

      controller.dispose();
    });
  });
}

class _NoFavorites implements FavoriteStopSources {
  const _NoFavorites();

  @override
  Future<List<Map<String, dynamic>>> favoriteStops() async => const [];

  @override
  Future<List<Map<String, dynamic>>> favoriteStations() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

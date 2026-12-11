import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/model/favorite_stops_widget_payload.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/services/favorite_stop_departure_service.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/services/favorite_stops_widget_sync.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime(2026, 12, 1, 8, 0);

class FakeSources implements FavoriteStopSources {
  List<Map<String, dynamic>> stops = [
    {'stopName': '臺北車站', 'city': 'Taipei'},
    {'stopName': '市政府', 'city': 'TPE'},
    {'stopName': '第三站', 'city': 'Taipei'},
  ];
  final failingStops = <String>{};
  final rateLimitedOnce = <String>{};
  final cities = <String>[];
  List<Map<String, dynamic>> stations = [];
  final failingStations = <String>{};

  @override
  Future<List<Map<String, dynamic>>> favoriteStations() async => stations;

  NextDeparture _rail(TransitMode mode, String id, String line, int minutes) =>
      NextDeparture(
        mode: mode,
        source: DepartureSource.live,
        stationId: id,
        stationNameZh: id,
        stationNameEn: id,
        lineId: line,
        lineNameZh: line,
        lineNameEn: line,
        departAt: now.add(Duration(minutes: minutes)),
      );

  @override
  Future<List<NextDeparture>> metroDepartures(
      String groupId, DateTime now) async {
    if (failingStations.contains(groupId))
      throw const HttpException('metro down');
    return [
      _rail(TransitMode.metro, groupId, 'BL', 4),
      _rail(TransitMode.metro, groupId, 'BL', 9)
    ];
  }

  @override
  Future<List<NextDeparture>> traDepartures(
          String stationId, DateTime now) async =>
      [_rail(TransitMode.tra, stationId, '自強 123', 12)];

  @override
  Future<List<NextDeparture>> thsrDepartures(
          String stationId, DateTime now) async =>
      [
        _rail(TransitMode.thsr, stationId, '高鐵 803', 7),
        _rail(TransitMode.thsr, stationId, '高鐵 1505', 21),
      ];

  @override
  Future<List<Map<String, dynamic>>> favoriteStops() async => stops;

  @override
  Future<List<String>> stationIds(String stopName) async {
    if (failingStops.contains(stopName)) throw const HttpException('down');
    if (rateLimitedOnce.remove(stopName)) {
      throw const HttpException(
          'TDX API error: 429 - {"message":"API rate limit exceeded"}');
    }
    return ['$stopName-A', '$stopName-B'];
  }

  @override
  Future<List<Map<String, dynamic>>> busEstimates(
      List<String> ids, String city) async {
    cities.add(city);
    Map<String, dynamic> row(String station, String route, int dir, int sec) =>
        {
          'StationID': station,
          'RouteID': route,
          'RouteName': {'Zh_tw': route, 'En': route},
          'Direction': dir,
          'EstimateTime': sec,
        };
    return [
      row(ids[0], '307', 0, 600),
      row(ids[1], '307', 0, 300), // 同路線同方向、另一個站位：只留較早的一班
      row(ids[0], '262', 1, 120),
      row(ids[0], '藍1', 0, 900),
      row(ids[0], '紅2', 0, 1200),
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
        '262': {
          'DepartureStopNameZh': '民生社區',
          'DepartureStopNameEn': 'Minsheng'
        },
      };
}

class FakeGateway implements HomeWidgetGateway {
  bool installed = true;
  final store = <String, String>{};
  int redraws = 0;
  List<DateTime> scheduled = [];

  @override
  Future<bool> hasInstalled(String providerClass) async => installed;

  @override
  Future<String?> read(String key) async => store[key];

  @override
  Future<void> save(String key, String value) async => store[key] = value;

  @override
  Future<void> redraw(String providerClass) async => redraws++;

  @override
  Future<void> scheduleRedraws(
          String providerClass, List<DateTime> times) async =>
      scheduled = times;
}

void main() {
  late FakeSources sources;
  late AppLocalizations zh;

  setUp(() {
    sources = FakeSources();
    zh = lookupAppLocalizations(const Locale('zh'));
  });

  group('FavoriteStopDepartureService', () {
    test('依上限取站與班次，依到站時間排序並去重，城市轉成 TDX 名稱', () async {
      final result =
          await FavoriteStopDepartureService(sources, maxStops: 2, perStop: 3)
              .load(now: now);
      expect(result.map((s) => s.stopName), ['臺北車站', '市政府']);
      expect(sources.cities, ['Taipei', 'Taipei']);
      final first = result.first.departures;
      expect(first.map((d) => d.lineId), ['262', '307', '藍1']);
      expect(first[1].departAt, now.add(const Duration(minutes: 5)));
      expect(first[0].headsignZh, '民生社區');
      expect(first[1].headsignZh, '板橋');
    });

    test('單站失敗只標記該站；全部失敗才拋出', () async {
      sources.failingStops.add('市政府');
      final partial =
          await FavoriteStopDepartureService(sources).load(now: now);
      expect(partial.map((s) => s.failed), [false, true, false]);

      sources.failingStops.addAll(['臺北車站', '第三站']);
      expect(FavoriteStopDepartureService(sources).load(now: now),
          throwsA(isA<HttpException>()));
    });

    test('TDX 限流（429）→ 稍等後重試該站一次；其他錯誤不重試', () async {
      sources.rateLimitedOnce.add('市政府');
      final result = await FavoriteStopDepartureService(sources,
              rateLimitBackoff: Duration.zero)
          .load(now: now);
      expect(result.map((s) => s.failed), [false, false, false]);
      expect(sources.rateLimitedOnce, isEmpty);
    });

    test('預設上限 4 站 × 4 班（供放到最大的小工具）', () async {
      final result = await FavoriteStopDepartureService(sources).load(now: now);
      expect(result, hasLength(3), reason: '只有 3 個收藏');
      expect(result.first.departures, hasLength(4));
    });

    test('捷運／臺鐵收藏依收藏時間與公車站牌合併，連結指向各自畫面', () async {
      sources.stops = [
        {'stopName': '臺北車站', 'city': 'Taipei', 'created_at': 100},
      ];
      sources.stations = [
        {
          'mode': 'metro',
          'stationId': 'G-BL12',
          'nameZh': '台北車站',
          'nameEn': 'Taipei Main',
          'created_at': 300
        },
        {
          'mode': 'tra',
          'stationId': '1000',
          'nameZh': '臺北',
          'nameEn': 'Taipei',
          'created_at': 200
        },
        {'mode': 'hsr', 'stationId': 'x', 'nameZh': '不支援', 'created_at': 400},
      ];
      final result = await FavoriteStopDepartureService(sources).load(now: now);
      expect(result.map((s) => s.mode),
          [TransitMode.metro, TransitMode.tra, TransitMode.bus],
          reason: '不認得的 mode 略過');
      expect(result[0].departures.map((d) => d.lineId), ['BL'],
          reason: '同路線同方向只留最早一班');
      expect(result[0].name('en'), 'Taipei Main');
      expect(result[0].link.toUri().toString(),
          'taiwantransit://widget/metro-station?id=G-BL12');
      expect(
          result[1].link.toUri().toString(), contains('tra-station?id=1000'));

      sources.failingStations.add('G-BL12');
      final partial =
          await FavoriteStopDepartureService(sources).load(now: now);
      expect(partial.first.failed, isTrue);
      expect(partial.skip(1).every((s) => !s.failed), isTrue);
    });

    test('高鐵收藏：取當日站別時刻表、連結開高鐵車站頁', () async {
      sources.stops = [];
      sources.stations = [
        {
          'mode': 'thsr',
          'stationId': '1040',
          'nameZh': '台中',
          'nameEn': 'Taichung',
          'created_at': 100
        },
      ];
      final result = await FavoriteStopDepartureService(sources).load(now: now);
      expect(result.single.mode, TransitMode.thsr);
      expect(
          result.single.departures.map((d) => d.lineId), ['高鐵 803', '高鐵 1505']);
      expect(result.single.link.toUri().toString(),
          'taiwantransit://widget/hsr-station?id=1040&name=%E5%8F%B0%E4%B8%AD&en=Taichung');
    });

    test('沒有收藏站牌 → 空清單', () async {
      sources.stops = [];
      expect(
          await FavoriteStopDepartureService(sources).load(now: now), isEmpty);
    });
  });

  group('FavoriteStopsWidgetPayload', () {
    test('成功：文字已翻譯、時間為 epoch 毫秒', () async {
      final stops = await FavoriteStopDepartureService(sources).load(now: now);
      final json = jsonDecode(FavoriteStopsWidgetPayload.build(
        stops: stops,
        l10n: zh,
        languageCode: 'zh',
        now: now,
      )) as Map<String, dynamic>;
      expect(json['state'], 'ok');
      expect(json['labels']['title'], '收藏站牌');
      expect(json['labels']['updated'], '更新 {time}');
      final row = json['stops'][0]['rows'][1] as Map<String, dynamic>;
      expect(row['line'], '307');
      expect(row['head'], '往 板橋');
      expect(row['at'],
          now.add(const Duration(minutes: 5)).millisecondsSinceEpoch);
      expect(row['live'], isTrue);
      expect(json['labels']['approx'], '約');
      expect(json['stops'][0]['link'],
          'taiwantransit://widget/bus-stop?name=%E8%87%BA%E5%8C%97%E8%BB%8A%E7%AB%99&city=Taipei');
      expect(json['stops'][1]['link'], contains('city=Taipei'),
          reason: '城市代碼 TPE 轉成 TDX 名稱');
    });

    test('沒有收藏 → empty', () {
      final json = jsonDecode(FavoriteStopsWidgetPayload.build(
          stops: const [], l10n: zh, languageCode: 'zh', now: now));
      expect(json['state'], 'empty');
      expect(json['stops'], isEmpty);
    });

    test('失敗：保留上次的站牌與更新時間，狀態改為 error', () async {
      final stops = await FavoriteStopDepartureService(sources).load(now: now);
      final previous = FavoriteStopsWidgetPayload.build(
          stops: stops, l10n: zh, languageCode: 'zh', now: now);
      final json = jsonDecode(FavoriteStopsWidgetPayload.markFailed(
          previous: previous,
          l10n: zh,
          now: now.add(const Duration(minutes: 10))));
      expect(json['state'], 'error');
      expect(json['labels']['updated'], '更新 {time}');
      expect(json['stops'], hasLength(3));

      final none = jsonDecode(FavoriteStopsWidgetPayload.markFailed(
          previous: 'not json', l10n: zh, now: now));
      expect(none['state'], 'error');
      expect(none['stops'], isEmpty);
      expect(none['labels']['updated'], '');
    });

    test('重繪時間：每班車到站時，去重、排序、上限', () {
      NextDeparture d(int min) => NextDeparture(
            mode: TransitMode.bus,
            source: DepartureSource.live,
            stationId: 's',
            stationNameZh: 's',
            stationNameEn: 's',
            lineId: 'l$min',
            lineNameZh: 'l',
            lineNameEn: 'l',
            departAt: now.add(Duration(minutes: min)),
          );
      final times = FavoriteStopsWidgetPayload.redrawTimes([
        FavoriteStopDepartures(
            stopName: 'a', city: 'c', departures: [d(5), d(3), d(-1)]),
        FavoriteStopDepartures(
            stopName: 'b', city: 'c', departures: [d(3), d(9)]),
      ], now: now, max: 2);
      expect(times, [
        now.add(const Duration(minutes: 3)),
        now.add(const Duration(minutes: 5))
      ]);
    });
  });

  group('FavoriteStopsWidgetSync', () {
    late FakeGateway gateway;
    FavoriteStopsWidgetSync sync() => FavoriteStopsWidgetSync(
          service: FavoriteStopDepartureService(sources),
          gateway: gateway,
          l10nLoader: () async => (zh, 'zh'),
          clock: () => now,
        );

    setUp(() => gateway = FakeGateway());

    test('桌面沒有小工具 → 不取資料、不寫入', () async {
      gateway.installed = false;
      await sync().syncIfInstalled();
      expect(sources.cities, isEmpty);
      expect(gateway.store, isEmpty);
    });

    test('成功 → 寫入、重繪、排程到站時重繪', () async {
      await sync().syncIfInstalled();
      final json =
          jsonDecode(gateway.store[FavoriteStopsWidgetSync.payloadKey]!);
      expect(json['state'], 'ok');
      expect(gateway.redraws, 1);
      expect(gateway.scheduled.first, now.add(const Duration(minutes: 2)));
    });

    test('失敗 → 保留上次資料並標示 error，仍通知重繪', () async {
      final s = sync();
      await s.refresh();
      sources.failingStops.addAll(['臺北車站', '市政府', '第三站']);
      await s.refresh();
      final json =
          jsonDecode(gateway.store[FavoriteStopsWidgetSync.payloadKey]!);
      expect(json['state'], 'error');
      expect(json['stops'], hasLength(3));
      expect(gateway.redraws, 2);
      expect(gateway.scheduled, isEmpty);
    });

    test('同時多次呼叫合併成一次', () async {
      final s = sync();
      await Future.wait([s.refresh(), s.refresh(), s.refresh()]);
      expect(gateway.redraws, 1);
    });
  });
}

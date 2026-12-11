// 臺鐵／高鐵車站：BootstrapService 啟動時下載到 SQLite，之後畫面讀本地資料。
// 鎖定：ETag 條件式下載（304 不重寫）、本地有資料時不連網、首次即時下載、
// 失敗拋出（不回傳 []）、同時請求只下載一次。
import 'dart:async';
import 'dart:convert';

import 'package:com.rsmn574.app/core/error/app_exception.dart';
import 'package:com.rsmn574.app/core/network/backend_client.dart';
import 'package:com.rsmn574.app/database/meta_db.dart';
import 'package:com.rsmn574.app/database/rail_station_store.dart';
import 'package:com.rsmn574.app/features/railway/data/services/thsr/thsr_station_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../interaction/support/platform_fakes.dart';

final _tra = [
  {
    'StationID': '1000',
    'StationName': {'Zh_tw': '臺北', 'En': 'Taipei'},
    'StationPosition': '{"PositionLat":25.04,"PositionLon":121.51}',
  },
  {
    'StationID': '3300',
    'StationName': {'Zh_tw': '臺中', 'En': 'Taichung'},
    'StationPosition': '{"PositionLat":24.13,"PositionLon":120.68}',
  },
];

final _hsr = [
  {
    'StationID': '1040',
    'StationName': '{"Zh_tw":"台中","En":"Taichung"}',
    'StationPosition': '{"PositionLat":24.11,"PositionLon":120.61}',
  },
];

class _FakeBackend {
  final requests = <http.Request>[];
  int status = 200;
  Object? tra = _tra;
  Completer<void>? gate;

  void install() {
    BackendClient.debugReplaceInstance(BackendClient(
      baseUrl: 'https://backend.test',
      clientFactory: () => MockClient((request) async {
        requests.add(request);
        if (gate != null) await gate!.future;
        if (status != 200) return http.Response('{"error":"x"}', status);
        final isTra = request.url.path.contains('/tra/');
        final etag = isTra ? '"tra-v1"' : '"hsr-v1"';
        if (request.headers['If-None-Match'] == etag) {
          return http.Response('', 304);
        }
        return http.Response.bytes(
            utf8.encode(jsonEncode(isTra ? tra : _hsr)), 200,
            headers: {'content-type': 'application/json', 'etag': etag});
      }),
    ));
  }
}

void main() {
  late _FakeBackend backend;
  final store = RailStationStore.instance;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await PlatformFakes.install(onboardingCompleted: true, prefs: const {});
  });

  setUp(() async {
    backend = _FakeBackend()..install();
    await store.clear();
  });

  tearDown(() => BackendClient.debugReplaceInstance(null));

  test('first read downloads, stores, and later reads stay offline', () async {
    final first = await store.stations(RailStationStore.tra);
    expect(first.map((s) => s['StationID']), ['1000', '3300']);
    expect(backend.requests, hasLength(1));
    expect(backend.requests.single.headers['If-None-Match'], isNull);

    backend.status = 500; // 本地已有資料：不連網，也不受後端故障影響
    final again = await store.stations(RailStationStore.tra);
    expect(again, first);
    // legacyRow 形狀：JSON 欄位是字串（與先前 BackendClient.getRows 相同）
    expect(jsonDecode(again.first['StationName'] as String)['Zh_tw'], '臺北');
    expect(again.first['StationPosition'], isA<String>());
    expect(backend.requests, hasLength(1));
  });

  test('bootstrap sync sends the stored ETag; 304 keeps local rows', () async {
    expect(await store.sync(RailStationStore.tra), isTrue);
    expect(await store.sync(RailStationStore.tra), isFalse);
    expect(backend.requests.last.headers['If-None-Match'], '"tra-v1"');
    expect(await store.stations(RailStationStore.tra), hasLength(2));
  });

  test('a changed list replaces the local rows', () async {
    await store.sync(RailStationStore.tra);
    backend.tra = [_tra.last];
    await store.clear(); // 清掉 ETag → 下一次是 200
    await store.sync(RailStationStore.tra);
    final rows = await store.stations(RailStationStore.tra);
    expect(rows.single['StationID'], '3300');
  });

  test('an empty server list does not wipe local stations', () async {
    await store.sync(RailStationStore.tra);
    backend.tra = <Object>[];
    // 清掉本地 ETag 但保留資料 → 伺服器回 200 空清單
    await MetaDb.instance.set('rail_stations_etag_tra', '');
    expect(await store.sync(RailStationStore.tra), isFalse);
    expect(await store.stations(RailStationStore.tra), hasLength(2));
  });

  test('no local data + backend failure throws instead of returning []',
      () async {
    backend.status = 503;
    await expectLater(
      store.stations(RailStationStore.tra),
      throwsA(isA<BackendException>()
          .having((e) => e.errorCode, 'code', ErrorCode.server)),
    );
  });

  test('concurrent bootstrap + screen reads share one download', () async {
    backend.gate = Completer<void>();
    final sync = store.sync(RailStationStore.tra);
    final read1 = store.stations(RailStationStore.tra);
    final read2 = store.stations(RailStationStore.tra);
    await Future<void>.delayed(Duration.zero);
    backend.gate!.complete();
    await Future.wait([sync, read1, read2]);
    expect(backend.requests, hasLength(1));
    expect(await read2, hasLength(2));
  });

  test('HSR service reads the stored rows (name is a JSON string)', () async {
    final stations = await const ThsrStationService().fetchStations();
    expect((stations.single['StationName'] as Map)['Zh_tw'], '台中');
    expect(backend.requests.single.url.path, '/api/rail/hsr/stations');
  });
}

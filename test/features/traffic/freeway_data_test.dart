// 國道路段／即時車速／CMS／事件：解析與合併。JSON 形狀取自 2026-12-11 正式回應。
import 'package:com.rsmn574.app/features/traffic/data/model/freeway_models.dart';
import 'package:com.rsmn574.app/features/traffic/data/repositories/traffic_repository.dart';
import 'package:com.rsmn574.app/features/traffic/data/services/freeway_traffic_service.dart';
import 'package:com.rsmn574.app/features/traffic/data/state/traffic_provider.dart';
import 'package:flutter_test/flutter_test.dart';

const _section = {
  'SectionID': '0003',
  'SectionName': '國道1號(基隆到八堵)',
  'RoadID': '000010',
  'RoadName': '國道1號',
  'RoadDirection': 'S',
  'RoadSection': {'Start': '基隆', 'End': '八堵'},
  'SectionLength': 1.5,
  'SectionMile': {'StartKM': '1K+100', 'EndKM': '2K+600'},
  'SpeedLimit': 100,
};

class _FakeService implements FreewayTrafficService {
  _FakeService({this.fail = false});
  final bool fail;
  int liveCalls = 0;

  @override
  Future<List<FreewaySection>> sections() async =>
      [FreewaySection.fromJson(Map<String, dynamic>.from(_section))];

  @override
  Future<List<FreewayLiveTraffic>> liveTraffic() async {
    liveCalls++;
    if (fail) throw Exception('offline');
    return [
      FreewayLiveTraffic.fromJson({
        'SectionID': '0003',
        'TravelTime': 58,
        'TravelSpeed': 91,
        'DataCollectTime': '2026-12-11T02:06:00+08:00',
      }),
    ];
  }

  @override
  Future<List<FreewayCms>> cmsSites() async => [
        FreewayCms.fromJson({
          'CMSID': 'CMS-N1-S-0.730-M',
          'PositionLon': 121.7304291,
          'PositionLat': 25.1176049,
          'RoadID': '000010',
          'RoadName': '國道1號',
          'RoadDirection': 'S',
          'LocationMile': '0K+730',
        })!,
        FreewayCms.fromJson({
          'CMSID': 'CMS-EMPTY',
          'PositionLon': 121.7,
          'PositionLat': 25.1,
          'RoadID': '000010',
          'RoadName': '國道1號',
          'RoadDirection': 'S',
        })!,
      ];

  @override
  Future<Map<String, ({List<String> lines, DateTime? collectedAt})>>
      cmsLive() async => {
            'CMS-N1-S-0.730-M': (
              lines: FreewayCmsMessage.linesFromLive({
                'Messages': [
                  {'Text': '開車不超速', 'Priority': 30},
                  {'Text': '至  汐止  約 7分', 'Priority': 20},
                ],
              }),
              collectedAt: null,
            ),
            'CMS-EMPTY': (lines: const <String>[], collectedAt: null),
          };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('mile and WKT parsing', () {
    expect(parseFreewayMileKm('33K+100'), closeTo(33.1, 1e-9));
    expect(parseFreewayMileKm('0K+730'), closeTo(0.73, 1e-9));
    expect(parseFreewayMileKm('—'), isNull);
    final p = parseWktPoint('POINT(121.436746 25.068622)')!;
    expect(p.lat, 25.068622);
    expect(p.lng, 121.436746);
    expect(parseWktPoint(null), isNull);
    expect(parseWktPoint('POINT(999 999)'), isNull);
  });

  test('section, live and congestion bands', () {
    final s = FreewaySection.fromJson(Map<String, dynamic>.from(_section));
    expect(s.road, const FreewayRoad('000010', '國道1號'));
    expect(s.direction, FreewayDirection.south);
    expect(s.startKm, closeTo(1.1, 1e-9));
    expect(s.speedLimit, 100);
    final l = FreewayLiveTraffic.fromJson(
        {'SectionID': '1', 'TravelTime': -99, 'TravelSpeed': -99});
    expect(l.speedKmh, isNull, reason: 'invalid values are not shown as 0');
    expect(l.travelTime, isNull);
    expect(FreewayCongestion.fromSpeed(91), FreewayCongestion.smooth);
    expect(FreewayCongestion.fromSpeed(55), FreewayCongestion.heavy);
    expect(FreewayCongestion.fromSpeed(20), FreewayCongestion.congested);
    expect(FreewayCongestion.fromSpeed(null), FreewayCongestion.unknown);
  });

  test('CMS without valid position is skipped', () {
    expect(
        FreewayCms.fromJson({'CMSID': 'x', 'PositionLat': 0, 'PositionLon': 0}),
        isNull);
  });

  test('event position from WKT; missing position is allowed', () {
    final e = FreewayEvent.fromJson({
      'EventID': 'A1',
      'EventTitle': '施工事件',
      'EventType': 2,
      'Description': '國道一號 南向 33K+100 施工事件-施工維護',
      'Positions': 'POINT(121.436746 25.068622)',
      'Location': {
        'FreeExpressHighway': {'Road': '國道一號', 'Direction': '南向'}
      },
    });
    expect(e.hasPosition, isTrue);
    expect(e.road, '國道一號');
    expect(FreewayEvent.fromJson({'EventID': 'B'}).hasPosition, isFalse);
  });

  test('provider joins sections with live speed and CMS messages', () async {
    final service = _FakeService();
    final provider =
        TrafficProvider(repository: TrafficRepository(freeway: () => service));
    final speeds = await provider.sectionSpeeds();
    expect(speeds.single.speedKmh, 91);
    expect(speeds.single.travelTime, const Duration(seconds: 58));
    final cms = await provider.cmsMessages();
    expect(cms.single.cms.id, 'CMS-N1-S-0.730-M',
        reason: 'signs without messages are not listed');
    expect(cms.single.lines, ['至 汐止 約 7分', '開車不超速'],
        reason: 'priority order, whitespace collapsed');
    await provider.sectionSpeeds();
    expect(service.liveCalls, 1, reason: 'live data cached for 60 s');
    await provider.sectionSpeeds(force: true);
    expect(service.liveCalls, 2);
  });

  test('live failure is thrown, not returned as empty', () async {
    final provider = TrafficProvider(
        repository: TrafficRepository(freeway: () => _FakeService(fail: true)));
    await expectLater(provider.sectionSpeeds(), throwsException);
  });
}

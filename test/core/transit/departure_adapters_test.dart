import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_departure_adapter.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_board_models.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_models.dart';
import 'package:com.rsmn574.app/features/metro/data/services/metro_departure_adapter.dart';
import 'package:com.rsmn574.app/features/railway/data/services/rail_departure_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 1, 8, 0);

  group('BusDepartureAdapter', () {
    // 公車資料的時間帶時區（+08:00），以時間點比較；`now` 也要是同一個
    // 台灣時間點，否則在 UTC 的 CI 上 08:00 會變成台灣 16:00。
    final now = DateTime.parse('2026-12-01T08:00:00+08:00');

    List<NextDeparture> convert(List<Map<String, dynamic>> rows) =>
        BusDepartureAdapter.fromEstimates(
          rows,
          stationNameZh: '臺北車站',
          stationNameEn: 'Taipei Main Sta.',
          now: now,
          headsignOf: (route, dir) =>
              route == '307' && dir == 0 ? ('板橋', 'Banqiao') : null,
        );

    test('EstimateTime → 即時', () {
      final d = convert([
        {
          'StationID': '1001',
          'RouteID': '10417',
          'RouteName': {'Zh_tw': '307', 'En': '307'},
          'Direction': 0,
          'EstimateTime': 185,
          'StopStatus': 0,
          'SrcUpdateTime': '2026-12-01T07:59:40+08:00',
        }
      ]).single;
      expect(d.mode, TransitMode.bus);
      expect(d.isLive, isTrue);
      expect(d.departAt, now.add(const Duration(seconds: 185)));
      expect(d.minutesFrom(now), 3);
      expect(d.headsignZh, '板橋');
      expect(d.stationId, '1001');
      expect(d.updatedAt, isNotNull);
    });

    test('尚未發車且有 NextBusTime → 預定；JSON 字串名稱可解析', () {
      final d = convert([
        {
          'StationID': '1001',
          'RouteID': 'R2',
          'RouteName': '{"Zh_tw":"紅2","En":"R2"}',
          'Direction': 1,
          'StopStatus': 1,
          'NextBusTime': '2026-12-01T08:20:00+08:00',
        }
      ]).single;
      expect(d.source, DepartureSource.scheduled);
      expect(d.lineNameZh, '紅2');
      expect(d.lineNameEn, 'R2');
      expect(d.headsignZh, '');
    });

    test('交管不停靠、末班已過、沒有時間 → 略過', () {
      expect(
        convert([
          {'RouteName': '1', 'StopStatus': 2, 'EstimateTime': 60},
          {'RouteName': '2', 'StopStatus': 3},
          {'RouteName': '3', 'StopStatus': 4},
          {'RouteName': '4', 'StopStatus': 1},
          {
            'RouteName': '5',
            'StopStatus': 1,
            'NextBusTime': '2026-12-01T07:00:00+08:00'
          },
        ]),
        isEmpty,
      );
    });
  });

  group('MetroDepartureAdapter', () {
    final catalog = MetroCatalog(
      version: 't',
      systems: const [],
      lines: [
        const MetroLine(
          uid: 'TRTC:BL',
          operator: 'TRTC',
          id: 'BL',
          name: LocalizedText(zh: '板南線', en: 'Bannan Line'),
          colorArgb: null,
          stationUids: [],
          edges: [],
          hasShape: false,
        ),
      ],
      stations: const [],
      links: const [],
    );
    const group = MetroStationGroup(
      id: 'G1',
      operator: 'TRTC',
      name: LocalizedText(zh: '市政府', en: 'Taipei City Hall'),
      lat: 25.04,
      lon: 121.56,
      stationUids: ['TRTC:BL18'],
      codes: ['BL18'],
      lineUids: ['TRTC:BL'],
    );

    test('即時與預定都轉換，路線名稱由目錄查得', () {
      final result = MetroDepartureAdapter.fromArrivals(
        [
          const MetroNextArrival(
            source: MetroArrivalSource.live,
            lineId: 'BL',
            destination: LocalizedText(
                zh: '南港展覽館', en: 'Taipei Nangang Exhibition Center'),
            headSign: '往南港展覽館',
            minutes: 4,
          ),
          MetroNextArrival(
            source: MetroArrivalSource.scheduled,
            lineId: 'XX',
            destination: const LocalizedText(),
            headSign: '往頂埔',
            at: now.add(const Duration(minutes: 9)),
          ),
        ],
        group: group,
        catalog: catalog,
        now: now,
      );
      expect(result, hasLength(2));
      expect(result[0].isLive, isTrue);
      expect(result[0].departAt, now.add(const Duration(minutes: 4)));
      expect(result[0].lineNameZh, '板南線');
      expect(result[0].stationId, 'G1');
      expect(result[1].source, DepartureSource.scheduled);
      expect(result[1].lineNameZh, 'XX');
      expect(result[1].headsignZh, '頂埔');
    });

    MetroStationBoard board({
      List<MetroUpcomingDeparture> scheduled = const [],
      MetroHeadway? headway,
    }) =>
        MetroStationBoard(
          system: 'TMRT',
          stationId: 'G10',
          source: scheduled.isEmpty
              ? MetroArrivalSource.none
              : MetroArrivalSource.scheduled,
          fetchedAt: now,
          scheduled: scheduled,
          headway: headway,
        );
    const headway = MetroHeadway(
        start: '17:00', end: '20:00', minMinutes: 6, maxMinutes: 9, peak: '1');

    test('沒有即時與時刻表、只有班距（台中捷運）→ 每條路線一筆「現在＋最長班距」', () {
      final result = MetroDepartureAdapter.fromBoards([board(headway: headway)],
          group: group, catalog: catalog, now: now);
      expect(result, hasLength(1));
      expect(result.single.lineId, 'BL');
      expect(result.single.lineNameZh, '板南線');
      expect(result.single.source, DepartureSource.scheduled);
      expect(result.single.departAt, now.add(const Duration(minutes: 9)));
      expect(result.single.headsignZh, '');
    });

    test('有時刻表時不使用班距；非營運時段（無班距）→ 空', () {
      final withTimetable = MetroDepartureAdapter.fromBoards([
        board(headway: headway, scheduled: [
          MetroUpcomingDeparture(
            lineId: 'BL',
            direction: 0,
            destinationName: const LocalizedText(zh: '頂埔'),
            at: now.add(const Duration(minutes: 3)),
          ),
        ]),
      ], group: group, catalog: catalog, now: now);
      expect(
          withTimetable.single.departAt, now.add(const Duration(minutes: 3)));

      expect(
          MetroDepartureAdapter.fromBoards([board()],
              group: group, catalog: catalog, now: now),
          isEmpty);
    });
  });

  group('RailDepartureAdapter', () {
    test('臺鐵即時看板：誤點加入時間、已開走略過、車種簡寫', () {
      final result = RailDepartureAdapter.fromTraLiveBoard([
        {
          'StationID': '1000',
          'StationName': {'Zh_tw': '臺北', 'En': 'Taipei'},
          'TrainNo': '123',
          'Direction': 0,
          'TrainTypeName': {
            'Zh_tw': '自強(3000)',
            'En': 'Tze-Chiang Limited Express(3000)'
          },
          'EndingStationName': {'Zh_tw': '高雄', 'En': 'Kaohsiung'},
          'ScheduledDepartureTime': '08:10:00',
          'DelayTime': 5,
        },
        {
          'StationID': '1000',
          'TrainNo': '456',
          'ScheduledDepartureTime': '07:50:00',
          'DelayTime': 0,
        },
      ], now: now);
      final d = result.single;
      expect(d.mode, TransitMode.tra);
      expect(d.departAt, DateTime(2026, 12, 1, 8, 15));
      expect(d.delayMinutes, 5);
      expect(d.lineNameZh, '自強 123');
      expect(d.lineNameEn, 'Tze-Chiang Limited Express 123');
      expect(d.headsignZh, '高雄');
    });

    test('跨午夜：深夜查詢時凌晨班次視為隔天', () {
      final late = DateTime(2026, 12, 1, 23, 50);
      final d = RailDepartureAdapter.fromTraLiveBoard([
        {
          'StationID': '1000',
          'TrainNo': '9',
          'ScheduledDepartureTime': '00:10:00'
        },
      ], now: late)
          .single;
      expect(d.departAt, DateTime(2026, 12, 2, 0, 10));
    });

    test('高鐵站別時刻表 → 預定', () {
      final result = RailDepartureAdapter.fromThsrStationTimetable([
        {
          'StationID': '1000',
          'StationName': {'Zh_tw': '台北', 'En': 'Taipei'},
          'TrainNo': '0603',
          'Direction': 0,
          'EndingStationName': {'Zh_tw': '左營', 'En': 'Zuoying'},
          'DepartureTime': '08:21',
        },
        {'StationID': '1000', 'TrainNo': '0601', 'DepartureTime': '07:31'},
        {'StationID': '1000', 'TrainNo': '', 'DepartureTime': '09:00'},
      ], now: now);
      final d = result.single;
      expect(d.mode, TransitMode.thsr);
      expect(d.source, DepartureSource.scheduled);
      expect(d.departAt, DateTime(2026, 12, 1, 8, 21));
      expect(d.lineNameZh, '高鐵 0603');
      expect(d.headsignEn, 'Zuoying');
    });
  });
}

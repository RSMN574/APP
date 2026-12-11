// 起點定義與共用測試流程：主機端（flutter test）與實機（integration_test）共用。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:com.rsmn574.app/features/bus/data/pages/bus_history_page.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_schedule_page.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_stop_info_page.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_time_page.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/route_planning_page.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/pages/ev_station_page.dart';
import 'package:com.rsmn574.app/features/mileage/data/pages/mileage_history_page.dart';
import 'package:com.rsmn574.app/features/mileage/data/pages/mileage_page.dart';
import 'package:com.rsmn574.app/features/railway/data/pages/hsr_page.dart'
    as hsr;
import 'package:com.rsmn574.app/features/railway/data/pages/hsr_schedule_page.dart';
import 'package:com.rsmn574.app/features/railway/data/pages/train_page.dart'
    as tra;
import 'package:com.rsmn574.app/features/railway/data/pages/train_schedule_page.dart';
import 'package:com.rsmn574.app/features/settings/data/pages/legal_page.dart';
import 'package:com.rsmn574.app/features/settings/data/pages/settings_page.dart';
import 'package:com.rsmn574.app/features/traffic/data/pages/traffic_page.dart';
import 'package:com.rsmn574.app/models/bus_route.dart';

import 'app_harness.dart';
import 'fixtures.dart';
import 'coverage.dart';
import 'crawler.dart';
import 'network_isolation.dart';
import 'platform_fakes.dart';

/// 一個爬蟲起點：啟動 App 後執行 [enter] 走到起點頁面，再開始探索。
class CrawlStart {
  const CrawlStart(this.name, this.enter,
      {this.onboardingCompleted = true,
      this.offline = false,
      this.serverError = false});
  final String name;
  final Future<void> Function(
      WidgetTester tester, RouteTracker tracker, Crawler crawler) enter;
  final bool onboardingCompleted;

  /// 模擬離線（所有 HTTP 丟 SocketException）。
  final bool offline;

  /// 模擬伺服器錯誤（所有 HTTP 回 500）。
  final bool serverError;
}

Future<void> _noop(WidgetTester t, RouteTracker r, Crawler c) async {}

Future<void> Function(WidgetTester, RouteTracker, Crawler) tab(int index) =>
    (tester, tracker, crawler) async {
      final dests = find.byType(NavigationDestination);
      if (dests.evaluate().length > index) {
        await tester.tap(dests.at(index), warnIfMissed: false);
        await crawler.settle();
      }
    };

Future<void> Function(WidgetTester, RouteTracker, Crawler) named(
        String route) =>
    (tester, tracker, crawler) async {
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      unawaited(nav.pushNamed(route));
      await crawler.settle();
    };

/// 直接推入需要建構參數的深層頁面（其上游列表依賴 MySQL／即時資料，
/// 在隔離環境中無法經由點擊抵達）。參數取自 fixtures。
Future<void> Function(WidgetTester, RouteTracker, Crawler) push(
        Widget Function() page) =>
    (tester, tracker, crawler) async {
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      unawaited(nav.push(MaterialPageRoute<void>(builder: (_) => page())));
      await crawler.settle();
    };

final DateTime kTestDate = DateTime(2026, 11, 20, 8);

final List<CrawlStart> kDeepPageStarts = [
  CrawlStart(
      'deep_bus_time',
      push(() => BusTime(
            routeName: '300',
            routeID: '300',
            city: 'Taichung',
            hasSubRoutes: false,
            departureStopName: '靜宜大學',
            destinationStopName: '臺中車站',
            data: BusRoute.fromJson({...kBusRoute300, 'HasSubRoutes': false}),
          ))),
  CrawlStart('deep_bus_stop_info',
      push(() => const BusStopInfo('市政府', city: 'Taichung'))),
  CrawlStart('deep_bus_history',
      push(() => BusDetailPage(routeId: '300', city: 'Taichung'))),
  CrawlStart(
      'deep_bus_schedule',
      push(() => const BusSchedulePage(
          city: 'Taichung', routeName: '300', routeId: '300'))),
  // RoutePlanner 在 App 中是公車頁的分頁內容（外層有 Scaffold），單獨推入時要補上。
  CrawlStart('deep_route_planner', push(() => Scaffold(body: RoutePlanner()))),
  CrawlStart(
      'deep_tra_station',
      push(() => tra.StationPage(
          stationName: '臺中', stationID: '3300', datetime: kTestDate))),
  CrawlStart(
      'deep_tra_schedule',
      push(() =>
          TrainSchedulePage(type: 'trainNo', time: kTestDate, trainNo: 123))),
  CrawlStart(
      'deep_hsr_route',
      push(() => hsr.RoutePage(
            departure: kThsrStations[0],
            destination: kThsrStations[1],
            date: kTestDate,
          ))),
  CrawlStart(
      'deep_tra_route',
      push(() => tra.RoutePage(
            departure: kTraStations[1],
            destination: kTraStations[0],
            date: kTestDate,
          ))),
  CrawlStart(
      'deep_hsr_schedule',
      push(() => HSRSchedulePage(
            trainData: {
              'TrainDate': '2026-11-20',
              'DailyTrainInfo': {
                'TrainNo': '0603',
                'Direction': 0,
                'StartingStationName': {'Zh_tw': '南港', 'En': 'Nangang'},
                'EndingStationName': {'Zh_tw': '左營', 'En': 'Zuoying'},
              },
              'OriginStopTime': {
                'StationName': {'Zh_tw': '台北', 'En': 'Taipei'},
                'DepartureTime': '08:00'
              },
              'DestinationStopTime': {
                'StationName': {'Zh_tw': '台中', 'En': 'Taichung'},
                'ArrivalTime': '08:50'
              },
              'StopTimes': <Object?>[],
            },
            type: 'trainNo',
            time: kTestDate,
          ))),
  CrawlStart(
      'deep_ev_station_detail',
      push(() => StationDetailPage(station: {
            'StationID': '12681939-TEST01', // 正式資料都有 StationID
            'StationName': '市政府充電站',
            'Name': '市政府充電站',
            'Address': '臺中市西屯區臺灣大道三段99號',
            'Latitude': kFakeLat,
            'Longitude': kFakeLng,
            'phone': '0422289111',
            'totalSpace': 10,
            'availableSpace': 4,
          }))),
  CrawlStart('deep_legal_privacy',
      push(() => const LegalPage(section: LegalSection.privacy))),
  CrawlStart('deep_legal_terms',
      push(() => const LegalPage(section: LegalSection.terms))),
  CrawlStart('deep_settings', push(() => const SettingsPage())),
  CrawlStart('deep_mileage', push(() => const MileagePage())),
  CrawlStart('deep_mileage_history', push(() => const MileageHistoryPage())),
  CrawlStart('deep_freeway_info', push(() => const FreeWayInfoPage())),
  CrawlStart('deep_offline_bus',
      push(() => const BusStopInfo('市政府', city: 'Taichung')),
      offline: true),
];

/// 所有起點：導覽頁、四個底部分頁、所有具名路由、深層頁面直接進入。
/// 其餘需要建構參數的頁面由上述起點導航而來（遞迴探索）。
final List<CrawlStart> kCrawlStarts = [
  CrawlStart('onboarding', _noop, onboardingCompleted: false),
  CrawlStart('tab0_home', tab(0)),
  CrawlStart('tab1_commute', tab(1)),
  CrawlStart('tab2_nearby', tab(2)),
  CrawlStart('tab3_profile', tab(3)),
  for (final r in const [
    'bus',
    'IntercityBus',
    'metro',
    'train',
    'HSR',
    'plane',
    'notification',
    'EVStation',
    'parking',
    'traffic',
    'speedometer',
    'taxi',
    '/auth/login',
    '/auth/profile',
    'test',
  ])
    CrawlStart('route_${r.replaceAll('/', '_')}', named(r)),
  ...kDeepPageStarts,
  // 離線與伺服器錯誤情境：同樣的頁面在 API 失敗時不可崩潰。
  CrawlStart('offline_home', tab(0), offline: true),
  CrawlStart('server_error_bus', named('bus'), serverError: true),
];

/// 執行單一起點。所有例外都轉成記錄，不讓單一起點中斷整個測試檔。
Future<void> runCrawlStart(WidgetTester tester, CrawlStart start,
    {required String suite}) async {
  final cov = Coverage.instance;
  final asyncErrors = <String>[];
  NetworkLog.offline = start.offline;
  NetworkLog.serverError = start.serverError;
  // 錯誤情境不與正常情境共用「已執行」集合，才會重新操作同一頁面。
  final savedExecuted = Set.of(Crawler.executed);
  final savedExplored = Set.of(Crawler.exploredPages);
  if (start.offline || start.serverError) {
    Crawler.executed.clear();
    Crawler.exploredPages.clear();
  }
  await runNetworkIsolated(() async {
    // App 啟動、探索、卸載全部放在同一個受保護的 zone 內：App 未處理的非同步例外
    // （例如被阻擋的 MySQL 連線）由 zone 記錄，不會冒到測試框架而中斷整個測試
    // （實機 LiveTestWidgetsFlutterBinding 在 FlutterError.onError 被覆寫時會直接判定失敗）。
    // 用 Completer 等待，避免 body 的 future 因錯誤被 zone 吞掉而永遠不完成。
    final done = Completer<void>();
    Crawler? crawler;
    runZonedGuarded(() async {
      try {
        final tracker = await launchApp(tester,
            onboardingCompleted: start.onboardingCompleted);
        final c =
            crawler = Crawler(tester, tracker, suite: suite)..captureErrors();
        await start.enter(tester, tracker, c);
        final startRoute = tracker.top;
        final base = tracker.stack.isEmpty ? null : tracker.stack.first;
        // 起點頁被關閉（例如點了返回鍵）時重新進入起點，繼續探索剩餘元件。
        Future<bool> reenter() async {
          if (base == null || startRoute == base) return false;
          final nav =
              tester.state<NavigatorState>(find.byType(Navigator).first);
          nav.popUntil((r) => r == base);
          await c.settle();
          await start.enter(tester, tracker, c);
          return tracker.top != base;
        }

        await c.exploreTop(reopen: reenter);
      } catch (e, st) {
        cov.finding(Finding('crawler', start.name, '爬蟲例外：$e\n$st'));
      } finally {
        try {
          await shutdownApp(tester);
        } catch (e) {
          cov.finding(Finding('dispose-error', start.name, '$e'));
        }
        if (!done.isCompleted) done.complete();
      }
    }, (e, st) {
      asyncErrors.add('$e\n${st.toString().split('\n').take(5).join('\n')}');
    });
    await done.future;
    crawler?.releaseErrors();
    for (final e in asyncErrors) {
      cov.finding(Finding('async-error', start.name, e));
    }
    // 卸載後殘留的例外（dispose 中的錯誤）
    Object? e;
    while ((e = tester.takeException()) != null) {
      cov.finding(Finding('dispose-error', start.name, '$e'));
    }
  });
  if (start.offline || start.serverError) {
    Crawler.executed
      ..clear()
      ..addAll(savedExecuted);
    Crawler.exploredPages
      ..clear()
      ..addAll(savedExplored);
  }
  NetworkLog.offline = false;
  NetworkLog.serverError = false;
  cov.flush(suite, {
    'networkRequests': [
      for (final r in NetworkLog.requests)
        {
          'method': r.method,
          'url': r.url,
          'status': r.status,
          'rule': r.matchedRule
        }
    ].take(3000).toList(),
    'blockedSockets': NetworkLog.blockedSockets.toSet().toList(),
    'unmockedChannels': PlatformLog.unmockedChannels.toList()..sort(),
    'platformCalls': {
      for (final c in PlatformLog.calls.map((c) => '$c').toSet())
        c: PlatformLog.calls.where((x) => '$x' == c).length
    },
    'totalActions': Crawler.totalActions,
    'starts': kCrawlStarts.map((s) => s.name).toList(),
  });
}

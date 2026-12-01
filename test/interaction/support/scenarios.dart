// 整合情境（第十階段 Integration Test）：主機端 flutter test 與實機 integration_test 共用。
//
// 每個情境啟動完整 App（與 main() 相同的 Provider 組合），API 一律由 fixtures 回應，
// 驗證「互動後的狀態變化」，不是只檢查 Widget 存在。
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/features/settings/data/pages/settings_page.dart';
import 'dart:async';

import 'package:com.rsmn574.app/core/city/city_provider.dart';
import 'package:com.rsmn574.app/core/city/city_selection_policy.dart';
import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';
import 'package:com.rsmn574.app/core/widgets/map_locate_button.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_page.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_time_page.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/route_planning_page.dart';
import 'package:com.rsmn574.app/features/metro/data/pages/metro_page.dart';
import 'package:com.rsmn574.app/features/metro/data/widgets/metro_station_sheet.dart';
import 'package:com.rsmn574.app/features/startup/data/pages/splash_page.dart';
import 'package:com.rsmn574.app/main.dart' show TaiwanPass;
import 'package:com.rsmn574.app/models/bus_route.dart';
import 'package:com.rsmn574.app/const/regular_class.dart' show LocationProvider;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_harness.dart';
import 'fixtures.dart';
import 'network_isolation.dart';
import 'platform_fakes.dart' show PlatformLog;
import 'test_clock.dart';

/// 有上限的等待（避免無限動畫讓 pumpAndSettle 卡住）。
Future<void> pumpFor(WidgetTester tester, Duration d) async {
  const step = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < d; t += step) {
    await tester.pump(step);
  }
}

Future<T> pumpUntil<T>(WidgetTester tester, T? Function() probe,
    {Duration timeout = const Duration(seconds: 10), String label = ''}) async {
  for (var t = Duration.zero; t < timeout; t += const Duration(milliseconds: 100)) {
    final v = probe();
    if (v != null && v != false) return v;
    await tester.pump(const Duration(milliseconds: 100));
  }
  final visible = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().take(25).join(' | ');
  throw TestFailure('condition "$label" not met within $timeout. Visible text: $visible');
}

BuildContext _ctx(WidgetTester tester) => tester.element(find.byType(Navigator).first);
NavigatorState _nav(WidgetTester tester) => tester.state<NavigatorState>(find.byType(Navigator).first);

/// 模擬 App 進入背景 [away] 後回到前景（照 Android 的狀態順序）。
///
/// 進入 hidden/paused 後 SchedulerBinding 會停止排程畫面；實機（Live binding）上此時呼叫
/// `pump()` 會永遠等不到下一幀而卡住，所以狀態切換期間只用不依賴幀的 `binding.delayed`
/// （主機上推進假時間、實機上是真實等待），回到 resumed 後才再 pump。
Future<void> backgroundAndResume(WidgetTester tester, Duration away) async {
  const settle = Duration(milliseconds: 50);
  for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
    tester.binding.handleAppLifecycleStateChanged(s);
    await tester.binding.delayed(settle);
  }
  TestClock.instance.advance(away);
  await tester.binding.delayed(const Duration(seconds: 1));
  for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
    tester.binding.handleAppLifecycleStateChanged(s);
    await tester.binding.delayed(settle);
  }
  await pumpFor(tester, const Duration(seconds: 3));
}

/// 情境：結束時清掉 widget 樹與全域狀態。
Future<void> _run(WidgetTester tester, Future<void> Function() body) async {
  await runNetworkIsolated(() async {
    try {
      await body();
    } finally {
      kFakeDistrictCity = 'Taichung';
      await shutdownApp(tester);
    }
  });
}

class Scenario {
  const Scenario(this.name, this.body);
  final String name;
  final Future<void> Function(WidgetTester tester) body;
}

final List<Scenario> kScenarios = [
  Scenario('splash → home: animation completes before home appears', (tester) async {
    await _run(tester, () async {
      await launchApp(tester, settle: false);
      await tester.pump();
      expect(find.byType(SplashPage), findsOneWidget);
      // 以 binding 的時鐘量「啟動畫面實際停留多久」：主機上是假時間、實機上是真實時間。
      // 實機每一幀本身要花時間，不能假設 pump(100ms) 剛好前進 100 ms。
      final clock = tester.binding.clock;
      final shownAt = clock.now();
      await pumpUntil(tester, () => find.byType(SplashPage).evaluate().isEmpty ? true : null,
          timeout: const Duration(seconds: 5), label: 'splash hidden');
      final visibleFor = clock.now().difference(shownAt);
      expect(visibleFor, greaterThanOrEqualTo(SplashPage.entranceDuration),
          reason: 'splash must stay until the ${SplashPage.entranceDuration.inMilliseconds} ms entrance finishes '
              '(was ${visibleFor.inMilliseconds} ms)');
      expect(find.byType(TaiwanPass), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }),
  Scenario('city: GPS in another city switches and persists the saved city', (tester) async {
    await _run(tester, () async {
      kFakeDistrictCity = 'Taichung';
      await launchApp(tester, city: '臺南市');
      final city = await pumpUntil<CityProvider>(tester, () {
        final p = _ctx(tester).read<CityProvider>();
        return p.citySource == CitySource.gps ? p : null;
      });
      expect(city.city, '臺中市');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(CityProvider.prefsKey), '臺中市');
    });
  }),
  Scenario('city: manual choice holds for the session, GPS returns after a long background', (tester) async {
    await _run(tester, () async {
      await launchApp(tester, city: '臺中市');
      await pumpFor(tester, const Duration(seconds: 1));
      // 透過首頁下拉選單手動切換（選單依 TaiwanCity 固定順序；選相鄰的彰化縣，
      // 確保它在下拉清單可視範圍內）
      await tester.tap(find.byType(DropdownButton<String>).first);
      await pumpFor(tester, const Duration(seconds: 1));
      await tester.tap(find.text('彰化縣').last);
      await pumpFor(tester, const Duration(seconds: 1));
      final city = _ctx(tester).read<CityProvider>();
      expect(city.city, '彰化縣');
      expect(city.citySource, CitySource.manual);

      await backgroundAndResume(tester, const Duration(minutes: 10));
      expect(city.city, '彰化縣', reason: '10 min away: still the manual choice');

      await backgroundAndResume(tester, const Duration(minutes: 40));
      await pumpUntil(tester, () => city.city == '臺中市' ? true : null);
      expect(city.citySource, CitySource.gps);
    });
  }),
  Scenario('map: locate button moves to the user and updates location state', (tester) async {
    await _run(tester, () async {
      await launchApp(tester);
      final location = _ctx(tester).read<LocationProvider>();
      location.setLocation(0, 0);
      await tester.tap(find.byType(MapLocateButton).first);
      await pumpFor(tester, const Duration(seconds: 2));
      expect(find.text('已更新目前位置'), findsOneWidget);
      expect(location.latitude, closeTo(24.1618, 1e-4));
      expect(tester.takeException(), isNull);
    });
  }),
  Scenario('metro: nearest station by GPS → station sheet with TDX data', (tester) async {
    await _run(tester, () async {
      await launchApp(tester);
      unawaited(_nav(tester).pushNamed('metro'));
      await pumpUntil(tester, () => find.text('附近').evaluate().isNotEmpty ? true : null, label: 'nearby tab');
      await tester.tap(find.text('附近'));
      await pumpUntil(tester, () => find.text('最近的捷運站').evaluate().isNotEmpty ? true : null, label: 'nearest');
      expect(find.text('文心森林公園'), findsWidgets);
      await pumpFor(tester, const Duration(seconds: 1)); // 等分頁切換動畫結束，卡片位置固定
      // 分頁標籤副標也會顯示最近站名，點擊卡片本身。
      expect(find.widgetWithText(Tab, '文心森林公園').evaluate().isNotEmpty || find.text('文心森林公園').evaluate().length > 1, isTrue,
          reason: 'tab subtitle shows the nearest station');
      await tester.tap(find.widgetWithText(InkWell, '文心森林公園').last);
      await pumpUntil(tester, () => find.byType(MetroGroupSheet).evaluate().isNotEmpty ? true : null, label: 'sheet');
      await pumpUntil(tester, () => find.text('此系統未提供即時到站資料').evaluate().isNotEmpty ? true : null, label: 'board');
      expect(find.textContaining('距離你'), findsOneWidget);
      expect(find.textContaining('首班 06:00'), findsWidgets);
      expect(find.text('1號出口'), findsWidgets);
      expect(NetworkLog.requests.where((r) => r.url.contains('/Rail/Metro/LiveBoard/TMRT')), isEmpty,
          reason: 'OAS: LiveBoard does not support TMRT, so it must not be requested');
      expect(tester.takeException(), isNull);
    });
  }),
  Scenario('traffic: freeway events come from TDX; no fabricated incident or warning', (tester) async {
    await _run(tester, () async {
      await launchApp(tester);
      unawaited(_nav(tester).pushNamed('traffic'));
      await pumpUntil(tester, () => find.textContaining('天候事件').evaluate().isNotEmpty ? true : null, label: 'events');
      expect(find.text('國道即時事件'), findsOneWidget);
      expect(find.text('查看全部（2）'), findsOneWidget);
      // 稽核前的寫死／隨機示範資料不可再出現。
      for (final fake in ['國道1號 23.6k 道路施工', '圓山交流道', '前方道路施工 請減速慢行', '國道1號 25.2k 小客車追撞', '重新整理（示範）']) {
        expect(find.textContaining(fake), findsNothing, reason: fake);
      }
      expect(NetworkLog.requests.where((r) => r.url.contains('/Traffic/RoadEvent/LiveEvent/Freeway')), isNotEmpty);
      // 先前每 5 秒在時速 < 75 時跳出紅色事故警示；等 12 秒確認不再出現。
      await pumpFor(tester, const Duration(seconds: 12));
      expect(find.byType(SnackBar), findsNothing);
      // 查看全部 → 完整事件清單
      await tester.tap(find.text('查看全部（2）'));
      await pumpUntil(tester, () => find.text('高速公路道路事件資訊').evaluate().isNotEmpty ? true : null, label: 'all events');
      expect(find.text('施工'), findsWidgets, reason: 'second event title in the full list');
      expect(tester.takeException(), isNull);
    });
  }),
  Scenario('network: offline shows an error with retry (not "no data"), then recovers after reconnecting', (tester) async {
    await _run(tester, () async {
      await launchApp(tester);
      NetworkLog.offline = true;
      try {
        unawaited(_nav(tester).pushNamed('traffic'));
        // 先等路況頁開啟（首頁的天氣卡也有「重試」，不可誤判）。
        await pumpUntil(tester, () => find.text('國道即時事件').evaluate().isNotEmpty ? true : null, label: 'traffic page');
        await pumpUntil(tester, () => find.text('無法連線，請檢查網路後重試。').evaluate().isNotEmpty ? true : null,
            label: 'offline error');
        expect(find.text('沒有事件資料'), findsNothing, reason: 'API failure must not be shown as empty data');
        NetworkLog.offline = false;
        await tester.tap(find.descendant(of: find.byType(AppErrorView), matching: find.text('重試')));
        await pumpUntil(tester, () => find.textContaining('天候事件').evaluate().isNotEmpty ? true : null, label: 'recovered');
        expect(find.text('無法連線，請檢查網路後重試。'), findsNothing);
      } finally {
        NetworkLog.offline = false;
      }
      expect(tester.takeException(), isNull);
    });
  }),
  Scenario('settings: feedback opens GitHub Issues safely, About shows the version, no dead entries', (tester) async {
    await _run(tester, () async {
      await launchApp(tester);
      unawaited(_nav(tester).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage())));
      await pumpUntil(tester, () => find.text('資料管理').evaluate().isNotEmpty ? true : null, label: 'settings');
      // 設定頁是延遲建立的清單：先捲到「支援與關於」區塊。
      await tester.scrollUntilVisible(find.text('問題回饋'), 300,
          scrollable: find.ancestor(of: find.text('資料管理'), matching: find.byType(Scrollable)).first);
      await pumpFor(tester, const Duration(milliseconds: 500));
      // 稽核前為空回呼的項目已移除。
      expect(find.text('評分我們'), findsNothing);
      expect(find.text('開發者設定'), findsNothing);
      final mark = PlatformLog.length;
      await tester.tap(find.text('問題回饋'));
      await pumpFor(tester, const Duration(seconds: 1));
      expect(PlatformLog.since(mark).where((c) => c.channel.contains('url_launcher')), isNotEmpty,
          reason: 'feedback must try to open the issues page');
      // 開啟成功時不顯示失敗提示（失敗路徑見 test/core/utils/external_link_test.dart）。
      expect(find.text('無法開啟連結，請稍後再試。'), findsNothing);
      await tester.tap(find.text('關於我們'));
      await pumpUntil(tester, () => find.byType(AboutDialog).evaluate().isNotEmpty ? true : null, label: 'about');
      expect(find.text('台灣通'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }),
  Scenario('nearby: metro tab shows nearest stations and arrival info from the shared metro data layer', (tester) async {
    await _run(tester, () async {
      await launchApp(tester);
      await tester.tap(find.byType(NavigationDestination).at(2), warnIfMissed: false);
      await pumpFor(tester, const Duration(seconds: 2));
      await tester.tap(find.text('捷運站').last, warnIfMissed: false);
      // 最近的站：假 GPS（24.1618, 120.6469）旁的文心森林公園；資料來自共用的捷運目錄（api/metro/v2/catalog）。
      await pumpUntil(tester, () => find.text('文心森林公園').evaluate().isNotEmpty ? true : null, label: 'nearest metro card');
      expect(find.text('112'), findsWidgets, reason: 'station code');
      expect(find.textContaining('公里'), findsWidgets, reason: 'distance');
      // 臺中捷運依 OAS 無即時看板與站別時刻表：明確顯示「暫無即時資訊」與官方班距，不顯示任何虛構時間。
      await pumpUntil(tester, () => find.text('暫無即時資訊').evaluate().isNotEmpty ? true : null, label: 'no live info');
      expect(find.textContaining('依預定班距'), findsWidgets);
      expect(NetworkLog.requests.where((r) => r.url.contains('/Rail/Metro/LiveBoard/TMRT')), isEmpty);
      expect(NetworkLog.requests.where((r) => r.url.contains('/Rail/Metro/StationTimeTable/TMRT')), isEmpty);
      expect(NetworkLog.requests.where((r) => r.url.contains('/Rail/Metro/Frequency/TMRT')), isNotEmpty);
      // 點卡片 → 第二頁顯示與捷運頁相同的完整看板（首末班、出入口）。
      final card = find.ancestor(of: find.text('文心森林公園').first, matching: find.byType(InkWell)).first;
      await tester.ensureVisible(card);
      await pumpFor(tester, const Duration(milliseconds: 500));
      await tester.tap(card);
      await pumpUntil(tester, () => find.textContaining('首班 06:00').evaluate().isNotEmpty ? true : null, label: 'full board');
      expect(tester.takeException(), isNull);
    });
  }),
  for (final (name, enter, finder) in <(String, Future<void> Function(WidgetTester), Finder)>[
    ('bus', (t) async => unawaited(_nav(t).pushNamed('bus')), find.byType(Bus)),
    ('metro', (t) async => unawaited(_nav(t).pushNamed('metro')), find.byType(Metro)),
    ('route planning', (t) async => unawaited(_nav(t).push(MaterialPageRoute<void>(builder: (_) => Scaffold(body: RoutePlanner())))), find.byType(RoutePlanner)),
    ('bus time (live data)', (t) async {
      unawaited(_nav(t).push(MaterialPageRoute<void>(builder: (_) => BusTime(
            routeName: '300', routeID: '300', city: 'Taichung', hasSubRoutes: false,
            data: BusRoute.fromJson({...kBusRoute300, 'HasSubRoutes': false}),
          ))));
    }, find.byType(BusTime)),
    ('youbike (home)', (t) async {
      await t.tap(find.text('YouBike').first, warnIfMissed: false);
    }, find.byType(TaiwanPass)),
  ])
    Scenario('lifecycle: $name survives background → foreground', (tester) async {
      await _run(tester, () async {
        await launchApp(tester);
        await enter(tester);
        await pumpFor(tester, const Duration(seconds: 3));
        expect(finder, findsOneWidget);
        final coordinator = _ctx(tester).read<LifecycleCoordinator>();
        final participants = coordinator.participantCount;
        final before = NetworkLog.length;

        await backgroundAndResume(tester, const Duration(minutes: 2));

        expect(finder, findsOneWidget, reason: 'page still shown after resume');
        expect(coordinator.isInBackground, isFalse);
        expect(coordinator.participantCount, participants, reason: 'no duplicate or lost lifecycle subscriptions');
        expect(find.byType(AppPageLoading), findsNothing, reason: 'loading finished after resume');
        expect(tester.takeException(), isNull);
        if (name.startsWith('bus time')) {
          expect(NetworkLog.length, greaterThan(before), reason: 'stale live data is refetched after 2 min away');
        }
        // 再按一次互動：頁面仍可操作（返回鍵可用）
        await tester.binding.handlePopRoute();
        await pumpFor(tester, const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });
    }),
];

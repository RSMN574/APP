import 'dart:io';

import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/services/nearby_departure_service.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/state/nearby_departures_view_model.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/widgets/nearby_fastest_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

final now = DateTime(2026, 12, 1, 8, 0);

/// 直接回傳預先設定結果的服務（不經過任何資料來源）。
class StubService extends NearbyDepartureService {
  StubService() : super(_NoSources());

  Object? error;
  NearbyDepartures result =
      NearbyDepartures(items: const [], failedModes: const {}, fetchedAt: now);
  int calls = 0;

  @override
  Future<NearbyDepartures> load({
    required double latitude,
    required double longitude,
    required DateTime now,
  }) async {
    calls++;
    if (error != null) throw error!;
    return result;
  }
}

class _NoSources implements NearbyDepartureSources {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

CatchableDeparture item(TransitMode mode, String line, int minutes,
    {DepartureSource source = DepartureSource.live,
    int? delay,
    String head = '板橋'}) {
  const ranker = CatchableRanker();
  final walk = ranker.walkTime(100);
  final at = now.add(Duration(minutes: minutes));
  return CatchableDeparture(
    departure: NextDeparture(
      mode: mode,
      source: source,
      stationId: 'S',
      stationNameZh: '臺北車站',
      stationNameEn: 'Taipei Main Sta.',
      lineId: line,
      lineNameZh: line,
      lineNameEn: line,
      headsignZh: head,
      headsignEn: 'Banqiao',
      departAt: at,
      delayMinutes: delay,
    ),
    distanceMeters: 100,
    walk: walk,
    slack: at.difference(now.add(walk)),
  );
}

void main() {
  late StubService service;
  late NearbyDeparturesViewModel vm;

  setUp(() {
    service = StubService();
    vm = NearbyDeparturesViewModel(service: service, clock: () => now);
  });
  tearDown(() => vm.dispose());

  Future<void> pump(WidgetTester tester, {Locale? locale}) async {
    final home = Scaffold(
        body: NearbyFastestSection(
            viewModel: vm, scrollController: ScrollController()));
    await tester.pumpWidget(locale == null
        ? buildTestApp(home)
        : buildTestApp(home, locale: locale));
    await tester.pump();
  }

  testWidgets('顯示排序後的班次、即時／時刻表標籤、誤點與出發提醒', (tester) async {
    service.result = NearbyDepartures(
      items: [
        item(TransitMode.bus, '307', 5),
        item(TransitMode.tra, '自強 123', 12, delay: 3, head: '高雄'),
        item(TransitMode.thsr, '高鐵 0603', 30,
            source: DepartureSource.scheduled, head: '左營'),
      ],
      failedModes: {TransitMode.metro},
      fetchedAt: now,
    );
    await vm.update(25.04, 121.51);
    await pump(tester);

    expect(find.text('最快能搭上'), findsOneWidget);
    expect(find.text('307  往 板橋'), findsOneWidget);
    expect(find.text('5 分'), findsOneWidget);
    expect(find.text('即時'), findsNWidgets(2));
    expect(find.text('時刻表'), findsOneWidget);
    expect(find.text('誤點 3 分'), findsOneWidget);
    expect(find.text('部分資料暫時無法取得：捷運'), findsOneWidget);
    expect(find.textContaining('分鐘內出發'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('英文介面', (tester) async {
    service.result = NearbyDepartures(
      items: [item(TransitMode.bus, '307', 0)],
      failedModes: const {},
      fetchedAt: now,
    );
    await vm.update(25.04, 121.51);
    await pump(tester, locale: const Locale('en'));
    expect(find.text('Catch next'), findsOneWidget);
    expect(find.text('307  To Banqiao'), findsOneWidget);
    expect(find.text('Due'), findsOneWidget);
  });

  testWidgets('附近沒有能搭上的班次 → 空狀態而非錯誤', (tester) async {
    await vm.update(25.04, 121.51);
    await pump(tester);
    expect(find.textContaining('沒有能搭上的班次'), findsOneWidget);
  });

  testWidgets('載入失敗 → 錯誤畫面與重試；刷新失敗保留舊資料', (tester) async {
    service.error = const HttpException('down');
    await vm.update(25.04, 121.51);
    await pump(tester);
    expect(find.byType(NearbyFastestSection), findsOneWidget);
    expect(vm.state.hasError, isTrue);
    expect(find.text('307  往 板橋'), findsNothing);

    service
      ..error = null
      ..result = NearbyDepartures(
          items: [item(TransitMode.bus, '307', 5)],
          failedModes: const {},
          fetchedAt: now);
    await vm.refresh();
    await tester.pump();
    expect(find.text('307  往 板橋'), findsOneWidget);

    service.error = const HttpException('down again');
    await vm.refresh();
    await tester.pump();
    expect(vm.state.hasError, isTrue);
    expect(find.text('307  往 板橋'), findsOneWidget, reason: '刷新失敗仍顯示上次資料');
  });

  testWidgets('座標無效 → 提示需要定位，不呼叫服務', (tester) async {
    await vm.update(0, 0);
    await pump(tester);
    expect(service.calls, 0);
    expect(find.text('需要定位才能找出最快能搭上的車'), findsOneWidget);
  });
}

import 'dart:io';

import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/core/widgets/favorite_station_button.dart';
import 'package:com.rsmn574.app/features/nearby_stations/data/widgets/nearby_hsr_section.dart';
import 'package:com.rsmn574.app/features/railway/data/pages/hsr_station_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/temp_favorites_db.dart';
import '../../helpers/test_app.dart';

final now = DateTime(2026, 12, 2, 19, 0);

NextDeparture train(String no, int minutes, int direction, String ending) =>
    NextDeparture(
      mode: TransitMode.thsr,
      source: DepartureSource.scheduled,
      stationId: '1040',
      stationNameZh: '台中',
      stationNameEn: 'Taichung',
      lineId: no,
      lineNameZh: '高鐵 $no',
      lineNameEn: 'THSR $no',
      headsignZh: ending,
      headsignEn: ending,
      direction: direction,
      departAt: now.add(Duration(minutes: minutes)),
    );

void main() {
  useTempFavoritesDb();

  Future<void> pumpPage(WidgetTester tester, HsrStationDeparturesLoader loader,
      {Locale? locale}) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(buildTestApp(
        HsrStationPage(
          key: UniqueKey(),
          stationId: '1040',
          stationName: '台中',
          stationNameEn: 'Taichung',
          loader: loader,
          clock: () => now,
        ),
        locale: locale ?? const Locale('zh', 'TW'),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
  }

  testWidgets('列出今天接下來的班次：時間、車次、方向、終點、幾分後；標題列可收藏', (tester) async {
    await pumpPage(
        tester,
        (id, _) async => [
              train('803', 7, 0, '左營'),
              train('1520', 25, 1, '南港'),
            ]);
    expect(find.text('高鐵台中站'), findsOneWidget);
    expect(find.text('車次 803 · 南下 · 往 左營'), findsOneWidget);
    expect(find.text('車次 1520 · 北上 · 往 南港'), findsOneWidget);
    expect(find.text('7 分'), findsOneWidget);
    expect(find.byType(FavoriteStationButton), findsOneWidget);
  });

  testWidgets('今天已無班次 → 空狀態；失敗 → 錯誤與重試', (tester) async {
    await pumpPage(tester, (_, __) async => const []);
    expect(find.text('今天這一站已經沒有班次了'), findsOneWidget);

    var calls = 0;
    await pumpPage(tester, (_, __) async {
      calls++;
      throw const HttpException('TDX THSR station timetable error: 500');
    });
    expect(find.byType(AppErrorView), findsOneWidget);
    expect(calls, 1);
  });

  testWidgets('附近高鐵分頁：卡片顯示站名與距離、有收藏按鈕；沒有站時顯示提示', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(buildTestApp(Scaffold(
        body: NearbyHsrList(
          stations: Future.value([
            {
              'StationID': '1040',
              'StationName': {'Zh_tw': '台中', 'En': 'Taichung'},
              'distance': 2.4,
            },
          ]),
          onRetry: () {},
        ),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    expect(find.text('台中'), findsOneWidget);
    expect(find.byType(FavoriteStationButton), findsOneWidget);

    await tester.pumpWidget(buildTestApp(Scaffold(
      body: NearbyHsrList(stations: Future.value(const []), onRetry: () {}),
    )));
    await tester.pump();
    expect(find.text('附近 60 公里內沒有高鐵站'), findsOneWidget);
  });
}

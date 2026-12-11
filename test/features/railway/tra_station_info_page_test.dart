// 臺鐵車站頁「主頁」分頁（車站資訊）：使用者回報顯示「未知車站」。
//
// 根因：後端 `/api/rail/tra/stations/:id/facility` 的 facility 列是 TDX v3 的巢狀形狀
// （StationName 物件、FacilityMapURLs／Elevators 陣列），頁面卻讀舊 MySQL 攤平欄位
// （StationNameZh_tw、FacilityMapURLs0MapURL），名稱永遠取不到 → 落到「未知車站」。
// fixtures 已改成正式後端（2026-12-09 實測）的形狀。
import 'dart:io';

import 'package:com.rsmn574.app/core/network/backend_client.dart';
import 'package:com.rsmn574.app/features/railway/data/pages/train_page.dart';
import 'package:com.rsmn574.app/features/railway/data/state/railway_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/temp_favorites_db.dart';
import '../../helpers/test_app.dart';
import '../../interaction/support/fixture_http_client.dart';
import '../../interaction/support/network_isolation.dart';

void main() {
  useTempFavoritesDb();

  setUp(() {
    BackendClient.debugReplaceInstance(BackendClient(
        clientFactory: buildFixtureClient, baseUrl: 'https://backend.test'));
    // 頁首圖與平面圖（Image.network）走 dart:io，由 fixtures 回透明圖。
    HttpOverrides.global = FixtureHttpOverrides(respondFromFixtures);
  });
  tearDown(() {
    BackendClient.debugReplaceInstance(null);
    HttpOverrides.global = null;
    NetworkLog.serverError = false;
  });

  Future<void> pumpStation(WidgetTester tester, String stationId,
      {Locale locale = zhTW}) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ChangeNotifierProvider(
        create: (_) => RailwayProvider(),
        child: buildTestApp(
          StationPage(
            stationName: '臺北',
            stationNameEn: 'Taipei',
            stationID: stationId,
            datetime: DateTime(2026, 12, 9, 8),
          ),
          locale: locale,
        ),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
  }

  testWidgets('正式後端形狀：顯示站名、平面圖與電梯資訊，不顯示「未知車站」', (tester) async {
    await pumpStation(tester, '1000');

    expect(find.text('未知車站'), findsNothing);
    // 頁首卡片的站名（AppBar 另有「臺北車站」）。
    expect(find.text('臺北'), findsOneWidget);
    expect(find.text('地下3樓平面圖'), findsOneWidget);
    expect(find.text('電梯資訊：8 車 (往 1F 大廳)'), findsOneWidget);
  });

  testWidgets('英文語系取 En 站名', (tester) async {
    await pumpStation(tester, '1000', locale: en);
    expect(find.text('Taipei'), findsWidgets);
    expect(find.text('Unknown station'), findsNothing);
  });

  testWidgets('查無此站 → 空狀態，不是「未知車站」也不崩潰', (tester) async {
    await pumpStation(tester, '9999');
    expect(find.text('暫無車站資訊'), findsOneWidget);
    expect(find.text('未知車站'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('載入失敗 → 錯誤畫面，不以「未知車站」掩蓋', (tester) async {
    NetworkLog.serverError = true;
    await pumpStation(tester, '1000');
    expect(find.text('載入失敗'), findsOneWidget);
    expect(find.text('未知車站'), findsNothing);
    expect(find.text('暫無車站資訊'), findsNothing);
  });
}

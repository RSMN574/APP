import 'dart:async';

import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/features/bus/data/model/bus_fare_summary.dart';
import 'package:com.rsmn574.app/features/bus/data/widgets/bus_fare_info_view.dart';
import 'package:com.rsmn574.app/features/youbike/data/services/nearby_bike_service.dart';
import 'package:com.rsmn574.app/features/youbike/data/widgets/nearby_bike_transfers.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';
import 'package:com.rsmn574.app/models/bike.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// 第三十四批：票價說明隨城市、公車站旁 YouBike 轉乘的畫面。
void main() {
  final zh = lookupAppLocalizations(const Locale('zh'));

  Widget host(Widget child) =>
      buildTestApp(Scaffold(body: SingleChildScrollView(child: child)));

  group('BusFareInfoView', () {
    testWidgets('未選縣市只提示選擇，不發請求', (tester) async {
      var calls = 0;
      await tester.pumpWidget(host(BusFareInfoView(
        city: 'all',
        cityLabel: '全部',
        loader: (_) async {
          calls++;
          return BusFareSummary.unavailable;
        },
      )));
      await tester.pumpAndSettle();
      expect(find.text(zh.busFareSelectCity), findsOneWidget);
      expect(calls, 0);
    });

    testWidgets('切換縣市重新載入，顯示該縣市的一段票', (tester) async {
      final asked = <String>[];
      Future<BusFareSummary> loader(String city) async {
        asked.add(city);
        return BusFareSummary(
          routeCount: 10,
          pricing: const {BusFarePricing.section: 10},
          freeRoutes: 0,
          cashAdult: city == 'Hsinchu' ? 15 : 20,
          eTicketAdult: city == 'Hsinchu' ? 15 : 20,
        );
      }

      await tester.pumpWidget(host(
          BusFareInfoView(city: 'Hsinchu', cityLabel: '新竹市', loader: loader)));
      await tester.pumpAndSettle();
      expect(find.text(zh.busFareYuan(15)), findsWidgets);

      await tester.pumpWidget(host(BusFareInfoView(
          city: 'ChanghuaCounty', cityLabel: '彰化縣', loader: loader)));
      await tester.pumpAndSettle();
      expect(asked, ['Hsinchu', 'ChanghuaCounty']);
      expect(find.text(zh.busFareYuan(20)), findsWidgets);
      expect(find.text(zh.busFareYuan(15)), findsNothing);
    });

    testWidgets('載入失敗顯示可重試的錯誤，不顯示成「沒有資料」', (tester) async {
      var fail = true;
      await tester.pumpWidget(host(BusFareInfoView(
        city: 'Taipei',
        cityLabel: '臺北市',
        loader: (_) async {
          if (fail) throw Exception('offline');
          return const BusFareSummary(
              routeCount: 1,
              pricing: {BusFarePricing.section: 1},
              freeRoutes: 0,
              cashAdult: 15);
        },
      )));
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.text(zh.busFareNoData('臺北市')), findsNothing);

      fail = false;
      await tester.tap(find
          .byWidgetPredicate((w) => w is ButtonStyleButton || w is IconButton)
          .first);
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.text(zh.busFareYuan(15)), findsWidgets);
    });

    testWidgets('公路客運顯示靜態說明', (tester) async {
      await tester.pumpWidget(host(BusFareInfoView(
        city: 'InterCity',
        cityLabel: '公路客運',
        loader: (_) => Completer<BusFareSummary>().future,
      )));
      await tester.pumpAndSettle();
      expect(find.text(zh.busFareInterCityBody), findsOneWidget);
    });
  });

  group('NearbyBikeTransfers', () {
    NearbyBike bike(String name, int rent) => NearbyBike(
          station: YouBikeStation.fromJson({
            'StationUID': 'TPE$name',
            'StationID': name,
            'AuthorityID': 'TPE',
            'StationName': {'Zh_tw': 'YouBike2.0_$name', 'En': name},
            'StationPosition': {'PositionLat': 25.04, 'PositionLon': 121.51},
          }),
          availability: null,
          distanceMeters: 120,
        );

    testWidgets('附近沒有站顯示半徑說明', (tester) async {
      await tester.pumpWidget(host(NearbyBikeTransfers(
          lat: 25.04, lng: 121.51, loader: (a, b) async => const [])));
      await tester.pumpAndSettle();
      expect(find.text(zh.transferNoBikeNearby(300)), findsOneWidget);
    });

    testWidgets('有站時列出卡片；失敗時顯示錯誤', (tester) async {
      await tester.pumpWidget(host(NearbyBikeTransfers(
          lat: 25.04,
          lng: 121.51,
          loader: (a, b) async => [bike('A', 3), bike('B', 0)])));
      await tester.pumpAndSettle();
      expect(find.byType(NearbyBikeCard), findsNWidgets(2));

      await tester.pumpWidget(host(NearbyBikeTransfers(
          key: const ValueKey('fail'),
          lat: 25.04,
          lng: 121.51,
          loader: (a, b) async => throw Exception('offline'))));
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorView), findsOneWidget);
    });

    testWidgets('站牌頁轉乘列：沒有車站時整列隱藏', (tester) async {
      await tester.pumpWidget(host(NearbyBikeTransferBar(
          lat: 25.04, lng: 121.51, loader: (a, b) async => const [])));
      await tester.pumpAndSettle();
      expect(find.text(zh.transferNearbyTitle), findsNothing);
    });
  });
}

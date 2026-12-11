import 'package:com.rsmn574.app/const/regular_class.dart';
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/core/widgets/map/app_map_view.dart';
import 'package:com.rsmn574.app/core/widgets/map/marker_clusterer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import '../../helpers/test_app.dart';
import '../../interaction/support/fake_map_platform.dart';

const _taichung = LatLng(24.1618, 120.6469);

Marker _m(String id, double lat, double lng) =>
    Marker(markerId: MarkerId(id), position: LatLng(lat, lng));

Widget _host(Widget child,
        {LocationProvider? location, ThemeMode theme = ThemeMode.light}) =>
    ChangeNotifierProvider<LocationProvider>.value(
      value: location ?? LocationProvider(),
      child: buildTestApp(Scaffold(body: child), themeMode: theme),
    );

void main() {
  group('clusterMarkers', () {
    final dense = [
      for (var i = 0; i < 30; i++)
        _m('s$i', 24.16 + i * 0.0001, 120.64 + i * 0.0001)
    ];

    test('低縮放把鄰近的點聚成一群，高縮放全部分開', () {
      final low = clusterMarkers(dense, zoom: 12);
      expect(low, hasLength(1));
      expect(low.single.members, hasLength(30));
      final high = clusterMarkers(dense, zoom: 17);
      expect(high.every((c) => c.isSingle), isTrue);
      expect(high, hasLength(30));
    });

    test('只保留可見範圍（含外擴）內的點', () {
      final far = _m('far', 25.03, 121.56);
      final out = clusterMarkers([...dense, far],
          zoom: 17,
          visible: LatLngBounds(
              southwest: const LatLng(24.15, 120.63),
              northeast: const LatLng(24.17, 120.65)));
      expect(out.map((c) => c.members.single.markerId.value),
          isNot(contains('far')));
    });

    test('聚合 id 依成員穩定、標籤分級', () {
      final a = clusterMarkers(dense, zoom: 12).single.id;
      final b = clusterMarkers(dense.reversed, zoom: 12).single.id;
      expect(a, b);
      expect(clusterLabel(7), '7');
      expect(clusterLabel(42), '10+');
      expect(clusterLabel(1234), '1000+');
    });
  });

  group('AppMapView（台灣通地圖 SDK）', () {
    late FakeMapWebViewPlatform fake;
    setUp(() {
      fake = FakeMapWebViewPlatform.instance..reset();
      WebViewPlatform.instance = fake;
    });

    testWidgets('載入 bus-planner 的地圖頁並送出 Marker；深色主題用深色地圖', (tester) async {
      await tester.pumpWidget(_host(
        AppMapView(
          initialCameraPosition:
              const CameraPosition(target: _taichung, zoom: 15),
          markers: {_m('a', 24.16, 120.64)},
        ),
        theme: ThemeMode.dark,
      ));
      await tester.pumpAndSettle();
      final page = fake.last!;
      expect(page.url!.path, endsWith('/bus-planner/sdk/v1/embed.html'));
      expect(page.theme, 'dark');
      expect(page.markers.keys, ['a']);
    });

    testWidgets('就地修改同一個 Set 也會同步到地圖頁', (tester) async {
      final lines = <Polyline>{};
      late StateSetter rebuild;
      await tester.pumpWidget(_host(StatefulBuilder(builder: (context, set) {
        rebuild = set;
        return AppMapView(
          initialCameraPosition:
              const CameraPosition(target: _taichung, zoom: 15),
          polylines: lines,
        );
      })));
      await tester.pumpAndSettle();
      expect(fake.last!.polylines, isEmpty);
      rebuild(() => lines.add(
          const Polyline(polylineId: PolylineId('r'), points: [_taichung])));
      await tester.pumpAndSettle();
      expect(fake.last!.polylines.keys, ['r']);
    });

    testWidgets('目前位置由 LocationProvider 傳給地圖頁（藍點）', (tester) async {
      final loc = LocationProvider()..setLocation(24.15, 120.66);
      await tester.pumpWidget(_host(
        const AppMapView(
            initialCameraPosition: CameraPosition(target: _taichung, zoom: 15)),
        location: loc,
      ));
      await tester.pumpAndSettle();
      expect(fake.last!.myLocation, containsPair('lat', 24.15));
      loc.setLocation(24.2, 120.7);
      await tester.pumpAndSettle();
      expect(fake.last!.myLocation, containsPair('lat', 24.2));
    });

    testWidgets('地圖頁載入失敗顯示 AppErrorView，重試後重新載入', (tester) async {
      fake.failNextLoad = true;
      await tester.pumpWidget(_host(
        const AppMapView(
            initialCameraPosition: CameraPosition(target: _taichung, zoom: 15)),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorView), findsOneWidget);
      await tester.tap(find.byWidgetPredicate((w) => w is FilledButton).first);
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorView), findsNothing);
      expect(fake.last!.ready, isTrue);
    });

    testWidgets('右下角顯示 OSM 版權標示；載入失敗或關閉時不顯示', (tester) async {
      await tester.pumpWidget(_host(
        const AppMapView(
            initialCameraPosition: CameraPosition(target: _taichung, zoom: 15)),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(MapAttribution), findsOneWidget);
      expect(find.textContaining('OpenStreetMap'), findsOneWidget);

      await tester.pumpWidget(_host(
        const AppMapView(
            initialCameraPosition: CameraPosition(target: _taichung, zoom: 15),
            showAttribution: false),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(MapAttribution), findsNothing);

      fake.failNextLoad = true;
      await tester.pumpWidget(_host(const SizedBox()));
      await tester.pumpWidget(_host(
        const AppMapView(
            initialCameraPosition: CameraPosition(target: _taichung, zoom: 15)),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.byType(MapAttribution), findsNothing);
    });

    testWidgets('OSM 標示避開手勢列；頁面中間的地圖卡片不額外內縮', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(bottom: 34 * 3);
      tester.view.viewPadding = const FakeViewPadding(bottom: 34 * 3);
      addTearDown(tester.view.reset);
      const screenH = 780.0;
      Rect link() => tester.getRect(find.descendant(
          of: find.byType(MapAttribution), matching: find.byType(InkWell)));

      await tester.pumpWidget(_host(const AppMapView(
          initialCameraPosition: CameraPosition(target: _taichung, zoom: 15))));
      await tester.pumpAndSettle();
      expect(link().bottom, lessThanOrEqualTo(screenH - 34));

      await tester.pumpWidget(_host(const Column(children: [
        SizedBox(
          height: 200,
          child: AppMapView(
              initialCameraPosition:
                  CameraPosition(target: _taichung, zoom: 15)),
        ),
      ])));
      await tester.pumpAndSettle();
      final mapBottom = tester.getRect(find.byType(AppMapView)).bottom;
      expect(link().bottom, closeTo(mapBottom, 0.5));
    });

    testWidgets('地圖頁內的外部連結不會讓地圖離開', (tester) async {
      await tester.pumpWidget(_host(
        const AppMapView(
            initialCameraPosition: CameraPosition(target: _taichung, zoom: 15)),
      ));
      await tester.pumpAndSettle();
      final decision =
          await fake.last!.clickLink('https://www.openstreetmap.org/copyright');
      expect(decision, NavigationDecision.prevent);
    });

    testWidgets('聚合點：低縮放顯示一個聚合 Marker，點擊後放大', (tester) async {
      await tester.pumpWidget(_host(AppMapView(
        initialCameraPosition:
            const CameraPosition(target: _taichung, zoom: 12),
        clusteredMarkers: {
          for (var i = 0; i < 20; i++) _m('b$i', 24.1618 + i * 0.0001, 120.6469)
        },
      )));
      await tester.pumpAndSettle();
      final page = fake.last!;
      expect(page.markers.keys.where((k) => k.startsWith('cluster:')),
          hasLength(1));
      page.tapMarker(page.markers.keys.first);
      await tester.pumpAndSettle();
      expect(page.zoom, 14);
    });

    testWidgets('地圖關閉後的相機操作不會變成未處理錯誤', (tester) async {
      TaiwantongMapController? controller;
      await tester.pumpWidget(_host(AppMapView(
        initialCameraPosition:
            const CameraPosition(target: _taichung, zoom: 15),
        onMapCreated: (c) => controller = c,
      )));
      await tester.pumpAndSettle();
      expect(controller, isNotNull);
      await tester.pumpWidget(_host(const SizedBox()));
      await controller!.tryAnimateCamera(CameraUpdate.zoomIn());
      expect(await controller!.tryGetZoomLevel(fallback: 9), 9);
      await expectLater(
          controller!.getZoomLevel(), throwsA(isA<MapBridgeException>()));
    });
  });
}

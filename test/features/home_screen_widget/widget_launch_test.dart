import 'dart:async';

import 'package:com.rsmn574.app/features/home_screen_widget/data/model/widget_launch_link.dart';
import 'package:com.rsmn574.app/features/home_screen_widget/data/services/widget_launch_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WidgetLaunchLink', () {
    test('各種連結來回轉換（含中文站名）', () {
      const links = <WidgetLaunchLink>[
        BusStopLink(stopName: '臺中二中', city: 'Taichung'),
        MetroStationLink(groupId: 'TRTC:BL12'),
        TraStationLink(stationId: '1000', stationName: '臺北'),
        TraStationLink(
            stationId: '3300', stationName: '臺中', stationNameEn: 'Taichung'),
        HsrStationLink(
            stationId: '1040', stationName: '台中', stationNameEn: 'Taichung'),
        NearbyLink(),
      ];
      for (final link in links) {
        expect(
            WidgetLaunchLink.parse(Uri.parse(link.toUri().toString())), link);
      }
    });

    test('無法辨識的連結 → null（只開 App 不導頁）', () {
      for (final raw in [
        'taiwantransit://widget/favorite-stops',
        'taiwantransit://widget/favorite-stops/refresh',
        'taiwantransit://widget/bus-stop?name=臺中二中',
        'taiwantransit://widget/hsr-station?name=台中',
        'https://widget/bus-stop?name=a&city=b',
        'taiwantransit://other/nearby',
      ]) {
        expect(WidgetLaunchLink.parse(Uri.parse(raw)), isNull, reason: raw);
      }
      expect(WidgetLaunchLink.parse(null), isNull);
    });
  });

  group('WidgetLaunchRouter', () {
    test('冷啟動連結等首頁可互動後才導頁；之後的點擊也會導頁', () async {
      final ready = Completer<void>();
      final clicks = StreamController<Uri?>();
      final opened = <WidgetLaunchLink>[];
      final router = WidgetLaunchRouter(
        ready: ready.future,
        open: opened.add,
        clicks: clicks.stream,
        initialLink: () async =>
            const BusStopLink(stopName: '臺中二中', city: 'Taichung').toUri(),
      );

      final started = router.start();
      await Future<void>.delayed(Duration.zero);
      expect(opened, isEmpty, reason: '首頁尚未可互動');

      ready.complete();
      await started;
      expect(opened, [const BusStopLink(stopName: '臺中二中', city: 'Taichung')]);

      clicks.add(const NearbyLink().toUri());
      clicks.add(Uri.parse('taiwantransit://widget/favorite-stops/refresh'));
      await Future<void>.delayed(Duration.zero);
      expect(opened.last, const NearbyLink());
      expect(opened, hasLength(2));

      router.dispose();
      await clicks.close();
    });

    test('沒有冷啟動連結 → 不導頁', () async {
      final opened = <WidgetLaunchLink>[];
      final router = WidgetLaunchRouter(
        ready: Future.value(),
        open: opened.add,
        clicks: const Stream.empty(),
        initialLink: () async => null,
      );
      await router.start();
      expect(opened, isEmpty);
      router.dispose();
    });
  });
}

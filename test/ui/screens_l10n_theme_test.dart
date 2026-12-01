import 'package:com.rsmn574.app/features/bus/data/pages/route_planning_page.dart';
import 'package:com.rsmn574.app/features/home/data/widgets/transport_grid.dart';
import 'package:com.rsmn574.app/features/settings/data/widgets/app_update_section.dart';
import 'package:com.rsmn574.app/features/transit_alerts/data/services/transit_alert_adapters.dart';
import 'package:com.rsmn574.app/features/transit_alerts/data/repositories/transit_alert_repository.dart';
import 'package:com.rsmn574.app/features/transit_alerts/data/model/transit_alert.dart';
import 'package:com.rsmn574.app/features/transit_alerts/data/state/transit_alert_provider.dart';
import 'package:com.rsmn574.app/features/transit_alerts/data/widgets/transit_alert_center.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/test_app.dart';

class _FakeAdapter implements TransitAlertAdapter {
  _FakeAdapter(this.alerts);
  final List<TransitAlert> alerts;
  @override
  String get sourceName => 'test';
  @override
  Future<List<TransitAlert>> fetchAlerts() async => alerts;
}

TransitAlert _alert() => TransitAlert(
      id: 'a1',
      title: '臺中捷運綠線 文心森林公園站 電扶梯維修',
      description: '施工期間請改搭電梯。',
      transportType: TransportType.metro,
      alertType: AlertType.facilityNotice,
      severity: AlertSeverity.moderate,
      affectedRoutes: const ['綠線'],
      affectedStops: const ['文心森林公園'],
      location: '臺中市',
      startTime: DateTime.utc(2026, 11, 20, 0, 30),
      endTime: null,
      publishedAt: DateTime.utc(2026, 11, 20, 0, 30),
      updatedAt: DateTime.utc(2026, 11, 20, 0, 30),
      source: 'test',
      sourceUrl: null,
      status: AlertStatus.active,
    );

/// 每個畫面都在「繁中/英文 × 淺色/深色」、窄螢幕 360dp、字級 1.3 下檢查不溢出。
Future<void> pumpMatrix(
  WidgetTester tester,
  Widget Function() build,
  void Function(Locale locale, ThemeMode mode) verify,
) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  for (final locale in const [zhTW, en]) {
    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      await tester.pumpWidget(MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 780),
          textScaler: TextScaler.linear(1.3),
        ),
        child: buildTestApp(build(), locale: locale, themeMode: mode),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$locale / $mode');
      verify(locale, mode);
    }
  }
}

void main() {
  testWidgets('首頁交通入口（TransportGrid）', (tester) async {
    await pumpMatrix(
      tester,
      () => Scaffold(body: TransportGrid(onClick: (_) {})),
      (locale, _) {
        if (locale == en) {
          expect(find.textContaining('航空'), findsNothing);
        }
      },
    );
  });

  testWidgets('交通公告中心（深淺色、中英文）', (tester) async {
    await pumpMatrix(
      tester,
      () => ChangeNotifierProvider(
        create: (_) => TransitAlertProvider(
          repository: TransitAlertRepository(adapters: [
            _FakeAdapter([_alert()])
          ]),
        ),
        child: const Scaffold(
          body: SingleChildScrollView(child: TransitAlertCenter()),
        ),
      ),
      (locale, _) {
        expect(
          find.text(locale == en ? 'Transit Alerts' : '交通公告中心'),
          findsOneWidget,
        );
      },
    );
  });

  testWidgets('路線規劃：站點選擇對話框', (tester) async {
    await pumpMatrix(
      tester,
      () => const Scaffold(
        body: StationPickerDialog(stations: [
          {
            'StopName': {'Zh_tw': '臺中車站', 'En': 'Taichung Station'},
            'StopSequence': 1,
          },
        ]),
      ),
      (locale, _) {
        expect(
            find.text(locale == en ? 'Select a stop' : '選擇站點'), findsOneWidget);
      },
    );
  });

  testWidgets('設定頁：版本更新區塊', (tester) async {
    await pumpMatrix(
      tester,
      () => const Scaffold(
        body: Padding(
          padding: EdgeInsets.all(16),
          child: AppUpdateSection(),
        ),
      ),
      (locale, _) {
        expect(
            find.text(locale == en ? 'App updates' : '版本更新'), findsOneWidget);
      },
    );
  });
}

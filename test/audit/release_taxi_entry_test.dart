// AUD-15（2026-12-11 Release 實機複驗）：計程車頁在上架版顯示
// 「--dart-define=UBER_CLIENT_ID」開發者說明與「需先完成 Uber API 核准」，
// 且未設定 Client ID 時叫車連結無法建立、整頁不能用。
// 修正：未設定時首頁不顯示「計程車」入口；開發者說明只在 Debug 顯示。
import 'package:com.rsmn574.app/features/home/data/widgets/transport_grid.dart';
import 'package:com.rsmn574.app/features/taxi/data/pages/taxi_page.dart';
import 'package:com.rsmn574.app/features/taxi/data/services/uber_ride_link_service.dart';
import 'package:com.rsmn574.app/features/taxi/data/state/taxi_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/test_app.dart';

void main() {
  Future<void> pumpGrid(WidgetTester tester, bool? taxiAvailable) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTestApp(Scaffold(
        body: TransportGrid(onClick: (_) {}, taxiAvailable: taxiAvailable))));
    await tester.pumpAndSettle();
  }

  testWidgets('taxi entry is hidden when Uber is not configured',
      (tester) async {
    await pumpGrid(tester, false);
    expect(find.text('計程車'), findsNothing);
    expect(find.text('客運'), findsOneWidget, reason: 'next item moves up');
  });

  testWidgets('taxi entry is shown when Uber is configured', (tester) async {
    await pumpGrid(tester, true);
    expect(find.text('計程車'), findsOneWidget);
  });

  testWidgets('default follows the build: no UBER_CLIENT_ID in tests',
      (tester) async {
    expect(UberRideLinkService().isConfigured, isFalse);
    await pumpGrid(tester, null);
    expect(find.text('計程車'), findsNothing);
  });

  Future<void> pumpTaxi(WidgetTester tester,
      {required String clientId, required bool showDeveloperNotes}) async {
    await tester.pumpWidget(buildTestApp(ChangeNotifierProvider(
      create: (_) => TaxiProvider(
          rideLinkService: UberRideLinkService(clientId: clientId)),
      child: TaxiPage(showDeveloperNotes: showDeveloperNotes),
    )));
    await tester.pumpAndSettle();
  }

  bool devTextShown() => find
      .textContaining('dart-define', findRichText: true)
      .evaluate()
      .isNotEmpty;

  testWidgets('release taxi page has no developer or "pending API" copy',
      (tester) async {
    await pumpTaxi(tester, clientId: '', showDeveloperNotes: false);
    expect(devTextShown(), isFalse);
    expect(find.textContaining('Uber API'), findsNothing);
    expect(find.textContaining('開啟 Uber App'), findsOneWidget);
  });

  testWidgets('debug build still explains the missing client ID',
      (tester) async {
    await pumpTaxi(tester, clientId: '', showDeveloperNotes: true);
    expect(devTextShown(), isTrue);
  });

  testWidgets('configured build never shows the developer note',
      (tester) async {
    await pumpTaxi(tester, clientId: 'abc', showDeveloperNotes: true);
    expect(devTextShown(), isFalse);
  });
}

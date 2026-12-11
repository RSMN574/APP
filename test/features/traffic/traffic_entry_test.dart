// 第四十二批：行車資訊頁（route 'traffic'）自 2026-10 起沒有任何 UI 入口，
// 新增的路段車速、事件地圖、資訊看板使用者無法到達。首頁入口第二頁加回「高速公路」。
import 'package:com.rsmn574.app/features/home/data/widgets/transport_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('home grid has a 高速公路 entry that opens the traffic route',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // 格子自己 pushNamed；用內層 Navigator 記下被推的路由名稱。
    final pushed = <String?>[];
    await tester.pumpWidget(buildTestApp(Navigator(
      onGenerateRoute: (settings) {
        if (settings.name != Navigator.defaultRouteName) {
          pushed.add(settings.name);
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => Scaffold(
              body: TransportGrid(onClick: (_) {}, taxiAvailable: false)),
        );
      },
    )));
    await tester.pumpAndSettle();

    // 8 個一頁，高速公路排在第二頁。
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('高速公路'), findsOneWidget);

    await tester.tap(find.text('高速公路'));
    await tester.pump();
    expect(pushed, ['traffic']);
  });
}

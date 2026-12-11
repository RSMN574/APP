// Final Release Audit：Flutter 3.35 起有 action 的 SnackBar 預設不會自動消失，
// 實機上「解鎖成就：初來乍到」一路蓋在各頁底部好幾分鐘。showAppSnackBar 應到時關閉；
// 只有螢幕閱讀器開啟（accessibleNavigation）時保留。
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app({bool accessible = false}) => MaterialApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data:
              MediaQuery.of(context).copyWith(accessibleNavigation: accessible),
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showAppSnackBar(context,
                    message: 'unlocked', actionLabel: 'view', onAction: () {}),
                child: const Text('show'),
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('snackbar with an action closes after its duration',
      (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    expect(find.text('unlocked'), findsOneWidget);
    await tester.pump(AppMotion.snackBar + const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('unlocked'), findsNothing);
  });

  testWidgets('screen reader users keep the action snackbar', (tester) async {
    await tester.pumpWidget(_app(accessible: true));
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    await tester.pump(AppMotion.snackBar + const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('unlocked'), findsOneWidget);
  });
}

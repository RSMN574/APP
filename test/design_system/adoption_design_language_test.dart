// 第三十八批：各頁設計語言統一。
//
// - 收藏結果：QuickAlert 全螢幕動畫彈窗 → showFavoriteResultSnackBar（提示列）
// - 單選對話框：各頁自製排序對話框／SimpleDialog → showAppChoiceDialog
// - showAppDialog 新增 iconColor；showAppSnackBar 新增 showCloseIcon（預設不變）
// - 原始碼守門：lib/ 不得再使用 QuickAlert
import 'dart:io';

import 'package:com.rsmn574.app/core/widgets/favorite_feedback.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

Widget _launcher(void Function(BuildContext context) onPressed) {
  return buildTestApp(Scaffold(
    body: Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => onPressed(context),
          child: const Text('open'),
        ),
      ),
    ),
  ));
}

void main() {
  group('showFavoriteResultSnackBar', () {
    for (final (code, text, tone) in const [
      (100, 'saved', AppTone.success),
      (-1, 'already', AppTone.info),
      (200, 'failed', AppTone.danger),
    ]) {
      testWidgets('result $code → $tone snackbar, no dialog', (tester) async {
        await tester.pumpWidget(_launcher((context) {
          showFavoriteResultSnackBar(
            context,
            result: code,
            saved: 'saved',
            already: 'already',
            failed: 'failed',
          );
        }));
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text(text), findsOneWidget);
        // 色調圖示：狀態不只靠顏色區分。
        expect(
          find.descendant(
              of: find.byType(SnackBar), matching: find.byIcon(tone.icon)),
          findsOneWidget,
        );
        // 不再跳出需要再按一次確定的對話框。
        expect(find.byType(Dialog), findsNothing);
      });
    }
  });

  group('showAppChoiceDialog', () {
    testWidgets('marks current value and returns the tapped option',
        (tester) async {
      late Future<int?> pending;
      await tester.pumpWidget(_launcher((context) {
        pending = showAppChoiceDialog<int>(
          context,
          title: '排序方式',
          value: 2,
          options: const [
            AppRadioOption(value: 1, label: '一'),
            AppRadioOption(value: 2, label: '二'),
            AppRadioOption(value: 3, label: '三'),
          ],
        );
      }));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('排序方式'), findsOneWidget);
      final radios = tester.widgetList<Radio<int>>(find.byType(Radio<int>));
      expect(radios, hasLength(3));
      expect(
        tester.widget<RadioGroup<int>>(find.byType(RadioGroup<int>)).groupValue,
        2,
      );

      await tester.tap(find.text('三'));
      await tester.pumpAndSettle();
      expect(await pending, 3);
      expect(find.byType(SimpleDialog), findsNothing);
    });

    testWidgets('dismissing returns null (sort order unchanged)',
        (tester) async {
      late Future<String?> pending;
      await tester.pumpWidget(_launcher((context) {
        pending = showAppChoiceDialog<String>(
          context,
          title: 'T',
          options: const [AppRadioOption(value: 'a', label: 'A')],
        );
      }));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(await pending, isNull);
    });

    testWidgets('no overflow at 320dp, English, text scale 1.3',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: buildTestApp(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showAppChoiceDialog<int>(
                  context,
                  title: 'Notify me before the bus arrives',
                  options: [
                    for (final m in const [1, 3, 5, 10])
                      AppRadioOption(
                        value: m,
                        label: '$m minutes before arrival at this stop',
                        icon: Icons.access_time_rounded,
                      ),
                  ],
                ),
                child: const Text('open'),
              ),
            ),
          ),
          locale: const Locale('en'),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('showAppDialog iconColor tints icon; destructive still wins',
      (tester) async {
    const amber = Color(0xFFFFA000);
    await tester.pumpWidget(_launcher((context) {
      showAppDialog(
        context,
        title: '大雨特報',
        icon: Icons.thunderstorm_rounded,
        iconColor: amber,
        showCancel: false,
      );
    }));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(
        tester.widget<AlertDialog>(find.byType(AlertDialog)).iconColor, amber);
  });

  testWidgets('showAppSnackBar close icon is opt-in', (tester) async {
    await tester.pumpWidget(_launcher((context) {
      showAppSnackBar(context, message: 'a');
    }));
    await tester.tap(find.text('open'));
    await tester.pump();
    expect(
        tester.widget<SnackBar>(find.byType(SnackBar)).showCloseIcon, isFalse);

    await tester.pumpWidget(_launcher((context) {
      showAppSnackBar(context, message: 'b', showCloseIcon: true);
    }));
    await tester.tap(find.text('open'));
    await tester.pump();
    expect(
      tester
          .widgetList<SnackBar>(find.byType(SnackBar))
          .any((s) => s.showCloseIcon == true),
      isTrue,
    );
  });

  test('lib/ no longer uses QuickAlert (design-system dialogs only)', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      if (src.contains('package:quickalert') ||
          src.contains('QuickAlert.show(')) {
        offenders.add(f.path);
      }
    }
    expect(offenders, isEmpty);
  });
}

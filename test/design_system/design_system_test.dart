import 'dart:io';

import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/design_system/gallery/design_system_gallery.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

Widget _host(Widget child,
        {ThemeMode mode = ThemeMode.light, bool reduceMotion = false}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child:
          buildTestApp(Scaffold(body: Center(child: child)), themeMode: mode),
    );

void main() {
  group('AppTone', () {
    for (final (name, colors) in [
      ('light', AppColors.light),
      ('dark', AppColors.dark)
    ]) {
      test('$name: foreground on container ≥ 4.5:1 for every tone', () {
        for (final tone in AppTone.values) {
          final t = tone.resolveWith(colors);
          expect(
              _contrast(t.foreground, t.container), greaterThanOrEqualTo(4.5),
              reason: '$name ${tone.name}');
        }
      });
    }

    test('every tone has a distinct icon (not colour alone)', () {
      final icons = AppTone.values.map((t) => t.icon).toSet();
      expect(icons, hasLength(AppTone.values.length));
    });
  });

  group('AppCapacityBar', () {
    test('toneFor thresholds', () {
      expect(AppCapacityBar.toneFor(0.05), AppTone.danger);
      expect(AppCapacityBar.toneFor(0.2), AppTone.warning);
      expect(AppCapacityBar.toneFor(0.8), AppTone.success);
      expect(AppCapacityBar.toneFor(0.95, lowIsGood: true), AppTone.danger);
    });

    testWidgets('reduced motion jumps to the final width in one frame',
        (tester) async {
      await tester.pumpWidget(_host(
        const SizedBox(
            width: 200,
            child: AppCapacityBar(value: 5, max: 10, label: 'Bikes')),
        reduceMotion: true,
      ));
      await tester.pump();
      final box = tester
          .widget<FractionallySizedBox>(find.byType(FractionallySizedBox));
      expect(box.widthFactor, 0.5);
    });

    testWidgets('exposes label and value to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const SizedBox(
          width: 200,
          child: AppCapacityBar(value: 3, max: 40, label: 'Docks'))));
      expect(find.bySemanticsLabel('Docks'), findsOneWidget);
      handle.dispose();
    });
  });

  group('AppSegmentedControl', () {
    testWidgets('tap changes value; selected flag set', (tester) async {
      final handle = tester.ensureSemantics();
      String value = 'a';
      await tester.pumpWidget(StatefulBuilder(
        builder: (context, setState) => _host(AppSegmentedControl<String>(
          segments: const [
            AppSegment(value: 'a', label: 'Alpha', icon: Icons.star),
            AppSegment(value: 'b', label: 'Beta', icon: Icons.star),
          ],
          selected: value,
          onChanged: (v) => setState(() => value = v),
        )),
      ));
      await tester.tap(find.text('Beta'));
      await tester.pumpAndSettle();
      expect(value, 'b');
      expect(
        tester.getSemantics(find
            .ancestor(of: find.text('Beta'), matching: find.byType(Semantics))
            .first),
        containsSemantics(isSelected: true, isButton: true),
      );
      handle.dispose();
    });
  });

  group('AppBanner', () {
    testWidgets('dismiss button calls onDismiss; danger is a live region',
        (tester) async {
      var dismissed = false;
      await tester.pumpWidget(_host(AppBanner(
        tone: AppTone.danger,
        message: 'Offline',
        onDismiss: () => dismissed = true,
      )));
      expect(find.byIcon(AppTone.danger.icon), findsOneWidget);
      expect(
          find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.liveRegion == true),
          findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(dismissed, isTrue);
    });
  });

  testWidgets('AppRouteBadge picks a readable foreground on brand colours',
      (tester) async {
    for (final color in [TransitBrandColors.youBike, TransitBrandColors.tra]) {
      await tester.pumpWidget(_host(AppRouteBadge(label: '307', color: color)));
      final text = tester.widget<Text>(find.text('307'));
      expect(_contrast(text.style!.color!, color), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('showAppSnackBar shows tone icon and message', (tester) async {
    await tester.pumpWidget(buildTestApp(Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () =>
              showAppSnackBar(context, message: 'Saved', tone: AppTone.success),
          child: const Text('go'),
        ),
      ),
    )));
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byIcon(AppTone.success.icon), findsOneWidget);
  });

  // 展示頁涵蓋所有元件：窄螢幕 × 大字級 × 淺／深色都不能有版面例外。
  for (final width in const [320.0, 360.0]) {
    for (final locale in const [zhTW, en]) {
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
            'gallery renders at ${width.toInt()}dp ${locale.languageCode} ${mode.name} ×1.3 without overflow',
            (tester) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          await tester.pumpWidget(MediaQuery(
            data: MediaQueryData(
              size: Size(width, 800),
              textScaler: const TextScaler.linear(1.3),
            ),
            child: buildTestApp(const DesignSystemGallery(),
                themeMode: mode, locale: locale),
          ));
          // 展示頁有「載入中」按鈕（無限進度圈），不能 pumpAndSettle。
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          final list = find.byType(Scrollable).first;
          for (var i = 0;
              i < 60 && find.text('States').evaluate().isEmpty;
              i++) {
            await tester.drag(list, const Offset(0, -400));
            await tester.pump(const Duration(milliseconds: 500));
            expect(tester.takeException(), isNull, reason: 'scroll step $i');
          }
          expect(find.text('States'), findsOneWidget);
        });
      }
    }
  }

  // 守門：設計系統元件不得寫死顏色；顏色只能在 foundations 定義。
  test('components contain no raw Color literals (guard)', () {
    final raw = RegExp(r'Color\(0x|(?<![A-Za-z_])Colors\.(?!transparent)\w+');
    final offenders = <String>[];
    for (final f in Directory('lib/design_system/components')
        .listSync()
        .whereType<File>()) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final l = lines[i].trimLeft();
        if (!l.startsWith('//') && raw.hasMatch(l)) {
          offenders.add('${f.path}:${i + 1}');
        }
      }
    }
    expect(offenders, isEmpty);
  });
}

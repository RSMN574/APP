import 'dart:io';

import 'package:com.rsmn574.app/core/widgets/app_custom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home,
        {Brightness brightness = Brightness.light,
        double textScale = 1,
        Size size = const Size(400, 800)}) =>
    MediaQuery(
      data:
          MediaQueryData(size: size, textScaler: TextScaler.linear(textScale)),
      child: MaterialApp(
        theme: ThemeData(colorSchemeSeed: Colors.blue, brightness: brightness),
        home: home,
      ),
    );

Text _titleText(WidgetTester tester, String title) =>
    tester.widget<Text>(find.text(title));

void main() {
  testWidgets(
      'root page shows no back button; pushed page shows the unified one and pops',
      (tester) async {
    await tester.pumpWidget(_app(Builder(
      builder: (context) => Scaffold(
        appBar: const AppCustomBar(title: 'Root'),
        body: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) =>
                const Scaffold(appBar: AppCustomBar(title: 'Child')),
          )),
          child: const Text('go'),
        ),
      ),
    )));
    expect(find.byType(AppBarBackButton), findsNothing);
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBarBackButton), findsOneWidget);
    await tester.tap(find.byType(AppBarBackButton));
    await tester.pumpAndSettle();
    expect(find.text('Root'), findsOneWidget);
    expect(find.text('Child'), findsNothing);
  });

  testWidgets(
      'automaticallyImplyLeading: false hides the back button even when poppable',
      (tester) async {
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
              appBar: AppCustomBar(
                  title: 'Sheet', automaticallyImplyLeading: false)),
        )),
        child: const Text('go'),
      ),
    )));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBarBackButton), findsNothing);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
        'title uses primary colour, single line, header semantics ($brightness)',
        (tester) async {
      await tester.pumpWidget(_app(
          const Scaffold(appBar: AppCustomBar(title: '公車')),
          brightness: brightness));
      final cs = Theme.of(tester.element(find.text('公車'))).colorScheme;
      final t = _titleText(tester, '公車');
      expect(t.style!.color, cs.primary);
      expect(t.maxLines, 1);
      expect(t.overflow, TextOverflow.ellipsis);
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.backgroundColor, cs.surface);
      expect(appBar.scrolledUnderElevation, 0);
      expect(tester.getSemantics(find.text('公車')).flagsCollection.isHeader,
          isTrue);
    });
  }

  testWidgets(
      'long English title at 2x text scale on a 320px phone does not overflow',
      (tester) async {
    await tester.pumpWidget(_app(
      Scaffold(
        appBar: AppCustomBar(
          title:
              'Taoyuan International Airport Terminal 2 Departures and Arrivals',
          actions: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.refresh))
          ],
        ),
      ),
      textScale: 2,
      size: const Size(320, 640),
    ));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'opaque custom background derives a readable foreground; transparent keeps theme colours',
      (tester) async {
    await tester.pumpWidget(_app(const Scaffold(
        appBar: AppCustomBar(title: 'HUD', backgroundColor: Colors.black))));
    expect(_titleText(tester, 'HUD').style!.color, Colors.white);

    await tester.pumpWidget(_app(const Scaffold(
        appBar: AppCustomBar(
            title: 'Sheet', backgroundColor: Colors.transparent))));
    final cs = Theme.of(tester.element(find.text('Sheet'))).colorScheme;
    expect(_titleText(tester, 'Sheet').style!.color, cs.primary);
  });

  testWidgets('preferredSize includes bottom and custom toolbar height',
      (tester) async {
    const bar = AppCustomBar(
      title: 'x',
      toolbarHeight: 64,
      bottom:
          PreferredSize(preferredSize: Size.fromHeight(48), child: SizedBox()),
    );
    expect(bar.preferredSize.height, 112);
    expect(const AppCustomBar().preferredSize.height, kToolbarHeight);
  });

  testWidgets('AppCustomSliverBar: same title style, pinned while scrolling',
      (tester) async {
    await tester.pumpWidget(_app(Scaffold(
      body: CustomScrollView(
        slivers: [
          const AppCustomSliverBar(title: '捷運'),
          SliverList.list(children: [
            for (var i = 0; i < 50; i++)
              SizedBox(height: 60, child: Text('row $i'))
          ]),
        ],
      ),
    )));
    final cs = Theme.of(tester.element(find.text('捷運'))).colorScheme;
    expect(_titleText(tester, '捷運').style!.color, cs.primary);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(find.text('捷運'), findsOneWidget, reason: 'pinned');
    expect(
        tester.widget<SliverAppBar>(find.byType(SliverAppBar)).surfaceTintColor,
        Colors.transparent);
  });

  test('no raw AppBar / SliverAppBar outside AppCustomBar (guard)', () {
    final raw = RegExp(r'(?<![A-Za-z_])(Sliver)?AppBar\(');
    final offenders = <String>[];
    var scanned = 0;
    for (final f
        in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.uri.pathSegments.where((s) => s.isNotEmpty).join('/');
      if (!path.endsWith('.dart') ||
          path.startsWith('lib/l10n/') ||
          path.endsWith('design_system/components/app_custom_bar.dart')) continue;
      scanned++;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final l = lines[i].trimLeft();
        if (!l.startsWith('//') && raw.hasMatch(l))
          offenders.add('$path:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
    expect(scanned, greaterThan(100), reason: 'guard must actually scan lib/');
  });
}

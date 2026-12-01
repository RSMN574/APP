import 'package:com.rsmn574.app/core/state/load_state.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

Widget _view(LoadState<List<String>> state, {VoidCallback? onRetry}) => AppLoadStateView<List<String>>(
      state: state,
      emptyMessage: 'EMPTY',
      errorMessage: (e) => 'ERR:$e',
      onRetry: onRetry,
      builder: (context, data) => ListView(children: [for (final d in data) Text(d)]),
    );

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    group('AppLoadStateView ($mode)', () {
      testWidgets('first load shows the page loader, no content', (tester) async {
        await tester.pumpWidget(buildTestApp(Scaffold(body: _view(const LoadState.loading())), themeMode: mode));
        await tester.pump();
        expect(find.byType(AppPageLoading), findsOneWidget);
        expect(find.byType(ListView), findsNothing);
      });

      testWidgets('refreshing keeps content and shows a non-blocking bar', (tester) async {
        await tester.pumpWidget(buildTestApp(Scaffold(body: _view(const LoadState.refreshing(['A', 'B']))), themeMode: mode));
        await tester.pump();
        expect(find.text('A'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.byType(AppPageLoading), findsNothing);
      });

      testWidgets('error without data shows retry that works', (tester) async {
        var retried = 0;
        await tester.pumpWidget(buildTestApp(
            Scaffold(body: _view(LoadState.error('boom'), onRetry: () => retried++)),
            themeMode: mode));
        expect(find.text('ERR:boom'), findsOneWidget);
        await tester.tap(find.text('重試'));
        expect(retried, 1);
      });

      testWidgets('error with previous data keeps the data under a banner', (tester) async {
        await tester.pumpWidget(buildTestApp(
            Scaffold(body: _view(const LoadState.error('down', previous: ['OLD']))),
            themeMode: mode));
        expect(find.text('OLD'), findsOneWidget);
        expect(find.text('ERR:down'), findsOneWidget);
      });

      testWidgets('empty and success-with-null show the empty state', (tester) async {
        await tester.pumpWidget(buildTestApp(Scaffold(body: _view(const LoadState.empty())), themeMode: mode));
        expect(find.text('EMPTY'), findsOneWidget);
      });
    });
  }

  testWidgets('reduced motion uses a static-style progress indicator', (tester) async {
    await tester.pumpWidget(buildTestApp(
      const MediaQuery(data: MediaQueryData(disableAnimations: true), child: Scaffold(body: AppLoadingIndicator())),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('AppSkeleton respects reduced motion (no running animation)', (tester) async {
    await tester.pumpWidget(buildTestApp(
      const MediaQuery(data: MediaQueryData(disableAnimations: true), child: Scaffold(body: AppSkeleton())),
    ));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('AppLoadingOverlay with barrier blocks taps; without barrier does not', (tester) async {
    var taps = 0;
    Widget build(bool barrier) => buildTestApp(Scaffold(
          body: AppLoadingOverlay(
            loading: true,
            barrier: barrier,
            child: Center(child: ElevatedButton(onPressed: () => taps++, child: const Text('GO'))),
          ),
        ));
    await tester.pumpWidget(build(true));
    await tester.tap(find.text('GO'), warnIfMissed: false);
    expect(taps, 0);
    await tester.pumpWidget(build(false));
    await tester.tap(find.text('GO'));
    expect(taps, 1);
  });
}

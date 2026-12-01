import 'dart:async';

import 'package:com.rsmn574.app/core/update/app_restarter.dart';
import 'package:com.rsmn574.app/core/update/code_push_controller.dart';
import 'package:com.rsmn574.app/core/update/code_push_restart_prompt.dart';
import 'package:com.rsmn574.app/core/update/code_push_updater.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/test_app.dart';

class FakeUpdater implements CodePushUpdater {
  FakeUpdater(
      {this.available = true,
      this.result = CodePushCheckResult.upToDate,
      this.patch});

  bool available;
  CodePushCheckResult result;
  int? patch;
  Object? checkError;
  Object? downloadError;
  Completer<void>? downloadGate;
  int checks = 0;
  int downloads = 0;

  @override
  bool get isAvailable => available;

  @override
  Future<int?> currentPatchNumber() async => patch;

  @override
  Future<CodePushCheckResult> checkForUpdate() async {
    checks++;
    final e = checkError;
    if (e != null) throw e;
    return result;
  }

  @override
  Future<void> downloadUpdate() async {
    downloads++;
    await downloadGate?.future;
    final e = downloadError;
    if (e != null) throw e;
  }
}

void main() {
  group('CodePushController', () {
    test('unsupported build never calls the updater', () async {
      final updater = FakeUpdater(available: false);
      final c = CodePushController(updater: updater);
      await c.check(force: true);
      expect(c.status, CodePushStatus.unavailable);
      expect(updater.checks, 0);
    });

    test('debug/test default implementation is unavailable', () async {
      final c = CodePushController();
      expect(c.isSupported, isFalse);
      await c.check();
      expect(c.status, CodePushStatus.unavailable);
    });

    test('up to date records current patch', () async {
      final c = CodePushController(updater: FakeUpdater(patch: 3));
      await c.check();
      expect(c.status, CodePushStatus.upToDate);
      expect(c.currentPatch, 3);
      expect(c.shouldPromptRestart, isFalse);
    });

    test('outdated downloads then requires restart', () async {
      final updater = FakeUpdater(result: CodePushCheckResult.outdated)
        ..downloadGate = Completer();
      final c = CodePushController(updater: updater);
      final statuses = <CodePushStatus>[];
      c.addListener(() => statuses.add(c.status));
      final done = c.check();
      await Future<void>.delayed(Duration.zero);
      expect(c.status, CodePushStatus.downloading);
      updater.downloadGate!.complete();
      await done;
      expect(statuses, [
        CodePushStatus.checking,
        CodePushStatus.downloading,
        CodePushStatus.restartRequired
      ]);
      expect(updater.downloads, 1);
      expect(c.shouldPromptRestart, isTrue);

      // 已下載完成：之後的檢查不再發請求。
      await c.check(force: true);
      expect(updater.checks, 1);
    });

    test(
        'already-downloaded patch (restartRequired) prompts without downloading',
        () async {
      final updater = FakeUpdater(result: CodePushCheckResult.restartRequired);
      final c = CodePushController(updater: updater);
      await c.check();
      expect(c.status, CodePushStatus.restartRequired);
      expect(updater.downloads, 0);
    });

    test('failure sets failed and does not throw; next forced check retries',
        () async {
      final updater = FakeUpdater(result: CodePushCheckResult.outdated)
        ..downloadError = Exception('download failed');
      final c = CodePushController(updater: updater);
      await c.check();
      expect(c.status, CodePushStatus.failed);
      updater.downloadError = null;
      await c.check(force: true);
      expect(c.status, CodePushStatus.restartRequired);
    });

    test('concurrent checks are merged', () async {
      final updater = FakeUpdater(result: CodePushCheckResult.outdated)
        ..downloadGate = Completer();
      final c = CodePushController(updater: updater);
      final a = c.check();
      final b = c.check(force: true);
      updater.downloadGate!.complete();
      await Future.wait([a, b]);
      expect(updater.checks, 1);
    });

    test('automatic checks are throttled; forced checks are not', () async {
      var now = DateTime(2026, 11, 30, 8);
      final updater = FakeUpdater();
      final c = CodePushController(updater: updater, clock: () => now);
      await c.check();
      await c.check();
      expect(updater.checks, 1);
      await c.check(force: true);
      expect(updater.checks, 2);
      now = now.add(const Duration(hours: 2));
      await c.check();
      expect(updater.checks, 3);
    });

    test('foreground only re-checks after being away long enough', () async {
      var now = DateTime(2026, 11, 30, 8);
      final updater = FakeUpdater();
      final c = CodePushController(updater: updater, clock: () => now);
      c.onAppForeground(const Duration(minutes: 5));
      await Future<void>.delayed(Duration.zero);
      expect(updater.checks, 0);
      c.onAppForeground(const Duration(hours: 1));
      await Future<void>.delayed(Duration.zero);
      expect(updater.checks, 1);
    });

    test('dismissing the prompt hides it for this launch', () async {
      final c = CodePushController(
          updater: FakeUpdater(result: CodePushCheckResult.restartRequired));
      await c.check();
      c.dismissRestartPrompt();
      expect(c.shouldPromptRestart, isFalse);
      expect(c.status, CodePushStatus.restartRequired);
    });
  });

  group('CodePushRestartPrompt', () {
    late List<MethodCall> calls;
    const channel = MethodChannel('test/app_restart');

    setUp(() {
      calls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    Future<CodePushController> pump(
        WidgetTester tester, FakeUpdater updater) async {
      final controller = CodePushController(updater: updater);
      await tester.pumpWidget(ChangeNotifierProvider<CodePushController>.value(
        value: controller,
        child: buildTestApp(const CodePushRestartPrompt(
          restarter: AppRestarter(channel: channel),
          child: Scaffold(body: SizedBox.expand()),
        )),
      ));
      return controller;
    }

    testWidgets('shows snackbar when patch is ready and restarts on action',
        (tester) async {
      final controller =
          await pump(tester, FakeUpdater(result: CodePushCheckResult.outdated));
      expect(find.byType(SnackBar), findsNothing);

      await controller.check();
      await tester.pumpAndSettle();
      expect(find.text('已下載新的更新，重新啟動 App 即可套用'), findsOneWidget);

      await tester.tap(find.text('重新啟動'));
      await tester.pumpAndSettle();
      expect(calls.single.method, 'restart');
    });

    testWidgets('closing the snackbar dismisses the prompt', (tester) async {
      final controller = await pump(
          tester, FakeUpdater(result: CodePushCheckResult.restartRequired));
      await controller.check();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(controller.shouldPromptRestart, isFalse);
    });

    testWidgets('no snackbar when up to date', (tester) async {
      final controller = await pump(tester, FakeUpdater());
      await controller.check();
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}

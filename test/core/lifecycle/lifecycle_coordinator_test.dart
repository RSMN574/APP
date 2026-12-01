import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Recorder implements LifecycleAware {
  final events = <String>[];
  @override
  void onAppBackground() => events.add('bg');
  @override
  void onAppForeground(Duration backgroundFor) => events.add('fg:${backgroundFor.inSeconds}');
}

class _Throws implements LifecycleAware {
  @override
  void onAppBackground() => throw StateError('boom');
  @override
  void onAppForeground(Duration backgroundFor) => throw StateError('boom');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;
  late LifecycleCoordinator c;
  late _Recorder r;

  setUp(() {
    now = DateTime(2026, 11, 23, 9);
    c = LifecycleCoordinator(clock: () => now, listen: false);
    r = _Recorder();
    c.register(r);
  });

  test('inactive alone (notification shade, dialogs) is not background', () {
    c.handleStateChange(AppLifecycleState.inactive);
    c.handleStateChange(AppLifecycleState.resumed);
    expect(r.events, isEmpty);
  });

  test('Android order inactive→hidden→paused notifies background exactly once', () {
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      c.handleStateChange(s);
    }
    expect(r.events, ['bg']);
    expect(c.isInBackground, isTrue);
  });

  test('foreground reports how long the app was away', () {
    c.handleStateChange(AppLifecycleState.paused);
    now = now.add(const Duration(minutes: 3));
    c.handleStateChange(AppLifecycleState.resumed);
    expect(r.events, ['bg', 'fg:180']);
    expect(c.isInBackground, isFalse);
  });

  test('desktop-style hidden without paused still works', () {
    c.handleStateChange(AppLifecycleState.hidden);
    c.handleStateChange(AppLifecycleState.resumed);
    expect(r.events, ['bg', 'fg:0']);
  });

  test('one failing participant does not stop the others', () {
    final errors = <FlutterErrorDetails>[];
    final prev = FlutterError.onError;
    FlutterError.onError = errors.add;
    c.unregister(r);
    c
      ..register(_Throws())
      ..register(r);
    c.handleStateChange(AppLifecycleState.paused);
    c.handleStateChange(AppLifecycleState.resumed);
    FlutterError.onError = prev;
    expect(r.events, ['bg', 'fg:0']);
    expect(errors, hasLength(2));
  });

  test('unregistered participants receive nothing', () {
    c.unregister(r);
    c.handleStateChange(AppLifecycleState.paused);
    expect(r.events, isEmpty);
    expect(c.participantCount, 0);
  });

  group('PeriodicRefresher', () {
    test('stops in background, refreshes on return only when stale', () {
      fakeAsync((async) {
        var refreshes = 0;
        final p = PeriodicRefresher(
          interval: const Duration(seconds: 30),
          staleAfter: const Duration(seconds: 30),
          onRefresh: () => refreshes++,
        )..start();
        async.elapse(const Duration(seconds: 61));
        expect(refreshes, 2);

        p.onAppBackground();
        async.elapse(const Duration(minutes: 5));
        expect(refreshes, 2, reason: 'no timer runs in background');

        p.onAppForeground(const Duration(seconds: 5));
        expect(refreshes, 2, reason: 'short absence: data still fresh');
        p.onAppBackground();
        p.onAppForeground(const Duration(minutes: 5));
        expect(refreshes, 3, reason: 'long absence: refresh immediately');
        async.elapse(const Duration(seconds: 30));
        expect(refreshes, 4, reason: 'timer resumed');
        p.stop();
        async.elapse(const Duration(minutes: 1));
        expect(refreshes, 4);
      });
    });

    test('a stopped refresher is not restarted by foreground events', () {
      fakeAsync((async) {
        var refreshes = 0;
        final p = PeriodicRefresher(interval: const Duration(seconds: 10), onRefresh: () => refreshes++);
        p.onAppForeground(const Duration(minutes: 10));
        async.elapse(const Duration(minutes: 1));
        expect(refreshes, 0);
        expect(p.isRunning, isFalse);
      });
    });
  });
}

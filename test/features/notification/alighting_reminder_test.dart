import 'dart:async';
import 'dart:io';

import 'package:com.rsmn574.app/core/location/location_models.dart';
import 'package:com.rsmn574.app/features/notification/data/services/alighting_location_source.dart';
import 'package:com.rsmn574.app/features/notification/data/services/alighting_tracker.dart';
import 'package:com.rsmn574.app/features/notification/data/state/alighting_reminder_controller.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

const target =
    AlightingTarget(stopName: '臺中二中', latitude: 24.1500, longitude: 120.6800);
final start = DateTime(2026, 12, 2, 8, 0);

/// 緯度每 0.001 度約 111 公尺。
LocationFix fixAt(double metersNorth,
        {double accuracy = 10, Duration after = const Duration(minutes: 1)}) =>
    LocationFix(
      latitude: target.latitude + metersNorth / 111195,
      longitude: target.longitude,
      accuracyMeters: accuracy,
      timestamp: start.add(after),
    );

class FakeSource implements AlightingLocationSource {
  bool granted = true;
  final controller = StreamController<LocationFix>.broadcast();
  String? title;
  int cancels = 0;

  FakeSource() {
    controller.onCancel = () => cancels++;
  }

  @override
  Future<bool> ensurePermission() async => granted;

  @override
  Stream<LocationFix> watch(
      {required String title,
      required String text,
      required String channelName}) {
    this.title = title;
    return controller.stream;
  }
}

void main() {
  group('AlightingTracker', () {
    final tracker = AlightingTracker(target: target, startedAt: start);

    test('400 公尺內 → arrived；之外 → tracking 並回報距離', () {
      expect(tracker.update(fixAt(390)).status, AlightingStatus.arrived);
      final far = tracker.update(fixAt(1200));
      expect(far.status, AlightingStatus.tracking);
      expect(far.distanceMeters, closeTo(1200, 5));
    });

    test('精度差於 150 公尺的定位略過（不回報距離、不觸發）', () {
      final r = tracker.update(fixAt(50, accuracy: 400));
      expect(r.status, AlightingStatus.tracking);
      expect(r.distanceMeters, isNull);
    });

    test('超過 2 小時 → expired', () {
      expect(tracker.update(fixAt(50, after: const Duration(hours: 2))).status,
          AlightingStatus.expired);
    });
  });

  group('AlightingReminderController', () {
    late FakeSource source;
    late List<String> notified;
    late AlightingReminderController controller;

    setUp(() {
      source = FakeSource();
      notified = [];
      controller = AlightingReminderController(
        source: source,
        notify: (stop) async => notified.add(stop),
        clock: () => start,
      );
    });
    tearDown(() => controller.dispose());

    Future<AlightingStartResult> begin() => controller.start(target,
        serviceTitle: '下車提醒進行中', serviceText: '目的地', channelName: '下車提醒');

    test('接近目的地 → 通知一次並停止定位', () async {
      expect(await begin(), AlightingStartResult.started);
      expect(controller.active?.stopName, '臺中二中');
      expect(source.title, '下車提醒進行中');

      source.controller.add(fixAt(1500));
      await Future<void>.delayed(Duration.zero);
      expect(controller.distanceMeters, closeTo(1500, 5));
      expect(notified, isEmpty);

      source.controller.add(fixAt(300));
      await Future<void>.delayed(Duration.zero);
      expect(notified, ['臺中二中']);
      expect(controller.isActive, isFalse);
      expect(source.cancels, 1, reason: '停止前景定位服務');

      source.controller.add(fixAt(100));
      await Future<void>.delayed(Duration.zero);
      expect(notified, hasLength(1), reason: '不重複通知');
    });

    test('沒有定位權限 → permissionDenied，不開始追蹤', () async {
      source.granted = false;
      expect(await begin(), AlightingStartResult.permissionDenied);
      expect(controller.isActive, isFalse);
    });

    test('使用者取消 → 停止定位、不通知', () async {
      await begin();
      await controller.cancel();
      expect(controller.isActive, isFalse);
      expect(source.cancels, 1);
      source.controller.add(fixAt(10));
      await Future<void>.delayed(Duration.zero);
      expect(notified, isEmpty);
    });

    test('定位串流錯誤（例如定位服務被關閉）→ 停止追蹤', () async {
      await begin();
      source.controller.addError(const SocketException('location off'));
      await Future<void>.delayed(Duration.zero);
      expect(controller.isActive, isFalse);
    });

    test('定位一直沒有更新，2 小時後也會自動停止', () {
      fakeAsync((async) {
        unawaited(begin());
        async.flushMicrotasks();
        expect(controller.isActive, isTrue);
        async.elapse(const Duration(hours: 2));
        async.flushMicrotasks();
        expect(controller.isActive, isFalse);
        expect(notified, isEmpty);
      });
    });
  });
}

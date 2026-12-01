import 'dart:async';

import 'package:com.rsmn574.app/features/notification/data/repositories/notification_repository.dart';
import 'package:com.rsmn574.app/features/notification/data/state/notification_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements NotificationRepository {
  List<NotificationItem> items = [];
  int calls = 0;

  @override
  Future<List<NotificationItem>> getNotifications() async {
    calls++;
    return List.of(items);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _item = NotificationItem(title: '公告', description: '系統維護', time: 't');

void main() {
  late _FakeRepository repository;
  late StreamController<void> changes;
  late NotificationProvider provider;

  setUp(() {
    repository = _FakeRepository();
    changes = StreamController<void>.broadcast();
    provider =
        NotificationProvider(repository: repository, changes: changes.stream);
  });

  tearDown(() async {
    provider.dispose();
    await changes.close();
  });

  test('新推播寫入後，已開啟的訊息頁會重新讀取並顯示', () async {
    await provider.load();
    expect(provider.items, isEmpty);

    repository.items = [_item];
    changes.add(null);
    await pumpEventQueue();

    expect(repository.calls, 2);
    expect(provider.items.single.title, '公告');
  });

  test('尚未開啟訊息頁時不因寫入事件而讀取資料庫', () async {
    changes.add(null);
    await pumpEventQueue();
    expect(repository.calls, 0);
  });

  test('dispose 後不再回應寫入事件', () async {
    await provider.load();
    provider.dispose();
    changes.add(null);
    await pumpEventQueue();
    expect(repository.calls, 1);
    // tearDown 會再 dispose 一次：換成新的實例避免重複釋放。
    provider =
        NotificationProvider(repository: repository, changes: changes.stream);
  });
}

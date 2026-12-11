import 'dart:convert';

import 'package:com.rsmn574.app/features/mileage/data/model/mileage_history_filter.dart';
import 'package:com.rsmn574.app/features/mileage/data/model/mileage_trip.dart';
import 'package:com.rsmn574.app/features/mileage/data/repositories/mileage_history_repository.dart';
import 'package:com.rsmn574.app/features/mileage/data/state/mileage_history_provider.dart';
import 'package:com.rsmn574.app/core/state/load_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mileage_test_support.dart';

String legacy(String id,
        {String op = 'tra', String at = '2026-11-20T08:00:00'}) =>
    json.encode({
      'id': id,
      'operator': op,
      'origin': '臺中',
      'destination': '彰化',
      'trainNo': '111',
      'distanceKm': 18.2,
      'rawQr': '',
      'createdAt': at,
    });

void main() {
  late MemoryMileageHistoryStore store;
  late FakeMileageCloud cloud;
  late MileageHistoryRepository repo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = MemoryMileageHistoryStore();
    cloud = FakeMileageCloud();
    repo = MileageHistoryRepository(
      store: store,
      cloud: () => cloud,
      clock: () => DateTime(2026, 12, 9, 12),
    );
  });

  group('legacy SharedPreferences migration', () {
    test('moves old rail records into the database once, then removes the key',
        () async {
      SharedPreferences.setMockInitialValues({
        MileageHistoryRepository.legacyPrefsKey: [
          legacy('1'),
          legacy('2', op: 'hsr', at: '2026-12-01T09:00:00'),
          'not json',
          json.encode({'id': 'broken'}),
        ],
      });
      final all = await repo.query(MileageHistoryFilter.everything);
      expect(all.map((t) => t.id), ['2', '1'], reason: '毀損的單筆略過');
      expect(all.first.kind, MileageKind.hsr);
      final prefs = await SharedPreferences.getInstance();
      expect(
          prefs.getStringList(MileageHistoryRepository.legacyPrefsKey), isNull);

      // 再查一次不會重複搬移。
      expect(await repo.query(MileageHistoryFilter.everything), hasLength(2));
    });

    test('keeps the old key when the database write fails, and retries',
        () async {
      SharedPreferences.setMockInitialValues({
        MileageHistoryRepository.legacyPrefsKey: [legacy('1')],
      });
      store.failWith = Exception('disk full');
      await expectLater(
          repo.query(MileageHistoryFilter.everything), throwsException);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList(MileageHistoryRepository.legacyPrefsKey),
          hasLength(1));

      store.failWith = null;
      expect(await repo.query(MileageHistoryFilter.everything), hasLength(1));
    });
  });

  test('query applies the date range relative to the clock and kinds',
      () async {
    await store.upsertAll([
      trip('old', at: DateTime(2026, 11, 1)),
      trip('recent', at: DateTime(2026, 12, 1)),
      trip('fly', kind: MileageKind.flight, at: DateTime(2026, 12, 2)),
    ]);
    final last30 = await repo.query(const MileageHistoryFilter());
    expect(last30.map((t) => t.id), ['fly', 'recent']);
    final rail30 = await repo
        .query(const MileageHistoryFilter().withKinds({MileageKind.tra}));
    expect(rail30.map((t) => t.id), ['recent']);
  });

  test('local failures propagate instead of returning an empty list', () async {
    store.failWith = Exception('db locked');
    await expectLater(
        repo.query(MileageHistoryFilter.everything), throwsA(isA<Exception>()));
    await expectLater(repo.add(trip('a')), throwsException);
  });

  group('cloud', () {
    test('add without uid stays local; with uid also uploads', () async {
      await repo.add(trip('a'));
      expect(cloud.upserts, isEmpty);
      await repo.add(trip('b'), uid: 'u1');
      expect(cloud.upserts, ['b']);
      expect(store.trips.keys, ['a', 'b']);
    });

    test('cloud failure keeps the local record and throws a sync exception',
        () async {
      cloud.fail = true;
      await expectLater(repo.add(trip('a'), uid: 'u1'),
          throwsA(isA<MileageCloudSyncException>()));
      expect(store.trips.keys, ['a']);

      await expectLater(repo.delete(trip('a'), uid: 'u1'),
          throwsA(isA<MileageCloudSyncException>()));
      expect(store.trips, isEmpty, reason: '本機先刪除，雲端失敗不回滾');
    });

    test('deleteMatching removes only matching trips, locally and in cloud',
        () async {
      for (final t in [
        trip('a', at: DateTime(2026, 12, 1)),
        trip('b', at: DateTime(2026, 12, 2), kind: MileageKind.flight),
        trip('c', at: DateTime(2025, 1, 1)),
      ]) {
        await repo.add(t, uid: 'u1');
      }
      final n = await repo.deleteMatching(
          const MileageHistoryFilter(preset: MileageRangePreset.thisYear),
          uid: 'u1');
      expect(n, 2);
      expect(store.trips.keys, ['c']);
      expect(cloud.of('u1').keys, ['c']);
    });

    test('pullFromCloud inserts missing records and keeps local edits',
        () async {
      await repo.add(trip('a', km: 1));
      cloud.of('u1')['a'] = trip('a', km: 999);
      cloud.of('u1')['z'] = trip('z', kind: MileageKind.flight);
      expect(await repo.pullFromCloud('u1'), 1);
      expect(store.trips['a']!.distanceKm, 1);
      expect(store.trips.keys, containsAll(['a', 'z']));

      cloud.fail = true;
      await expectLater(repo.pullFromCloud('u1'), throwsException);
    });
  });

  group('MileageHistoryProvider', () {
    late MileageHistoryProvider vm;
    setUp(() => vm = MileageHistoryProvider(repository: repo));
    tearDown(() => vm.dispose());

    test('load exposes all records; errors keep the previous data', () async {
      await store.upsertAll([trip('a'), trip('b', at: DateTime(2025))]);
      await vm.load();
      expect(vm.records.status, ViewState.success);
      expect(vm.records.data!.map((t) => t.id), ['a', 'b']);

      store.failWith = Exception('db');
      await vm.load();
      expect(vm.records.hasError, isTrue);
      expect(vm.records.data, hasLength(2));
    });

    test('search uses the filter; mutations refresh both lists', () async {
      await store.upsertAll([
        trip('a', at: DateTime(2026, 12, 1)),
        trip('b', at: DateTime(2025, 6, 1)),
      ]);
      await vm.load();
      await vm.search();
      expect(vm.history.data!.map((t) => t.id), ['a']);
      await vm.search(vm.filter.withPreset(MileageRangePreset.all));
      expect(vm.history.data!.map((t) => t.id), ['a', 'b']);

      await vm.delete(trip('a'));
      expect(vm.history.data!.map((t) => t.id), ['b']);
      expect(vm.records.data!.map((t) => t.id), ['b']);

      await vm.add(trip('c', at: DateTime(2026, 12, 8)));
      expect(vm.records.data!.map((t) => t.id), ['c', 'b']);

      expect(await vm.clearMatching(), 2);
      expect(vm.history.data, isEmpty);
      expect(vm.records.data, isEmpty);
      expect(vm.busy, isFalse);
    });

    test('signing in pulls cloud trips; failures surface as syncError',
        () async {
      cloud.of('u1')['z'] = trip('z');
      await vm.load();
      vm.attachUser('u1');
      await pumpEventQueue();
      expect(vm.signedIn, isTrue);
      expect(vm.records.data!.map((t) => t.id), ['z']);

      await vm.add(trip('n'));
      expect(cloud.upserts, ['n'], reason: '登入後新增會同步雲端');

      cloud.fail = true;
      await vm.pullFromCloud();
      expect(vm.syncError, isNotNull);
      vm.attachUser(null);
      expect(vm.signedIn, isFalse);
      expect(vm.syncError, isNull);
    });
  });
}

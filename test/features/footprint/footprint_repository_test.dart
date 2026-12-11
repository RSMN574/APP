import 'dart:io';

import 'package:com.rsmn574.app/features/footprint/data/model/achievement.dart';
import 'package:com.rsmn574.app/features/footprint/data/model/footprint_models.dart';
import 'package:com.rsmn574.app/features/footprint/data/repositories/footprint_repository.dart';
import 'package:com.rsmn574.app/features/footprint/data/services/footprint_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'footprint_test_support.dart';

const _xitun =
    DistrictVisit(city: 'Taichung', town: '西屯區', townCode: '66000060');
const _beitun = DistrictVisit(city: 'Taichung', town: '北屯區');

void main() {
  late MemoryFootprintStore store;
  late FakeFootprintCloud cloud;
  late TestClock clock;
  late FootprintRepository repo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = MemoryFootprintStore();
    cloud = FakeFootprintCloud();
    clock = TestClock(DateTime(2026, 12, 9, 8));
    repo = FootprintRepository(
        store: store, cloud: () => cloud, clock: clock.call);
  });

  tearDown(() => repo.dispose());

  group('check-in de-duplication', () {
    test('first visit creates a check-in and unlocks 初來乍到', () async {
      final r = await repo.recordVisit(_xitun);
      expect(r.isNewDistrict, isTrue);
      expect(r.counted, isTrue);
      expect(r.checkIn.visitCount, 1);
      expect(r.checkIn.townCode, '66000060');
      expect(r.newlyUnlocked.map((p) => p.id), [AchievementId.firstCheckIn]);
      expect(store.days, {'2026-12-09'});
      expect(store.unlocked.keys, [AchievementId.firstCheckIn]);
    });

    test('staying in the same district on the same day is not counted again',
        () async {
      await repo.recordVisit(_xitun);
      clock.advance(const Duration(hours: 3));
      final r = await repo.recordVisit(_xitun);
      expect(r.counted, isFalse);
      expect(r.isNewDistrict, isFalse);
      expect(r.newlyUnlocked, isEmpty);
      expect(store.checkIns[_xitun.key]!.visitCount, 1);
      expect(
          store.checkIns[_xitun.key]!.lastVisitedAt, DateTime(2026, 12, 9, 8));
    });

    test('leaving and coming back counts as another visit', () async {
      await repo.recordVisit(_xitun);
      clock.advance(const Duration(minutes: 30));
      await repo.recordVisit(_beitun);
      clock.advance(const Duration(minutes: 30));
      final r = await repo.recordVisit(_xitun);
      expect(r.counted, isTrue);
      expect(r.isNewDistrict, isFalse);
      expect(r.checkIn.visitCount, 2);
      expect(r.checkIn.firstVisitedAt, DateTime(2026, 12, 9, 8));
      expect(r.checkIn.lastVisitedAt, DateTime(2026, 12, 9, 9));
    });

    test('same district on the next day counts and extends the streak',
        () async {
      await repo.recordVisit(_xitun);
      clock.advance(const Duration(days: 1));
      await repo.recordVisit(_xitun);
      clock.advance(const Duration(days: 1));
      final r = await repo.recordVisit(_xitun);
      expect(r.checkIn.visitCount, 3);
      expect(store.days, {'2026-12-09', '2026-12-10', '2026-12-11'});
      expect(r.newlyUnlocked.map((p) => p.id), [AchievementId.streak3]);
    });

    test('concurrent visits are serialised (no double count)', () async {
      final results = await Future.wait(
          [repo.recordVisit(_xitun), repo.recordVisit(_xitun)]);
      expect(results.where((r) => r.counted), hasLength(1));
      expect(store.checkIns[_xitun.key]!.visitCount, 1);
    });

    test('achievements are reported once', () async {
      final first = await repo.recordVisit(_xitun);
      final second = await repo.recordVisit(_beitun);
      expect(first.newlyUnlocked, isNotEmpty);
      expect(second.newlyUnlocked.map((p) => p.id),
          isNot(contains(AchievementId.firstCheckIn)));
    });

    test('changes stream reports check-ins and clears', () async {
      final events = <FootprintChange>[];
      final sub = repo.changes.listen(events.add);
      await repo.recordVisit(_xitun);
      await repo.clear();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(events, hasLength(2));
      expect(events.first.checkIn?.isNewDistrict, isTrue);
      expect(events.last.cleared, isTrue);
    });

    test('storage failure is thrown, not swallowed', () async {
      store.failWith = Exception('disk full');
      await expectLater(repo.recordVisit(_xitun), throwsException);
      await expectLater(repo.load(), throwsException);
      // 失敗後佇列仍可繼續
      store.failWith = null;
      expect((await repo.recordVisit(_xitun)).counted, isTrue);
    });
  });

  group('clear', () {
    test('local only when no uid', () async {
      await repo.recordVisit(_xitun);
      await repo.clear();
      expect(store.checkIns, isEmpty);
      expect(store.days, isEmpty);
      expect(store.unlocked, isEmpty);
      expect(cloud.deletes, 0);
    });

    test('also deletes the cloud copy; cloud failure throws after local clear',
        () async {
      await repo.recordVisit(_xitun);
      await repo.clear(uid: 'u1');
      expect(cloud.deletes, 1);

      await repo.recordVisit(_xitun);
      cloud.fail = true;
      await expectLater(repo.clear(uid: 'u1'), throwsException);
      expect(store.checkIns, isEmpty, reason: '本機一定先清除');
    });
  });

  group('cloud sync merge', () {
    test('union of districts, earliest first visit, max count, earliest unlock',
        () {
      final a = FootprintSnapshot(
        checkIns: [
          FootprintCheckIn(
            city: 'Taipei',
            town: '大安區',
            firstVisitedAt: DateTime(2026, 5, 1),
            lastVisitedAt: DateTime(2026, 6, 1),
            visitCount: 2,
          ),
        ],
        visitDays: const {'2026-05-01'},
        unlocked: {AchievementId.firstCheckIn: DateTime(2026, 5, 1)},
      );
      final b = FootprintSnapshot(
        checkIns: [
          FootprintCheckIn(
            city: 'Taipei',
            town: '大安區',
            townCode: '63000030',
            firstVisitedAt: DateTime(2026, 4, 1),
            lastVisitedAt: DateTime(2026, 4, 2),
            visitCount: 5,
          ),
          checkIn('Keelung', '中正區', at: DateTime(2026, 3, 1)),
        ],
        visitDays: const {'2026-04-01', '2026-03-01'},
        unlocked: {AchievementId.firstCheckIn: DateTime(2026, 3, 1)},
      );
      final m = FootprintRepository.merge(a, b, now: DateTime(2026, 12, 9));
      expect(m.checkIns, hasLength(2));
      final daan = m.checkIns.firstWhere((c) => c.town == '大安區');
      expect(daan.firstVisitedAt, DateTime(2026, 4, 1));
      expect(daan.lastVisitedAt, DateTime(2026, 6, 1));
      expect(daan.visitCount, 5);
      expect(daan.townCode, '63000030');
      expect(m.visitDays, {'2026-05-01', '2026-04-01', '2026-03-01'});
      expect(m.unlocked[AchievementId.firstCheckIn], DateTime(2026, 3, 1));
      // 合併後兩邊都沒記錄的成就以合併時間解鎖
      expect(m.unlocked.containsKey(AchievementId.cities5), isFalse);
    });

    test('merge is idempotent', () {
      final a = FootprintSnapshot(
          checkIns: [checkIn('Taipei', '大安區', count: 3)],
          visitDays: const {'2026-12-01'});
      final once = FootprintRepository.merge(a, a, now: DateTime(2026, 12, 9));
      final twice =
          FootprintRepository.merge(once, a, now: DateTime(2026, 12, 9));
      expect(twice.checkIns.single.visitCount, 3);
      expect(twice.checkIns.single, once.checkIns.single);
    });

    test('sync writes the merged result to both sides', () async {
      await repo.recordVisit(_xitun);
      cloud.data['u1'] = FootprintSnapshot(
        checkIns: [checkIn('PenghuCounty', '馬公市', at: DateTime(2026, 8, 1))],
        visitDays: const {'2026-08-01'},
      );
      final merged = await repo.sync('u1');
      expect(merged.checkIns, hasLength(2));
      expect(store.checkIns.keys,
          containsAll(['Taichung|西屯區', 'PenghuCounty|馬公市']));
      expect(cloud.data['u1']!.checkIns, hasLength(2));
      expect(store.unlocked.keys, contains(AchievementId.islandFirst));
    });

    test('sync failure propagates', () async {
      cloud.fail = true;
      await expectLater(repo.sync('u1'), throwsException);
    });
  });

  group('real-time cloud backup (signed in, sync on by default)', () {
    test('signed out: nothing is uploaded', () async {
      await repo.recordVisit(_xitun);
      await pumpEventQueue();
      expect(cloud.uploads + cloud.puts, 0);
    });

    test('first check-in merges the whole account, later ones go one by one',
        () async {
      cloud.data['u1'] = FootprintSnapshot(
        checkIns: [checkIn('Taichung', '北屯區', at: DateTime(2026, 8, 1))],
        visitDays: const {'2026-08-01'},
      );
      repo.attachUser('u1');
      await repo.recordVisit(_xitun);
      await pumpEventQueue();
      expect(cloud.uploads, 1, reason: '先整份合併，不覆蓋另一台裝置的紀錄');
      expect(store.checkIns.keys, contains('Taichung|北屯區'));

      clock.advance(const Duration(days: 1));
      await repo.recordVisit(_beitun);
      await pumpEventQueue();
      expect(cloud.uploads, 1);
      expect(cloud.puts, 1);
      final remote = cloud.data['u1']!;
      expect(remote.checkIns.firstWhere((c) => c.town == '北屯區').visitCount, 2);
      expect(remote.visitDays, containsAll(['2026-08-01', '2026-12-10']));
    });

    test('turned off in settings: nothing is uploaded', () async {
      await repo.setCloudSync(false);
      repo.attachUser('u1');
      await repo.recordVisit(_xitun);
      await pumpEventQueue();
      expect(cloud.uploads + cloud.puts, 0);
    });

    test('offline backup does not fail the check-in', () async {
      cloud.fail = true;
      repo.attachUser('u1');
      final r = await repo.recordVisit(_xitun);
      await pumpEventQueue();
      expect(r.counted, isTrue);
      expect(store.checkIns.keys, ['Taichung|西屯區']);
    });

    test('signing out stops backups', () async {
      repo.attachUser('u1');
      await repo.recordVisit(_xitun);
      await pumpEventQueue();
      final before = cloud.uploads + cloud.puts;
      repo.attachUser(null);
      clock.advance(const Duration(days: 1));
      await repo.recordVisit(_beitun);
      await pumpEventQueue();
      expect(cloud.uploads + cloud.puts, before);
    });
  });

  group('FootprintStore (real SQLite)', () {
    late Directory dir;
    setUpAll(() async {
      sqfliteFfiInit();
      dir = await Directory.systemTemp.createTemp('footprint_db_test');
    });
    tearDownAll(() {
      try {
        dir.deleteSync(recursive: true);
      } on FileSystemException {
        // Windows 可能仍鎖著檔案。
      }
    });

    test('save / load / clear round trip and stores no coordinates', () async {
      final db = await databaseFactoryFfiNoIsolate.openDatabase(
        '${dir.path}/fp.db',
        options: OpenDatabaseOptions(
            version: 1, onCreate: (db, _) => FootprintStore.createTables(db)),
      );
      final real = FootprintStore(open: () async => db);
      final c =
          checkIn('Taichung', '西屯區', at: DateTime(2026, 12, 9, 8), count: 2);
      await real.save(
          checkIns: [c],
          days: ['2026-12-09'],
          unlocked: {AchievementId.firstCheckIn: DateTime(2026, 12, 9)});
      final s = await real.load();
      expect(s.checkIns.single, c);
      expect(s.visitDays, {'2026-12-09'});
      expect(s.unlocked[AchievementId.firstCheckIn], DateTime(2026, 12, 9));
      expect(await real.find(c.key), c);
      expect((await real.latest())?.key, c.key);

      final columns =
          await db.rawQuery('PRAGMA table_info(footprint_check_in)');
      final names = columns.map((r) => '${r['name']}'.toLowerCase());
      expect(
          names.any((n) =>
              n.contains('lat') || n.contains('lng') || n.contains('lon')),
          isFalse);

      await real.clear();
      expect((await real.load()).isEmpty, isTrue);
      await db.close();
    });
  });
}

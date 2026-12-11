import 'package:com.rsmn574.app/features/footprint/data/model/achievement.dart';
import 'package:com.rsmn574.app/features/footprint/data/model/footprint_models.dart';
import 'package:com.rsmn574.app/features/footprint/data/services/footprint_cloud_store.dart';
import 'package:com.rsmn574.app/features/footprint/data/services/footprint_store.dart';

/// 記憶體版本的足跡資料庫（Widget 測試的 fake async 中不跑真的 sqflite）。
class MemoryFootprintStore extends FootprintStore {
  MemoryFootprintStore();

  final checkIns = <String, FootprintCheckIn>{};
  final days = <String>{};
  final unlocked = <AchievementId, DateTime>{};
  Exception? failWith;

  void _maybeFail() {
    final e = failWith;
    if (e != null) throw e;
  }

  @override
  Future<FootprintSnapshot> load() async {
    _maybeFail();
    return FootprintSnapshot(
      checkIns: checkIns.values.toList()
        ..sort((a, b) => b.firstVisitedAt.compareTo(a.firstVisitedAt)),
      visitDays: {...days},
      unlocked: {...unlocked},
    );
  }

  @override
  Future<FootprintCheckIn?> find(String key) async => checkIns[key];

  @override
  Future<FootprintCheckIn?> latest() async {
    FootprintCheckIn? best;
    for (final c in checkIns.values) {
      if (best == null || c.lastVisitedAt.isAfter(best.lastVisitedAt)) best = c;
    }
    return best;
  }

  @override
  Future<void> save({
    Iterable<FootprintCheckIn> checkIns = const [],
    Iterable<String> days = const [],
    Map<AchievementId, DateTime> unlocked = const {},
  }) async {
    _maybeFail();
    for (final c in checkIns) {
      this.checkIns[c.key] = c;
    }
    this.days.addAll(days);
    this.unlocked.addAll(unlocked);
  }

  @override
  Future<void> clear() async {
    _maybeFail();
    checkIns.clear();
    days.clear();
    unlocked.clear();
  }
}

/// 記憶體版本的雲端副本。
class FakeFootprintCloud implements FootprintCloud {
  final data = <String, FootprintSnapshot>{};
  int uploads = 0;
  int puts = 0;
  int deletes = 0;
  bool fail = false;

  @override
  Future<FootprintSnapshot> download(String uid) async {
    if (fail) throw Exception('offline');
    return data[uid] ?? FootprintSnapshot.empty;
  }

  @override
  Future<void> upload(String uid, FootprintSnapshot snapshot) async {
    if (fail) throw Exception('offline');
    uploads++;
    data[uid] = snapshot;
  }

  @override
  Future<void> putCheckIn(
    String uid,
    FootprintCheckIn checkIn, {
    required String day,
    Map<AchievementId, DateTime> unlocked = const {},
  }) async {
    if (fail) throw Exception('offline');
    puts++;
    final current = data[uid] ?? FootprintSnapshot.empty;
    final remote = current.checkIns.where((c) => c.key == checkIn.key);
    data[uid] = FootprintSnapshot(
      checkIns: [
        for (final c in current.checkIns)
          if (c.key != checkIn.key) c,
        remote.isEmpty ? checkIn : checkIn.mergeWith(remote.first),
      ],
      visitDays: {...current.visitDays, day},
      unlocked: {...unlocked, ...current.unlocked},
    );
  }

  @override
  Future<void> deleteAll(String uid) async {
    if (fail) throw Exception('offline');
    deletes++;
    data.remove(uid);
  }
}

FootprintCheckIn checkIn(String city, String town,
    {DateTime? at, int count = 1}) {
  final t = at ?? DateTime(2026, 12, 1, 9);
  return FootprintCheckIn(
      city: city,
      town: town,
      firstVisitedAt: t,
      lastVisitedAt: t,
      visitCount: count);
}

/// 可手動前進的時鐘。
class TestClock {
  TestClock(this.now);
  DateTime now;
  DateTime call() => now;
  void advance(Duration d) => now = now.add(d);
}

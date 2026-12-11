import 'package:com.rsmn574.app/features/mileage/data/model/mileage_history_filter.dart';
import 'package:com.rsmn574.app/features/mileage/data/model/mileage_trip.dart';
import 'package:com.rsmn574.app/features/mileage/data/services/mileage_cloud.dart';
import 'package:com.rsmn574.app/features/mileage/data/services/mileage_history_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// 記憶體版本的里程資料庫（Widget 測試的 fake async 中不跑真的 sqflite）。
class MemoryMileageHistoryStore extends MileageHistoryStore {
  MemoryMileageHistoryStore();

  final trips = <String, MileageTrip>{};
  Exception? failWith;
  int queries = 0;

  void _maybeFail() {
    final e = failWith;
    if (e != null) throw e;
  }

  @override
  Future<List<MileageTrip>> query({
    MileageDateRange range = const MileageDateRange(),
    Set<MileageKind> kinds = const {},
  }) async {
    queries++;
    _maybeFail();
    return trips.values
        .where((t) =>
            range.contains(t.travelledAt) &&
            (kinds.isEmpty || kinds.contains(t.kind)))
        .toList()
      ..sort((a, b) {
        final c = b.travelledAt.compareTo(a.travelledAt);
        return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
      });
  }

  @override
  Future<void> upsertAll(Iterable<MileageTrip> trips) async {
    _maybeFail();
    for (final t in trips) {
      this.trips[t.id] = t;
    }
  }

  @override
  Future<int> insertMissing(Iterable<MileageTrip> trips) async {
    _maybeFail();
    var n = 0;
    for (final t in trips) {
      if (this.trips.containsKey(t.id)) continue;
      this.trips[t.id] = t;
      n++;
    }
    return n;
  }

  @override
  Future<int> deleteIds(Iterable<String> ids) async {
    _maybeFail();
    var n = 0;
    for (final id in ids) {
      if (trips.remove(id) != null) n++;
    }
    return n;
  }

  @override
  Future<void> clear() async {
    _maybeFail();
    trips.clear();
  }
}

/// 記憶體版本的雲端副本。
class FakeMileageCloud implements MileageCloud {
  final data = <String, Map<String, MileageTrip>>{};
  final upserts = <String>[];
  final deletes = <String>[];
  bool fail = false;

  Map<String, MileageTrip> of(String uid) => data.putIfAbsent(uid, () => {});

  @override
  Future<List<MileageTrip>> download(String uid) async {
    if (fail) throw Exception('offline');
    return of(uid).values.toList();
  }

  @override
  Future<void> upsert(String uid, MileageTrip trip) async {
    if (fail) throw Exception('offline');
    upserts.add(trip.id);
    of(uid)[trip.id] = trip;
  }

  @override
  Future<void> delete(String uid, MileageTrip trip) async {
    if (fail) throw Exception('offline');
    deletes.add(trip.id);
    of(uid).remove(trip.id);
  }
}

MileageTrip trip(
  String id, {
  MileageKind kind = MileageKind.tra,
  DateTime? at,
  double km = 10,
  String origin = '臺中',
  String destination = '新烏日',
  String number = '123',
  String carrier = '',
  String note = '',
}) =>
    MileageTrip(
      id: id,
      kind: kind,
      origin: origin,
      destination: destination,
      number: number,
      carrier: carrier,
      note: note,
      distanceKm: km,
      travelledAt: at ?? DateTime(2026, 12, 1, 9),
    );

/// 真正的 SQLite（FFI、記憶體資料庫，每次呼叫都是新的一份）。
Future<(MileageHistoryStore, Database)> openRealStore() async {
  final db = await databaseFactoryFfiNoIsolate.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: 1,
      singleInstance: false,
      onCreate: (db, _) => MileageHistoryStore.createTables(db),
    ),
  );
  return (MileageHistoryStore(open: () async => db), db);
}

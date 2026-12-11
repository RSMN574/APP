import 'package:com.rsmn574.app/features/mileage/data/model/mileage_history_filter.dart';
import 'package:com.rsmn574.app/features/mileage/data/model/mileage_trip.dart';
import 'package:com.rsmn574.app/features/mileage/data/services/mileage_history_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'mileage_test_support.dart';

void main() {
  late MileageHistoryStore store;
  late Database db;

  setUp(() async {
    (store, db) = await openRealStore();
    await store.upsertAll([
      trip('a', at: DateTime(2026, 10, 31, 23, 59), km: 1),
      trip('b', kind: MileageKind.hsr, at: DateTime(2026, 11, 1), km: 2),
      trip('c', kind: MileageKind.flight, at: DateTime(2026, 11, 15), km: 3),
      trip('d', at: DateTime(2026, 12, 1, 8), km: 4),
    ]);
  });

  tearDown(() => db.close());

  test('round trip keeps every field', () async {
    final t = MileageTrip(
      id: 'x',
      kind: MileageKind.flight,
      origin: 'TSA',
      destination: 'KNH',
      carrier: '立榮',
      number: 'B7 8701',
      distanceKm: 187.5,
      travelledAt: DateTime(2026, 12, 5),
      note: '出差',
      rawQr: 'raw',
      createdAt: DateTime(2026, 12, 6, 10),
    );
    await store.upsertAll([t]);
    final got = (await store.query(kinds: {MileageKind.flight}))
        .firstWhere((e) => e.id == 'x');
    expect(got.toRow(), t.toRow());
  });

  test('query orders newest first and filters by [from, to) and kind',
      () async {
    expect((await store.query()).map((t) => t.id), ['d', 'c', 'b', 'a']);

    final nov = await store.query(
        range: MileageDateRange(
            from: DateTime(2026, 11, 1), to: DateTime(2026, 12, 1)));
    expect(nov.map((t) => t.id), ['c', 'b'],
        reason: 'from 含、to 不含：10/31 23:59 與 12/01 都不在 11 月');

    final rail = await store.query(kinds: {MileageKind.tra, MileageKind.hsr});
    expect(rail.map((t) => t.id), ['d', 'b', 'a']);
  });

  test('upsert replaces, insertMissing keeps local and counts new rows',
      () async {
    await store.upsertAll([trip('a', at: DateTime(2026, 10, 31), km: 99)]);
    final inserted = await store.insertMissing([
      trip('a', km: 1000),
      trip('e', at: DateTime(2026, 9, 1)),
    ]);
    expect(inserted, 1);
    final all = {for (final t in await store.query()) t.id: t};
    expect(all['a']!.distanceKm, 99, reason: '本機資料優先');
    expect(all.keys, containsAll(['a', 'e']));
  });

  test('deleteIds returns the deleted count; clear empties the table',
      () async {
    expect(await store.deleteIds(['a', 'zzz', 'c']), 2);
    expect((await store.query()).map((t) => t.id), ['d', 'b']);
    expect(await store.deleteIds(const []), 0);
    await store.clear();
    expect(await store.query(), isEmpty);
  });

  test('a database that fails to open throws and is retried next time',
      () async {
    var attempts = 0;
    final flaky = MileageHistoryStore(open: () async {
      attempts++;
      if (attempts == 1) throw Exception('disk full');
      return db;
    });
    await expectLater(flaky.query(), throwsException);
    expect(await flaky.query(), hasLength(4));
    expect(attempts, 2);
  });
}

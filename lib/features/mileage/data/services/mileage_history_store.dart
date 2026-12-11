import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/mileage_history_filter.dart';
import '../model/mileage_trip.dart';

/// 里程歷史本機資料庫（獨立的 `mileage_history.db`，不與其他快取共用版本號）。
///
/// 失敗一律拋出（sqflite 例外原樣往上），不回傳空清單。
class MileageHistoryStore {
  MileageHistoryStore(
      {String fileName = 'mileage_history.db',
      Future<Database> Function()? open})
      : _fileName = fileName,
        _openOverride = open;

  final String _fileName;
  final Future<Database> Function()? _openOverride;
  Future<Database>? _db;

  static const table = 'mileage_trip';

  Future<Database> get _database =>
      _db ??= (_openOverride?.call() ?? _open()).catchError((Object e) {
        // 開啟失敗不要永久快取失敗的 Future，下次再試。
        _db = null;
        throw e;
      });

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _fileName);
    return openDatabase(path,
        version: 1, onCreate: (db, _) => createTables(db));
  }

  static Future<void> createTables(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $table (
        id TEXT PRIMARY KEY,
        kind TEXT NOT NULL,
        origin TEXT NOT NULL,
        destination TEXT NOT NULL,
        carrier TEXT NOT NULL DEFAULT '',
        number TEXT NOT NULL DEFAULT '',
        distance_km REAL NOT NULL,
        travelled_at INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        raw_qr TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_${table}_travelled_at '
        'ON $table (travelled_at)');
  }

  /// 依搭乘時間（[range]）與類型（[kinds]，空＝全部）查詢，新到舊排序。
  Future<List<MileageTrip>> query({
    MileageDateRange range = const MileageDateRange(),
    Set<MileageKind> kinds = const {},
  }) async {
    final db = await _database;
    final where = <String>[];
    final args = <Object>[];
    if (range.from case final from?) {
      where.add('travelled_at >= ?');
      args.add(from.millisecondsSinceEpoch);
    }
    if (range.to case final to?) {
      where.add('travelled_at < ?');
      args.add(to.millisecondsSinceEpoch);
    }
    if (kinds.isNotEmpty) {
      where.add('kind IN (${List.filled(kinds.length, '?').join(', ')})');
      args.addAll(kinds.map((k) => k.name));
    }
    final rows = await db.query(
      table,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'travelled_at DESC, created_at DESC',
    );
    return rows.map(MileageTrip.fromRow).toList();
  }

  /// 寫入或覆蓋（同 id 以新資料為準）。
  Future<void> upsertAll(Iterable<MileageTrip> trips) =>
      _write(trips, ConflictAlgorithm.replace);

  /// 只寫入本機沒有的 id（雲端合併用：本機資料優先）。回傳新增筆數。
  Future<int> insertMissing(Iterable<MileageTrip> trips) async {
    final db = await _database;
    var inserted = 0;
    await db.transaction((txn) async {
      for (final t in trips) {
        final id = await txn.insert(table, t.toRow(),
            conflictAlgorithm: ConflictAlgorithm.ignore);
        // ignore 時 sqflite 回傳 0（或 -1），新增時回傳 rowid。
        if (id > 0) inserted++;
      }
    });
    return inserted;
  }

  Future<void> _write(
      Iterable<MileageTrip> trips, ConflictAlgorithm conflict) async {
    final db = await _database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final t in trips) {
        batch.insert(table, t.toRow(), conflictAlgorithm: conflict);
      }
      await batch.commit(noResult: true);
    });
  }

  /// 刪除指定 id；回傳實際刪除筆數。
  Future<int> deleteIds(Iterable<String> ids) async {
    final list = ids.toList();
    if (list.isEmpty) return 0;
    final db = await _database;
    var deleted = 0;
    await db.transaction((txn) async {
      // SQLite 參數上限 999，分批刪除。
      for (var i = 0; i < list.length; i += 500) {
        final chunk = list.sublist(i, (i + 500).clamp(0, list.length));
        deleted += await txn.delete(table,
            where: 'id IN (${List.filled(chunk.length, '?').join(', ')})',
            whereArgs: chunk);
      }
    });
    return deleted;
  }

  Future<void> clear() async {
    final db = await _database;
    await db.delete(table);
  }
}

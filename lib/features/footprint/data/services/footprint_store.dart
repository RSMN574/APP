import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/achievement.dart';
import '../model/footprint_models.dart';

/// 足跡本機資料庫（獨立的 `footprint.db`，不與公車路線快取共用版本號）。
///
/// 只保存行政區、日期與成就，**不保存座標**。失敗一律拋出（sqflite 例外原樣往上）。
class FootprintStore {
  FootprintStore(
      {String fileName = 'footprint.db', Future<Database> Function()? open})
      : _fileName = fileName,
        _openOverride = open;

  final String _fileName;
  final Future<Database> Function()? _openOverride;
  Future<Database>? _db;

  static const _checkIns = 'footprint_check_in';
  static const _days = 'footprint_visit_day';
  static const _achievements = 'footprint_achievement';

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
      CREATE TABLE IF NOT EXISTS $_checkIns (
        key TEXT PRIMARY KEY,
        city TEXT NOT NULL,
        town TEXT NOT NULL,
        town_code TEXT NOT NULL DEFAULT '',
        first_visited_at INTEGER NOT NULL,
        last_visited_at INTEGER NOT NULL,
        visit_count INTEGER NOT NULL
      )
    ''');
    await db
        .execute('CREATE TABLE IF NOT EXISTS $_days (day TEXT PRIMARY KEY)');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_achievements (
        id TEXT PRIMARY KEY,
        unlocked_at INTEGER NOT NULL
      )
    ''');
  }

  Future<FootprintSnapshot> load() async {
    final db = await _database;
    final rows = await db.query(_checkIns, orderBy: 'first_visited_at DESC');
    final days = await db.query(_days);
    final unlocked = await db.query(_achievements);
    return FootprintSnapshot(
      checkIns: rows.map(FootprintCheckIn.fromRow).toList(),
      visitDays: {for (final d in days) '${d['day']}'},
      unlocked: {
        for (final a in unlocked)
          if (AchievementId.tryParse('${a['id']}') case final id?)
            id: DateTime.fromMillisecondsSinceEpoch(a['unlocked_at'] as int),
      },
    );
  }

  /// 最近一次到達的行政區（判斷「離開後再回來」用）。
  Future<FootprintCheckIn?> latest() async {
    final db = await _database;
    final rows =
        await db.query(_checkIns, orderBy: 'last_visited_at DESC', limit: 1);
    return rows.isEmpty ? null : FootprintCheckIn.fromRow(rows.first);
  }

  Future<FootprintCheckIn?> find(String key) async {
    final db = await _database;
    final rows =
        await db.query(_checkIns, where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : FootprintCheckIn.fromRow(rows.first);
  }

  /// 一次交易寫入打卡、日期與新解鎖成就。
  Future<void> save({
    Iterable<FootprintCheckIn> checkIns = const [],
    Iterable<String> days = const [],
    Map<AchievementId, DateTime> unlocked = const {},
  }) async {
    final db = await _database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final c in checkIns) {
        batch.insert(_checkIns, c.toRow(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final d in days) {
        batch.insert(_days, {'day': d},
            conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      for (final e in unlocked.entries) {
        batch.insert(
          _achievements,
          {'id': e.key.name, 'unlocked_at': e.value.millisecondsSinceEpoch},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  /// 清除全部足跡（打卡、日期、成就）。
  Future<void> clear() async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete(_checkIns);
      await txn.delete(_days);
      await txn.delete(_achievements);
    });
  }
}

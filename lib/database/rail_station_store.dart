import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../core/network/backend_client.dart';
import 'sql/app_database.dart';

/// 臺鐵／高鐵車站的本地資料（SQLite `rail_station`）。
///
/// - [BootstrapService] 在 App 啟動時呼叫 [sync]：帶上次的 ETag 條件式下載
///   `GET /api/rail/{tra|hsr}/stations`，304 時沿用本地資料，200 時整批替換。
/// - 畫面與服務呼叫 [stations]：本地有資料就直接讀 SQLite（不連網）；
///   本地沒有資料（首次啟動、Bootstrap 尚未完成或失敗）才即時下載並寫入。
///   下載失敗照常拋出，不回傳 []，讓 UI 能區分「載入失敗」與「沒有資料」。
/// - 同一路線同時只會有一個下載（請求合併）：Bootstrap 與畫面同時要資料時共用同一次請求。
class RailStationStore {
  RailStationStore._();
  static final RailStationStore instance = RailStationStore._();

  static const tra = 'tra';
  static const hsr = 'hsr';
  static const operators = [tra, hsr];

  static String _etagKey(String operator) => 'rail_stations_etag_$operator';

  /// 進行中的下載：值為下載到的車站；null 表示未變更（304）或伺服器回空清單。
  final Map<String, Future<List<Map<String, dynamic>>?>> _inflight = {};

  /// 讀取車站（[BackendClient.legacyRows] 形狀，順序與 API 相同）。
  Future<List<Map<String, dynamic>>> stations(String operator) async {
    _checkOperator(operator);
    final local = await _read(operator);
    if (local.isNotEmpty) return local;
    // 直接使用下載結果：即使寫入 SQLite 失敗，畫面仍有資料。
    return await _download(operator) ?? await _read(operator);
  }

  /// 與後端同步；有更新時回傳 true，未變更（304）時回傳 false。失敗拋出。
  Future<bool> sync(String operator) async {
    _checkOperator(operator);
    return await _download(operator) != null;
  }

  Future<List<Map<String, dynamic>>?> _download(String operator) =>
      _inflight[operator] ??= _sync(operator).whenComplete(() {
        // 不可寫成 `=> _inflight.remove(...)`：會回傳這個 Future 本身，whenComplete 等待自己而卡死。
        _inflight.remove(operator);
      });

  Future<List<Map<String, dynamic>>?> _sync(String operator) async {
    final db = await AppDatabase.instance.database;
    final count = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT COUNT(*) FROM rail_station WHERE operator = ?',
            [operator])) ??
        0;
    // 本地沒有資料時不帶 ETag，避免 304 之後仍然沒有資料可讀。
    final etag = count > 0 ? await _readEtag(db, operator) : null;

    final result = await BackendClient.instance
        .getIfChanged('api/rail/$operator/stations', etag: etag);
    if (result == null) return null;

    // 與先前 getRows 相同的形狀（mysql_client 的全字串列），既有解析程式不用改。
    final rows = BackendClient.legacyRows(result.body);
    // 伺服器回空清單時不覆蓋本地資料（與公車路線 Bootstrap 相同的保護）。
    if (rows.isEmpty) return null;

    try {
      await _store(db, operator, rows, result.etag);
      debugPrint('[rail_station] $operator synced: ${rows.length}');
    } on Exception catch (e) {
      // 寫入失敗（例如空間不足）不影響這次的資料；下次啟動會再下載。
      debugPrint('[rail_station] $operator store failed: $e');
    }
    return rows;
  }

  static Future<void> _store(Database db, String operator,
      List<Map<String, dynamic>> rows, String? etag) async {
    await db.transaction((txn) async {
      await txn
          .delete('rail_station', where: 'operator = ?', whereArgs: [operator]);
      final batch = txn.batch();
      for (var i = 0; i < rows.length; i++) {
        batch.insert('rail_station', {
          'operator': operator,
          'ord': i,
          'station_id': rows[i]['StationID']?.toString(),
          'data': jsonEncode(rows[i]),
        });
      }
      batch.insert(
        'meta',
        {'key': _etagKey(operator), 'value': etag ?? ''},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await batch.commit(noResult: true);
    });
  }

  Future<List<Map<String, dynamic>>> _read(String operator) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('rail_station',
        columns: ['data'],
        where: 'operator = ?',
        whereArgs: [operator],
        orderBy: 'ord ASC');
    return [
      for (final row in rows)
        Map<String, dynamic>.from(jsonDecode(row['data'] as String) as Map),
    ];
  }

  static Future<String?> _readEtag(Database db, String operator) async {
    final rows = await db.query('meta',
        columns: ['value'], where: 'key = ?', whereArgs: [_etagKey(operator)]);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  static void _checkOperator(String operator) {
    if (!operators.contains(operator)) {
      throw ArgumentError.value(operator, 'operator');
    }
  }

  /// 測試用：清空本地車站與 ETag。
  @visibleForTesting
  Future<void> clear() async {
    final db = await AppDatabase.instance.database;
    await db.delete('rail_station');
    await db.delete('meta',
        where: 'key IN (?, ?)', whereArgs: operators.map(_etagKey).toList());
  }
}

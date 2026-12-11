import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/mileage_history_filter.dart';
import '../model/mileage_trip.dart';
import '../services/mileage_cloud.dart';
import '../services/mileage_history_store.dart';

/// 本機已寫入，但雲端同步失敗（畫面提示「仍保留本地紀錄」）。
class MileageCloudSyncException implements Exception {
  const MileageCloudSyncException(this.cause);

  final Object cause;

  @override
  String toString() => 'MileageCloudSyncException';
}

/// 里程紀錄對外的資料入口：本機歷史查詢、新增／刪除、舊資料搬移、雲端合併。
///
/// 本機優先：所有寫入先落本機資料庫，再同步雲端（有 uid 時）；
/// 本機失敗直接拋出，雲端失敗拋 [MileageCloudSyncException]。
class MileageHistoryRepository {
  MileageHistoryRepository({
    MileageHistoryStore? store,
    MileageCloud Function()? cloud,
    DateTime Function()? clock,
  })  : _store = store ?? MileageHistoryStore(),
        _cloudFactory = cloud ?? FirestoreMileageCloud.new,
        _clock = clock ?? DateTime.now;

  /// 舊版里程頁把鐵道紀錄存在 SharedPreferences 的這個 key。
  static const legacyPrefsKey = 'rail_mileage_records';

  final MileageHistoryStore _store;
  final MileageCloud Function() _cloudFactory;
  MileageCloud? _cloudInstance;
  // 延後到真的需要雲端時才建立（Firebase 未初始化也能使用本機紀錄）。
  MileageCloud get _cloud => _cloudInstance ??= _cloudFactory();
  final DateTime Function() _clock;

  Future<void>? _migration;

  DateTime now() => _clock();

  /// 第一次讀取前，把舊版 SharedPreferences 的鐵道紀錄搬進資料庫（只做一次）。
  /// 寫入資料庫成功後才移除舊 key；失敗拋出，下次再試。
  Future<void> _ensureMigrated() =>
      _migration ??= _migrateLegacy().catchError((Object e) {
        _migration = null;
        throw e;
      });

  Future<void> _migrateLegacy() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = prefs.getStringList(legacyPrefsKey);
    if (payload == null) return;
    final trips = <MileageTrip>[];
    for (final item in payload) {
      try {
        final decoded = json.decode(item);
        if (decoded is Map<String, dynamic>) {
          trips.add(MileageTrip.fromLegacyJson(decoded));
        }
      } on FormatException {
        // 毀損的單筆舊資料略過，不阻擋其他紀錄搬移。
      }
    }
    await _store.insertMissing(trips);
    await prefs.remove(legacyPrefsKey);
  }

  /// 依條件查詢（新到舊）。
  Future<List<MileageTrip>> query(MileageHistoryFilter filter) async {
    await _ensureMigrated();
    return _store.query(range: filter.resolve(_clock()), kinds: filter.kinds);
  }

  /// 新增一筆；[uid] 不為 null 時同步雲端。
  Future<void> add(MileageTrip trip, {String? uid}) async {
    await _ensureMigrated();
    await _store.upsertAll([trip]);
    if (uid == null) return;
    try {
      await _cloud.upsert(uid, trip);
    } on Exception catch (e) {
      throw MileageCloudSyncException(e);
    }
  }

  /// 刪除一筆；[uid] 不為 null 時一併刪除雲端副本。
  Future<void> delete(MileageTrip trip, {String? uid}) =>
      deleteAll([trip], uid: uid);

  /// 刪除多筆（先本機、再雲端）。回傳本機刪除筆數。
  Future<int> deleteAll(List<MileageTrip> trips, {String? uid}) async {
    await _ensureMigrated();
    final deleted = await _store.deleteIds(trips.map((t) => t.id));
    if (uid == null) return deleted;
    Exception? failure;
    for (final t in trips) {
      try {
        await _cloud.delete(uid, t);
      } on Exception catch (e) {
        failure ??= e;
      }
    }
    if (failure != null) throw MileageCloudSyncException(failure);
    return deleted;
  }

  /// 刪除符合條件的全部紀錄。回傳刪除筆數。
  Future<int> deleteMatching(MileageHistoryFilter filter, {String? uid}) async {
    final trips = await query(filter);
    return deleteAll(trips, uid: uid);
  }

  /// 下載雲端紀錄，寫入本機沒有的部分（本機優先）。回傳新增筆數。
  Future<int> pullFromCloud(String uid) async {
    await _ensureMigrated();
    final remote = await _cloud.download(uid);
    return _store.insertMissing(remote);
  }
}

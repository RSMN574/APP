import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/achievement.dart';
import '../model/footprint_models.dart';
import '../services/footprint_cloud_store.dart';
import '../services/footprint_settings_store.dart';
import '../services/footprint_store.dart';

/// 足跡資料變動（打卡、同步、清除）。畫面與解鎖提示訂閱 [FootprintRepository.changes]。
class FootprintChange {
  const FootprintChange({this.checkIn, this.cleared = false});

  /// 這次變動來自打卡時才有值。
  final CheckInResult? checkIn;
  final bool cleared;
}

/// 足跡資料層目前綁定的帳號（ProviderSetup 用它把登入狀態交給 [FootprintRepository]）。
class FootprintAccount {
  const FootprintAccount(this.uid);
  final String? uid;
}

/// 足跡對外的資料入口：打卡去重、成就解鎖、雲端合併、清除。
///
/// 所有寫入依序執行（同時拿到兩個定位也不會重複計次）；失敗一律拋出。
class FootprintRepository {
  FootprintRepository({
    FootprintStore? store,
    FootprintCloud Function()? cloud,
    FootprintSettingsStore settings = const FootprintSettingsStore(),
    DateTime Function()? clock,
  })  : _store = store ?? FootprintStore(),
        _cloudFactory = cloud ?? FootprintCloudStore.new,
        _settings = settings,
        _clock = clock ?? DateTime.now;

  final FootprintStore _store;
  final FootprintCloud Function() _cloudFactory;
  FootprintCloud? _cloudInstance;
  FootprintCloud get _cloud => _cloudInstance ??= _cloudFactory();
  final FootprintSettingsStore _settings;
  final DateTime Function() _clock;

  final _changes = StreamController<FootprintChange>.broadcast();
  Future<void>? _tail;

  Stream<FootprintChange> get changes => _changes.stream;

  String? _uid;

  /// 這次執行已和雲端整份合併過的帳號（之後的打卡只需逐筆備份）。
  String? _syncedUid;

  /// 目前登入的帳號（由 ProviderSetup 從 AuthProvider 轉交；登出時為 null）。
  /// 登入且「同步到雲端」開啟時，新的打卡會即時備份到 Firestore。
  void attachUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _syncedUid = null;
  }

  /// 打卡後的雲端備份：不阻塞打卡佇列，失敗只記錄（下次整份同步會補上）。
  /// 這次執行第一次備份時先整份合併，避免以本機資料覆蓋另一台裝置的紀錄。
  Future<void> _backup(FootprintCheckIn checkIn, String day,
      Map<AchievementId, DateTime> unlocked) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      if (!await _settings.cloudSync()) return;
      if (_syncedUid != uid) {
        await sync(uid);
      } else {
        await _cloud.putCheckIn(uid, checkIn, day: day, unlocked: unlocked);
      }
    } on Exception catch (e) {
      debugPrint('Footprint cloud backup failed: ${e.runtimeType}');
    }
  }

  /// 依序執行寫入：前一個失敗不影響下一個。
  /// 佇列空時不預先建立 Future（避免綁在建立時的 Zone，測試的 fake async 才能推進）。
  Future<T> _serial<T>(Future<T> Function() action) async {
    final previous = _tail;
    final done = Completer<void>();
    _tail = done.future;
    try {
      if (previous != null) await previous;
      return await action();
    } finally {
      done.complete();
      if (identical(_tail, done.future)) _tail = null;
    }
  }

  void _emit(FootprintChange change) {
    if (!_changes.isClosed) _changes.add(change);
  }

  Future<FootprintSnapshot> load() => _store.load();

  /// 記錄一次「目前在 [visit] 這一區」。
  ///
  /// - 沒去過：新增打卡（次數 1）。
  /// - 去過、而且上一次打卡就是這一區、同一天：視為同一次停留，不寫入。
  /// - 其他（離開後再回來、隔天再來）：次數 +1。
  Future<CheckInResult> recordVisit(DistrictVisit visit) => _serial(() async {
        final now = _clock();
        final day = footprintDayKey(now);
        final before = await _store.load();

        FootprintCheckIn? existing;
        FootprintCheckIn? latest;
        for (final c in before.checkIns) {
          if (c.key == visit.key) existing = c;
          if (latest == null || c.lastVisitedAt.isAfter(latest.lastVisitedAt)) {
            latest = c;
          }
        }

        final sameStay = existing != null &&
            latest?.key == existing.key &&
            footprintDayKey(existing.lastVisitedAt) == day &&
            before.visitDays.contains(day);
        if (sameStay) {
          return CheckInResult(
              checkIn: existing, isNewDistrict: false, counted: false);
        }

        final updated = existing == null
            ? FootprintCheckIn(
                city: visit.city,
                town: visit.town,
                townCode: visit.townCode,
                firstVisitedAt: now,
                lastVisitedAt: now,
                visitCount: 1,
              )
            : existing.copyWith(
                lastVisitedAt: now,
                visitCount: existing.visitCount + 1,
                townCode: existing.townCode.isEmpty ? visit.townCode : null,
              );

        final after = FootprintSnapshot(
          checkIns: [
            for (final c in before.checkIns)
              if (c.key != updated.key) c,
            updated,
          ],
          visitDays: {...before.visitDays, day},
          unlocked: before.unlocked,
        );
        final newly = [
          for (final p in AchievementRules.evaluate(after))
            if (p.achieved && !before.unlocked.containsKey(p.id))
              p.withUnlockedAt(now),
        ];

        await _store.save(
          checkIns: [updated],
          days: [day],
          unlocked: {for (final p in newly) p.id: now},
        );
        final result = CheckInResult(
          checkIn: updated,
          isNewDistrict: existing == null,
          counted: true,
          newlyUnlocked: newly,
        );
        _emit(FootprintChange(checkIn: result));
        unawaited(_backup(updated, day, {for (final p in newly) p.id: now}));
        return result;
      });

  /// 本機與雲端雙向合併後寫回兩邊。回傳合併後的足跡。
  Future<FootprintSnapshot> sync(String uid) => _serial(() async {
        final local = await _store.load();
        final remote = await _cloud.download(uid);
        final merged = merge(local, remote, now: _clock());
        await _store.save(
            checkIns: merged.checkIns,
            days: merged.visitDays,
            unlocked: merged.unlocked);
        await _cloud.upload(uid, merged);
        if (uid == _uid) _syncedUid = uid;
        _emit(const FootprintChange());
        return merged;
      });

  /// 合併兩份足跡（純函式）：同一區取最早／最近／較大次數，日期取聯集，
  /// 成就取較早的解鎖時間；合併後新達成、兩邊都沒記錄的成就以 [now] 解鎖。
  static FootprintSnapshot merge(FootprintSnapshot a, FootprintSnapshot b,
      {required DateTime now}) {
    final byKey = <String, FootprintCheckIn>{
      for (final c in a.checkIns) c.key: c
    };
    for (final c in b.checkIns) {
      final mine = byKey[c.key];
      byKey[c.key] = mine == null ? c : mine.mergeWith(c);
    }
    final unlocked = Map<AchievementId, DateTime>.of(a.unlocked);
    b.unlocked.forEach((id, at) {
      final mine = unlocked[id];
      if (mine == null || at.isBefore(mine)) unlocked[id] = at;
    });
    final merged = FootprintSnapshot(
      checkIns: byKey.values.toList()
        ..sort((x, y) => y.firstVisitedAt.compareTo(x.firstVisitedAt)),
      visitDays: {...a.visitDays, ...b.visitDays},
      unlocked: unlocked,
    );
    for (final p in AchievementRules.evaluate(merged)) {
      if (p.achieved) unlocked.putIfAbsent(p.id, () => now);
    }
    return merged.copyWith(unlocked: unlocked);
  }

  /// 清除足跡：先清本機（隱私優先，離線也能清），再刪雲端副本（[uid] 不為 null 時）。
  /// 雲端刪除失敗會拋出，本機已清除；呼叫端可再試一次。
  Future<void> clear({String? uid}) => _serial(() async {
        await _store.clear();
        _emit(const FootprintChange(cleared: true));
        if (uid != null) await _cloud.deleteAll(uid);
      });

  Future<bool> autoCheckInEnabled() => _settings.autoCheckIn();
  Future<void> setAutoCheckIn(bool value) => _settings.setAutoCheckIn(value);
  Future<bool> cloudSyncEnabled() => _settings.cloudSync();
  Future<void> setCloudSync(bool value) => _settings.setCloudSync(value);

  void dispose() => _changes.close();
}

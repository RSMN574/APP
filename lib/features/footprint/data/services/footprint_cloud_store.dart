import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../sync/data/services/schedule_cloud_store.dart';
import '../model/achievement.dart';
import '../model/footprint_models.dart';

/// 足跡雲端副本的介面（測試以記憶體實作取代 Firestore）。
abstract interface class FootprintCloud {
  Future<FootprintSnapshot> download(String uid);
  Future<void> upload(String uid, FootprintSnapshot snapshot);

  /// 即時備份一次打卡：與雲端同一區的紀錄合併後寫回，打卡日期與成就以聯集寫入。
  Future<void> putCheckIn(
    String uid,
    FootprintCheckIn checkIn, {
    required String day,
    Map<AchievementId, DateTime> unlocked = const {},
  });

  Future<void> deleteAll(String uid);
}

/// 足跡的雲端副本（登入且「同步到雲端」開啟時使用；預設開啟）。
///
/// 位置沿用使用者資料模式：`users/{uid}/footprints/{行政區}` 每區一份，
/// `users/{uid}/footprint_meta/summary` 保存打卡日期與成就解鎖時間。
/// Firestore 規則（`firestore.rules`）已限制只有本人可讀寫 `users/{uid}/**`。
class FootprintCloudStore implements FootprintCloud {
  FootprintCloudStore({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  static const footprintsCollection = 'footprints';
  static const metaCollection = 'footprint_meta';
  static const summaryDoc = 'summary';

  final FirebaseFirestore? _firestoreOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection(ScheduleCloudStore.usersCollection).doc(uid);

  CollectionReference<Map<String, dynamic>> footprints(String uid) =>
      _user(uid).collection(footprintsCollection);

  DocumentReference<Map<String, dynamic>> summary(String uid) =>
      _user(uid).collection(metaCollection).doc(summaryDoc);

  /// 文件 ID 不可含 `/`：以 base64url 編碼行政區鍵值。
  static String documentId(String key) =>
      base64Url.encode(utf8.encode(key)).replaceAll('=', '');

  @override
  Future<FootprintSnapshot> download(String uid) async {
    final docs = await footprints(uid).get();
    final meta = await summary(uid).get();
    final data = meta.data() ?? const <String, dynamic>{};
    final rawDays = data['days'];
    final rawAchievements = data['achievements'];
    return FootprintSnapshot(
      checkIns: [
        for (final d in docs.docs)
          if (_checkInFrom(d.data()) case final c?) c,
      ],
      visitDays: {
        if (rawDays is List)
          for (final d in rawDays) '$d',
      },
      unlocked: {
        if (rawAchievements is Map)
          for (final e in rawAchievements.entries)
            if ((AchievementId.tryParse('${e.key}'), e.value)
                case (final id?, final int ms))
              id: DateTime.fromMillisecondsSinceEpoch(ms),
      },
    );
  }

  /// 寫入整份足跡（同步時先合併再上傳，覆寫是安全的）。
  @override
  Future<void> upload(String uid, FootprintSnapshot s) async {
    var batch = _firestore.batch();
    var pending = 0;
    for (final c in s.checkIns) {
      batch.set(footprints(uid).doc(documentId(c.key)), _checkInData(c));
      if (++pending == 400) {
        await batch.commit();
        batch = _firestore.batch();
        pending = 0;
      }
    }
    batch.set(summary(uid), {
      'days': (s.visitDays.toList()..sort()),
      'achievements': {
        for (final e in s.unlocked.entries)
          e.key.name: e.value.millisecondsSinceEpoch
      },
      'syncedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  /// 以交易讀回雲端同一區的紀錄再合併（另一台裝置的次數不會被覆蓋）；
  /// 打卡日期用 `arrayUnion`、成就用欄位合併，不覆寫其他日期與成就。
  @override
  Future<void> putCheckIn(
    String uid,
    FootprintCheckIn checkIn, {
    required String day,
    Map<AchievementId, DateTime> unlocked = const {},
  }) {
    final ref = footprints(uid).doc(documentId(checkIn.key));
    return _firestore.runTransaction((tx) async {
      final remote = _checkInFrom((await tx.get(ref)).data() ?? const {});
      tx.set(ref,
          _checkInData(remote == null ? checkIn : checkIn.mergeWith(remote)));
      tx.set(
        summary(uid),
        {
          'days': FieldValue.arrayUnion([day]),
          if (unlocked.isNotEmpty)
            'achievements': {
              for (final e in unlocked.entries)
                e.key.name: e.value.millisecondsSinceEpoch
            },
          'syncedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });
  }

  static Map<String, Object?> _checkInData(FootprintCheckIn c) => {
        'city': c.city,
        'town': c.town,
        'townCode': c.townCode,
        'firstVisitedAt': c.firstVisitedAt.millisecondsSinceEpoch,
        'lastVisitedAt': c.lastVisitedAt.millisecondsSinceEpoch,
        'visitCount': c.visitCount,
        'syncedAt': FieldValue.serverTimestamp(),
      };

  /// 刪除雲端足跡（清除足跡、刪除帳號時使用）。
  @override
  Future<void> deleteAll(String uid) async {
    final snapshot = await footprints(uid).get();
    for (var i = 0; i < snapshot.docs.length; i += 400) {
      final batch = _firestore.batch();
      for (final doc in snapshot.docs.skip(i).take(400)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
    await summary(uid).delete();
  }

  static FootprintCheckIn? _checkInFrom(Map<String, dynamic> m) {
    final city = m['city'];
    final town = m['town'];
    final first = m['firstVisitedAt'];
    final last = m['lastVisitedAt'];
    if (city is! String || town is! String || first is! int || last is! int) {
      return null;
    }
    return FootprintCheckIn(
      city: city,
      town: town,
      townCode: m['townCode'] is String ? m['townCode'] as String : '',
      firstVisitedAt: DateTime.fromMillisecondsSinceEpoch(first),
      lastVisitedAt: DateTime.fromMillisecondsSinceEpoch(last),
      visitCount: m['visitCount'] is int ? m['visitCount'] as int : 1,
    );
  }
}

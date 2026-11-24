import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/flight_mileage_record.dart';

class FlightMileageRepository {
  FlightMileageRepository({FirebaseFirestore? firestore}) : _injected = firestore;

  final FirebaseFirestore? _injected;

  /// 延後到第一次真正讀寫雲端時才取得 Firestore。
  /// 建構時就呼叫 `FirebaseFirestore.instance`，在 Firebase 未初始化（例如初始化失敗、
  /// 改走 `UnavailableAuthRepository`）時會讓里程頁一開啟就拋 `[core/no-app]`；
  /// 未登入時頁面只用本機紀錄，根本不需要 Firestore。
  FirebaseFirestore get _firestore => _injected ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('flight_records');

  Stream<List<FlightMileageRecord>> stream(String? uid) {
    if (uid == null || uid.isEmpty) {
      return const Stream.empty();
    }
    return _collection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FlightMileageRecord.fromMap(doc.data(), overrideId: doc.id))
            .toList());
  }

  Future<List<FlightMileageRecord>> load(String uid) async {
    final snapshot = await _collection(uid).orderBy('createdAt', descending: true).get();
    return snapshot.docs
        .map((doc) => FlightMileageRecord.fromMap(doc.data(), overrideId: doc.id))
        .toList();
  }

  Future<void> upsert(String uid, FlightMileageRecord record) async {
    await _collection(uid).doc(record.id).set(record.toMap(), SetOptions(merge: true));
  }

  Future<void> delete(String uid, String id) async {
    await _collection(uid).doc(id).delete();
  }

  Future<double> totalDistance(String uid) async {
    final records = await load(uid);
    return records.fold<double>(0, (sum, item) => sum + item.distanceKm);
  }
}

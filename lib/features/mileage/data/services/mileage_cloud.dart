import '../model/mileage_trip.dart';
import '../repositories/flight_mileage_repository.dart';
import '../repositories/rail_mileage_repository.dart';

/// 里程紀錄的雲端副本（登入後才使用）。失敗一律拋出。
abstract interface class MileageCloud {
  Future<List<MileageTrip>> download(String uid);
  Future<void> upsert(String uid, MileageTrip trip);
  Future<void> delete(String uid, MileageTrip trip);
}

/// Firestore 實作：沿用既有的 `users/{uid}/rail_records`、`flight_records` 集合，
/// 舊版 App 寫入的雲端資料可直接讀回。
class FirestoreMileageCloud implements MileageCloud {
  FirestoreMileageCloud({
    RailMileageRepository? rail,
    FlightMileageRepository? flight,
  })  : _rail = rail ?? RailMileageRepository(),
        _flight = flight ?? FlightMileageRepository();

  final RailMileageRepository _rail;
  final FlightMileageRepository _flight;

  @override
  Future<List<MileageTrip>> download(String uid) async {
    final rail = await _rail.load(uid);
    final flight = await _flight.load(uid);
    return [
      ...rail.map(MileageTrip.fromRail),
      ...flight.map(MileageTrip.fromFlight),
    ];
  }

  @override
  Future<void> upsert(String uid, MileageTrip trip) => trip.kind.isRail
      ? _rail.upsert(uid, trip.toRail())
      : _flight.upsert(uid, trip.toFlight());

  @override
  Future<void> delete(String uid, MileageTrip trip) => trip.kind.isRail
      ? _rail.delete(uid, trip.id)
      : _flight.delete(uid, trip.id);
}

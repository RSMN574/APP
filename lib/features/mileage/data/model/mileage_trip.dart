import 'flight_mileage_record.dart';
import 'rail_mileage_record.dart';

/// 里程紀錄的交通類型。
enum MileageKind {
  tra,
  hsr,
  flight;

  bool get isRail => this != MileageKind.flight;

  static MileageKind parse(Object? value) => MileageKind.values.firstWhere(
        (k) => k.name == value,
        orElse: () => MileageKind.tra,
      );
}

/// 一筆里程紀錄（鐵道或航班），本機歷史資料庫與畫面共用的形狀。
///
/// - 鐵道：[number] 是車次，[carrier] 為空字串。
/// - 航班：[carrier] 是航空公司，[number] 是航班編號，[origin]／[destination] 是機場。
class MileageTrip {
  const MileageTrip({
    required this.id,
    required this.kind,
    required this.origin,
    required this.destination,
    required this.distanceKm,
    required this.travelledAt,
    this.carrier = '',
    this.number = '',
    this.note = '',
    this.rawQr = '',
    DateTime? createdAt,
  }) : _createdAt = createdAt;

  final String id;
  final MileageKind kind;
  final String origin;
  final String destination;
  final String carrier;
  final String number;
  final double distanceKm;

  /// 搭乘時間（歷史查詢依此欄位篩選與排序）。
  final DateTime travelledAt;
  final String note;
  final String rawQr;
  final DateTime? _createdAt;

  /// 建立時間；舊資料沒有時以搭乘時間代替。
  DateTime get createdAt => _createdAt ?? travelledAt;

  Map<String, Object?> toRow() => {
        'id': id,
        'kind': kind.name,
        'origin': origin,
        'destination': destination,
        'carrier': carrier,
        'number': number,
        'distance_km': distanceKm,
        'travelled_at': travelledAt.millisecondsSinceEpoch,
        'note': note,
        'raw_qr': rawQr,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory MileageTrip.fromRow(Map<String, Object?> row) => MileageTrip(
        id: '${row['id']}',
        kind: MileageKind.parse(row['kind']),
        origin: '${row['origin'] ?? ''}',
        destination: '${row['destination'] ?? ''}',
        carrier: '${row['carrier'] ?? ''}',
        number: '${row['number'] ?? ''}',
        distanceKm: (row['distance_km'] as num? ?? 0).toDouble(),
        travelledAt:
            DateTime.fromMillisecondsSinceEpoch(row['travelled_at'] as int),
        note: '${row['note'] ?? ''}',
        rawQr: '${row['raw_qr'] ?? ''}',
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
      );

  /// 舊版 SharedPreferences（`rail_mileage_records`）的 JSON。
  /// 格式不符時拋出 [FormatException]。
  factory MileageTrip.fromLegacyJson(Map<String, dynamic> json) {
    final id = json['id'];
    final created = DateTime.tryParse('${json['createdAt']}');
    final distance = json['distanceKm'];
    if (id == null || created == null || distance is! num) {
      throw const FormatException('Invalid legacy mileage record');
    }
    return MileageTrip(
      id: '$id',
      kind: json['operator'] == 'hsr' ? MileageKind.hsr : MileageKind.tra,
      origin: '${json['origin'] ?? ''}',
      destination: '${json['destination'] ?? ''}',
      number: '${json['trainNo'] ?? ''}',
      distanceKm: distance.toDouble(),
      rawQr: '${json['rawQr'] ?? ''}',
      travelledAt: created,
    );
  }

  factory MileageTrip.fromRail(RailMileageRecord r) => MileageTrip(
        id: r.id,
        kind: r.operator == RailTrafficType.hsr
            ? MileageKind.hsr
            : MileageKind.tra,
        origin: r.origin,
        destination: r.destination,
        number: r.trainNo,
        distanceKm: r.distanceKm,
        rawQr: r.rawQr,
        note: r.note ?? '',
        travelledAt: r.createdAt,
      );

  factory MileageTrip.fromFlight(FlightMileageRecord r) => MileageTrip(
        id: r.id,
        kind: MileageKind.flight,
        origin: r.departureAirport,
        destination: r.arrivalAirport,
        carrier: r.airline,
        number: r.flightNo,
        distanceKm: r.distanceKm,
        note: r.note,
        travelledAt: r.travelDate,
        createdAt: r.createdAt,
      );

  /// 雲端（Firestore `rail_records`）沿用舊形狀：`createdAt` 存搭乘時間。
  RailMileageRecord toRail() => RailMileageRecord(
        id: id,
        operator:
            kind == MileageKind.hsr ? RailTrafficType.hsr : RailTrafficType.tra,
        origin: origin,
        destination: destination,
        trainNo: number,
        distanceKm: distanceKm,
        rawQr: rawQr,
        createdAt: travelledAt,
        note: note.isEmpty ? null : note,
      );

  FlightMileageRecord toFlight() => FlightMileageRecord(
        id: id,
        airline: carrier,
        flightNo: number,
        departureAirport: origin,
        arrivalAirport: destination,
        travelDate: travelledAt,
        distanceKm: distanceKm,
        note: note,
        createdAt: createdAt,
      );
}

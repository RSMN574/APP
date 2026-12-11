import '../../../../core/city/taiwan_city.dart';
import 'achievement.dart';
import 'taiwan_towns.dart';

/// 一次「到達某行政區」的事件（由 GeoLocating 結果轉換而來）。
/// 足跡只保存行政區，不保存座標。
class DistrictVisit {
  const DistrictVisit({
    required this.city,
    required this.town,
    this.townCode = '',
  });

  /// 縣市的 [TaiwanCity.tdxCityName]（例如 `Taichung`）。
  final String city;

  /// 鄉鎮市區中文名稱（已正規化為「臺」）。
  final String town;
  final String townCode;

  String get key => FootprintCheckIn.keyOf(city, town);

  /// 由 TDX 縣市值（英文代碼或中文名稱）與鄉鎮名稱建立；無法辨識時回傳 null。
  static DistrictVisit? tryCreate({
    required String cityValue,
    required String townName,
    String townCode = '',
  }) {
    final city = TaiwanCity.tryParse(cityValue);
    final town = TaiwanTowns.normalize(townName);
    if (city == null || town.isEmpty) return null;
    return DistrictVisit(
        city: city.tdxCityName, town: town, townCode: townCode.trim());
  }
}

/// 一個行政區的打卡紀錄。
class FootprintCheckIn {
  const FootprintCheckIn({
    required this.city,
    required this.town,
    required this.firstVisitedAt,
    required this.lastVisitedAt,
    required this.visitCount,
    this.townCode = '',
  });

  final String city;
  final String town;
  final String townCode;
  final DateTime firstVisitedAt;
  final DateTime lastVisitedAt;

  /// 到達次數：第一次到達、離開後再回來、或隔天再次出現都算一次；
  /// 同一天停留在同一區不重複計算。
  final int visitCount;

  String get key => keyOf(city, town);

  TaiwanCity? get taiwanCity => TaiwanCity.tryParse(city);

  static String keyOf(String city, String town) =>
      '$city|${TaiwanTowns.normalize(town)}';

  FootprintCheckIn copyWith(
          {DateTime? lastVisitedAt,
          int? visitCount,
          String? townCode,
          DateTime? firstVisitedAt}) =>
      FootprintCheckIn(
        city: city,
        town: town,
        townCode: townCode ?? this.townCode,
        firstVisitedAt: firstVisitedAt ?? this.firstVisitedAt,
        lastVisitedAt: lastVisitedAt ?? this.lastVisitedAt,
        visitCount: visitCount ?? this.visitCount,
      );

  /// 合併兩台裝置的同一區紀錄：最早到達、最近到達、次數取較大值
  /// （同步可能重複執行，相加會越算越多）。
  FootprintCheckIn mergeWith(FootprintCheckIn other) {
    assert(other.key == key);
    return FootprintCheckIn(
      city: city,
      town: town,
      townCode: townCode.isNotEmpty ? townCode : other.townCode,
      firstVisitedAt: firstVisitedAt.isBefore(other.firstVisitedAt)
          ? firstVisitedAt
          : other.firstVisitedAt,
      lastVisitedAt: lastVisitedAt.isAfter(other.lastVisitedAt)
          ? lastVisitedAt
          : other.lastVisitedAt,
      visitCount: visitCount > other.visitCount ? visitCount : other.visitCount,
    );
  }

  Map<String, Object?> toRow() => {
        'key': key,
        'city': city,
        'town': town,
        'town_code': townCode,
        'first_visited_at': firstVisitedAt.millisecondsSinceEpoch,
        'last_visited_at': lastVisitedAt.millisecondsSinceEpoch,
        'visit_count': visitCount,
      };

  factory FootprintCheckIn.fromRow(Map<String, Object?> row) =>
      FootprintCheckIn(
        city: '${row['city']}',
        town: '${row['town']}',
        townCode: '${row['town_code'] ?? ''}',
        firstVisitedAt:
            DateTime.fromMillisecondsSinceEpoch(_int(row['first_visited_at'])),
        lastVisitedAt:
            DateTime.fromMillisecondsSinceEpoch(_int(row['last_visited_at'])),
        visitCount: _int(row['visit_count']),
      );

  static int _int(Object? v) => v is int ? v : int.tryParse('$v') ?? 0;

  @override
  bool operator ==(Object other) =>
      other is FootprintCheckIn &&
      other.key == key &&
      other.townCode == townCode &&
      other.firstVisitedAt == firstVisitedAt &&
      other.lastVisitedAt == lastVisitedAt &&
      other.visitCount == visitCount;

  @override
  int get hashCode =>
      Object.hash(key, townCode, firstVisitedAt, lastVisitedAt, visitCount);
}

/// 本機日期字串 `yyyy-MM-dd`（連續天數以使用者當地日期計算）。
String footprintDayKey(DateTime t) {
  final l = t.toLocal();
  return '${l.year.toString().padLeft(4, '0')}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')}';
}

/// 足跡全貌：打卡紀錄、有打卡的日期、已解鎖成就。成就規則只讀這個物件。
class FootprintSnapshot {
  const FootprintSnapshot({
    required this.checkIns,
    required this.visitDays,
    this.unlocked = const {},
  });

  static const empty = FootprintSnapshot(checkIns: [], visitDays: {});

  final List<FootprintCheckIn> checkIns;

  /// 有打卡（到達任一行政區）的日期，`yyyy-MM-dd`。
  final Set<String> visitDays;

  /// 已解鎖成就與解鎖時間。
  final Map<AchievementId, DateTime> unlocked;

  bool get isEmpty => checkIns.isEmpty;

  /// 各縣市（tdxCityName）已打卡的區數。
  Map<String, int> get townsByCity {
    final map = <String, int>{};
    for (final c in checkIns) {
      map[c.city] = (map[c.city] ?? 0) + 1;
    }
    return map;
  }

  FootprintSnapshot copyWith({Map<AchievementId, DateTime>? unlocked}) =>
      FootprintSnapshot(
          checkIns: checkIns,
          visitDays: visitDays,
          unlocked: unlocked ?? this.unlocked);
}

/// 一次打卡的結果（給提示與測試用）。
class CheckInResult {
  const CheckInResult({
    required this.checkIn,
    required this.isNewDistrict,
    required this.counted,
    this.newlyUnlocked = const [],
  });

  final FootprintCheckIn checkIn;

  /// 第一次到這一區。
  final bool isNewDistrict;

  /// 這次有沒有計入次數（同一天停留在同一區為 false）。
  final bool counted;

  /// 這次打卡新解鎖的成就。
  final List<AchievementProgress> newlyUnlocked;
}

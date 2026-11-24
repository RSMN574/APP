// TDX 捷運即時／時刻／出入口資料模型。
//
// 欄位依「公共運輸-軌道 v2」OAS（/v2/Rail/Metro/*）定義，nullable 與否照 OAS：
//   LiveBoard          → [MetroLiveArrival]
//   StationTimeTable   → [MetroStationTimetable]
//   FirstLastTimetable → [MetroFirstLast]
//   StationExit        → [MetroExit]
//   Frequency          → [MetroFrequency]
import 'metro_models.dart' show LocalizedText;

/// TDX `NameType`（Zh_tw 必填、En 選填）→ App 的中英文名稱。
LocalizedText tdxName(Object? json) {
  if (json is Map) {
    final zh = json['Zh_tw'];
    final en = json['En'];
    return LocalizedText(
      zh: zh is String && zh.isNotEmpty ? zh : null,
      en: en is String && en.isNotEmpty ? en : null,
    );
  }
  return const LocalizedText();
}

String _s(Object? v) => v is String ? v : (v?.toString() ?? '');
int? _i(Object? v) => v is int ? v : (v is num ? v.toInt() : int.tryParse('$v'));
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('$v');
DateTime? _t(Object? v) => v is String ? DateTime.tryParse(v) : null;

/// LiveBoard `ServiceStatus`（OAS：0 正常、1 尚未發車、2 交管不停靠、3 末班車已過、4 今日未營運）。
enum MetroServiceStatus {
  normal,
  notYetDeparted,
  notStopping,
  lastTrainPassed,
  notOperatingToday,
  unknown;

  static MetroServiceStatus fromCode(int? code) => switch (code) {
        0 => normal,
        1 => notYetDeparted,
        2 => notStopping,
        3 => lastTrainPassed,
        4 => notOperatingToday,
        _ => unknown,
      };
}

/// 車站別列車即時到離站看板（LiveBoard）。
class MetroLiveArrival {
  const MetroLiveArrival({
    required this.lineId,
    required this.lineName,
    required this.stationId,
    required this.tripHeadSign,
    required this.destinationId,
    required this.destinationName,
    required this.status,
    required this.estimateMinutes,
    required this.updatedAt,
    this.sourceUpdatedAt,
  });

  factory MetroLiveArrival.fromJson(Map<String, dynamic> j) => MetroLiveArrival(
        lineId: _s(j['LineID']),
        lineName: tdxName(j['LineName']),
        stationId: _s(j['StationID']),
        tripHeadSign: _s(j['TripHeadSign']),
        // OAS 同時有拼錯的 DestinationStaionID 與正確的 DestinationStationID。
        destinationId: _s(j['DestinationStationID'] ?? j['DestinationStaionID']),
        destinationName: tdxName(j['DestinationStationName']),
        status: MetroServiceStatus.fromCode(_i(j['ServiceStatus'])),
        estimateMinutes: _i(j['EstimateTime']),
        updatedAt: _t(j['UpdateTime']),
        sourceUpdatedAt: _t(j['SrcUpdateTime']),
      );

  final String lineId;
  final LocalizedText lineName;
  final String stationId;

  /// 下班車次方向描述（例如「往南港展覽館」）。
  final String tripHeadSign;
  final String destinationId;
  final LocalizedText destinationName;
  final MetroServiceStatus status;

  /// 下班車次抵達時間預估（分）；OAS 為 nullable。
  final int? estimateMinutes;
  final DateTime? updatedAt;
  final DateTime? sourceUpdatedAt;
}

/// 營運日（ServiceDay）。
class MetroServiceDay {
  const MetroServiceDay({required this.weekdays, required this.nationalHolidays, this.tag});

  factory MetroServiceDay.fromJson(Object? json) {
    final m = json is Map ? json : const {};
    return MetroServiceDay(
      weekdays: [
        m['Monday'] == true,
        m['Tuesday'] == true,
        m['Wednesday'] == true,
        m['Thursday'] == true,
        m['Friday'] == true,
        m['Saturday'] == true,
        m['Sunday'] == true,
      ],
      nationalHolidays: m['NationalHolidays'] == true,
      tag: m['ServiceTag'] is String ? m['ServiceTag'] as String : null,
    );
  }

  /// 索引 0 = 星期一（與 [DateTime.weekday] - 1 對應）。
  final List<bool> weekdays;
  final bool nationalHolidays;
  final String? tag;

  /// 是否適用於 [day] 的營運日。國定假日資料 OAS 未提供日曆，只依星期判斷。
  bool appliesTo(DateTime day) => weekdays[day.weekday - 1];
}

/// 時刻表中的一班車（時間為 OAS 定義的 hh:mm 字串）。
class MetroTimetableEntry {
  const MetroTimetableEntry({required this.sequence, required this.arrival, required this.departure, this.trainType});

  factory MetroTimetableEntry.fromJson(Map<String, dynamic> j) => MetroTimetableEntry(
        sequence: _i(j['Sequence']) ?? 0,
        arrival: _s(j['ArrivalTime']),
        departure: _s(j['DepartureTime']),
        trainType: _i(j['TrainType']),
      );

  final int sequence;
  final String arrival;
  final String departure;

  /// 0 不分車種、1 普通車、2 直達車。
  final int? trainType;
}

/// 車站別時刻表（StationTimeTable）。
class MetroStationTimetable {
  const MetroStationTimetable({
    required this.lineId,
    required this.stationId,
    required this.direction,
    required this.destinationId,
    required this.destinationName,
    required this.serviceDay,
    required this.entries,
    this.routeId,
  });

  factory MetroStationTimetable.fromJson(Map<String, dynamic> j) => MetroStationTimetable(
        lineId: _s(j['LineID']),
        routeId: j['RouteID'] is String ? j['RouteID'] as String : null,
        stationId: _s(j['StationID']),
        direction: _i(j['Direction']),
        destinationId: _s(j['DestinationStationID'] ?? j['DestinationStaionID']),
        destinationName: tdxName(j['DestinationStationName']),
        serviceDay: MetroServiceDay.fromJson(j['ServiceDay']),
        entries: [
          for (final e in (j['Timetables'] as List? ?? const []))
            if (e is Map) MetroTimetableEntry.fromJson(Map<String, dynamic>.from(e)),
        ],
      );

  final String lineId;
  final String? routeId;
  final String stationId;
  final int? direction;
  final String destinationId;
  final LocalizedText destinationName;
  final MetroServiceDay serviceDay;
  final List<MetroTimetableEntry> entries;
}

/// 首末班車（FirstLastTimetable）。
class MetroFirstLast {
  const MetroFirstLast({
    required this.lineId,
    required this.stationId,
    required this.destinationName,
    required this.firstTrain,
    required this.lastTrain,
    required this.serviceDay,
    this.tripHeadSign,
  });

  factory MetroFirstLast.fromJson(Map<String, dynamic> j) => MetroFirstLast(
        lineId: _s(j['LineID']),
        stationId: _s(j['StationID']),
        tripHeadSign: j['TripHeadSign'] is String ? j['TripHeadSign'] as String : null,
        destinationName: tdxName(j['DestinationStationName']),
        firstTrain: _s(j['FirstTrainTime']),
        lastTrain: _s(j['LastTrainTime']),
        serviceDay: MetroServiceDay.fromJson(j['ServiceDay']),
      );

  final String lineId;
  final String stationId;
  final String? tripHeadSign;
  final LocalizedText destinationName;
  final String firstTrain;
  final String lastTrain;
  final MetroServiceDay serviceDay;
}

/// 車站出入口（StationExit）。
class MetroExit {
  const MetroExit({
    required this.exitId,
    required this.name,
    required this.description,
    required this.hasStair,
    required this.escalators,
    required this.hasElevator,
    this.latitude,
    this.longitude,
  });

  factory MetroExit.fromJson(Map<String, dynamic> j) {
    final p = j['ExitPosition'];
    return MetroExit(
      exitId: _s(j['ExitID']),
      name: tdxName(j['ExitName']),
      description: _s(j['LocationDescription']),
      hasStair: j['Stair'] == true,
      escalators: _i(j['Escalator']) ?? 0,
      hasElevator: j['Elevator'] == true,
      latitude: p is Map ? _d(p['PositionLat']) : null,
      longitude: p is Map ? _d(p['PositionLon']) : null,
    );
  }

  final String exitId;
  final LocalizedText name;
  final String description;
  final bool hasStair;

  /// OAS 定義為整數（電扶梯數量／型態代碼），0 表示沒有。
  final int escalators;
  final bool hasElevator;
  final double? latitude;
  final double? longitude;
}

/// 路線班距（Frequency.Headways）。
class MetroHeadway {
  const MetroHeadway({required this.start, required this.end, required this.minMinutes, required this.maxMinutes, required this.peak});

  factory MetroHeadway.fromJson(Map<String, dynamic> j) => MetroHeadway(
        start: _s(j['StartTime']),
        end: _s(j['EndTime']),
        minMinutes: _i(j['MinHeadwayMins']) ?? 0,
        maxMinutes: _i(j['MaxHeadwayMins']) ?? 0,
        peak: _s(j['PeakFlag']),
      );

  final String start;
  final String end;
  final int minMinutes;
  final int maxMinutes;
  final String peak;
}

class MetroFrequency {
  const MetroFrequency({required this.lineId, required this.routeId, required this.serviceDay, required this.headways});

  factory MetroFrequency.fromJson(Map<String, dynamic> j) => MetroFrequency(
        lineId: _s(j['LineID']),
        routeId: _s(j['RouteID']),
        serviceDay: MetroServiceDay.fromJson(j['ServiceDay']),
        headways: [
          for (final h in (j['Headways'] as List? ?? const []))
            if (h is Map) MetroHeadway.fromJson(Map<String, dynamic>.from(h)),
        ],
      );

  final String lineId;
  final String routeId;
  final MetroServiceDay serviceDay;
  final List<MetroHeadway> headways;
}

/// 依時刻表算出的下一班（不是即時資料）。
class MetroUpcomingDeparture {
  const MetroUpcomingDeparture({
    required this.lineId,
    required this.destinationName,
    required this.at,
    required this.direction,
  });

  final String lineId;
  final LocalizedText destinationName;
  final DateTime at;
  final int? direction;

  Duration waitFrom(DateTime now) => at.difference(now);
}

/// 到站資訊來源：即時看板、預定時刻、或兩者都沒有。
enum MetroArrivalSource { live, scheduled, none }

/// 單一站碼（某系統某車站）的完整看板資料。
class MetroStationBoard {
  const MetroStationBoard({
    required this.system,
    required this.stationId,
    required this.source,
    required this.fetchedAt,
    this.live = const [],
    this.scheduled = const [],
    this.firstLast = const [],
    this.exits = const [],
    this.headway,
    this.liveSupported = false,
    this.timetableSupported = false,
    this.partialErrors = const [],
  });

  final String system;
  final String stationId;
  final MetroArrivalSource source;
  final DateTime fetchedAt;
  final List<MetroLiveArrival> live;
  final List<MetroUpcomingDeparture> scheduled;
  final List<MetroFirstLast> firstLast;
  final List<MetroExit> exits;

  /// 目前時段的預定班距（無即時資料時用於「預估等候時間」）。
  final MetroHeadway? headway;

  /// 此系統是否提供即時看板／站別時刻表（依 OAS 的 RailSystem 列舉）。
  final bool liveSupported;
  final bool timetableSupported;

  /// 部分來源失敗（例如即時看板逾時，但時刻表成功）。
  final List<String> partialErrors;

  /// 即時資料的更新時間（取最新一筆）。
  DateTime? get liveUpdatedAt {
    DateTime? latest;
    for (final a in live) {
      final t = a.updatedAt;
      if (t != null && (latest == null || t.isAfter(latest))) latest = t;
    }
    return latest;
  }
}

/// 一個看板查詢目標：TDX RailSystem + StationID（+ 用於班距的 LineID）。
///
/// [system] 必須是 TDX 的 RailSystem 代碼；後端目錄的營運商代碼請先經
/// `MetroSystemAdapter` 轉換（例如 `NTMCC` → `NTMC`、`MG` → `TRTCMG`）。
class MetroBoardTarget {
  const MetroBoardTarget({required this.system, required this.stationId, this.lineIds = const {}});
  final String system;
  final String stationId;
  final Set<String> lineIds;

  @override
  bool operator ==(Object other) =>
      other is MetroBoardTarget && other.system == system && other.stationId == stationId;

  @override
  int get hashCode => Object.hash(system, stationId);
}

/// 一個實體站「下一班車」的摘要（附近站點卡片、捷運頁共用）。
///
/// 依官方資料來源優先順序：
/// 1. 即時看板（LiveBoard）的 `EstimateTime`（分）——依官方欄位直接顯示，不自行推算到站時刻；
/// 2. 站別時刻表（StationTimeTable）——一律標示為預定，不當成即時資料。
///
/// 兩者都沒有時 [pick] 回傳空清單，UI 顯示「暫無即時資訊」，不產生任何時間。
class MetroNextArrival {
  const MetroNextArrival({
    required this.source,
    required this.lineId,
    required this.destination,
    required this.headSign,
    this.minutes,
    this.at,
    this.updatedAt,
  });

  /// [MetroArrivalSource.live] 或 [MetroArrivalSource.scheduled]。
  final MetroArrivalSource source;
  final String lineId;
  final LocalizedText destination;

  /// TDX 的 TripHeadSign（例如「往南港展覽館」）；即時資料才有。
  final String headSign;

  /// 即時：官方 EstimateTime；預定：發車時刻與現在的差（分）。
  final int? minutes;

  /// 預定發車時刻（只有預定資料有）。
  final DateTime? at;

  /// 即時：TDX UpdateTime；預定：取得時間。
  final DateTime? updatedAt;

  bool get isLive => source == MetroArrivalSource.live;

  /// 每個方向（終點站）取最近一班，最多 [maxDirections] 個方向，依等候時間排序。
  ///
  /// 只要任一站碼有即時資料，就只回傳即時資料（不把預定時刻混進「即時」清單）。
  static List<MetroNextArrival> pick(Iterable<MetroStationBoard> boards, DateTime now, {int maxDirections = 2}) {
    final live = <String, MetroNextArrival>{};
    for (final b in boards) {
      for (final a in b.live) {
        final m = a.estimateMinutes;
        if (a.status != MetroServiceStatus.normal || m == null || m < 0) continue;
        final key = '${a.lineId}/${a.destinationId.isEmpty ? a.tripHeadSign : a.destinationId}';
        final existing = live[key];
        if (existing == null || m < existing.minutes!) {
          live[key] = MetroNextArrival(
            source: MetroArrivalSource.live,
            lineId: a.lineId,
            destination: a.destinationName,
            headSign: a.tripHeadSign,
            minutes: m,
            updatedAt: a.updatedAt ?? b.fetchedAt,
          );
        }
      }
    }
    if (live.isNotEmpty) return _top(live.values, maxDirections);

    final scheduled = <String, MetroNextArrival>{};
    for (final b in boards) {
      for (final d in b.scheduled) {
        final wait = d.at.difference(now).inMinutes;
        if (wait < 0) continue;
        final key = '${d.lineId}/${d.destinationName.zh ?? d.destinationName.en ?? d.direction}';
        final existing = scheduled[key];
        if (existing == null || wait < existing.minutes!) {
          scheduled[key] = MetroNextArrival(
            source: MetroArrivalSource.scheduled,
            lineId: d.lineId,
            destination: d.destinationName,
            headSign: '',
            minutes: wait,
            at: d.at,
            updatedAt: b.fetchedAt,
          );
        }
      }
    }
    return _top(scheduled.values, maxDirections);
  }

  static List<MetroNextArrival> _top(Iterable<MetroNextArrival> items, int max) {
    final list = items.toList()..sort((a, b) => a.minutes!.compareTo(b.minutes!));
    return list.take(max).toList(growable: false);
  }
}

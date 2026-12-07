import 'dart:convert';

import 'package:com.rsmn574.app/core/transit/next_departure.dart';

/// 公車：TDX `EstimatedTimeOfArrival`（PassThrough/Station）→ [NextDeparture]。
///
/// 規則：
/// - 有 `EstimateTime`（秒）→ 即時，`departAt = now + 秒數`；
/// - 沒有即時、但 `StopStatus == 1`（尚未發車）且有 `NextBusTime` → 預定；
/// - 交管不停靠、末班已過、今日未營運或沒有任何時間 → 不產生班次。
abstract final class BusDepartureAdapter {
  /// [headsignOf] 回傳某路線某方向的終點站名稱（中、英），沒有時回傳 null。
  static List<NextDeparture> fromEstimates(
    Iterable<Map<String, dynamic>> rows, {
    required String stationNameZh,
    required String stationNameEn,
    required DateTime now,
    (String, String)? Function(String routeNameZh, int? direction)? headsignOf,
  }) {
    final result = <NextDeparture>[];
    for (final row in rows) {
      final departAt = _departAt(row, now);
      if (departAt == null) continue;
      final routeName = _localized(row['RouteName']);
      final direction = _int(row['Direction']);
      final headsign = headsignOf?.call(routeName.$1, direction);
      result.add(NextDeparture(
        mode: TransitMode.bus,
        source: departAt.$2,
        stationId: (row['StationID'] ?? row['StopID'] ?? '').toString(),
        stationNameZh: stationNameZh,
        stationNameEn: stationNameEn,
        lineId: (row['RouteID'] ?? row['RouteUID'] ?? routeName.$1).toString(),
        lineNameZh: routeName.$1,
        lineNameEn: routeName.$2,
        headsignZh: headsign?.$1 ?? '',
        headsignEn: headsign?.$2 ?? '',
        direction: direction,
        departAt: departAt.$1,
        updatedAt: _time(row['SrcUpdateTime']) ?? _time(row['UpdateTime']),
      ));
    }
    return result;
  }

  /// 後端路線資料（`DepartureStopNameZh`／`DestinationStopNameZh`…）→ 某方向的終點站。
  /// 去程（0）往終點站、返程（1）往起點站；查不到時回傳 null。
  static (String, String)? headsignFromRoute(
      Map<String, dynamic>? route, int? direction) {
    if (route == null || direction == null) return null;
    final prefix = direction == 1 ? 'DepartureStopName' : 'DestinationStopName';
    final zh = '${route['${prefix}Zh'] ?? ''}';
    final en = '${route['${prefix}En'] ?? ''}';
    if (zh.isEmpty && en.isEmpty) return null;
    return (zh, en);
  }

  /// TDX `RouteName` 欄位的中文名稱（查詢路線終點站用）。
  static String routeNameZh(dynamic raw) => _localized(raw).$1;

  static (DateTime, DepartureSource)? _departAt(
      Map<String, dynamic> row, DateTime now) {
    final status = _int(row['StopStatus']);
    // 2 交管不停靠、3 末班已過、4 今日未營運。
    if (status != null && status >= 2) return null;

    final estimate = row['EstimateTime'];
    final seconds =
        estimate is num ? estimate : num.tryParse('${estimate ?? ''}');
    if (seconds != null && seconds >= 0) {
      return (
        now.add(Duration(seconds: seconds.round())),
        DepartureSource.live
      );
    }

    final next = _time(row['NextBusTime']);
    if (next != null && !next.isBefore(now)) {
      return (next, DepartureSource.scheduled);
    }
    return null;
  }

  static DateTime? _time(dynamic raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  static int? _int(dynamic raw) =>
      raw is int ? raw : int.tryParse('${raw ?? ''}');

  /// TDX 名稱欄位：Map（`Zh_tw`／`En`）、JSON 字串或純文字。
  static (String, String) _localized(dynamic raw) {
    dynamic value = raw;
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.startsWith('{')) {
        try {
          value = json.decode(trimmed);
        } on FormatException {
          return (trimmed, trimmed);
        }
      } else {
        return (trimmed, trimmed);
      }
    }
    if (value is Map) {
      final zh = (value['Zh_tw'] ?? '').toString();
      final en = (value['En'] ?? '').toString();
      return (zh.isNotEmpty ? zh : en, en.isNotEmpty ? en : zh);
    }
    return ('', '');
  }
}

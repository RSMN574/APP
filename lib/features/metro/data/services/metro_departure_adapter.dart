import 'package:com.rsmn574.app/core/transit/next_departure.dart';

import '../model/metro_board_models.dart';
import '../model/metro_models.dart';

/// 捷運：[MetroNextArrival]（由 `MetroNextArrival.pick` 從看板挑出）→ [NextDeparture]。
abstract final class MetroDepartureAdapter {
  /// [group] 為實體站；[catalog] 用來查路線名稱（查不到時以路線代碼顯示）。
  static List<NextDeparture> fromArrivals(
    Iterable<MetroNextArrival> arrivals, {
    required MetroStationGroup group,
    required MetroCatalog catalog,
    required DateTime now,
  }) {
    final result = <NextDeparture>[];
    for (final a in arrivals) {
      if (a.source == MetroArrivalSource.none) continue;
      final departAt = a.isLive
          ? (a.minutes == null ? null : now.add(Duration(minutes: a.minutes!)))
          : (a.at ??
              (a.minutes == null
                  ? null
                  : now.add(Duration(minutes: a.minutes!))));
      if (departAt == null) continue;
      final line = _line(catalog, group, a.lineId);
      final headZh = a.destination.zh ?? _stripTo(a.headSign);
      final headEn = a.destination.en ?? '';
      result.add(NextDeparture(
        mode: TransitMode.metro,
        source: a.isLive ? DepartureSource.live : DepartureSource.scheduled,
        stationId: group.id,
        stationNameZh: group.name.zh ?? group.name.en ?? '',
        stationNameEn: group.name.en ?? group.name.zh ?? '',
        lineId: a.lineId,
        lineNameZh: line?.name.zh ?? line?.name.en ?? a.lineId,
        lineNameEn: line?.name.en ?? line?.name.zh ?? a.lineId,
        headsignZh: headZh,
        headsignEn: headEn,
        departAt: departAt,
        updatedAt: a.updatedAt,
      ));
    }
    return result;
  }

  static MetroLine? _line(
      MetroCatalog catalog, MetroStationGroup group, String lineId) {
    MetroLine? fallback;
    for (final uid in group.lineUids) {
      final line = catalog.lineByUid[uid];
      if (line == null) continue;
      if (line.id == lineId) return line;
    }
    for (final line in catalog.lines) {
      if (line.id == lineId) {
        if (line.operator == group.operator) return line;
        fallback ??= line;
      }
    }
    return fallback;
  }

  /// TripHeadSign 形如「往南港展覽館」，去掉「往」。
  static String _stripTo(String headSign) =>
      headSign.startsWith('往') ? headSign.substring(1) : headSign;
}

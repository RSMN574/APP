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

  /// 從看板取下一班：先用即時／站別時刻表（[MetroNextArrival.pick]）；兩者都沒有
  /// （例如台中捷運只提供班距）時，改用目前時段的班距，以「現在＋最長班距」作為
  /// 保守的預估班次（[DepartureSource.scheduled]，畫面會標「約」）。
  static List<NextDeparture> fromBoards(
    List<MetroStationBoard> boards, {
    required MetroStationGroup group,
    required MetroCatalog catalog,
    required DateTime now,
    int maxDirections = 8,
  }) {
    final picked = fromArrivals(
      MetroNextArrival.pick(boards, now, maxDirections: maxDirections),
      group: group,
      catalog: catalog,
      now: now,
    );
    if (picked.isNotEmpty) return picked;
    return fromHeadway(boards, group: group, catalog: catalog, now: now);
  }

  /// 只有班距時：每條路線一筆（方向未知，不填終點）。不在營運時段（沒有班距）時回傳空。
  static List<NextDeparture> fromHeadway(
    List<MetroStationBoard> boards, {
    required MetroStationGroup group,
    required MetroCatalog catalog,
    required DateTime now,
  }) {
    MetroHeadway? headway;
    for (final b in boards) {
      final h = b.headway;
      if (h == null || h.maxMinutes <= 0) continue;
      if (headway == null || h.maxMinutes < headway.maxMinutes) headway = h;
    }
    if (headway == null) return const [];
    final lines = <MetroLine>[
      for (final uid in group.lineUids)
        if (catalog.lineByUid[uid] case final line?) line,
    ];
    final departAt = now.add(Duration(minutes: headway.maxMinutes));
    final updatedAt = boards.first.fetchedAt;
    NextDeparture build(String lineId, MetroLine? line) => NextDeparture(
          mode: TransitMode.metro,
          source: DepartureSource.scheduled,
          stationId: group.id,
          stationNameZh: group.name.zh ?? group.name.en ?? '',
          stationNameEn: group.name.en ?? group.name.zh ?? '',
          lineId: lineId,
          lineNameZh: line?.name.zh ?? line?.name.en ?? lineId,
          lineNameEn: line?.name.en ?? line?.name.zh ?? lineId,
          departAt: departAt,
          updatedAt: updatedAt,
        );
    if (lines.isEmpty) return [build(group.id, null)];
    final seen = <String>{};
    return [
      for (final line in lines)
        if (seen.add(line.id)) build(line.id, line),
    ];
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

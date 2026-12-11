import 'mileage_trip.dart';

/// 歷史查詢的日期範圍選項。
enum MileageRangePreset { last30Days, thisYear, all, custom }

/// 已換算成實際時間的查詢範圍：[from] 含、[to] 不含；null 代表不限。
class MileageDateRange {
  const MileageDateRange({this.from, this.to});

  final DateTime? from;
  final DateTime? to;

  bool contains(DateTime t) =>
      (from == null || !t.isBefore(from!)) && (to == null || t.isBefore(to!));
}

/// 歷史查詢條件：日期範圍＋交通類型（[kinds] 為空代表全部類型）。
class MileageHistoryFilter {
  const MileageHistoryFilter({
    this.preset = MileageRangePreset.last30Days,
    this.customStart,
    this.customEnd,
    this.kinds = const {},
  }) : assert(preset != MileageRangePreset.custom ||
            (customStart != null && customEnd != null));

  /// 全部紀錄（主頁統計用）。
  static const everything =
      MileageHistoryFilter(preset: MileageRangePreset.all);

  final MileageRangePreset preset;

  /// 自訂範圍的起訖「日期」（含當天，時間部分忽略）。
  final DateTime? customStart;
  final DateTime? customEnd;
  final Set<MileageKind> kinds;

  /// 依 [now] 換算查詢範圍（以裝置當地日期為準）。
  MileageDateRange resolve(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (preset) {
      MileageRangePreset.last30Days => MileageDateRange(
          from: today.subtract(const Duration(days: 29)),
          to: DateTime(today.year, today.month, today.day + 1),
        ),
      MileageRangePreset.thisYear => MileageDateRange(
          from: DateTime(now.year),
          to: DateTime(now.year + 1),
        ),
      MileageRangePreset.all => const MileageDateRange(),
      MileageRangePreset.custom => MileageDateRange(
          from:
              DateTime(customStart!.year, customStart!.month, customStart!.day),
          to: DateTime(customEnd!.year, customEnd!.month, customEnd!.day + 1),
        ),
    };
  }

  bool matchesKind(MileageKind kind) => kinds.isEmpty || kinds.contains(kind);

  MileageHistoryFilter withPreset(MileageRangePreset value) =>
      MileageHistoryFilter(preset: value, kinds: kinds);

  /// 自訂範圍；起訖顛倒時自動對調。
  MileageHistoryFilter withCustomRange(DateTime start, DateTime end) {
    final swap = end.isBefore(start);
    return MileageHistoryFilter(
      preset: MileageRangePreset.custom,
      customStart: swap ? end : start,
      customEnd: swap ? start : end,
      kinds: kinds,
    );
  }

  MileageHistoryFilter withKinds(Set<MileageKind> value) =>
      MileageHistoryFilter(
        preset: preset,
        customStart: customStart,
        customEnd: customEnd,
        kinds: value,
      );

  @override
  bool operator ==(Object other) =>
      other is MileageHistoryFilter &&
      other.preset == preset &&
      other.customStart == customStart &&
      other.customEnd == customEnd &&
      other.kinds.length == kinds.length &&
      other.kinds.containsAll(kinds);

  @override
  int get hashCode => Object.hash(
      preset, customStart, customEnd, Object.hashAllUnordered(kinds));
}

/// 一組紀錄的統計：筆數、總里程、各類型里程。
class MileageSummary {
  const MileageSummary._(this.count, this.totalKm, this.byKind);

  factory MileageSummary.of(Iterable<MileageTrip> trips) {
    var count = 0;
    var total = 0.0;
    final byKind = {for (final k in MileageKind.values) k: 0.0};
    for (final t in trips) {
      count++;
      total += t.distanceKm;
      byKind[t.kind] = byKind[t.kind]! + t.distanceKm;
    }
    return MileageSummary._(count, total, Map.unmodifiable(byKind));
  }

  final int count;
  final double totalKm;
  final Map<MileageKind, double> byKind;
}

/// 依月份分組（輸入需已依搭乘時間新到舊排序，分組維持原順序）。
class MileageMonthGroup {
  const MileageMonthGroup(this.month, this.trips);

  /// 該月 1 日 00:00。
  final DateTime month;
  final List<MileageTrip> trips;

  double get totalKm => trips.fold(0, (sum, t) => sum + t.distanceKm);

  static List<MileageMonthGroup> group(List<MileageTrip> trips) {
    final groups = <MileageMonthGroup>[];
    for (final t in trips) {
      final month = DateTime(t.travelledAt.year, t.travelledAt.month);
      if (groups.isEmpty || groups.last.month != month) {
        groups.add(MileageMonthGroup(month, []));
      }
      groups.last.trips.add(t);
    }
    return groups;
  }
}

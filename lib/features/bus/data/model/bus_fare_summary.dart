import 'package:collection/collection.dart';

/// TDX `FarePricingType`：0 段次、1 里程、2 區間（站間分段）。
enum BusFarePricing { section, mileage, stage, other }

BusFarePricing busFarePricingFromTdx(Object? raw) => switch (raw) {
      0 => BusFarePricing.section,
      1 => BusFarePricing.mileage,
      2 => BusFarePricing.stage,
      _ => BusFarePricing.other,
    };

/// 一個縣市市區公車的票價概況（由 TDX `Bus/RouteFare/City/{City}` 彙整）。
///
/// 只做「這個縣市怎麼收費」的說明，不是單一路線的實際票價；
/// 一段票價取所有收費路線第一段的眾數（例外路線不影響顯示）。
class BusFareSummary {
  const BusFareSummary({
    required this.routeCount,
    required this.pricing,
    required this.freeRoutes,
    this.cashAdult,
    this.eTicketAdult,
    this.eTicketStudent,
    this.eTicketSenior,
  });

  /// 此縣市 TDX 沒有票價資料（例如 TDX 不受理該縣市的 RouteFare 查詢）。
  static const unavailable = BusFareSummary(
    routeCount: 0,
    pricing: {},
    freeRoutes: 0,
  );

  final int routeCount;
  final Map<BusFarePricing, int> pricing;
  final int freeRoutes;

  /// 段次計費的一段票：現金全票、電子票證全票／學生／敬老。
  final int? cashAdult;
  final int? eTicketAdult;
  final int? eTicketStudent;
  final int? eTicketSenior;

  bool get hasData => routeCount > 0;
  bool get hasSectionFares =>
      cashAdult != null || eTicketAdult != null || eTicketStudent != null;

  /// 路線數最多的計費方式。
  BusFarePricing? get dominant =>
      pricing.entries.sortedBy<num>((e) => -e.value).firstOrNull?.key;

  /// 由 RouteFare 原始資料彙整（純函式，方便單元測試）。
  factory BusFareSummary.fromRouteFares(List<dynamic> rows) {
    final pricing = <BusFarePricing, int>{};
    var free = 0;
    final prices = <(int, int), Map<int, int>>{};
    for (final row in rows.whereType<Map>()) {
      final type = busFarePricingFromTdx(row['FarePricingType']);
      pricing[type] = (pricing[type] ?? 0) + 1;
      final isFree = row['IsFreeBus'] == 1 || row['IsFreeBus'] == true;
      if (isFree) {
        free++;
        continue;
      }
      final sections = row['SectionFares'];
      if (sections is! List || sections.isEmpty) continue;
      final first = sections.first;
      if (first is! Map || first['Fares'] is! List) continue;
      for (final fare in (first['Fares'] as List).whereType<Map>()) {
        final ticket = fare['TicketType'];
        final cls = fare['FareClass'];
        final price = fare['Price'];
        if (ticket is! int || cls is! int || price is! num) continue;
        final counts = prices[(ticket, cls)] ??= <int, int>{};
        counts[price.round()] = (counts[price.round()] ?? 0) + 1;
      }
    }
    int? mode(int ticket, int cls) => prices[(ticket, cls)]
        ?.entries
        .sortedBy<num>((e) => -e.value)
        .firstOrNull
        ?.key;
    return BusFareSummary(
      routeCount: rows.length,
      pricing: pricing,
      freeRoutes: free,
      // TicketType 1 一般票（現金）、3 電子票證；FareClass 1 全票、2 學生、4 敬老。
      cashAdult: mode(1, 1),
      eTicketAdult: mode(3, 1),
      eTicketStudent: mode(3, 2),
      eTicketSenior: mode(3, 4),
    );
  }
}

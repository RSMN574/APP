/// 鐵路站間票價（TDX `ODFare`）。
///
/// 只呈現「單程票」（TicketType 1）的全票與優待票（半價：孩童、敬老、愛心）。
library;

/// 票價列分類。
enum RailFareKind {
  // 高鐵車廂
  thsrStandard,
  thsrBusiness,
  thsrNonReserved,
  // 臺鐵車種級距
  traTzeChiang,
  traChuKuang,
  traLocal,
}

class RailFare {
  const RailFare({required this.kind, required this.adult, this.concession});

  final RailFareKind kind;

  /// 全票（元）。
  final int adult;

  /// 優待票（元）：高鐵 FareClass 9；臺鐵孩童票 FareClass 3。沒有資料時為 null。
  final int? concession;

  @override
  bool operator ==(Object other) =>
      other is RailFare &&
      other.kind == kind &&
      other.adult == adult &&
      other.concession == concession;

  @override
  int get hashCode => Object.hash(kind, adult, concession);

  @override
  String toString() => 'RailFare($kind, $adult, $concession)';
}

int? _price(List fares, {required int fareClass, int? cabinClass}) {
  for (final f in fares) {
    if (f is! Map) continue;
    if (f['TicketType'] != 1) continue;
    if (f['FareClass'] != fareClass) continue;
    if (cabinClass != null && f['CabinClass'] != cabinClass) continue;
    final price = f['Price'];
    if (price is num && price > 0) return price.round();
  }
  return null;
}

/// 高鐵 `v2/Rail/THSR/ODFare/{from}/to/{to}`（陣列）。
///
/// CabinClass 1 標準、2 商務、3 自由座；FareClass 1 全票、9 優待。
List<RailFare> parseThsrFares(Object? body) {
  if (body is! List) {
    throw const FormatException('THSR ODFare: expected a list');
  }
  if (body.isEmpty) return const [];
  final first = body.first;
  if (first is! Map || first['Fares'] is! List) {
    throw const FormatException('THSR ODFare: missing Fares');
  }
  final fares = first['Fares'] as List;
  const cabins = {
    1: RailFareKind.thsrStandard,
    2: RailFareKind.thsrBusiness,
    3: RailFareKind.thsrNonReserved,
  };
  return [
    for (final entry in cabins.entries)
      if (_price(fares, fareClass: 1, cabinClass: entry.key) case final adult?)
        RailFare(
          kind: entry.value,
          adult: adult,
          concession: _price(fares, fareClass: 9, cabinClass: entry.key),
        ),
  ];
}

/// 臺鐵 TrainType 對應票價級距。
///
/// 依 2026-12-11 實測臺北→臺中（164.6 km）的票價歸納：1/2/3/11 同價（自強級）、
/// 4（莒光）、5/6/10 同價（復興／區間／區間快），比例與臺鐵費率相符。
/// TrainType 7 的票價（臺北→臺中 174、大甲→清水 12，約區間的一半）不符合普快
/// 費率，意義無法確認 → 不顯示，待官方文件確認後再加回。
const Map<int, RailFareKind> traTrainTypeKinds = {
  1: RailFareKind.traTzeChiang,
  2: RailFareKind.traTzeChiang,
  3: RailFareKind.traTzeChiang,
  11: RailFareKind.traTzeChiang,
  4: RailFareKind.traChuKuang,
  5: RailFareKind.traLocal,
  6: RailFareKind.traLocal,
  10: RailFareKind.traLocal,
};

/// 臺鐵 `v3/Rail/TRA/ODFare/{from}/to/{to}`（`{ ODFares: [...] }`）。
///
/// 同一起訖有兩個方向（例如繞環島的長程）；只取里程最短的方向。
/// 每個級距取該方向中的最低全票（同級距車種同價）。
List<RailFare> parseTraFares(Object? body) {
  if (body is! Map || body['ODFares'] is! List) {
    throw const FormatException('TRA ODFare: missing ODFares');
  }
  final rows = [
    for (final row in body['ODFares'] as List)
      if (row is Map && row['Fares'] is List) row,
  ];
  if (rows.isEmpty) return const [];

  double distance(Map row) {
    final d = row['TravelDistance'];
    return d is num ? d.toDouble() : double.infinity;
  }

  final shortest = rows.map(distance).reduce((a, b) => a < b ? a : b);
  final best = <RailFareKind, RailFare>{};
  for (final row in rows) {
    if (distance(row) != shortest) continue;
    final type = row['TrainType'];
    final kind = type is int ? traTrainTypeKinds[type] : null;
    if (kind == null) continue;
    final fares = row['Fares'] as List;
    final adult = _price(fares, fareClass: 1);
    if (adult == null) continue;
    final current = best[kind];
    if (current == null || adult < current.adult) {
      best[kind] = RailFare(
        kind: kind,
        adult: adult,
        concession: _price(fares, fareClass: 3),
      );
    }
  }
  return [
    for (final kind in RailFareKind.values)
      if (best[kind] case final fare?) fare,
  ];
}

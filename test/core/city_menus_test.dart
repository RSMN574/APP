import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_page.dart' as bus;
import 'package:com.rsmn574.app/features/parking/data/pages/parking_page.dart'
    as parking;
import 'package:flutter_test/flutter_test.dart';

/// 各頁城市選單都必須來自 TaiwanCity，並維持固定順序。
void main() {
  List<int> orders(Iterable<String> ids) =>
      [for (final id in ids) TaiwanCity.tryParse(id)!.sortOrder];
  bool ascending(List<int> v) =>
      [for (var i = 1; i < v.length; i++) v[i - 1] < v[i]].every((x) => x);

  test('bus city menu: 全部 first, 公路客運 last, cities in fixed order', () {
    final ids = bus.cities.map((c) => c.id).toList();
    expect(ids.first, 'all');
    expect(ids.last, 'InterCity');
    final cityIds = ids.sublist(1, ids.length - 1);
    expect(ascending(orders(cityIds)), isTrue, reason: '$cityIds');
    expect(cityIds, [
      for (final c in TaiwanCity.supporting(CityTransportType.bus))
        c.tdxCityName
    ]);
  });

  test('parking city menu follows the fixed order', () {
    final ids = parking.cities.map((c) => c.id).toList();
    expect(ids, [
      for (final c in TaiwanCity.supporting(CityTransportType.parking))
        c.tdxCityName
    ]);
    expect(ids, hasLength(21), reason: 'TDX 路外停車場涵蓋新北以外 21 縣市');
    expect(ascending(orders(ids)), isTrue);
  });
}

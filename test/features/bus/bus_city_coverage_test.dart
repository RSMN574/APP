import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/features/bus/data/repositories/bus_repository.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_route_service.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_search_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// 公車縣市清單只能由 [TaiwanCity] 產生；三處白名單必須一致且涵蓋 22 縣市＋公路客運。
void main() {
  test('公車白名單＝22 縣市 TDX 名稱＋InterCity，三處一致', () {
    final expected = {
      for (final c in TaiwanCity.all) c.tdxCityName,
      'InterCity',
    };
    expect(BusRouteService.allowedCityIds, expected);
    expect(BusSearchService.allowedCityIds, expected);
    expect(BusRepository.allCities.toSet(), expected);
    expect(BusRepository.allCities.last, 'InterCity');
    for (final id in [
      'ChanghuaCounty',
      'PingtungCounty',
      'KinmenCounty',
      'LienchiangCounty'
    ]) {
      expect(BusRepository.isSupportedCity(id), isTrue, reason: id);
    }
  });
}

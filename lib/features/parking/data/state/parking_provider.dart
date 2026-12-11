import 'package:com.rsmn574.app/core/network/request_cache.dart';
import 'package:com.rsmn574.app/features/parking/data/repositories/parking_repository.dart';
import 'package:com.rsmn574.app/features/parking/data/model/on_street_parking.dart';
import 'package:flutter/foundation.dart';

class ParkingProvider extends ChangeNotifier {
  ParkingProvider({
    ParkingRepository? repository,
    Duration liveTtl = const Duration(seconds: 30),
    Duration staticTtl = const Duration(hours: 6),
  })  : _repository = repository ?? const ParkingRepository(),
        _live = RequestCache(ttl: liveTtl),
        _static = RequestCache(ttl: staticTtl, maxEntries: 8);

  final ParkingRepository _repository;
  final RequestCache _live;

  /// 停車場基本資料一天內幾乎不變：長 TTL，切換縣市再回來不必重抓上千筆。
  final RequestCache _static;

  Future<List<dynamic>> liveStatus(String tdxCity, {bool force = false}) =>
      _live.get('live:$tdxCity', () => _repository.liveStatus(tdxCity),
          force: force);

  Future<List<dynamic>> offStreetCarParks(String tdxCity,
          {bool force = false}) =>
      _static.get(
          'static:$tdxCity', () => _repository.offStreetCarParks(tdxCity),
          force: force);

  /// 路邊停車路段：靜態資料，6 小時快取（後端代理對此路徑只快取 30 秒）。
  Future<List<OnStreetSegment>> onStreetSegments(
    String tdxCity, {
    bool force = false,
  }) =>
      _static.get(
        'onstreet:$tdxCity',
        () => _repository.onStreetSegments(tdxCity),
        force: force,
      );

  /// 路邊停車即時空位。
  Future<List<OnStreetAvailability>> onStreetAvailability(
    String tdxCity, {
    bool force = false,
  }) =>
      _live.get(
        'onstreet-live:$tdxCity',
        () => _repository.onStreetAvailability(tdxCity),
        force: force,
      );

  /// 重新整理：只清即時車位（基本資料維持快取）。
  void refresh() {
    _live.invalidate();
    notifyListeners();
  }
}

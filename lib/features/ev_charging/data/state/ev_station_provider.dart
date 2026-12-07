import 'package:com.rsmn574.app/core/network/request_cache.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/repositories/ev_station_repository.dart';
import 'package:flutter/foundation.dart';

class EvStationProvider extends ChangeNotifier {
  EvStationProvider({
    EvStationRepository? repository,
    Duration liveTtl = const Duration(seconds: 30),
    Duration staticTtl = const Duration(hours: 6),
  })  : _repository = repository ?? const EvStationRepository(),
        _live = RequestCache(ttl: liveTtl),
        _static = RequestCache(ttl: staticTtl, maxEntries: 50);

  final EvStationRepository _repository;
  final RequestCache _live;

  /// 充電站與充電槍資料一天內幾乎不變：長 TTL。
  final RequestCache _static;

  Future<List<dynamic>> connectorLiveStatus(String tdxCity, String stationId,
          {bool force = false}) =>
      _live.get('connector:$tdxCity:$stationId',
          () => _repository.connectorLiveStatus(tdxCity, stationId),
          force: force);

  /// 整個縣市各站空槍數（與單站槍況同為 30 秒即時快取）。
  Future<Map<String, EvAvailability>> cityAvailability(String tdxCity,
          {bool force = false}) =>
      _live.get(
          'availability:$tdxCity', () => _repository.cityAvailability(tdxCity),
          force: force);

  Future<List<Map<String, dynamic>>> stations(String tdxCity,
          {bool force = false}) =>
      _static.get('stations:$tdxCity', () => _repository.stations(tdxCity),
          force: force);

  Future<List<Map<String, dynamic>>> chargingPoints(
          String tdxCity, String stationId, {bool force = false}) =>
      _static.get('points:$tdxCity:$stationId',
          () => _repository.chargingPoints(tdxCity, stationId),
          force: force);

  void refresh() {
    _live.invalidate();
    notifyListeners();
  }
}

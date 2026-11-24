import 'package:com.rsmn574.app/core/network/request_cache.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/repositories/ev_station_repository.dart';
import 'package:flutter/foundation.dart';

class EvStationProvider extends ChangeNotifier {
  EvStationProvider({
    EvStationRepository? repository,
    Duration cacheTtl = const Duration(seconds: 30),
  })  : _repository = repository ?? const EvStationRepository(),
        _cache = RequestCache(ttl: cacheTtl);

  final EvStationRepository _repository;
  final RequestCache _cache;

  Future<List<dynamic>> connectorLiveStatus(String stationId,
          {bool force = false}) =>
      _cache.get('connector:$stationId',
          () => _repository.connectorLiveStatus(stationId),
          force: force);

  Future<List<Map<String, dynamic>>> stations({bool force = false}) =>
      _cache.get('stations', _repository.stations, force: force);

  Future<List<Map<String, dynamic>>> chargingPoints(String stationId,
          {bool force = false}) =>
      _cache.get(
          'points:$stationId', () => _repository.chargingPoints(stationId),
          force: force);

  void refresh() {
    _cache.invalidate();
    notifyListeners();
  }
}

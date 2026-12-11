import '../model/freeway_models.dart';
import '../services/freeway_traffic_service.dart';
import '../services/get_traffic.dart';

class TrafficRepository {
  const TrafficRepository({FreewayTrafficService Function()? freeway})
      : _freeway = freeway;

  final FreewayTrafficService Function()? _freeway;
  FreewayTrafficService get _service =>
      (_freeway ?? FreewayTrafficService.new)();

  Future<List<dynamic>> freewayRoadEvents() => fetchFreewayRoadEvent();

  Future<List<FreewaySection>> freewaySections() => _service.sections();

  Future<List<FreewayLiveTraffic>> freewayLiveTraffic() =>
      _service.liveTraffic();

  Future<List<FreewayCms>> freewayCmsSites() => _service.cmsSites();

  Future<Map<String, ({List<String> lines, DateTime? collectedAt})>>
      freewayCmsLive() => _service.cmsLive();
}

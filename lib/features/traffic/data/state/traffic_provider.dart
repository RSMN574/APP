import 'package:com.rsmn574.app/core/network/request_cache.dart';
import 'package:com.rsmn574.app/features/traffic/data/model/freeway_models.dart';
import 'package:com.rsmn574.app/features/traffic/data/repositories/traffic_repository.dart';
import 'package:flutter/foundation.dart';

class TrafficProvider extends ChangeNotifier {
  TrafficProvider({
    TrafficRepository? repository,
    Duration cacheTtl = const Duration(seconds: 30),
    Duration liveTtl = const Duration(seconds: 60),
    Duration staticTtl = const Duration(hours: 6),
  })  : _repository = repository ?? const TrafficRepository(),
        _cache = RequestCache(ttl: cacheTtl),
        _live = RequestCache(ttl: liveTtl),
        _static = RequestCache(ttl: staticTtl, maxEntries: 4);

  final TrafficRepository _repository;
  final RequestCache _cache;

  /// 路段車速、CMS 訊息：TDX 每 60 秒更新。
  final RequestCache _live;

  /// 路段與 CMS 設置點：每日更新，約 250～320 KB，長時間快取。
  final RequestCache _static;

  Future<List<dynamic>> freewayRoadEvents({bool force = false}) => _cache.get(
        'freeway-events',
        _repository.freewayRoadEvents,
        force: force,
      );

  /// 即時事件轉成模型（地圖、距離排序用）。
  Future<List<FreewayEvent>> freewayEvents({bool force = false}) async => [
        for (final e in await freewayRoadEvents(force: force))
          if (e is Map) FreewayEvent.fromJson(Map<String, dynamic>.from(e)),
      ];

  Future<List<FreewaySection>> _sections() =>
      _static.get('sections', _repository.freewaySections);

  /// 所有路段＋即時車速（沒有即時資料的路段車速為 null）。
  Future<List<FreewaySectionSpeed>> sectionSpeeds({bool force = false}) async {
    final results = await Future.wait([
      _sections(),
      _live.get('live', _repository.freewayLiveTraffic, force: force),
    ]);
    final sections = results[0] as List<FreewaySection>;
    final live = {
      for (final l in results[1] as List<FreewayLiveTraffic>) l.sectionId: l,
    };
    return [
      for (final s in sections)
        FreewaySectionSpeed(
          section: s,
          speedKmh: live[s.id]?.speedKmh,
          travelTime: live[s.id]?.travelTime,
          collectedAt: live[s.id]?.collectedAt,
        ),
    ];
  }

  /// 有訊息的 CMS（設置點座標有效者）。
  Future<List<FreewayCmsMessage>> cmsMessages({bool force = false}) async {
    final results = await Future.wait([
      _static.get('cms-sites', _repository.freewayCmsSites),
      _live.get('cms-live', _repository.freewayCmsLive, force: force),
    ]);
    final sites = results[0] as List<FreewayCms>;
    final live = results[1]
        as Map<String, ({List<String> lines, DateTime? collectedAt})>;
    return [
      for (final site in sites)
        if (live[site.id] case final l? when l.lines.isNotEmpty)
          FreewayCmsMessage(
              cms: site, lines: l.lines, collectedAt: l.collectedAt),
    ];
  }

  void refresh() {
    _cache.invalidate();
    _live.invalidate();
    notifyListeners();
  }
}

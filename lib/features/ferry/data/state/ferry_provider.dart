import 'package:com.rsmn574.app/core/network/request_cache.dart';
import 'package:flutter/foundation.dart';

import '../model/ferry_models.dart';
import '../repositories/ferry_repository.dart';

/// 船運：航線／港口／業者為靜態資料（6 小時；後端代理對 Ship/Port 只快取 30 秒），
/// 公告 1 分鐘。
class FerryProvider extends ChangeNotifier {
  FerryProvider({FerryRepository? repository})
      : _repository = repository ?? FerryRepository();

  final FerryRepository _repository;
  final RequestCache _static =
      RequestCache(ttl: const Duration(hours: 6), maxEntries: 2);
  final RequestCache _news = RequestCache(ttl: const Duration(minutes: 1));

  Future<FerryCatalog> catalog({bool force = false}) =>
      _static.get('catalog', _repository.catalog, force: force);

  Future<List<FerryNews>> news({bool force = false}) =>
      _news.get('news', () => _repository.news(), force: force);
}

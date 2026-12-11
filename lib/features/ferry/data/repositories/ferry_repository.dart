import '../model/ferry_models.dart';
import '../services/ferry_service.dart';

/// 船運資料入口。
class FerryRepository {
  FerryRepository({FerryService? service})
      : _service = service ?? FerryService();

  final FerryService _service;

  /// 航線＋港口＋業者（三份都成功才回傳；任一失敗拋出）。
  Future<FerryCatalog> catalog() async {
    final results = await Future.wait([
      _service.routes(),
      _service.ports(),
      _service.operators(),
    ]);
    return FerryCatalog(
      routes: results[0] as List<FerryRoute>,
      ports: results[1] as List<FerryPort>,
      operators: results[2] as List<FerryOperator>,
    );
  }

  /// 航運公告（停航、替代船、淡季無固定航班…），排除已過期。
  Future<List<FerryNews>> news({DateTime? now}) async {
    final at = now ?? DateTime.now();
    return [
      for (final n in await _service.news())
        if (!n.isExpired(at)) n,
    ];
  }
}

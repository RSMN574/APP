import 'package:com.rsmn574.app/database/tdx_api_client.dart';

import '../model/ferry_models.dart';

/// TDX 國內航運（v3/Ship）。失敗一律拋出；查無資料回傳空清單。
class FerryService {
  FerryService({TdxApiClient? client}) : _client = client ?? TdxApiClient();

  final TdxApiClient _client;

  static const _base = '/api/basic/v3/Ship';

  Future<List<Map<String, dynamic>>> _list(String name, String key) async {
    final body =
        await _client.get('$_base/$name', queryParams: {r'$format': 'JSON'});
    final list = body is Map ? body[key] : null;
    if (list is! List) {
      throw FormatException('TDX Ship $name: missing $key');
    }
    return [
      for (final e in list)
        if (e is Map) Map<String, dynamic>.from(e),
    ];
  }

  Future<List<FerryRoute>> routes() async => [
        for (final e in await _list('Route', 'Routes'))
          if (FerryRoute.fromJson(e) case final r?) r,
      ];

  Future<List<FerryPort>> ports() async => [
        for (final e in await _list('Port', 'Ports'))
          if (FerryPort.fromJson(e) case final p?) p,
      ];

  Future<List<FerryOperator>> operators() async => [
        for (final e in await _list('Operator', 'Operators'))
          if (FerryOperator.fromJson(e) case final o?) o,
      ];

  Future<List<FerryNews>> news() async => [
        for (final e in await _list('News', 'Newses'))
          if (FerryNews.fromJson(e) case final n?) n,
      ];
}

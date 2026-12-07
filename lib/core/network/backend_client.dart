import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../error/app_exception.dart';

/// 後端回應非 200（或網路／逾時／格式錯誤）時拋出。
///
/// 只帶狀態碼與錯誤種類，不帶 URL 或回應內容，避免被顯示到畫面上。
class BackendException implements CodedException {
  const BackendException(this.errorCode, {this.statusCode});

  @override
  final ErrorCode errorCode;

  /// HTTP 狀態碼；網路、逾時與格式錯誤時為 null。
  final int? statusCode;

  /// 依後端錯誤格式（見 server `docs/phase1_mysql_endpoints.md` 第 4 節）分類。
  static ErrorCode codeForStatus(int status) => switch (status) {
        401 || 403 => ErrorCode.auth,
        404 => ErrorCode.notFound,
        429 => ErrorCode.rateLimited,
        >= 500 => ErrorCode.server,
        _ => ErrorCode.unknown,
      };

  @override
  String toString() => 'BackendException($errorCode, status=$statusCode)';
}

/// 自家後端（[AppConfig.serviceUrl]）的唯讀 JSON 客戶端。
///
/// 取代 App 直連 MySQL（第二期）：每個端點都是固定、參數化的查詢，App 不再帶資料庫帳密。
/// - 失敗一律拋出 [BackendException]，不回傳空值（「查無資料」與「載入失敗」必須能區分）。
/// - 404 由呼叫端決定意義：[getJsonOrNull] 視為查無資料。
/// - 有 ETag 的清單端點會帶 `If-None-Match`，304 時沿用記憶體中的上一份回應。
class BackendClient {
  BackendClient({
    http.Client Function()? clientFactory,
    String? baseUrl,
    Duration timeout = const Duration(seconds: 20),
    int maxEtagEntries = 32,
  })  : _clientFactory = clientFactory ?? http.Client.new,
        _base = Uri.parse(baseUrl ?? AppConfig.serviceUrl),
        _timeout = timeout,
        _maxEtagEntries = maxEtagEntries;

  /// 全 App 共用（ETag 快取才有效）。測試可用 [debugReplaceInstance] 替換。
  static BackendClient get instance => _instance ??= BackendClient();
  static BackendClient? _instance;

  static void debugReplaceInstance(BackendClient? client) {
    _instance = client;
  }

  /// 每次請求才建立 http.Client，讓測試的 `http.runWithClient` 能攔截。
  final http.Client Function() _clientFactory;
  final Uri _base;
  final Duration _timeout;
  final int _maxEtagEntries;

  /// URL → (ETag, 已解碼的回應)。依插入順序淘汰最舊的項目。
  final LinkedHashMap<String, _EtagEntry> _etagCache = LinkedHashMap();

  /// 組出完整 URL。[path] 例如 `api/bus/names`；[query] 的值可為 Iterable（重複參數）。
  Uri uri(String path, [Map<String, Object?>? query]) {
    final segments = [
      ..._base.pathSegments.where((s) => s.isNotEmpty),
      ...path.split('/').where((s) => s.isNotEmpty),
    ];
    final params = <String, dynamic>{
      if (query != null)
        for (final entry in query.entries)
          if (entry.value != null)
            entry.key: entry.value is Iterable
                ? [for (final v in entry.value as Iterable) '$v']
                : '${entry.value}',
    };
    return _base.replace(
      pathSegments: segments,
      queryParameters: params.isEmpty ? null : params,
    );
  }

  /// GET 並解碼 JSON；非 200 一律拋出 [BackendException]。
  Future<dynamic> getJson(String path, {Map<String, Object?>? query}) async {
    final target = uri(path, query);
    final key = target.toString();
    final cached = _etagCache[key];

    final res = await _send(target, cached?.etag);
    if (res.statusCode == 304 && cached != null) {
      _touch(key, cached);
      return cached.body;
    }
    final body = _decode(res);

    final etag = res.headers['etag'];
    if (etag != null && etag.isNotEmpty) {
      _touch(key, _EtagEntry(etag, body));
    }
    return body;
  }

  /// 條件式 GET（ETag 由呼叫端保存，例如寫入 SQLite 的資料）。
  ///
  /// 伺服器回 304 時回傳 null（呼叫端沿用本地資料）；200 時回傳內容與新的 ETag；
  /// 其他狀態與網路錯誤照常拋出 [BackendException]。不經過記憶體 ETag 快取。
  Future<({Object? body, String? etag})?> getIfChanged(
    String path, {
    String? etag,
    Map<String, Object?>? query,
  }) async {
    final hasEtag = etag != null && etag.isNotEmpty;
    final res = await _send(uri(path, query), hasEtag ? etag : null);
    if (res.statusCode == 304 && hasEtag) return null;
    final body = _decode(res);
    final newEtag = res.headers['etag'];
    return (
      body: body,
      etag: newEtag == null || newEtag.isEmpty ? null : newEtag
    );
  }

  Future<http.Response> _send(Uri target, String? ifNoneMatch) async {
    final client = _clientFactory();
    try {
      return await client.get(target, headers: {
        'Accept': 'application/json',
        if (ifNoneMatch != null) 'If-None-Match': ifNoneMatch,
      }).timeout(_timeout);
    } on TimeoutException {
      throw const BackendException(ErrorCode.timeout);
    } on SocketException {
      throw const BackendException(ErrorCode.network);
    } on HandshakeException {
      throw const BackendException(ErrorCode.network);
    } on http.ClientException {
      throw const BackendException(ErrorCode.network);
    } finally {
      client.close();
    }
  }

  /// 200 → 解碼 JSON；其他狀態拋出 [BackendException]。
  static Object? _decode(http.Response res) {
    if (res.statusCode != 200) {
      throw BackendException(
        BackendException.codeForStatus(res.statusCode),
        statusCode: res.statusCode,
      );
    }
    try {
      return jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw BackendException(ErrorCode.parse, statusCode: res.statusCode);
    }
  }

  /// 404 視為「查無資料」回傳 null；其他失敗照常拋出。
  Future<dynamic> getJsonOrNull(String path,
      {Map<String, Object?>? query}) async {
    try {
      return await getJson(path, query: query);
    } on BackendException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  /// 回應必須是 JSON 陣列，每一列轉成 [legacyRow]。
  Future<List<Map<String, dynamic>>> getRows(
    String path, {
    Map<String, Object?>? query,
  }) async {
    return legacyRows(await getJson(path, query: query));
  }

  /// 回應必須是 JSON 物件，轉成 [legacyRow]；404 回傳 null。
  Future<Map<String, dynamic>?> getRowOrNull(
    String path, {
    Map<String, Object?>? query,
  }) async {
    final body = await getJsonOrNull(path, query: query);
    if (body == null) return null;
    if (body is! Map) throw const BackendException(ErrorCode.parse);
    return legacyRow(body);
  }

  void clearEtagCache() => _etagCache.clear();

  void _touch(String key, _EtagEntry entry) {
    _etagCache
      ..remove(key)
      ..[key] = entry;
    while (_etagCache.length > _maxEtagEntries) {
      _etagCache.remove(_etagCache.keys.first);
    }
  }

  /// 把後端（mysql2）的資料列轉成與 `mysql_client` 的 `row.assoc()` 相同的形狀：
  /// 欄位值一律是字串（JSON 欄位重新編碼成 JSON 字串、數字轉成字串），NULL 維持 null。
  ///
  /// 過渡用：既有的解析程式（例如 `json.decode(row['StationName'])`、`int.parse(...)`）
  /// 都假設 MySQL 直連的字串欄位，這樣遷移時不需要逐一改寫下游。
  static Map<String, dynamic> legacyRow(Map<dynamic, dynamic> row) => {
        for (final entry in row.entries)
          '${entry.key}': _legacyValue(entry.value),
      };

  static List<Map<String, dynamic>> legacyRows(Object? body) {
    if (body is! List) throw const BackendException(ErrorCode.parse);
    return [
      for (final row in body)
        if (row is Map)
          legacyRow(row)
        else
          throw const BackendException(ErrorCode.parse),
    ];
  }

  static String? _legacyValue(Object? value) => switch (value) {
        null => null,
        String v => v,
        Map() || List() => jsonEncode(value),
        bool v => v ? '1' : '0',
        _ => '$value',
      };
}

class _EtagEntry {
  const _EtagEntry(this.etag, this.body);
  final String etag;
  final Object? body;
}

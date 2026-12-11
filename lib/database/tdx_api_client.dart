import '../core/config/app_config.dart';
import '../core/error/app_exception.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/database/tdx_request_gate.dart';
import 'package:http/http.dart' as http;

typedef TdxClientFactory = http.Client Function();

class TdxRequestCancelledException implements CodedException {
  const TdxRequestCancelledException();

  @override
  ErrorCode get errorCode => ErrorCode.cancelled;

  @override
  String toString() => 'TDX request was cancelled';
}

/// TDX 請求一律經由自家後端代理（`GET {SERVICE_URL}/api/tdx/...`）。
///
/// 呼叫端照舊傳入 TDX 的網址（`https://tdx.transportdata.tw/api/basic/v2/...`），
/// 這裡改寫成後端網址、查詢字串原樣保留。後端負責 TDX Token、快取與請求合併
/// （Request Deduplication，見 server `services/tdxProxyService.js`），
/// App 不再持有 TDX Token 或 Token 服務金鑰。
class TdxApiClient {
  static const String _tdxHost = 'tdx.transportdata.tw';

  TdxApiClient({
    TdxClientFactory? clientFactory,
    String? baseUrl,
    Duration timeout = const Duration(seconds: 20),
    TdxRequestGate? gate,
    Duration rateLimitBackoff = const Duration(seconds: 1),
    Duration maxRetryAfter = const Duration(seconds: 5),
  })  : _clientFactory = clientFactory ?? http.Client.new,
        _baseUrl = baseUrl ?? AppConfig.serviceUrl,
        _timeout = timeout,
        _gate = gate,
        _rateLimitBackoff = rateLimitBackoff,
        _maxRetryAfter = maxRetryAfter;

  final TdxClientFactory _clientFactory;
  final String _baseUrl;
  final Duration _timeout;

  /// null 時使用全 App 共用的 [TdxRequestGate.shared]（各 service 多半即建即用）。
  final TdxRequestGate? _gate;

  /// 429 未帶 Retry-After 時的等待時間。
  final Duration _rateLimitBackoff;

  /// Retry-After 超過此值時不重試，直接拋出（避免畫面長時間轉圈）。
  final Duration _maxRetryAfter;

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParams,
    Future<void>? abortTrigger,
  }) async {
    final uri = Uri.https(_tdxHost, path, queryParams);
    final response = await getResponse(uri, abortTrigger: abortTrigger);
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<http.Response> getResponse(
    Uri uri, {
    Future<void>? abortTrigger,
  }) {
    return getRaw(uri, abortTrigger: abortTrigger);
  }

  /// TDX 網址 → 後端代理網址：`/api/basic/v2/Bus/...?q` → `{base}/api/tdx/basic/v2/Bus/...?q`。
  /// 路徑與查詢字串都保留原本的百分比編碼，後端原樣轉送給 TDX。
  Uri proxyUri(Uri tdxUri) {
    if (tdxUri.scheme != 'https' ||
        tdxUri.host != _tdxHost ||
        !tdxUri.path.startsWith('/api/')) {
      throw ArgumentError.value(tdxUri, 'uri', 'A TDX API URI is required');
    }
    var base = _baseUrl;
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    final rest = tdxUri.path.substring('/api/'.length);
    final prefix = base.isEmpty ? 'api/tdx' : '$base/api/tdx';
    return Uri.parse(
        tdxUri.hasQuery ? '$prefix/$rest?${tdxUri.query}' : '$prefix/$rest');
  }

  Future<http.Response> getRaw(
    Uri uri, {
    Map<String, String>? headers,
    Future<void>? abortTrigger,
  }) async {
    final target = proxyUri(uri);
    final gate = _gate ?? TdxRequestGate.shared;
    var rateLimitRetried = false;

    while (true) {
      final request = http.Request('GET', target)
        ..headers.addAll({
          if (headers != null)
            for (final entry in headers.entries)
              if (entry.key.toLowerCase() != 'authorization' &&
                  entry.key.toLowerCase() != 'accept')
                entry.key: entry.value,
          'accept': 'application/json',
        });

      // 全域並行上限：排隊時若被取消，直接以 TdxRequestCancelledException 結束。
      await gate.acquire(
        abortTrigger: abortTrigger,
        onAbort: () => const TdxRequestCancelledException(),
      );
      final client = _clientFactory();
      final http.Response response;
      Duration? rateLimitWait;
      try {
        response = await _send(client, request, abortTrigger: abortTrigger);
        if (response.statusCode == 429) {
          rateLimitWait = _rateLimitWait(response);
          // 必須在歸還名額前冷卻，否則排隊中的下一個請求會立刻送出又被 429。
          gate.coolDown(rateLimitWait ?? _rateLimitBackoff);
        }
      } finally {
        client.close();
        gate.release();
      }

      if (response.statusCode == 200) {
        return response;
      }

      // 只重試一次；重試同樣經過閘門，會排在冷卻結束之後。
      if (response.statusCode == 429 &&
          !rateLimitRetried &&
          rateLimitWait != null) {
        rateLimitRetried = true;
        continue;
      }

      // 失敗一律拋出（訊息格式供 AppErrorHandler 解析狀態碼，例如 429 → rateLimited）。
      // 不帶回應內容與網址，避免出現在日誌或畫面。
      throw TdxHttpException(response.statusCode);
    }
  }

  /// 429 的等待時間：優先採用 Retry-After（秒數或 HTTP 日期），否則用預設退避；
  /// 超過 [_maxRetryAfter] 時回傳 null，表示不重試。
  Duration? _rateLimitWait(http.Response response) {
    final header = response.headers['retry-after']?.trim();
    Duration wait = _rateLimitBackoff;
    if (header != null && header.isNotEmpty) {
      final seconds = int.tryParse(header);
      if (seconds != null) {
        wait = Duration(seconds: seconds < 0 ? 0 : seconds);
      } else {
        try {
          final diff = HttpDate.parse(header).difference(DateTime.now());
          wait = diff.isNegative ? Duration.zero : diff;
        } on HttpException {
          // 無法解析：沿用預設退避。
        } on FormatException {
          // 同上。
        }
      }
    }
    return wait > _maxRetryAfter ? null : wait;
  }

  Future<http.Response> _send(
    http.Client client,
    http.Request request, {
    Future<void>? abortTrigger,
  }) async {
    final responseFuture =
        client.send(request).then<http.Response>(http.Response.fromStream);
    final futures = <Future<http.Response>>[responseFuture];
    if (abortTrigger != null) {
      futures.add(
        abortTrigger.then<http.Response>((_) {
          client.close();
          throw const TdxRequestCancelledException();
        }),
      );
    }

    try {
      return await Future.any(futures).timeout(_timeout);
    } on TimeoutException {
      client.close();
      throw TimeoutException('TDX request timed out after $_timeout');
    }
  }
}

/// TDX（經後端代理）回傳非 200。訊息格式維持 `TDX API error: <code>`
/// （AppErrorHandler 依此解析狀態碼），另外提供 [statusCode] 讓呼叫端精準判斷，
/// 例如「此縣市未提供資料」的 400。
class TdxHttpException extends HttpException {
  const TdxHttpException(this.statusCode) : super('TDX API error: $statusCode');

  final int statusCode;
}

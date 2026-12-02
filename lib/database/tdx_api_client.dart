import '../core/error/app_exception.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/database/tdx_request_gate.dart';
import 'package:com.rsmn574.app/database/token_manager.dart';
import 'package:http/http.dart' as http;

typedef TdxTokenLoader = Future<String?> Function();
typedef TdxTokenRefresher = Future<String?> Function();
typedef TdxClientFactory = http.Client Function();

class TdxRequestCancelledException implements CodedException {
  const TdxRequestCancelledException();

  @override
  ErrorCode get errorCode => ErrorCode.cancelled;

  @override
  String toString() => 'TDX request was cancelled';
}

class TdxApiClient {
  static const String _baseUrl = 'tdx.transportdata.tw';

  TdxApiClient({
    TokenManager? tokenManager,
    TdxTokenLoader? loadToken,
    TdxTokenRefresher? refreshToken,
    TdxClientFactory? clientFactory,
    Duration timeout = const Duration(seconds: 20),
    TdxRequestGate? gate,
    Duration rateLimitBackoff = const Duration(seconds: 1),
    Duration maxRetryAfter = const Duration(seconds: 5),
  })  : _tokenManager = tokenManager ?? TokenManager(),
        _loadToken = loadToken,
        _refreshToken = refreshToken,
        _clientFactory = clientFactory ?? http.Client.new,
        _timeout = timeout,
        _gate = gate,
        _rateLimitBackoff = rateLimitBackoff,
        _maxRetryAfter = maxRetryAfter;

  final TokenManager _tokenManager;
  final TdxTokenLoader? _loadToken;
  final TdxTokenRefresher? _refreshToken;
  final TdxClientFactory _clientFactory;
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
    final uri = Uri.https(_baseUrl, path, queryParams);
    final response = await getResponse(uri, abortTrigger: abortTrigger);
    return jsonDecode(response.body);
  }

  Future<http.Response> getResponse(
    Uri uri, {
    Future<void>? abortTrigger,
  }) {
    return getRaw(uri, abortTrigger: abortTrigger);
  }

  Future<http.Response> getRaw(
    Uri uri, {
    Map<String, String>? headers,
    Future<void>? abortTrigger,
  }) async {
    if (uri.scheme != 'https' || uri.host != _baseUrl) {
      throw ArgumentError.value(uri, 'uri', 'A secure TDX API URI is required');
    }

    final gate = _gate ?? TdxRequestGate.shared;
    var token = await (_loadToken?.call() ?? _tokenManager.getToken());
    var authRetried = false;
    var rateLimitRetried = false;

    while (true) {
      if (token == null || token.isEmpty) {
        throw const HttpException('TDX token is unavailable');
      }

      final request = http.Request('GET', uri)
        ..headers.addAll({
          if (headers != null)
            for (final entry in headers.entries)
              if (entry.key.toLowerCase() != 'authorization' &&
                  entry.key.toLowerCase() != 'accept')
                entry.key: entry.value,
          HttpHeaders.authorizationHeader: 'Bearer $token',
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

      if (response.statusCode == 401 && !authRetried) {
        authRetried = true;
        token = await (_refreshToken?.call() ?? _tokenManager.refreshToken());
        continue;
      }

      // 只重試一次；重試同樣經過閘門，會排在冷卻結束之後。
      if (response.statusCode == 429 &&
          !rateLimitRetried &&
          rateLimitWait != null) {
        rateLimitRetried = true;
        continue;
      }

      // 失敗一律拋出（訊息格式供 AppErrorHandler 解析狀態碼，例如 429 → rateLimited）。
      throw HttpException(
        'TDX API error: ${response.statusCode} - ${response.body}',
      );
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

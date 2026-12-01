// 資料與 API 隔離（第五階段）：測試永遠不連到正式 API／資料庫。
//
// 三層防護：
//   1. package:http → http.runWithClient 注入 [FixtureHttpClient]，依規則回傳 fixtures。
//   2. dart:io HttpClient → HttpOverrides.global 換成假 HttpClient，同樣由 fixtures 回應
//      （實機上引擎驅動的程式碼不在測試 zone 內，package:http 會走這條路）。
//   3. Socket（mysql_client 等原始 TCP）→ IOOverrides 一律拒絕連線。
// 每一個請求都記錄在 [NetworkLog]，報告會列出「未提供 fixture 的端點」。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fixture_http_client.dart';
import 'fixtures.dart';

class NetworkRequestRecord {
  NetworkRequestRecord(this.method, this.url, this.status, this.matchedRule);
  final String method;
  final String url;
  final int status;
  final String matchedRule;
}

class NetworkLog {
  static final List<NetworkRequestRecord> requests = [];
  static final List<String> blockedSockets = [];

  /// 模擬離線：所有 HTTP 請求丟出 SocketException。
  static bool offline = false;

  /// 模擬伺服器錯誤：所有 HTTP 請求回 500。
  static bool serverError = false;

  static int get length => requests.length;
  static List<NetworkRequestRecord> since(int mark) => requests.sublist(mark.clamp(0, requests.length));
}

/// 依 [kFixtureRules] 產生回應（MockClient 與假 dart:io HttpClient 共用）。
Future<http.Response> respondFromFixtures(http.Request request) async {
  final url = request.url.toString();
  if (NetworkLog.offline) {
    NetworkLog.requests.add(NetworkRequestRecord(request.method, url, -1, 'offline'));
    throw const SocketException('offline (simulated by interaction test)');
  }
  if (NetworkLog.serverError) {
    NetworkLog.requests.add(NetworkRequestRecord(request.method, url, 500, 'serverError'));
    return http.Response('{"message":"simulated server error"}', 500);
  }
  for (final rule in kFixtureRules) {
    if (rule.matches(request)) {
      final body = rule.body(request);
      NetworkLog.requests.add(NetworkRequestRecord(request.method, url, rule.status, rule.name));
      return http.Response.bytes(
        utf8.encode(body is String ? body : jsonEncode(body)),
        rule.status,
        headers: {'content-type': 'application/json; charset=utf-8'},
        request: request,
      );
    }
  }
  NetworkLog.requests.add(NetworkRequestRecord(request.method, url, 404, '(無 fixture)'));
  return http.Response('{"message":"no fixture for $url"}', 404, request: request);
}

/// 依 [kFixtureRules] 回應的假 HTTP client。
MockClient buildFixtureClient() => MockClient(respondFromFixtures);

Future<Socket> _blockSocket(dynamic host, int port,
    {dynamic sourceAddress, int sourcePort = 0, Duration? timeout}) {
  NetworkLog.blockedSockets.add('Socket → $host:$port');
  return Future.error(SocketException('blocked by interaction test', address: null, port: port));
}

Future<ConnectionTask<Socket>> _blockStartConnect(dynamic host, int port,
    {dynamic sourceAddress, int sourcePort = 0}) {
  NetworkLog.blockedSockets.add('Socket → $host:$port');
  return Future.error(SocketException('blocked by interaction test', port: port));
}

/// 在隔離環境中執行 [body]。也設定全域 overrides，涵蓋不在此 zone 內建立的連線。
Future<T> runNetworkIsolated<T>(Future<T> Function() body) {
  HttpOverrides.global = FixtureHttpOverrides(respondFromFixtures);
  IOOverrides.global = _SocketBlocker();
  return IOOverrides.runZoned(
    () => HttpOverrides.runWithHttpOverrides(
      () => http.runWithClient(body, buildFixtureClient),
      FixtureHttpOverrides(respondFromFixtures),
    ),
    socketConnect: _blockSocket,
    socketStartConnect: _blockStartConnect,
  );
}

final class _SocketBlocker extends IOOverrides {
  @override
  Future<Socket> socketConnect(host, int port,
          {sourceAddress, int sourcePort = 0, Duration? timeout}) =>
      _blockSocket(host, port, sourceAddress: sourceAddress, sourcePort: sourcePort, timeout: timeout);

  @override
  Future<ConnectionTask<Socket>> socketStartConnect(host, int port, {sourceAddress, int sourcePort = 0}) =>
      _blockStartConnect(host, port, sourceAddress: sourceAddress, sourcePort: sourcePort);
}

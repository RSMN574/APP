// dart:io 層級的假 HttpClient：所有請求都由 fixtures 回應，不建立任何網路連線。
//
// 為何需要：實機（LiveTestWidgetsFlutterBinding）上，畫面幀與計時器由引擎驅動、
// 在測試 zone 之外執行，`http.runWithClient` 的 zone 設定不會生效，
// package:http 會改建 IOClient → dart:io HttpClient。這裡透過
// `HttpOverrides.global` 讓那條路徑也走同一份 fixtures（主機與實機行為一致）。
//
// 只實作 package:http 的 IOClient 與 NetworkImage 會用到的部分，其餘成員走 noSuchMethod。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// 1×1 透明 PNG：圖片請求的回應，避免 NetworkImage 解碼錯誤被當成 App 例外。
final Uint8List kTransparentPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');

typedef FixtureResponder = Future<http.Response> Function(http.Request request);

class FixtureHttpOverrides extends HttpOverrides {
  FixtureHttpOverrides(this.respond);
  final FixtureResponder respond;

  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeHttpClient(respond);
}

class _FakeHttpClient implements HttpClient {
  _FakeHttpClient(this.respond);
  final FixtureResponder respond;

  @override
  bool autoUncompress = true;
  @override
  Duration? connectionTimeout;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
  @override
  int? maxConnectionsPerHost;
  @override
  String? userAgent;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => _FakeRequest(method, url, respond);

  @override
  Future<HttpClientRequest> open(String method, String host, int port, String path) =>
      openUrl(method, Uri(scheme: 'http', host: host, port: port, path: path));

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);
  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);
  @override
  Future<HttpClientRequest> putUrl(Uri url) => openUrl('PUT', url);
  @override
  Future<HttpClientRequest> deleteUrl(Uri url) => openUrl('DELETE', url);
  @override
  Future<HttpClientRequest> patchUrl(Uri url) => openUrl('PATCH', url);
  @override
  Future<HttpClientRequest> headUrl(Uri url) => openUrl('HEAD', url);

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHeaders implements HttpHeaders {
  final Map<String, List<String>> _m = {};

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) =>
      _m[name.toLowerCase()] = ['$value'];

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) =>
      _m.putIfAbsent(name.toLowerCase(), () => []).add('$value');

  @override
  String? value(String name) => _m[name.toLowerCase()]?.join(',');

  @override
  List<String>? operator [](String name) => _m[name.toLowerCase()];

  @override
  void remove(String name, Object value) => _m[name.toLowerCase()]?.remove('$value');

  @override
  void removeAll(String name) => _m.remove(name.toLowerCase());

  @override
  void forEach(void Function(String name, List<String> values) action) => _m.forEach(action);

  @override
  ContentType? get contentType {
    final v = value(HttpHeaders.contentTypeHeader);
    return v == null ? null : ContentType.parse(v);
  }

  @override
  set contentType(ContentType? t) {
    if (t != null) set(HttpHeaders.contentTypeHeader, t.toString());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeRequest implements HttpClientRequest {
  _FakeRequest(this.method, this.uri, this.respond);

  @override
  final String method;
  @override
  final Uri uri;
  final FixtureResponder respond;
  final BytesBuilder _body = BytesBuilder();
  final Completer<HttpClientResponse> _done = Completer();

  @override
  final HttpHeaders headers = _FakeHeaders();
  @override
  bool followRedirects = true;
  @override
  int maxRedirects = 5;
  @override
  int contentLength = -1;
  @override
  bool persistentConnection = true;
  @override
  bool bufferOutput = true;
  @override
  Encoding encoding = utf8;

  @override
  void add(List<int> data) => _body.add(data);

  @override
  void write(Object? object) => _body.add(utf8.encode('$object'));

  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.forEach(_body.add);

  @override
  Future<HttpClientResponse> get done => _done.future;

  @override
  Future<HttpClientResponse> close() async {
    if (_done.isCompleted) return _done.future;
    try {
      final HttpClientResponse response;
      if (_isImage()) {
        response = _FakeResponse(200, 'OK', kTransparentPng, {'content-type': 'image/png'});
      } else {
        final req = http.Request(method, uri)..bodyBytes = _body.takeBytes();
        headers.forEach((k, v) => req.headers[k] = v.join(','));
        final r = await respond(req);
        response = _FakeResponse(r.statusCode, r.reasonPhrase ?? '', r.bodyBytes, r.headers);
      }
      _done.complete(response);
      return response;
    } catch (e, st) {
      // 錯誤已經由 close() 回傳給呼叫端（IOClient 只等 close()，不會監聽 done）；
      // done 若無人監聽會變成「未處理的非同步錯誤」，在實機上讓情境在結束後失敗。
      _done.future.ignore();
      _done.completeError(e, st);
      rethrow;
    }
  }

  bool _isImage() {
    final accept = headers.value(HttpHeaders.acceptHeader) ?? '';
    return accept.startsWith('image/') ||
        RegExp(r'\.(png|jpe?g|gif|webp|svg)$', caseSensitive: false).hasMatch(uri.path);
  }

  @override
  void abort([Object? exception, StackTrace? stackTrace]) {
    if (!_done.isCompleted) {
      _done.future.ignore();
      _done.completeError(exception ?? const HttpException('aborted'), stackTrace);
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeResponse extends Stream<List<int>> implements HttpClientResponse {
  _FakeResponse(this.statusCode, this.reasonPhrase, this._bytes, Map<String, String> h) {
    h.forEach(headers.set);
  }

  final List<int> _bytes;
  @override
  final int statusCode;
  @override
  final String reasonPhrase;
  @override
  final HttpHeaders headers = _FakeHeaders();
  @override
  int get contentLength => _bytes.length;
  @override
  bool get isRedirect => false;
  @override
  List<RedirectInfo> get redirects => const [];
  @override
  bool get persistentConnection => false;
  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;
  @override
  List<Cookie> get cookies => const [];

  @override
  StreamSubscription<List<int>> listen(void Function(List<int> event)? onData,
          {Function? onError, void Function()? onDone, bool? cancelOnError}) =>
      Stream<List<int>>.value(_bytes)
          .listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:com.rsmn574.app/database/tdx_api_client.dart';

/// TDX 請求一律經後端代理 `/api/tdx/...`；App 不帶 TDX Token。
void main() {
  late List<http.BaseRequest> requests;

  TdxApiClient api({
    String baseUrl = 'https://backend.example/app',
    http.Response Function(http.BaseRequest)? respond,
  }) {
    requests = [];
    return TdxApiClient(
      baseUrl: baseUrl,
      clientFactory: () => MockClient((request) async {
        requests.add(request);
        return respond?.call(request) ??
            http.Response.bytes(utf8.encode(jsonEncode({'名稱': '紅1'})), 200,
                headers: {'content-type': 'application/json'});
      }),
    );
  }

  test('rewrites to the backend proxy without an Authorization header',
      () async {
    final client = api();
    final result = await client.get('/api/basic/v2/Bus/Route/City/Taichung',
        queryParams: {r'$format': 'JSON', r'$top': '1'});

    // 內容以 UTF-8 解碼（沒有 charset 也不會亂碼）。
    expect(result, {'名稱': '紅1'});
    final url = requests.single.url.toString();
    expect(
        url,
        'https://backend.example/app/api/tdx/basic/v2/Bus/Route/City/Taichung'
        '?%24format=JSON&%24top=1');
    expect(requests.single.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('authorization')));
    expect(requests.single.headers['accept'], 'application/json');
  });

  test('keeps percent-encoded path segments and the raw query', () {
    final client = api(baseUrl: 'https://backend.example/');
    final tdx = Uri.parse("https://tdx.transportdata.tw/api/basic/v2/Bus/"
        "EstimatedTimeOfArrival/City/Taichung/%E7%B4%851"
        "?%24filter=StopID%20eq%20'1'&%24format=JSON");
    expect(
        client.proxyUri(tdx).toString(),
        "https://backend.example/api/tdx/basic/v2/Bus/EstimatedTimeOfArrival/"
        "City/Taichung/%E7%B4%851?%24filter=StopID%20eq%20'1'&%24format=JSON");
  });

  test('caller-supplied Authorization headers are not forwarded', () async {
    final client = api();
    await client.getRaw(
        Uri.https('tdx.transportdata.tw', '/api/basic/v2/Bus/Route'),
        headers: {'Authorization': 'Bearer leaked', 'X-Trace': '1'});
    expect(requests.single.headers['authorization'], isNull);
    expect(requests.single.headers['X-Trace'], '1');
  });

  test('rejects non-TDX URLs instead of proxying them', () {
    final client = api();
    for (final uri in [
      Uri.https('evil.example', '/api/basic/v2/Bus/Route'),
      Uri.https('tdx.transportdata.tw', '/auth/realms/TDXConnect'),
      Uri.http('tdx.transportdata.tw', '/api/basic/v2/Bus/Route'),
    ]) {
      expect(() => client.proxyUri(uri), throwsArgumentError, reason: '$uri');
    }
  });

  test('backend errors throw with the status code but no body', () async {
    final client = api(respond: (_) => http.Response('secret-ish body', 502));
    await expectLater(
      client.get('/api/basic/v2/Bus/Route'),
      throwsA(isA<HttpException>()
          .having((e) => e.message, 'message', 'TDX API error: 502')),
    );
  });
}

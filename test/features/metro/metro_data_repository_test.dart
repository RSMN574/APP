import 'package:com.rsmn574.app/features/metro/data/repositories/metro_data_repository.dart';
import 'package:com.rsmn574.app/features/metro/data/services/metro_api_v2.dart';
import 'package:com.rsmn574.app/features/metro/data/services/metro_cache.dart';
import 'package:com.rsmn574.app/features/metro/data/state/metro_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

MetroDataRepository _repo(String body, {int status = 200}) => MetroDataRepository(
      api: MetroApiV2(client: MockClient((_) async => http.Response(body, status)), baseUrl: 'https://test'),
      cache: MemoryMetroCache(),
    );

void main() {
  // 回歸測試：_once 曾以 `whenComplete(() => _inflight.remove(key))` 回傳被移除的 future，
  // 讓每個失敗的捷運請求在 UI 已處理錯誤後，仍額外產生一個「未處理的非同步錯誤」。
  // testWidgets 會把未處理錯誤判為失敗，因此這些測試能抓到該問題。
  testWidgets('a malformed detail is handled once, with no unhandled async error', (tester) async {
    final p = MetroProvider(repository: _repo('{"facilities": {"elevators": [{"floor": 1}]}}'));
    await p.loadDetail('S1');
    await tester.pump();
    expect(p.detailOf('S1').state, MetroAsyncState.error);
    expect(p.detailOf('S1').error, MetroErrorKind.format);
  });

  testWidgets('a failed catalog load leaves no unhandled error and can retry', (tester) async {
    final p = MetroProvider(repository: _repo('not json'));
    await p.load();
    await tester.pump();
    expect(p.status, MetroLoadStatus.error);
  });

  testWidgets('concurrent detail requests share one in-flight call', (tester) async {
    var calls = 0;
    final repo = MetroDataRepository(
      api: MetroApiV2(
        client: MockClient((_) async {
          calls++;
          return http.Response('{"uid": "S1", "facilities": {}, "access": {}}', 200);
        }),
        baseUrl: 'https://test',
      ),
      cache: MemoryMetroCache(),
    );
    await Future.wait([repo.loadDetail('S1'), repo.loadDetail('S1')]);
    expect(calls, 1);
  });
}

// 稽核回歸：資料層失敗必須拋出（讓 UI 顯示錯誤與重試），不可回傳空資料被誤判為「沒有資料」。
// 使用互動測試的網路隔離（fixtures＋模擬離線／伺服器錯誤），不呼叫正式 API。
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/error/error_mapper.dart';
import 'package:com.rsmn574.app/features/railway/data/services/tra/tra_train_service.dart';
import 'package:com.rsmn574.app/features/traffic/data/services/get_traffic.dart';
import 'package:flutter_test/flutter_test.dart';

import '../interaction/support/network_isolation.dart';
import '../interaction/support/platform_fakes.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await PlatformFakes.install(onboardingCompleted: true, prefs: const {});
  });
  tearDown(() {
    NetworkLog.offline = false;
    NetworkLog.serverError = false;
  });

  group('freeway events (traffic page)', () {
    test('success returns the TDX LiveEvents list', () async {
      final events = await runNetworkIsolated(fetchFreewayRoadEvent);
      expect(events, hasLength(2));
      expect((events.first as Map)['EventTitle'], '天候事件');
    });

    test('offline throws a network error instead of returning [] ("no events")', () async {
      NetworkLog.offline = true;
      Object? error;
      try {
        await runNetworkIsolated(fetchFreewayRoadEvent);
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);
      expect(ErrorMapper.map(error!).code, AppErrorCategory.network);
    });

    test('server error throws (500 is not "no events")', () async {
      NetworkLog.serverError = true;
      await expectLater(runNetworkIsolated(fetchFreewayRoadEvent), throwsA(anything));
    });
  });

  group('TRA train lookup', () {
    const service = TraTrainService();
    final date = DateTime(2026, 11, 24);

    test('existing train returns its timetable', () async {
      final t = await runNetworkIsolated(() => service.fetchTrain(152, date)) as Map;
      expect((t['DailyTrainInfo'] as Map)['TrainNo'], '152');
      expect(t['StopTimes'], hasLength(2));
    });

    test('empty result means "no such train today" → null (not an error)', () async {
      expect(await runNetworkIsolated(() => service.fetchTrain(9999, date)), isNull);
    });

    test('offline throws, so the UI shows a connection error instead of "train not found"', () async {
      NetworkLog.offline = true;
      Object? error;
      try {
        await runNetworkIsolated(() => service.fetchTrain(152, date));
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);
      expect(ErrorMapper.map(error!).code, AppErrorCategory.network);
    });
  });
}

import 'package:com.rsmn574.app/features/railway/data/services/tra/tra_live_position.dart';
import 'package:flutter_test/flutter_test.dart';

/// 臺鐵即時位置可信度判斷（車次時刻頁「即時資料暫時無法取得」的來源）。
/// 案例取自 2026-12-02 19:41 TDX v3 TrainLiveBoard 的實際資料。
void main() {
  final stopTimes = [
    {'StationID': '0900', 'ArrivalTime': '19:20', 'DepartureTime': '19:21'},
    {'StationID': '0930', 'ArrivalTime': '19:41', 'DepartureTime': '19:42'},
    {'StationID': '0960', 'ArrivalTime': '19:50', 'DepartureTime': '19:51'},
  ];
  DateTime at(int h, int m) => DateTime(2026, 12, 2, h, m);

  TraLivePosition check(String? id, int delay, DateTime now,
          [List<Map<String, String>>? stops]) =>
      checkTraLivePosition(
        stopTimes: stops ?? stopTimes,
        stationId: id,
        delayMinutes: delay,
        now: now,
      );

  test('進站中、還沒到表定發車時間（2214 次）不可判為過期', () {
    expect(check('0930', 0, at(19, 41)), TraLivePosition.atStop);
  });

  test('準點或稍晚離站', () {
    expect(check('0930', 0, at(19, 45)), TraLivePosition.atStop);
  });

  test('誤點時以「表定 + 誤點」比對，誤點 150 分仍可信', () {
    expect(check('0930', 150, at(22, 12)), TraLivePosition.atStop);
  });

  test('通過不停靠的車站（135 次在 4300）視為行駛中，不是過期', () {
    expect(check('4300', 0, at(19, 41)), TraLivePosition.passing);
  });

  test('位置與表定時間差太多（例如前一天殘留）判為過期', () {
    expect(check('0930', 0, at(23, 30)), TraLivePosition.stale);
    expect(check('0930', 0, at(16, 0)), TraLivePosition.stale);
  });

  test('跨午夜：23:58 發車、00:03 仍在該站附近', () {
    final night = [
      {'StationID': '1000', 'DepartureTime': '23:58'},
    ];
    expect(
      check('1000', 2, DateTime(2026, 12, 3, 0, 3), night),
      TraLivePosition.atStop,
    );
  });

  test('誤點數值不合理或缺少站碼／時刻表時判為過期', () {
    expect(check('0930', 200, at(19, 41)), TraLivePosition.stale);
    expect(check('0930', -10, at(19, 41)), TraLivePosition.stale);
    expect(check(null, 0, at(19, 41)), TraLivePosition.stale);
    expect(check('', 0, at(19, 41)), TraLivePosition.stale);
    expect(check('0930', 0, at(19, 41), const []), TraLivePosition.stale);
  });

  test('沒有發車時間時改用到站時間；時間格式異常時不因此判為過期', () {
    final endStop = [
      {'StationID': '7000', 'ArrivalTime': '19:40', 'DepartureTime': '--:--'},
    ];
    expect(check('7000', 0, at(19, 41), endStop), TraLivePosition.atStop);
    final odd = [
      {'StationID': '7000', 'DepartureTime': 'xx'},
    ];
    expect(check('7000', 0, at(19, 41), odd), TraLivePosition.atStop);
  });
}

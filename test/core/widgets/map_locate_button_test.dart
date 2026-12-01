import 'package:com.rsmn574.app/core/location/location_models.dart';
import 'package:com.rsmn574.app/core/location/location_service.dart';
import 'package:com.rsmn574.app/core/widgets/map_locate_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/test_app.dart';
import '../city/city_auto_detector_test.dart' show FakeLocation;

class _PermLocation extends FakeLocation {
  LocationPermissionStatus permission = LocationPermissionStatus.granted;
  int settingsOpened = 0;
  @override
  Future<LocationPermissionStatus> permissionStatus() async => permission;
  @override
  Future<bool> openSettings({bool app = true}) async {
    settingsOpened++;
    return true;
  }
}

Widget _app(LocationService location, Future<void> Function(LocationFix) onLocated) => Provider<LocationService>.value(
      value: location,
      child: buildTestApp(Scaffold(
        body: Center(child: MapLocateButton(onLocated: onLocated, redetectCity: false)),
      )),
    );

void main() {
  testWidgets('granted: locates, calls onLocated with the fix, shows success', (tester) async {
    final loc = _PermLocation();
    LocationFix? got;
    await tester.pumpWidget(_app(loc, (f) async => got = f));
    await tester.tap(find.byType(MapLocateButton));
    await tester.pumpAndSettle();
    expect(got, isNotNull);
    expect(loc.lastRequestPermission, isTrue);
    expect(find.text('已更新目前位置'), findsOneWidget);
  });

  testWidgets('not yet granted: explains first; cancel does not request', (tester) async {
    final loc = _PermLocation()..permission = LocationPermissionStatus.denied;
    await tester.pumpWidget(_app(loc, (_) async {}));
    await tester.tap(find.byType(MapLocateButton));
    // 等待對話框時按鈕顯示定位中的轉圈（無限動畫），因此不用 pumpAndSettle。
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('台灣通需要你的位置來顯示附近車站與判斷所在城市。'), findsOneWidget);
    await tester.tap(find.byType(TextButton)); // 取消
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AlertDialog), findsNothing);
    expect(loc.calls, 0, reason: 'cancel must not trigger the system permission prompt');
    expect(find.byIcon(Icons.my_location_rounded), findsOneWidget, reason: 'button back to idle');
  });

  testWidgets('permanently denied: message with an Open settings action', (tester) async {
    final loc = _PermLocation()..next = const LocationResult(LocationStatus.permissionDeniedForever);
    await tester.pumpWidget(_app(loc, (_) async => fail('must not be called')));
    await tester.tap(find.byType(MapLocateButton));
    await tester.pumpAndSettle();
    expect(find.text('定位權限被永久拒絕'), findsOneWidget);
    await tester.tap(find.text('開啟設定'));
    expect(loc.settingsOpened, 1);
  });

  testWidgets('low accuracy still moves the map and says so', (tester) async {
    final loc = _PermLocation()
      ..next = LocationResult(LocationStatus.lowAccuracy, fix: FakeLocation.fix(accuracy: 2400));
    var called = 0;
    await tester.pumpWidget(_app(loc, (_) async => called++));
    await tester.tap(find.byType(MapLocateButton));
    await tester.pumpAndSettle();
    expect(called, 1);
    expect(find.textContaining('2400'), findsOneWidget);
  });

  testWidgets('a second tap while locating is ignored', (tester) async {
    final loc = _PermLocation();
    await tester.pumpWidget(_app(loc, (_) => Future<void>.delayed(const Duration(seconds: 1))));
    await tester.tap(find.byType(MapLocateButton));
    await tester.pump();
    await tester.tap(find.byType(MapLocateButton));
    await tester.pumpAndSettle();
    expect(loc.calls, 1);
  });
}

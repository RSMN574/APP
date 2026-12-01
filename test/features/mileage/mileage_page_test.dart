import 'package:com.rsmn574.app/features/auth/data/repositories/unavailable_auth_repository.dart';
import 'package:com.rsmn574.app/features/auth/data/state/auth_provider.dart';
import 'package:com.rsmn574.app/features/mileage/data/pages/mileage_page.dart';
import 'package:com.rsmn574.app/features/mileage/data/repositories/flight_mileage_repository.dart';
import 'package:com.rsmn574.app/features/mileage/data/repositories/rail_mileage_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';

// 回歸測試：實機互動爬蟲發現，Firebase 未初始化時開啟里程頁會拋
// `[core/no-app] No Firebase App '[DEFAULT]' has been created`。
// 測試環境本來就沒有初始化 Firebase，正好重現「初始化失敗、登入改走
// UnavailableAuthRepository」的情境。
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('repositories can be created without Firebase', () {
    expect(RailMileageRepository.new, returnsNormally);
    expect(FlightMileageRepository.new, returnsNormally);
  });

  testWidgets('mileage page opens and works locally when Firebase is unavailable', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(repository: const UnavailableAuthRepository()),
        child: buildTestApp(const MileagePage()),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(tester.takeException(), isNull);
    expect(find.byType(MileagePage), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
  });
}

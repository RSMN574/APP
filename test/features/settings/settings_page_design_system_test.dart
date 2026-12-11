// 第三十一批：設定頁改用設計系統元件（AppGroupedList／AppListTile／
// AppSwitchTile／AppRadioGroup／showAppDialog）。
//
// 以整合情境的 App 殼（與 main() 相同的 Provider，網路走 fixtures）驗證：
// 主題單選對話框、資料來源（地圖改台灣通地圖）、清除數據庫的破壞性確認。
import 'dart:async';

import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/features/settings/data/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../interaction/support/app_harness.dart';
import '../../interaction/support/network_isolation.dart';
import '../../interaction/support/scenarios.dart' show pumpFor, pumpUntil;

void main() {
  testWidgets(
      'settings: theme radio dialog, map data source, destructive clear confirm',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        // 統計開關（Final Release Audit）：用不連 Firebase 的服務實例。
        final analytics = AnalyticsService(debugBuild: false);
        AnalyticsService.resetForTest(analytics);
        await launchApp(tester);
        unawaited(tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(
                MaterialPageRoute<void>(builder: (_) => const SettingsPage())));
        await pumpUntil(
            tester, () => find.text('資料管理').evaluate().isNotEmpty ? true : null,
            label: 'settings');
        // 開關列：AppSwitchTile（整列可點、MergeSemantics）。
        expect(find.byType(AppSwitchTile), findsNWidgets(3));
        final list0 = find
            .ancestor(of: find.text('資料管理'), matching: find.byType(Scrollable))
            .first;

        // 使用統計開關：預設開；關閉後服務停止收集並寫入偏好設定。
        await tester.scrollUntilVisible(find.text('傳送使用統計'), 200,
            scrollable: list0);
        expect(analytics.userEnabled.value, isTrue);
        await tester.tap(find.text('傳送使用統計'));
        await pumpFor(tester, const Duration(milliseconds: 300));
        expect(analytics.userEnabled.value, isFalse);
        expect(analytics.isCollecting, isFalse);
        await tester.tap(find.text('傳送使用統計'));
        await pumpFor(tester, const Duration(milliseconds: 300));
        expect(analytics.isCollecting, isTrue);
        await tester.scrollUntilVisible(find.text('深色模式'), -200,
            scrollable: list0);
        expect(find.byType(AppGroupedList), findsWidgets);
        final list = find
            .ancestor(of: find.text('資料管理'), matching: find.byType(Scrollable))
            .first;

        // 主題：AppRadioGroup 單選對話框，點選即關閉。
        final themeTile = find.text('深色模式').first;
        await tester.ensureVisible(themeTile);
        await pumpFor(tester, const Duration(milliseconds: 300));
        await tester.tap(themeTile);
        await pumpUntil(
            tester,
            () => find.byType(RadioGroup<ThemeMode>).evaluate().isNotEmpty
                ? true
                : null,
            label: 'theme dialog');
        expect(find.byType(Radio<ThemeMode>), findsNWidgets(3));
        await tester.tap(find.descendant(
            of: find.byType(SimpleDialog), matching: find.text('跟隨系統')));
        await pumpFor(tester, const Duration(milliseconds: 500));
        expect(find.byType(RadioGroup<ThemeMode>), findsNothing);

        // 資料來源：地圖已改用台灣通地圖 SDK，不再列 Google Maps API。
        await tester.scrollUntilVisible(find.text('資料來源說明'), 200,
            scrollable: list);
        await tester.tap(find.text('資料來源說明'));
        await pumpUntil(
            tester,
            () => find.textContaining('OpenStreetMap').evaluate().isNotEmpty
                ? true
                : null,
            label: 'data source dialog');
        expect(find.textContaining('Google Maps'), findsNothing);
        await tester.tap(find.text('確定'));
        await pumpFor(tester, const Duration(milliseconds: 500));

        // 清除數據庫：showAppDialog 破壞性確認（紅色確認鈕）；取消不清除。
        await tester.scrollUntilVisible(find.text('清除數據庫'), 200,
            scrollable: list);
        await tester.tap(find.text('清除數據庫'));
        await pumpUntil(tester,
            () => find.text('確認清除？').evaluate().isNotEmpty ? true : null,
            label: 'clear dialog');
        final confirm = tester.widget<FilledButton>(find.ancestor(
            of: find.text('確定清除'), matching: find.byType(FilledButton)));
        final scheme = Theme.of(tester.element(find.text('確定清除'))).colorScheme;
        expect(confirm.style?.backgroundColor?.resolve(<WidgetState>{}),
            scheme.error);
        await tester.tap(find.text('取消'));
        await pumpFor(tester, const Duration(milliseconds: 500));
        expect(find.text('確認清除？'), findsNothing);
        expect(tester.takeException(), isNull);
      } finally {
        AnalyticsService.resetForTest();
        await shutdownApp(tester);
      }
    });
  }, timeout: const Timeout(Duration(minutes: 3)));
}

// 第三十三批：回饋元件統一（對話框與提示列）。
//
// - showAppDialog 新增 icon、showCancel（純說明對話框只有一顆鈕）
// - 車牌詳細資訊：自製 AlertDialog → showAppDialog(showCancel: false)
// - 捷運規劃途經站：ExpansionTile → AppExpansionTile(dense)
// - 時速表重設：寫死 grey[900] 的 AlertDialog → showAppDialog(destructive)，
//   成功提示改 showAppSnackBar(success)
import 'dart:async';

import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/features/bus/data/widgets/bubble.dart';
import 'package:com.rsmn574.app/features/metro/data/model/metro_models.dart';
import 'package:com.rsmn574.app/features/metro/data/services/metro_route_planner.dart';
import 'package:com.rsmn574.app/features/metro/data/state/metro_provider.dart';
import 'package:com.rsmn574.app/features/metro/data/widgets/metro_plan_tab.dart';
import 'package:com.rsmn574.app/features/tools/data/pages/speedometer_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/test_app.dart';
import '../interaction/support/app_harness.dart';
import '../interaction/support/network_isolation.dart';
import '../interaction/support/scenarios.dart' show pumpFor, pumpUntil;

void main() {
  group('showAppDialog', () {
    testWidgets('icon is shown; destructive tints icon and confirm with error',
        (tester) async {
      await tester.pumpWidget(buildTestApp(Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showAppDialog(context,
                title: 'T',
                message: 'M',
                icon: Icons.warning_amber_rounded,
                confirmLabel: '刪除',
                destructive: true),
            child: const Text('open'),
          ),
        ),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      final scheme =
          Theme.of(tester.element(find.byType(AlertDialog))).colorScheme;
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(dialog.iconColor, scheme.error);
      // 給了 confirmLabel → 預設顯示取消（相容既有呼叫）。
      expect(find.text('取消'), findsOneWidget);
    });

    testWidgets('showCancel: false gives a single button that returns true',
        (tester) async {
      late Future<bool?> pending;
      await tester.pumpWidget(buildTestApp(Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => pending = showAppDialog(context,
                title: 'T',
                message: 'M',
                confirmLabel: '關閉',
                showCancel: false),
            child: const Text('open'),
          ),
        ),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(
          find.descendant(
              of: find.byType(AlertDialog), matching: find.byType(TextButton)),
          findsNothing);
      await tester.tap(find.text('關閉'));
      await tester.pumpAndSettle();
      expect(await pending, isTrue);
    });
  });

  testWidgets('bus plate bubble opens an info dialog with only "close"',
      (tester) async {
    await tester.pumpWidget(buildTestApp(
        const Scaffold(body: Center(child: bubble(plateNum: 'KKA-1234')))));
    await tester.tap(find.text('KKA-1234'));
    await tester.pumpAndSettle();
    expect(find.text('車牌詳細資訊'), findsOneWidget);
    final dialog = find.byType(AlertDialog);
    expect(find.descendant(of: dialog, matching: find.byType(TextButton)),
        findsNothing);
    expect(
        find.descendant(of: dialog, matching: find.text('關閉')), findsOneWidget);
    await tester.tap(find.text('關閉'));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('speedometer reset: destructive confirm, then success snackbar',
      (tester) async {
    await runNetworkIsolated(() async {
      try {
        await launchApp(tester);
        unawaited(tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(
                MaterialPageRoute<void>(builder: (_) => const Speedometer())));
        await pumpUntil(
            tester, () => find.text('重置').evaluate().isNotEmpty ? true : null,
            label: 'speedometer');
        final reset = find.text('重置').first;
        await tester.ensureVisible(reset);
        await pumpFor(tester, const Duration(milliseconds: 300));
        await tester.tap(reset);
        await pumpUntil(
            tester, () => find.text('重置確認').evaluate().isNotEmpty ? true : null,
            label: 'reset dialog');

        // 跟隨主題的設計系統對話框：紅色實心確認鈕、重設圖示。
        final scheme = Theme.of(tester.element(find.text('重置確認'))).colorScheme;
        final confirm = tester.widget<FilledButton>(find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
        expect(confirm.style?.backgroundColor?.resolve(<WidgetState>{}),
            scheme.error);
        expect(find.byIcon(Icons.restart_alt_rounded), findsOneWidget);

        // 取消：不重設、沒有提示。
        await tester.tap(find.text('取消'));
        await pumpFor(tester, const Duration(milliseconds: 500));
        expect(find.text('行程數據已重置'), findsNothing);

        // 確認：重設並顯示成功色調提示列。
        await tester.tap(reset);
        await pumpUntil(
            tester, () => find.text('重置確認').evaluate().isNotEmpty ? true : null,
            label: 'reset dialog again');
        await tester.tap(find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
        await pumpUntil(tester,
            () => find.text('行程數據已重置').evaluate().isNotEmpty ? true : null,
            label: 'reset snackbar');
        final bar = tester.widget<SnackBar>(find.byType(SnackBar));
        expect(
            bar.backgroundColor,
            AppTone.success
                .resolve(tester.element(find.byType(SnackBar)))
                .container);
        expect(find.byIcon(AppTone.success.icon), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await shutdownApp(tester);
      }
    });
  }, timeout: const Timeout(Duration(minutes: 3)));

  group('Metro plan: intermediate stops use AppExpansionTile', () {
    // 單線 4 站：A → D 途經 B、C。
    MetroCatalog catalog() {
      Map<String, Object> station(
              String uid, String code, String name, double lat) =>
          {
            'uid': uid,
            'operator': 'TMRT',
            'code': code,
            'name': {'zh': name, 'en': 'Station $name long English name'},
            'lat': lat,
            'lon': 120.65,
            'lineUids': ['TMRT-G'],
            'groupId': 'G$uid',
          };
      Map<String, Object> group(
              String uid, String code, String name, double lat) =>
          {
            'id': 'G$uid',
            'operator': 'TMRT',
            'name': {'zh': name, 'en': 'Station $name long English name'},
            'lat': lat,
            'lon': 120.65,
            'stationUids': [uid],
            'codes': [code],
            'lineUids': ['TMRT-G'],
          };
      const stops = [
        ('A', '101', '甲站', 24.10),
        ('B', '102', '乙站', 24.11),
        ('C', '103', '丙站', 24.12),
        ('D', '104', '丁站', 24.13),
      ];
      return MetroCatalog.fromJson({
        'version': 't',
        'systems': [
          {
            'code': 'TMRT',
            'name': {'zh': '台中捷運'},
            'lineUids': ['TMRT-G'],
          }
        ],
        'lines': [
          {
            'uid': 'TMRT-G',
            'operator': 'TMRT',
            'id': 'G',
            'name': {'zh': '綠線', 'en': 'Green Line'},
            'color': '8CC540',
            'stationUids': [for (final s in stops) s.$1],
            'edges': [
              for (var i = 0; i + 1 < stops.length; i++)
                [stops[i].$1, stops[i + 1].$1],
            ],
          }
        ],
        'stations': [for (final s in stops) station(s.$1, s.$2, s.$3, s.$4)],
        'groups': [for (final s in stops) group(s.$1, s.$2, s.$3, s.$4)],
      });
    }

    for (final width in const [320.0, 360.0]) {
      for (final locale in const [zhTW, en]) {
        testWidgets('${width.toInt()}dp $locale ×1.3 expands to stops',
            (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          final provider = _PlanProvider()..debugSetCatalog(catalog());
          provider
            ..setStartGroup('GA')
            ..setEndGroup('GD');
          await tester.pumpWidget(buildTestApp(
            ChangeNotifierProvider<MetroProvider>.value(
              value: provider,
              child: Scaffold(body: MetroPlanTab(onShowOnMap: () {})),
            ),
            locale: locale,
          ));
          await tester.pumpAndSettle();
          expect(provider.plan, isNotNull);
          final tile = find.byType(AppExpansionTile);
          expect(tile, findsOneWidget);
          expect(tester.widget<AppExpansionTile>(tile).dense, isTrue);
          final middle = locale == zhTW ? '乙站' : 'Station 乙站 long English name';
          expect(find.textContaining(middle), findsNothing);
          await tester.ensureVisible(tile);
          await tester.tap(tile);
          await tester.pumpAndSettle();
          expect(find.textContaining(middle), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}

/// debugSetCatalog 不建立路徑規劃器；測試直接以 [MetroRoutePlanner] 算出路徑。
class _PlanProvider extends MetroProvider {
  @override
  RoutePlan? get plan {
    final c = catalog;
    final s = startGroup;
    final e = endGroup;
    if (c == null || s == null || e == null) return null;
    return MetroRoutePlanner(c).planBetween(s.stationUids, e.stationUids);
  }
}

import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/database/sql/sqlite.dart';
import 'package:com.rsmn574.app/features/notification/data/pages/notification_page.dart';
import 'package:com.rsmn574.app/features/notification/data/repositories/notification_repository.dart';
import 'package:com.rsmn574.app/features/notification/data/state/notification_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/test_app.dart';
import '../../interaction/support/platform_fakes.dart';

/// 手寫 fake：依序回傳 [results]（List 為成功、Exception 為失敗）。
class _ScriptedRepository implements NotificationRepository {
  _ScriptedRepository(this.results);

  final List<Object> results;
  int calls = 0;

  @override
  Future<List<NotificationItem>> getNotifications() async {
    final result = results[calls < results.length ? calls : results.length - 1];
    calls++;
    if (result is Exception) throw result;
    return List.of(result as List<NotificationItem>);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _item = NotificationItem(title: '公告', description: '系統維護', time: 't');

Widget _page({NotificationProvider? provider}) => MultiProvider(
      providers: [
        Provider<LifecycleCoordinator>(
            create: (_) => LifecycleCoordinator(listen: false)),
        ChangeNotifierProvider(
            create: (_) => provider ?? NotificationProvider()),
      ],
      child: buildTestApp(NotificationPage()),
    );

NotificationProvider _scripted(List<Object> results) => NotificationProvider(
    repository: _ScriptedRepository(results),
    changes: const Stream<void>.empty());

/// 讓真正的 SQLite（FFI）I/O 完成後再重繪。
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

void main() {
  setUp(() async {
    await PlatformFakes.install();
  });

  testWidgets('背景 isolate 寫入資料庫的推播，打開訊息頁就會顯示（真實 DatabaseHelper）',
      (tester) async {
    await tester.runAsync(() => DatabaseHelper().insertNotification({
          'title': '測試-關閉',
          'description': '背景收到',
          'time': '2026-12-01 19:21:43.638833',
        }));
    await tester.pumpWidget(_page());
    await _settle(tester);
    expect(find.text('測試-關閉'), findsOneWidget);
    expect(find.byType(AppErrorView), findsNothing);
  });

  testWidgets('沒有通知時顯示空狀態，不顯示錯誤', (tester) async {
    await tester.pumpWidget(_page(provider: _scripted([<NotificationItem>[]])));
    await tester.pumpAndSettle();
    expect(find.text('暫無新通知'), findsOneWidget);
    expect(find.byType(AppErrorView), findsNothing);
  });

  testWidgets('讀取失敗時顯示錯誤與重試，不可誤顯示「暫無新通知」', (tester) async {
    final provider = _scripted([
      Exception('database is locked'),
      <NotificationItem>[_item]
    ]);
    await tester.pumpWidget(_page(provider: provider));
    await tester.pumpAndSettle();

    expect(find.byType(AppErrorView), findsOneWidget);
    expect(find.text('暫無新通知'), findsNothing);
    // 不可把原始例外顯示在畫面上。
    expect(find.textContaining('database is locked'), findsNothing);

    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pumpAndSettle();
    expect(find.text('公告'), findsOneWidget);
    expect(find.byType(AppErrorView), findsNothing);
  });

  testWidgets('重新讀取失敗時保留已顯示的通知，並提示錯誤', (tester) async {
    final provider = _scripted([
      <NotificationItem>[_item],
      Exception('disk I/O error')
    ]);
    await tester.pumpWidget(_page(provider: provider));
    await tester.pumpAndSettle();
    expect(find.text('公告'), findsOneWidget);

    await provider.load();
    await tester.pumpAndSettle();
    expect(find.text('公告'), findsOneWidget);
    expect(find.byType(AppErrorView), findsOneWidget);
    expect(provider.state.hasError, isTrue);
  });
}

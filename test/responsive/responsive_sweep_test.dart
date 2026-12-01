// 響應式／SafeArea 掃描：所有頁面 × 多種裝置設定（尺寸、瀏海與手勢列、字級、橫向）。
//
// 偵測：
//   1. 版面溢出（RenderFlex overflowed 等 FlutterError）；
//   2. 可點元件落在系統安全區內（被狀態列／瀏海／手勢列遮住）。
//
// 執行：flutter test test/responsive/responsive_sweep_test.dart
//   --dart-define=RESPONSIVE_ONLY=tab0_home,route_bus   只跑指定頁面
//   --dart-define=RESPONSIVE_VIEWPORTS=notch,landscape  只跑指定設定
// 結果：test/reports/responsive/responsive.json
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../interaction/support/app_harness.dart';
import '../interaction/support/crawl_suite.dart';
import '../interaction/support/crawler.dart';
import '../interaction/support/network_isolation.dart';

const kViewports = [
  // 小螢幕舊機（iPhone SE 1 代等級），無手勢列。
  TestViewport('small', Size(320, 568),
      dpr: 2, padding: EdgeInsets.only(top: 20)),
  // 一般 Android＋三鍵導覽列，系統字級 2.0（無障礙最大）。
  TestViewport('large_text', Size(360, 640),
      dpr: 3, padding: EdgeInsets.only(top: 24, bottom: 48), textScale: 2),
  // 瀏海＋手勢列手機，字級 1.3。
  TestViewport('notch', Size(393, 852),
      dpr: 3, padding: EdgeInsets.only(top: 59, bottom: 34), textScale: 1.3),
  // 橫向：左右瀏海與底部手勢列。
  TestViewport('landscape', Size(852, 393),
      dpr: 3, padding: EdgeInsets.only(left: 59, right: 59, bottom: 21)),
  // 平板直向。
  TestViewport('tablet', Size(800, 1280),
      dpr: 2, padding: EdgeInsets.only(top: 24, bottom: 24)),
];

const _skipStarts = {
  'test',
  'route_test',
  'offline_home',
  'server_error_bus',
  'deep_offline_bus'
};

class Issue {
  Issue(this.page, this.viewport, this.kind, this.detail);
  final String page, viewport, kind, detail;
  Map<String, String> toJson() =>
      {'page': page, 'viewport': viewport, 'kind': kind, 'detail': detail};
  @override
  String toString() => '[$viewport] $page $kind: $detail';
}

final List<Issue> _issues = [];

bool _isTappable(Widget w) =>
    w is ButtonStyleButton ||
    w is IconButton ||
    w is FloatingActionButton ||
    w is InkWell ||
    w is Checkbox ||
    w is Switch;

String _describe(Element e) {
  final w = e.widget;
  String? label;
  e.visitChildElements((c) {});
  void find(Element x) {
    if (label != null) return;
    final cw = x.widget;
    if (cw is Text && cw.data != null) label = cw.data;
    if (cw is Icon && cw.icon != null)
      label ??= 'icon:${cw.icon!.codePoint.toRadixString(16)}';
    if (cw is IconButton && cw.tooltip != null) label ??= cw.tooltip;
    x.visitChildElements(find);
  }

  if (w is IconButton && w.tooltip != null) label = w.tooltip;
  e.visitChildElements(find);
  return '${w.runtimeType.toString().split('<').first}(${label ?? '?'})';
}

void _scanInsets(WidgetTester tester, String page, TestViewport v) {
  final size = v.size;
  final p = v.padding;
  final seen = <String>{};
  for (final e in find.byWidgetPredicate(_isTappable).evaluate()) {
    final ro = e.renderObject;
    if (ro is! RenderBox || !ro.attached || !ro.hasSize || ro.size.isEmpty)
      continue;
    final r = ro.localToGlobal(Offset.zero) & ro.size;
    // 不在畫面上（捲出、或在其他分頁）的元件不檢查。
    if (r.bottom <= 0 ||
        r.top >= size.height ||
        r.right <= 0 ||
        r.left >= size.width) continue;
    // 被 Offstage／透明遮蔽的元件略過。
    if (e.findAncestorWidgetOfExactType<Offstage>()?.offstage ?? false)
      continue;
    final c = r.center;
    // 中心點已在畫面外：只是露出一角的捲動內容，不算遮擋。
    if (c.dy > size.height || c.dx > size.width || c.dy < 0 || c.dx < 0)
      continue;
    String? where;
    if (p.top > 0 && c.dy < p.top) where = 'status bar';
    if (p.bottom > 0 && c.dy > size.height - p.bottom)
      where = 'gesture/nav bar';
    if (p.left > 0 && c.dx < p.left) where = 'left cutout';
    if (p.right > 0 && c.dx > size.width - p.right) where = 'right cutout';
    if (where == null) continue;
    // 在同方向仍可往後捲的清單中：使用者可以把它捲離遮擋區；只有捲到底仍被遮住才算問題。
    final vertical = where == 'gesture/nav bar' || where == 'status bar';
    var canScrollAway = false;
    for (var se = Scrollable.maybeOf(e);
        se != null;
        se = Scrollable.maybeOf(se.context)) {
      final pos = se.position;
      // PageView 換頁不會把元件移開（例如分頁切換），不算可捲離。
      if (pos is PageMetrics) continue;
      if ((pos.axis == Axis.vertical) == vertical &&
          pos.hasContentDimensions &&
          pos.extentAfter > 0) {
        canScrollAway = true;
        break;
      }
    }
    if (canScrollAway) continue;
    final d =
        '${_describe(e)} center=(${c.dx.toStringAsFixed(0)},${c.dy.toStringAsFixed(0)}) under $where';
    if (seen.add(d)) _issues.add(Issue(page, v.name, 'inset', d));
  }
}

void main() {
  const only = String.fromEnvironment('RESPONSIVE_ONLY');
  const vpOnly = String.fromEnvironment('RESPONSIVE_VIEWPORTS');
  final starts = kCrawlStarts.where((s) =>
      !_skipStarts.contains(s.name) &&
      (only.isEmpty || only.split(',').contains(s.name)));
  final viewports = kViewports
      .where((v) => vpOnly.isEmpty || vpOnly.split(',').contains(v.name));

  tearDownAll(() {
    final out = File('test/reports/responsive/responsive.json')
      ..createSync(recursive: true);
    out.writeAsStringSync(const JsonEncoder.withIndent('  ')
        .convert([for (final i in _issues) i.toJson()]));
  });

  for (final v in viewports) {
    for (final start in starts) {
      testWidgets('responsive ${start.name} @ ${v.name}', (tester) async {
        final before = _issues.length;
        await runNetworkIsolated(() async {
          final done = Completer<void>();
          final prev = FlutterError.onError;
          FlutterError.onError = (d) {
            final msg = d.exceptionAsString().split('\n').first;
            final kind = msg.contains('overflowed') ? 'overflow' : 'error';
            // 溢出錯誤的「造成錯誤的 widget」位置在完整訊息中（需 track-widget-creation，flutter test 預設開啟）。
            final info = d.toString();
            final loc = RegExp(r'/lib/([A-Za-z0-9_/]+\.dart:\d+)')
                    .firstMatch(info)
                    ?.group(1) ??
                '';
            _issues.add(Issue(start.name, v.name, kind, '$msg $loc'.trim()));
            if (kind == 'error' && const bool.fromEnvironment('RESPONSIVE_STACKS')) {
              final frames = d.stack.toString().split('\n').where((l) => l.contains('package:com.rsmn574')).take(6);
              debugPrint('STACK ${start.name}: $msg\n${frames.join('\n')}');
            }
          };
          runZonedGuarded(() async {
            try {
              final tracker = await launchApp(tester,
                  onboardingCompleted: start.onboardingCompleted, viewport: v);
              final crawler = Crawler(tester, tracker, suite: 'responsive');
              await start.enter(tester, tracker, crawler);
              await crawler.settle(const Duration(seconds: 3));
              _scanInsets(tester, start.name, v);
            } catch (e) {
              _issues.add(
                  Issue(start.name, v.name, 'error', '$e'.split('\n').first));
            } finally {
              await shutdownApp(tester);
              if (!done.isCompleted) done.complete();
            }
          }, (e, st) {});
          await done.future;
          FlutterError.onError = prev;
          while (tester.takeException() != null) {}
        });
        final mine = _issues.sublist(before);
        if (mine.isNotEmpty) debugPrint(mine.join('\n'));
        // 溢出、遮擋與執行期錯誤都不允許（2026-11-24 起全數歸零）。
        expect(mine, isEmpty);
      }, timeout: const Timeout(Duration(minutes: 3)));
    }
  }
}

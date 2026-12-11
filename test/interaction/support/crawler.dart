// 全 App 互動爬蟲（第三、四階段）。
//
// 從起點頁面開始：
//   1. 掃描目前最上層路由中「由專案程式碼建立」且列在互動清單中的元件。
//   2. 依元件類型執行對應測試套件（點擊／輸入／切換／選單／滑桿／捲動／
//      手勢／展開／分頁／底部導航／地圖）。
//   3. 觀察結果（路由變化、對話框、SnackBar、文字變化、網路與外部動作、
//      偏好設定寫入），與靜態推得的預期行為比對。
//   4. 若開啟新頁面或彈出視窗 → 遞迴探索（深度限制），再以 AppBar 返回鍵／
//      系統返回鍵回到原頁面，並做「再次進入」與「快速連點」檢查。
//   5. 每個動作的例外都被攔截並記錄，單一元件失敗不會中斷整個測試。
// 防護：已執行動作集合（跨測試共用）、每頁最大動作數、總動作數、深度、
// 每個建立位置最多測試的實例數、彈出視窗最多重開次數。
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

import 'fake_map_platform.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'coverage.dart';
import 'inventory_ref.dart';
import 'network_isolation.dart';
import 'platform_fakes.dart';

enum ScreenshotPolicy { none, pages, failures, all }

class CrawlConfig {
  const CrawlConfig({
    this.maxDepth = 3,
    this.maxActionsPerRoute = 120,
    this.maxTotalActions = 1500,
    this.maxInstancesPerLocation = 8,
    this.maxPopupReopens = 8,
    this.settleBudget = const Duration(seconds: 3),
    this.screenshots = ScreenshotPolicy.pages,
  });

  final int maxDepth;
  final int maxActionsPerRoute;
  final int maxTotalActions;
  final int maxInstancesPerLocation;
  final int maxPopupReopens;
  final Duration settleBudget;
  final ScreenshotPolicy screenshots;

  static CrawlConfig fromEnvironment() {
    const shots =
        String.fromEnvironment('CRAWL_SCREENSHOTS', defaultValue: 'pages');
    const depth = int.fromEnvironment('CRAWL_MAX_DEPTH', defaultValue: 3);
    const perRoute =
        int.fromEnvironment('CRAWL_MAX_ACTIONS_PER_ROUTE', defaultValue: 120);
    return CrawlConfig(
      maxDepth: depth,
      maxActionsPerRoute: perRoute,
      screenshots: ScreenshotPolicy.values.firstWhere((p) => p.name == shots,
          orElse: () => ScreenshotPolicy.pages),
    );
  }
}

/// 追蹤 Navigator 的路由堆疊；記錄 push 時的堆疊以歸屬彈出視窗呼叫點。
class RouteTracker extends NavigatorObserver {
  final List<Route<dynamic>> stack = [];
  final List<(Route<dynamic>, StackTrace)> pushes = [];

  Route<dynamic>? get top => stack.isEmpty ? null : stack.last;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    stack.add(route);
    pushes.add((route, StackTrace.current));
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      stack.remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      stack.remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = oldRoute == null ? -1 : stack.indexOf(oldRoute);
    if (i >= 0 && newRoute != null) {
      stack[i] = newRoute;
      pushes.add((newRoute, StackTrace.current));
    } else if (newRoute != null) {
      stack.add(newRoute);
    }
  }
}

/// 一個可操作的目標（畫面上的某個元件實例）。
class Target {
  Target(this.element, this.refs, this.instance);
  final Element element;
  final List<InventoryRef> refs;
  final int instance;

  Widget get widget => element.widget;
  String get type => widget.runtimeType.toString().split('<').first;
  String get location => refs.first.locationKey;
  bool get risky => refs.any((r) => r.risky);
}

class Crawler {
  Crawler(this.tester, this.tracker, {required this.suite, CrawlConfig? config})
      : config = config ?? CrawlConfig.fromEnvironment();

  final WidgetTester tester;
  final RouteTracker tracker;
  final String suite;
  final CrawlConfig config;

  /// 跨測試共用：已執行的動作、已探索的頁面。
  static final Set<String> executed = {};
  static final Set<String> exploredPages = {};
  static final Set<String> navChecked = {};
  static int totalActions = 0;
  static int _shotSeq = 0;

  final Coverage cov = Coverage.instance;
  final List<FlutterErrorDetails> _errors = [];
  FlutterExceptionHandler? _prevOnError;

  // ───────────────────────────── 生命週期 ─────────────────────────────

  void captureErrors() {
    _prevOnError = FlutterError.onError;
    FlutterError.onError = (details) => _errors.add(details);
  }

  void releaseErrors() {
    FlutterError.onError = _prevOnError;
  }

  /// 有上限的等待：讓動畫、HTTP（fixtures）與計時器推進，但不因無限動畫卡住。
  Future<void> settle([Duration? budget]) async {
    final max = budget ?? config.settleBudget;
    await tester.pump();
    var elapsed = Duration.zero;
    const step = Duration(milliseconds: 100);
    while (elapsed < max) {
      await tester.pump(step);
      elapsed += step;
      if (!tester.binding.hasScheduledFrame &&
          elapsed >= const Duration(milliseconds: 400)) break;
    }
  }

  /// 系統返回鍵。路由剛推入、scope 尚未建立時先推進一幀；仍失敗則改用 Navigator.maybePop。
  Future<void> systemBack() async {
    await tester.pump();
    try {
      await tester.binding.handlePopRoute();
    } on AssertionError {
      final top = tracker.top;
      final nav = top?.navigator;
      if (nav != null && nav.mounted) {
        try {
          await nav.maybePop();
        } catch (_) {
          if (top != null && tracker.stack.contains(top)) nav.removeRoute(top);
        }
      }
    }
  }

  // ───────────────────────────── 頁面識別 ─────────────────────────────

  String describeRoute(Route<dynamic>? route) {
    if (route == null) return '(none)';
    final kind = switch (route) {
      PopupRoute<dynamic>() => 'Popup',
      PageRoute<dynamic>() => 'Page',
      _ => 'Route',
    };
    var name = route.settings.name;
    if (route is ModalRoute) {
      final ctx = route.subtreeContext;
      if (ctx != null && (ctx as Element).mounted) {
        final first = _firstPageWidget(ctx) ??
            _firstProjectWidget(ctx, skipWrappers: true);
        if (first != null) name = first;
      }
    }
    if (route.runtimeType.toString().startsWith('_DropdownRoute'))
      name = 'DropdownMenu';
    if (route.runtimeType.toString().startsWith('_PopupMenuRoute')) {
      name = 'PopupMenu';
    }
    return '$kind:${name ?? route.runtimeType}';
  }

  static const _wrapperTypes = {
    'Theme',
    'Builder',
    'StatefulBuilder',
    'Padding',
    'SafeArea',
    'Container',
    'Material',
    'MediaQuery',
    'ChangeNotifierProvider',
    'Consumer',
    'Selector',
    'PopScope',
    'WillPopScope',
    'Directionality',
    'ValueListenableBuilder',
    'AnimatedBuilder',
    'SizedBox',
    'Center',
    'Align',
    'ClipRRect',
    'DecoratedBox',
  };

  static final Set<String> _pageNames = {
    for (final r in Coverage.instance.byId.values) r.page,
    for (final r in Coverage.instance.byId.values) ...r.nav,
  }..removeWhere((p) => p.startsWith('_') || p == '(top-level)');

  /// 子樹中第一個已知頁面類別（依型別名，不論在哪裡建立）。
  String? _firstPageWidget(Element root) {
    String? found;
    void visit(Element e, int depth) {
      if (found != null || depth > 80 || !e.mounted) return;
      final type = e.widget.runtimeType.toString().split('<').first;
      if (_pageNames.contains(type) && type != 'StartupGate') {
        found = type;
        return;
      }
      e.visitChildren((c) => visit(c, depth + 1));
    }

    visit(root, 0);
    return found;
  }

  String? _firstProjectWidget(Element root, {bool skipWrappers = false}) {
    String? found;
    void visit(Element e, int depth) {
      if (found != null || depth > 60) return;
      final loc = cov.locationOf(e.widget);
      final type = e.widget.runtimeType.toString().split('<').first;
      if (loc != null && !(skipWrappers && _wrapperTypes.contains(type))) {
        found = e.widget.runtimeType.toString().split('<').first;
        return;
      }
      e.visitChildren((c) => visit(c, depth + 1));
    }

    visit(root, 0);
    return found;
  }

  // ───────────────────────────── 目標探索 ─────────────────────────────

  static const _actionKinds = {'callback', 'inherent', 'map'};

  List<Target> discoverTargets() {
    final root = tester.binding.rootElement;
    if (root == null) return const [];
    final perLocation = <String, int>{};
    final out = <Target>[];
    final onstage = find
        .byElementPredicate((_) => true, skipOffstage: true)
        .evaluate()
        .toSet();
    void visit(Element e) {
      final refs = cov
          .entriesFor(e.widget)
          .where((r) => _actionKinds.contains(r.kind))
          .toList();
      if (refs.isNotEmpty && onstage.contains(e)) {
        final n = perLocation.update(refs.first.locationKey, (v) => v + 1,
            ifAbsent: () => 0);
        if (n < config.maxInstancesPerLocation) out.add(Target(e, refs, n));
      } else if (refs.isEmpty &&
          _looksInteractive(e.widget) &&
          cov.locationOf(e.widget) != null) {
        final loc = cov.locationOf(e.widget)!;
        cov.unmatchedLocalWidgets.update(loc, (v) => v + 1, ifAbsent: () => 1);
      }
      e.visitChildren(visit);
    }

    root.visitChildren(visit);
    // 只保留目前可互動（未被 barrier 或上層頁面遮住）的目標。
    final reachable = out.where(_isReachable).toList();
    reachable.sort((a, b) => _priority(a).compareTo(_priority(b)));
    return reachable;
  }

  bool _looksInteractive(Widget w) =>
      w is GestureDetector ||
      w is InkWell ||
      w is ButtonStyleButton ||
      w is IconButton ||
      w is ListTile;

  int _priority(Target t) {
    final cb = t.refs.first.callback;
    final inter = t.refs.first.interaction;
    var p = 50;
    if (inter == '輸入') p = 10;
    if (inter == '切換' || inter == '滑桿') p = 20;
    if (inter.contains('選單') || inter == '選擇') p = 30;
    if (cb == 'onTap' || cb == 'onPressed') p = 40;
    if (inter == '分頁切換' || inter == '底部導航切換') p = 60;
    if (inter.contains('捲動') || inter.contains('滑動') || inter.contains('刷新'))
      p = 70;
    if (inter.startsWith('返回')) p = 90;
    if (t.risky) p += 100;
    return p;
  }

  bool _isReachable(Target t) {
    final ro = t.element.renderObject;
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return false;
    // 必須屬於最上層路由（被對話框 barrier 或上層頁面蓋住的不算）。
    if (!_inTopRoute(t.element)) return false;
    if (t.refs.first.interaction.startsWith('返回')) return true; // AppBar 本身不需點
    if (t.widget is TaiwantongMap) return true;
    if (_tapPoint(t) != null || _isScrollableKind(t)) return true;
    // 不在可視範圍：位於可捲動容器內者，點擊前會先 ensureVisible。
    return t.element.findAncestorStateOfType<ScrollableState>() != null;
  }

  bool _inTopRoute(Element e) {
    final top = tracker.top;
    if (top is! ModalRoute) return true;
    final ctx = top.subtreeContext;
    if (ctx == null) return false;
    if (identical(ctx, e)) return true;
    var found = false;
    e.visitAncestorElements((a) {
      if (identical(a, ctx)) {
        found = true;
        return false;
      }
      return true;
    });
    return found;
  }

  bool _isScrollableKind(Target t) {
    final i = t.refs.first.interaction;
    return i.contains('捲動') ||
        i.contains('滑動') ||
        i.contains('刷新') ||
        i.contains('拖曳');
  }

  /// 找一個點擊後「第一個命中的互動元件就是目標本身」的座標。
  Offset? _tapPoint(Target t) {
    if (!t.element.mounted) return null;
    final ro = t.element.renderObject;
    if (ro is! RenderBox || !ro.attached || !ro.hasSize || ro.debugNeedsLayout)
      return null;
    final size = ro.size;
    if (size.isEmpty) return null;
    final origin = ro.localToGlobal(Offset.zero);
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final candidates = [
      size.center(Offset.zero),
      Offset(size.width * 0.2, size.height / 2),
      Offset(size.width * 0.8, size.height / 2),
      Offset(size.width / 2, size.height * 0.2),
      Offset(size.width / 2, size.height * 0.8),
      const Offset(3, 3),
    ];
    for (final c in candidates) {
      final g = origin + c;
      if (g.dx < 0 || g.dy < 0 || g.dx >= screen.width || g.dy >= screen.height)
        continue;
      final result = HitTestResult();
      try {
        tester.binding.hitTestInView(result, g, tester.view.viewId);
      } catch (_) {
        return null; // 版面尚未完成（例如對話框正在建立）
      }
      final targets = result.path.map((e) => e.target).toList();
      final selfIndex =
          targets.indexWhere((x) => x == ro || _isDescendantRender(x, ro));
      if (selfIndex < 0) continue;
      return g;
    }
    return null;
  }

  bool _isDescendantRender(Object x, RenderObject ancestor) {
    if (x is! RenderObject) return false;
    RenderObject? n = x;
    var depth = 0;
    while (n != null && depth < 60) {
      if (identical(n, ancestor)) return true;
      n = n.parent;
      depth++;
    }
    return false;
  }

  // ───────────────────────────── 觀察 ─────────────────────────────

  _Snapshot snapshot() => _Snapshot(
        routes: List.of(tracker.stack),
        pushes: tracker.pushes.length,
        texts: _visibleTextFingerprint(),
        net: NetworkLog.length,
        platform: PlatformLog.length,
        snack: find.byType(SnackBar).evaluate().length,
      );

  int _visibleTextFingerprint() {
    var h = 17;
    for (final e
        in find.byType(Text, skipOffstage: true).evaluate().take(400)) {
      final w = e.widget as Text;
      h = Object.hash(h, w.data ?? w.textSpan?.toPlainText());
    }
    for (final e in find.byType(EditableText, skipOffstage: true).evaluate()) {
      h = Object.hash(h, (e.widget as EditableText).controller.text);
    }
    return h;
  }

  Future<Map<String, Object?>> _prefs() async {
    final p = await SharedPreferences.getInstance();
    return {for (final k in p.getKeys()) k: p.get(k)};
  }

  List<String> _effects(_Snapshot before, _Snapshot after,
      Map<String, Object?> prefsBefore, Map<String, Object?> prefsAfter) {
    final out = <String>[];
    final pushed =
        after.routes.where((r) => !before.routes.contains(r)).toList();
    for (final r in pushed) {
      out.add('開啟 ${describeRoute(r)}');
    }
    if (after.routes.length < before.routes.length) out.add('關閉路由');
    if (after.snack > before.snack) out.add('顯示 SnackBar');
    if (after.texts != before.texts) out.add('畫面內容變化');
    final net = NetworkLog.since(before.net);
    if (net.isNotEmpty) out.add('發出 ${net.length} 個 API 請求');
    out.addAll(PlatformLog.describe(PlatformLog.since(before.platform)));
    final changedPrefs = {
      for (final k in {...prefsBefore.keys, ...prefsAfter.keys})
        if ('${prefsBefore[k]}' != '${prefsAfter[k]}') k
    };
    if (changedPrefs.isNotEmpty) out.add('寫入偏好設定：${changedPrefs.join(', ')}');
    return out;
  }

  // ───────────────────────────── 探索 ─────────────────────────────

  /// 探索目前最上層路由；回傳 false 代表該路由已被移除（無法返回）。
  Future<void> exploreTop(
      {int depth = 0, Future<bool> Function()? reopen}) async {
    var route = tracker.top;
    if (route == null) return;
    final pageKey = describeRoute(route);
    cov.visitedPages.add(pageKey);
    exploredPages.add(pageKey);
    if (config.screenshots == ScreenshotPolicy.pages ||
        config.screenshots == ScreenshotPolicy.all) {
      await screenshot('page_$pageKey');
    }
    var actions = 0;
    var reopens = 0;
    while (actions < config.maxActionsPerRoute &&
        totalActions < config.maxTotalActions) {
      if (tracker.top != route) {
        // 動作把本路由關掉了（例如對話框的確認鍵）→ 視需要重新開啟。
        if (!tracker.stack.contains(route) &&
            reopen != null &&
            reopens < config.maxPopupReopens) {
          reopens++;
          final ok = await reopen();
          if (!ok ||
              tracker.top == null ||
              describeRoute(tracker.top) != pageKey) break;
          route = tracker.top;
          continue;
        }
        if (!tracker.stack.contains(route)) break;
        await _popTo(route!);
        if (tracker.top != route) break;
      }
      final targets = discoverTargets();
      Target? next;
      for (final t in targets) {
        if (!executed.contains(_key(pageKey, t))) {
          next = t;
          break;
        }
      }
      if (next == null) break;
      executed.add(_key(pageKey, next));
      actions++;
      totalActions++;
      await _runTarget(next, pageKey, depth, route!);
    }
  }

  String _key(String page, Target t) => '$page|${t.location}|${t.instance}';

  Future<void> _runTarget(
      Target t, String page, int depth, Route<dynamic> home) async {
    final ref = t.refs.first;
    final prefsBefore = await _prefs();
    final before = snapshot();
    _errors.clear();
    String? shotBefore;
    if (config.screenshots == ScreenshotPolicy.all)
      shotBefore = await screenshot('before_${ref.id}');
    final notes = <String>[];
    Object? thrown;
    String action = ref.interaction;
    try {
      action = await _perform(t, notes);
    } catch (e, st) {
      thrown = e;
      notes.add('操作例外：$e\n${st.toString().split('\n').take(4).join('\n')}');
    }
    await settle();
    final after = snapshot();
    final effects = _effects(before, after, prefsBefore, await _prefs());
    final errors = _collectErrors();
    final layoutOnly = errors.isNotEmpty && errors.every(_isLayoutError);

    var outcome = Outcome.pass;
    if (thrown != null || (errors.isNotEmpty && !layoutOnly))
      outcome = Outcome.fail;
    // 爬蟲無法操作（被遮住、捲動後被回收）不是 App 錯誤：記為略過。
    if (thrown is _NotOperable && errors.isEmpty) outcome = Outcome.skip;
    // 診斷頁的「QA 測試例外」按鈕刻意丟出例外。
    if (errors.isNotEmpty &&
        errors.every(
            (e) => e.exceptionAsString().contains('QA FlutterError test'))) {
      outcome = Outcome.pass;
      notes.add('預期中的測試例外（診斷頁）');
    }
    if (layoutOnly) {
      outcome = Outcome.warn;
      notes.add('版面溢位：${errors.first.exceptionAsString().split('\n').first}');
    }
    // 預期導航比對
    final expectedNav = t.refs.expand((r) => r.nav).toSet();
    final pushedPages = after.routes
        .where((r) => !before.routes.contains(r))
        .map(describeRoute)
        .toList();
    if (expectedNav.isNotEmpty && outcome == Outcome.pass) {
      final hit = pushedPages.any((p) => expectedNav.any(p.contains));
      if (!hit) {
        outcome = Outcome.warn;
        notes.add(
            '預期導航至 ${expectedNav.join('/')}，實際：${pushedPages.isEmpty ? '未導航' : pushedPages.join(', ')}');
      }
    }
    if (effects.isEmpty &&
        outcome == Outcome.pass &&
        (ref.callback == 'onTap' || ref.callback == 'onPressed')) {
      notes.add('無可觀察的變化（可能為空回呼或條件不足）');
    }
    final errText = errors
        .map((e) => e.exceptionAsString().split('\n').first)
        .toSet()
        .join(' | ');
    String? shot;
    if (outcome == Outcome.fail &&
        (config.screenshots == ScreenshotPolicy.failures ||
            config.screenshots == ScreenshotPolicy.pages ||
            config.screenshots == ScreenshotPolicy.all)) {
      shot = await screenshot('fail_${ref.id}');
    } else if (config.screenshots == ScreenshotPolicy.all) {
      shot = await screenshot('after_${ref.id}');
    }
    final attempt = Attempt(
      outcome: outcome,
      action: action,
      page: page,
      suite: suite,
      detail: [
        ...notes,
        if (errText.isNotEmpty) '例外：$errText',
        if (shotBefore != null) 'before=$shotBefore'
      ].join('；'),
      effects: effects,
      screenshot: shot,
    );
    for (final r in t.refs) {
      cov.record(r, attempt);
      for (final b in cov.builderCallersOf(r)) {
        cov.record(
            b,
            Attempt(
                outcome: outcome == Outcome.fail
                    ? Outcome.fail
                    : Outcome.passIndirect,
                action: '內部元件：$action',
                page: page,
                suite: suite,
                detail: attempt.detail));
      }
    }
    if (t.element.mounted) cov.markAncestors(t.element, attempt);
    if (outcome == Outcome.fail) {
      cov.finding(Finding('crash', page, '${ref.id}：${attempt.detail}',
          entryId: ref.id, screenshot: shot));
    }

    // 新路由：彈出視窗歸屬 + 遞迴探索 + 返回
    final pushed =
        after.routes.where((r) => !before.routes.contains(r)).toList();
    for (final (route, st) in tracker.pushes.skip(before.pushes)) {
      if (route is PopupRoute) {
        for (final p in cov.popupEntriesFromStack(st)) {
          cov.record(
              p,
              Attempt(
                  outcome: Outcome.pass,
                  action: '由 ${ref.id} 開啟',
                  page: page,
                  suite: suite,
                  effects: [describeRoute(route)]));
        }
      }
    }
    if (after.snack > before.snack) _markFeedback('SnackBar', t, page);
    if (PlatformLog.since(before.platform)
        .any((c) => c.channel.contains('fluttertoast'))) {
      _markFeedback('Toast', t, page);
    }

    if (pushed.isNotEmpty && tracker.stack.contains(pushed.first)) {
      await _handlePushed(t, pushed.first, page, depth, home);
    }
    await _popTo(home);
  }

  void _markFeedback(String kind, Target t, String page) {
    final file = t.refs.first.file;
    for (final r in cov.byId.values) {
      if (r.kind == 'popup' && r.widgetType == kind && r.file == file) {
        cov.record(
            r,
            Attempt(
                outcome: Outcome.passIndirect,
                action: '$kind 顯示（同檔推定）',
                page: page,
                suite: suite));
      }
    }
  }

  bool _isLayoutError(FlutterErrorDetails d) {
    final s = d.exceptionAsString();
    return s.contains('overflowed') ||
        s.contains('RenderFlex') && s.contains('overflow');
  }

  List<FlutterErrorDetails> _collectErrors() {
    final out = List.of(_errors);
    _errors.clear();
    Object? e;
    while ((e = tester.takeException()) != null) {
      out.add(FlutterErrorDetails(exception: e!));
    }
    return out;
  }

  /// 新開啟的頁面／彈出視窗：驗證、遞迴探索、返回、再次進入、快速連點。
  Future<void> _handlePushed(Target opener, Route<dynamic> route,
      String fromPage, int depth, Route<dynamic> home) async {
    final key = describeRoute(route);
    final isPopup = route is PopupRoute;
    if (isPopup) {
      await _checkPopupLifecycle(opener, route, fromPage);
      if (tracker.stack.contains(route) || await _reopen(opener, home)) {
        if (depth < config.maxDepth + 1) {
          await exploreTop(
              depth: depth + 1, reopen: () => _reopen(opener, home));
        }
      }
      return;
    }
    // 頁面導航（頁面內動作把頁面關掉時，經由同一入口重新進入後繼續）
    if (!exploredPages.contains(key) && depth < config.maxDepth) {
      await exploreTop(depth: depth + 1, reopen: () => _reopen(opener, home));
    } else {
      cov.visitedPages.add(key);
    }
    if (navChecked.add('$fromPage→$key')) {
      await _checkNavigation(opener, key, fromPage, home);
    }
  }

  Future<bool> _reopen(Target opener, Route<dynamic> home) async {
    await _popTo(home);
    final again = discoverTargets().where(
        (x) => x.location == opener.location && x.instance == opener.instance);
    if (again.isEmpty) return false;
    final before = tracker.stack.length;
    await _perform(again.first, []);
    await settle();
    return tracker.stack.length > before;
  }

  /// Dialog／BottomSheet／選單生命週期：標題內容、點背景、返回鍵、再次開啟。
  Future<void> _checkPopupLifecycle(
      Target opener, Route<dynamic> route, String fromPage) async {
    final key = describeRoute(route);
    if (!navChecked.add('popup:$key')) return;
    final texts = find
        .byType(Text, skipOffstage: true)
        .evaluate()
        .where((e) => ModalRoute.of(e) == route)
        .map((e) => (e.widget as Text).data ?? '')
        .where((s) => s.trim().isNotEmpty)
        .take(6)
        .toList();
    final notes = <String>['內容：${texts.isEmpty ? '(無文字)' : texts.join(' / ')}'];
    if (texts.isEmpty &&
        !key.contains('Dropdown') &&
        !key.contains('PopupMenu')) {
      cov.finding(Finding('popup-empty', fromPage, '$key 開啟後沒有任何文字內容',
          entryId: opener.refs.first.id));
    }
    // 點背景
    final barrier = route is ModalRoute && route.barrierDismissible;
    await tester.tapAt(const Offset(4, 4));
    await settle();
    final closedByBarrier = !tracker.stack.contains(route);
    notes.add(barrier
        ? (closedByBarrier ? '點背景關閉 ✓' : '點背景未關閉 ✗')
        : (closedByBarrier ? '點背景關閉（非預期）' : '不可點背景關閉 ✓'));
    if (barrier && !closedByBarrier) {
      cov.finding(Finding(
          'popup-barrier', fromPage, '$key 設定 barrierDismissible 但點背景未關閉'));
    }
    // 返回鍵
    final home = tracker.stack.isEmpty ? route : tracker.stack.first;
    if (closedByBarrier) await _reopen(opener, home);
    final current = tracker.top;
    if (current != null && describeRoute(current) == key) {
      await systemBack();
      await settle();
      notes.add(
          !tracker.stack.contains(current) ? '返回鍵關閉 ✓' : '返回鍵未關閉（PopScope）');
      final reopened = await _reopen(opener, home);
      notes.add(reopened ? '再次開啟 ✓' : '再次開啟 ✗');
      if (!reopened) {
        cov.finding(Finding('popup-reopen', fromPage, '$key 關閉後無法再次開啟',
            entryId: opener.refs.first.id));
      }
    }
    for (final r in opener.refs) {
      cov.record(
          r,
          Attempt(
              outcome: Outcome.pass,
              action: 'Dialog/BottomSheet 生命週期',
              page: fromPage,
              suite: suite,
              detail: notes.join('；')));
    }
  }

  /// 導航入口：返回、再次進入、快速連點是否重複建立頁面。
  Future<void> _checkNavigation(Target opener, String destKey, String fromPage,
      Route<dynamic> home) async {
    final notes = <String>[];
    await _popTo(home, preferAppBarBack: true, notes: notes);
    notes.add(tracker.top == home ? '返回上一頁 ✓' : '返回失敗 ✗');
    final again = discoverTargets().where(
        (x) => x.location == opener.location && x.instance == opener.instance);
    if (again.isNotEmpty) {
      final before = tracker.stack.length;
      await _perform(again.first, []);
      await settle();
      final ok = tracker.stack.length > before &&
          describeRoute(tracker.top) == destKey;
      notes.add(ok ? '再次進入 ✓' : '再次進入結果不同（${describeRoute(tracker.top)}）');
      await _popTo(home);
      // 快速連點兩次
      final again2 = discoverTargets().where((x) =>
          x.location == opener.location && x.instance == opener.instance);
      if (again2.isNotEmpty) {
        final p = _tapPoint(again2.first);
        if (p != null) {
          final b = tracker.stack.length;
          await tester.tapAt(p);
          await tester.pump(const Duration(milliseconds: 60));
          await tester.tapAt(p);
          await settle();
          final added = tracker.stack.length - b;
          notes.add(added > 1 ? '快速連點建立了 $added 個頁面 ✗' : '快速連點未重複建立頁面 ✓');
          if (added > 1) {
            cov.finding(Finding('duplicate-route', fromPage,
                '快速連點 ${opener.refs.first.id} 推入 $added 個 $destKey',
                entryId: opener.refs.first.id));
          }
        }
      }
      await _popTo(home);
    }
    for (final r in opener.refs) {
      cov.record(
          r,
          Attempt(
              outcome: notes.any((n) => n.contains('✗'))
                  ? Outcome.warn
                  : Outcome.pass,
              action: '導航測試',
              page: fromPage,
              suite: suite,
              detail: notes.join('；')));
    }
  }

  /// 回到 [home]：優先使用 AppBar 返回鍵（覆蓋 AppBar 項目），否則系統返回鍵，最後強制 pop。
  Future<void> _popTo(Route<dynamic> home,
      {bool preferAppBarBack = false, List<String>? notes}) async {
    var guard = 0;
    while (tracker.top != null &&
        tracker.top != home &&
        tracker.stack.contains(home) &&
        guard++ < 8) {
      final top = tracker.top!;
      if (preferAppBarBack && top is PageRoute) {
        final back = find
            .byWidgetPredicate((w) => w is BackButton || w is BackButtonIcon,
                skipOffstage: true)
            .hitTestable();
        if (back.evaluate().isNotEmpty) {
          final appBarRefs = _appBarRefsOnTop();
          await tester.tap(back.first, warnIfMissed: false);
          await settle();
          if (!tracker.stack.contains(top)) {
            notes?.add('AppBar 返回鍵 ✓');
            for (final r in appBarRefs) {
              cov.record(
                  r,
                  Attempt(
                      outcome: Outcome.pass,
                      action: 'AppBar 返回鍵',
                      page: describeRoute(top),
                      suite: suite));
            }
            continue;
          }
        }
      }
      await systemBack();
      await settle(const Duration(milliseconds: 800));
      if (tracker.stack.contains(top)) {
        // PopScope 阻擋或確認對話框 → 直接移除
        final nav = top.navigator;
        if (nav != null && nav.mounted) {
          nav.removeRoute(top);
          await settle(const Duration(milliseconds: 500));
        } else {
          break;
        }
      } else if (top is PageRoute) {
        for (final r in _appBarRefsFor(top)) {
          cov.record(
              r,
              Attempt(
                  outcome: Outcome.pass,
                  action: '系統返回鍵',
                  page: describeRoute(top),
                  suite: suite));
        }
      }
    }
  }

  List<InventoryRef> _appBarRefsOnTop() => _appBarRefsFor(tracker.top);

  List<InventoryRef> _appBarRefsFor(Route<dynamic>? route) {
    if (route is! ModalRoute) return const [];
    final ctx = route.subtreeContext;
    if (ctx == null || !(ctx as Element).mounted) return const [];
    final out = <InventoryRef>[];
    try {
      void visit(Element e) {
        if (!e.mounted) return;
        if (e.widget is AppBar || e.widget is SliverAppBar) {
          out.addAll(cov
              .entriesFor(e.widget)
              .where((r) => r.interaction.startsWith('返回')));
        }
        e.visitChildren(visit);
      }

      ctx.visitChildren(visit);
    } catch (_) {}
    return out;
  }

  // ───────────────────────────── 動作 ─────────────────────────────

  /// 依元件類型執行測試套件，回傳實際執行的動作描述。
  Future<String> _perform(Target t, List<String> notes) async {
    final ref = t.refs.first;
    final w = t.widget;
    final inter = ref.interaction;
    final finder = find.byElementPredicate((e) => identical(e, t.element));

    if (w is TaiwantongMap) return _mapSuite(t, notes);
    if (inter.startsWith('返回')) {
      return '返回鍵（於離開頁面時測試）';
    }
    if (w is TextField ||
        w is TextFormField ||
        inter == '輸入' ||
        inter == '鍵盤送出') {
      return _inputSuite(t, finder, notes);
    }
    if (w is Switch ||
        w is Checkbox ||
        w is Radio ||
        w is SwitchListTile ||
        w is CheckboxListTile ||
        w is RadioListTile ||
        w is ChoiceChip ||
        w is FilterChip ||
        inter == '切換') {
      return _toggleSuite(t, finder, notes);
    }
    if (w is Slider || w is RangeSlider || inter == '滑桿')
      return _sliderSuite(t, finder, notes);
    if (w is DropdownButton ||
        w is DropdownButtonFormField ||
        w is PopupMenuButton ||
        w is DropdownMenu ||
        inter == '開啟選單' ||
        (inter == '選擇' && ref.widgetType.contains('Dropdown'))) {
      return _menuSuite(t, finder, notes);
    }
    if (w is NavigationBar || inter == '底部導航切換') return _navBarSuite(t, notes);
    if (w is TabBar || inter == '分頁切換') return _tabSuite(t, notes);
    if (w is ExpansionTile || inter == '展開／收合') {
      await _tap(t);
      await settle();
      await _tap(t);
      return '展開→收合';
    }
    if (w is RefreshIndicator || inter == '下拉刷新') {
      await tester.fling(finder, const Offset(0, 400), 1200,
          warnIfMissed: false);
      await settle();
      return '下拉刷新';
    }
    if (w is Dismissible || inter == '滑動刪除') {
      await tester.drag(finder, const Offset(-500, 0), warnIfMissed: false);
      return '左滑刪除';
    }
    if (w is PageView ||
        w is TabBarView ||
        inter == '左右滑動切頁' ||
        inter == '水平滑動') {
      await tester.drag(finder, const Offset(-300, 0), warnIfMissed: false);
      await settle();
      await tester.drag(finder, const Offset(300, 0), warnIfMissed: false);
      return '左右滑動';
    }
    if (inter == '捲動' || inter == '垂直滑動') return _scrollSuite(t, finder);
    if (inter == '拖曳' || inter == '拖曳結束' || inter == '拖曳開始' || inter == '縮放') {
      await tester.drag(finder, const Offset(0, -150), warnIfMissed: false);
      return '拖曳';
    }
    if (inter == '拖曳面板') {
      await tester.drag(finder, const Offset(0, -300), warnIfMissed: false);
      await settle();
      await tester.drag(finder, const Offset(0, 300), warnIfMissed: false);
      return '拖曳面板上下';
    }
    if (inter == '長按' || inter == '長按提示') {
      final p = _tapPoint(t);
      if (p == null) throw const _NotOperable('找不到可長按的位置');
      await tester.longPressAt(p);
      return '長按';
    }
    if (inter == '雙擊') {
      final p = _tapPoint(t);
      if (p == null) throw const _NotOperable('找不到可雙擊的位置');
      await tester.tapAt(p);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(p);
      return '雙擊';
    }
    if (inter == '相機掃描') {
      notes.add('需實機相機，主機端略過');
      return '略過（相機）';
    }
    await _tap(t);
    return '點擊';
  }

  Future<void> _tap(Target t) async {
    if (!t.element.mounted) throw const _NotOperable('元件已不在畫面上');
    var p = _tapPoint(t);
    if (p == null) {
      try {
        await tester.ensureVisible(
            find.byElementPredicate((e) => identical(e, t.element)));
      } catch (_) {}
      await tester.pump(const Duration(milliseconds: 300));
      if (!t.element.mounted) throw const _NotOperable('捲動後元件已被回收');
      p = _tapPoint(t);
    }
    if (p == null) throw const _NotOperable('元件被遮住或不在可點擊範圍');
    await tester.tapAt(p);
  }

  static final List<(String, String)> kInputCases = [
    ('正常輸入', '台中車站'),
    ('空白輸入', ''),
    ('中文輸入', '臺中市政府'),
    ('英文輸入', 'Taichung'),
    ('數字輸入', '300'),
    ('特殊字元', r"!@#$%^&*()_+-=[]{};':\|,.<>/?~`"),
    ('超長輸入', '臺' * 300 + 'A' * 300),
    ('錯誤格式輸入', '😀 ​ 💥 -1e309 NaN'),
  ];

  Future<String> _inputSuite(
      Target t, Finder finder, List<String> notes) async {
    final field = find
            .descendant(of: finder, matching: find.byType(EditableText))
            .evaluate()
            .isNotEmpty
        ? find.descendant(of: finder, matching: find.byType(EditableText)).first
        : finder;
    final base = tracker.top;
    final results = <String>[];
    for (final (name, text) in kInputCases) {
      if (!t.element.mounted) break;
      await tester.enterText(field, text);
      await settle(const Duration(milliseconds: 800));
      final errs = _collectErrors();
      final shown = field.evaluate().isEmpty
          ? null
          : (field.evaluate().first.widget is EditableText
              ? (field.evaluate().first.widget as EditableText).controller.text
              : null);
      final ok = errs.isEmpty;
      results.add(
          '$name${ok ? '✓' : '✗'}${shown != null && shown != text && text.isNotEmpty ? '(顯示長度 ${shown.length})' : ''}');
      if (!ok) {
        notes.add(
            '$name 例外：${errs.first.exceptionAsString().split('\n').first}');
        _errors.addAll(errs);
      }
      if (base != null && tracker.top != base) await _popTo(base);
    }
    if (t.element.mounted) {
      await tester.enterText(field, '');
      await settle(const Duration(milliseconds: 500));
      results.add('清除輸入✓');
    }
    // 最後留下符合 fixtures 的值並送出，讓依輸入而出現的結果（搜尋結果列表）成為後續目標。
    if (t.element.mounted) {
      await tester.enterText(field, '300');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle();
      results.add('鍵盤送出✓');
      if (base != null && tracker.top != base && tracker.top is PopupRoute)
        await _popTo(base);
    }
    notes.add(results.join(' '));
    return '輸入測試（${kInputCases.length + 2} 案例）';
  }

  Object? _valueOf(Widget w) => switch (w) {
        Switch s => s.value,
        Checkbox c => c.value,
        SwitchListTile s => s.value,
        CheckboxListTile c => c.value,
        ChoiceChip c => c.selected,
        FilterChip c => c.selected,
        // ignore: deprecated_member_use
        Radio r => r.groupValue,
        // ignore: deprecated_member_use
        RadioListTile r => r.groupValue,
        _ => null,
      };

  Element? _sameElement(Target t) {
    for (final e in discoverTargets()) {
      if (e.location == t.location && e.instance == t.instance)
        return e.element;
    }
    return null;
  }

  Future<String> _toggleSuite(
      Target t, Finder finder, List<String> notes) async {
    final before = _valueOf(t.widget);
    final prefsBefore = await _prefs();
    await _tap(t);
    await settle();
    final e1 = _sameElement(t);
    final mid = e1 == null ? null : _valueOf(e1.widget);
    final prefsMid = await _prefs();
    final persisted = {
      for (final k in {...prefsBefore.keys, ...prefsMid.keys})
        if ('${prefsBefore[k]}' != '${prefsMid[k]}') k
    };
    final changed = before != mid;
    notes.add('切換前=$before → 切換後=$mid ${changed ? '✓' : '（未改變）'}');
    if (persisted.isNotEmpty) notes.add('已持久化：${persisted.join(', ')}');
    if (e1 != null) {
      await _tap(Target(e1, t.refs, t.instance));
      await settle();
      final e2 = _sameElement(t);
      final after = e2 == null ? null : _valueOf(e2.widget);
      notes.add('再次切換=$after ${after == before ? '恢復原狀 ✓' : '未恢復'}');
    }
    return '切換測試';
  }

  Future<String> _sliderSuite(
      Target t, Finder finder, List<String> notes) async {
    double? v(Widget w) => w is Slider ? w.value : null;
    final before = v(t.widget);
    await tester.drag(finder, const Offset(80, 0), warnIfMissed: false);
    await settle();
    final e = _sameElement(t);
    final mid = e == null ? null : v(e.widget);
    await tester.drag(finder, const Offset(-80, 0), warnIfMissed: false);
    notes.add('滑桿 $before → $mid${before != mid ? ' ✓' : '（未改變）'}');
    return '滑桿拖曳';
  }

  Future<String> _menuSuite(Target t, Finder finder, List<String> notes) async {
    final base = tracker.top;
    Future<List<Element>> open() async {
      await _tap(Target(_sameElement(t) ?? t.element, t.refs, t.instance));
      await settle();
      if (tracker.top == base) return const [];
      final items = find
          .byWidgetPredicate(
              (w) =>
                  w is DropdownMenuItem ||
                  w is PopupMenuItem ||
                  w is CheckedPopupMenuItem ||
                  w is MenuItemButton,
              skipOffstage: true)
          .hitTestable()
          .evaluate()
          .toList();
      return items;
    }

    final items = await open();
    if (tracker.top == base) {
      notes.add('點擊後未開啟選單（可能停用或無資料）');
      return '開啟選單';
    }
    notes.add('選項數量=${items.length}');
    if (items.isEmpty) {
      notes.add('無資料情況：選單為空');
      await _popTo(base!);
      return '開啟選單（空）';
    }
    final firstLabel = _label(items.first);
    await tester.tapAt(tester
        .getCenter(find.byElementPredicate((e) => identical(e, items.first))));
    await settle();
    notes.add('選擇第一項「$firstLabel」${tracker.top == base ? '✓' : ''}');
    if (base != null && tracker.top != base && tracker.top is! PopupRoute) {
      // 選擇後導航到其他頁面：返回
      await _popTo(base);
    }
    if (items.length > 1 && _sameElement(t) != null) {
      final again = await open();
      if (again.length > 1) {
        final other = again[again.length > 2 ? 2 : 1];
        final label = _label(other);
        await tester.tapAt(tester
            .getCenter(find.byElementPredicate((e) => identical(e, other))));
        await settle();
        notes.add('選擇其他「$label」✓');
        if (base != null && tracker.top != base) await _popTo(base);
      }
      // 再次開啟後以返回鍵關閉，確認狀態
      final third = await open();
      if (third.isNotEmpty && base != null) {
        await systemBack();
        await settle();
        notes.add(tracker.top == base ? '返回鍵關閉選單 ✓' : '返回鍵未關閉選單');
        await _popTo(base);
      }
    }
    return '選單測試';
  }

  String _label(Element e) {
    final t = find.descendant(
        of: find.byElementPredicate((x) => identical(x, e)),
        matching: find.byType(Text));
    final els = t.evaluate();
    if (els.isEmpty) return '?';
    return (els.first.widget as Text).data ?? '?';
  }

  Future<String> _navBarSuite(Target t, List<String> notes) async {
    final dests = find.descendant(
        of: find.byElementPredicate((e) => identical(e, t.element)),
        matching: find.byType(NavigationDestination));
    final n = dests.evaluate().length;
    for (var i = 0; i < n; i++) {
      await tester.tap(dests.at(i), warnIfMissed: false);
      await settle();
    }
    // 快速連續切換
    for (var i = n - 1; i >= 0; i--) {
      await tester.tap(dests.at(i), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 30));
    }
    await settle();
    final bar = find.byType(NavigationBar).evaluate();
    final idx =
        bar.isEmpty ? null : (bar.first.widget as NavigationBar).selectedIndex;
    notes.add(
        '目的地 $n 個，逐一切換後快速連續切換，最終 selectedIndex=$idx ${idx == 0 ? '✓' : '✗'}');
    return '底部導航切換';
  }

  Future<String> _tabSuite(Target t, List<String> notes) async {
    final tabs = find.descendant(
        of: find.byElementPredicate((e) => identical(e, t.element)),
        matching: find.byType(Tab));
    final n = tabs.evaluate().length;
    final count = n == 0 ? 0 : n;
    for (var i = 0; i < count; i++) {
      await tester.tap(tabs.at(i), warnIfMissed: false);
      await settle();
    }
    if (count > 0) {
      await tester.tap(tabs.at(0), warnIfMissed: false);
      await settle();
    } else {
      await _tap(t);
    }
    notes.add('分頁 $count 個逐一切換並切回第一頁');
    return '分頁切換';
  }

  Future<String> _scrollSuite(Target t, Finder finder) async {
    final scrollable = find
        .descendant(of: finder, matching: find.byType(Scrollable))
        .evaluate();
    final axis = scrollable.isEmpty
        ? Axis.vertical
        : axisDirectionToAxis(
            (scrollable.first.widget as Scrollable).axisDirection);
    final d =
        axis == Axis.vertical ? const Offset(0, -300) : const Offset(-300, 0);
    await tester.drag(finder, d, warnIfMissed: false);
    await settle(const Duration(milliseconds: 600));
    await tester.drag(finder, d * 3, warnIfMissed: false);
    await settle(const Duration(milliseconds: 600));
    await tester.drag(finder, -d * 6, warnIfMissed: false);
    return axis == Axis.vertical ? '上下捲動' : '左右捲動';
  }

  Future<String> _mapSuite(Target t, List<String> notes) async {
    final map = t.widget as TaiwantongMap;
    final page = FakeMapWebViewPlatform.instance.last;
    if (page == null || !page.ready) {
      notes.add('地圖尚未建立');
      return '地圖';
    }
    // 縮放／拖曳：由假地圖頁送出相機移動事件（與實機地圖頁相同的訊息）
    page.simulateCameraMove(kFakeLat + 0.01, kFakeLng, 16);
    await settle();
    await tester.drag(find.byElementPredicate((e) => identical(e, t.element)),
        const Offset(-100, -50),
        warnIfMissed: false);
    final markers = {
      ...map.markers.map((m) => m.markerId.value),
      ...page.markers.keys
    }.toList();
    var tapped = 0;
    for (final id in markers.take(2)) {
      page.tapMarker(id);
      await settle();
      tapped++;
      final base = tracker.stack.isEmpty ? null : tracker.stack.first;
      if (tracker.top is PopupRoute && base != null) {
        await _popTo(tracker.stack[tracker.stack.length - 2]);
      }
    }
    page.tapMap(kFakeLat, kFakeLng);
    await settle();
    notes.add('相機移動事件 ✓；Marker ${markers.length} 個，點擊 $tapped 個；地圖點擊 ✓');
    if (tapped > 0) {
      final page = describeRoute(tracker.top);
      for (final r in cov.byId.values.where((r) => r.kind == 'map')) {
        if (page.contains(r.page) || r.file == t.refs.first.file) {
          cov.record(
              r,
              Attempt(
                  outcome: Outcome.passIndirect,
                  action: '透過地圖事件點擊 Marker',
                  page: page,
                  suite: suite));
        }
      }
    }
    return '地圖縮放／拖曳／Marker';
  }

  // ───────────────────────────── 截圖 ─────────────────────────────

  Future<String?> screenshot(String label) async {
    if (config.screenshots == ScreenshotPolicy.none) return null;
    if (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS)
      return null;
    try {
      final view = tester.binding.renderViews.first;
      // ignore: invalid_use_of_protected_member
      final layer = view.debugLayer;
      if (layer is! OffsetLayer) return null;
      final safe = label.replaceAll(RegExp(r'[^\w一-鿿.-]+'), '_');
      final name =
          '${(++_shotSeq).toString().padLeft(4, '0')}_${safe.length > 80 ? safe.substring(0, 80) : safe}.png';
      final dir = Directory('test/reports/screenshots/$suite')
        ..createSync(recursive: true);
      await tester.runAsync(() async {
        final image = await layer.toImage(view.paintBounds, pixelRatio: 0.5);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        if (bytes != null)
          File('${dir.path}/$name')
              .writeAsBytesSync(bytes.buffer.asUint8List());
      });
      return 'screenshots/$suite/$name';
    } catch (_) {
      return null;
    }
  }
}

class _NotOperable implements Exception {
  const _NotOperable(this.reason);
  final String reason;
  @override
  String toString() => '無法操作：$reason';
}

class _Snapshot {
  _Snapshot({
    required this.routes,
    required this.pushes,
    required this.texts,
    required this.net,
    required this.platform,
    required this.snack,
  });
  final List<Route<dynamic>> routes;
  final int pushes;
  final int texts;
  final int net;
  final int platform;
  final int snack;
}

// 執行期覆蓋率：以 Flutter debug 模式記錄的 widget 建立位置（file:line:column）
// 把畫面上的實際元件對回 interactive_inventory 的 ID。
//
// 狀態優先序：fail > warn > pass > pass_indirect > skip。
// 結果逐筆累積，於每個測試結束時寫入 test/reports/results/<suite>.json
// （實機時改以 `@@INTERACTION_RESULT@@` 前綴印到 log，並放入 reportData）。
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../generated/inventory_index.g.dart';
import 'inventory_ref.dart';

enum Outcome { fail, warn, pass, passIndirect, skip }

extension on Outcome {
  String get label => switch (this) {
        Outcome.fail => 'fail',
        Outcome.warn => 'warn',
        Outcome.pass => 'pass',
        Outcome.passIndirect => 'pass_indirect',
        Outcome.skip => 'skip',
      };
}

class Attempt {
  Attempt({
    required this.outcome,
    required this.action,
    required this.page,
    required this.suite,
    this.detail = '',
    this.effects = const [],
    this.screenshot,
  });

  final Outcome outcome;
  final String action;
  final String page;
  final String suite;
  final String detail;
  final List<String> effects;
  final String? screenshot;

  Map<String, Object?> toJson() => {
        'outcome': outcome.label,
        'action': action,
        'page': page,
        'suite': suite,
        if (detail.isNotEmpty) 'detail': detail,
        if (effects.isNotEmpty) 'effects': effects,
        if (screenshot != null) 'screenshot': screenshot,
      };
}

class Finding {
  Finding(this.category, this.page, this.message, {this.entryId, this.screenshot});
  final String category;
  final String page;
  final String message;
  final String? entryId;
  final String? screenshot;

  Map<String, Object?> toJson() => {
        'category': category,
        'page': page,
        'message': message,
        if (entryId != null) 'entryId': entryId,
        if (screenshot != null) 'screenshot': screenshot,
      };
}

class Coverage {
  Coverage._() {
    for (final r in kInventory) {
      _byLocation.putIfAbsent(r.locationKey, () => []).add(r);
      _byFileLine.putIfAbsent('${r.file}:${r.line}', () => []).add(r);
      byId[r.id] = r;
      _types.add(r.widgetType);
      if (r.kind == 'builder') {
        final fn = r.widgetType.replaceFirst('ƒ', '');
        _builderByMethod.putIfAbsent('${r.file}#$fn', () => []).add(r);
      }
    }
  }

  static final Coverage instance = Coverage._();

  final Map<String, List<InventoryRef>> _byLocation = {};
  final Map<String, List<InventoryRef>> _byFileLine = {};
  final Map<String, List<InventoryRef>> _builderByMethod = {};
  final Map<String, InventoryRef> byId = {};
  final Set<String> _types = {};
  final Map<String, List<Attempt>> attempts = {};
  final List<Finding> findings = [];
  final Set<String> visitedPages = {};
  final Map<String, int> unmatchedLocalWidgets = {};

  final Expando<String> _locCache = Expando();
  final InspectorSerializationDelegate _delegate =
      InspectorSerializationDelegate(service: WidgetInspectorService.instance);

  /// widget 的建立位置（專案相對路徑），非專案建立者回傳 null。
  String? locationOf(Widget w) {
    final cached = _locCache[w];
    if (cached != null) return cached.isEmpty ? null : cached;
    String result = '';
    try {
      final props = _delegate.additionalNodeProperties(w.toDiagnosticsNode());
      final loc = props['creationLocation'];
      if (loc is Map) {
        final file = (loc['file'] as String).replaceAll('\\', '/');
        final i = file.lastIndexOf('/lib/');
        if (i >= 0 && !file.contains('/pub.dev/') && !file.contains('/packages/flutter/')) {
          result = '${file.substring(i + 1)}:${loc['line']}:${loc['column']}';
        }
      }
    } catch (_) {}
    _locCache[w] = result;
    return result.isEmpty ? null : result;
  }

  /// 依建立位置找對應的清單項目；欄位對不上時以同檔同行同型別容錯。
  List<InventoryRef> entriesFor(Widget w) {
    // 先以型別過濾，避免為每個 element 序列化建立位置（效能關鍵）。
    if (!_types.contains(w.runtimeType.toString().split('<').first)) return const [];
    final loc = locationOf(w);
    if (loc == null) return const [];
    final exact = _byLocation[loc];
    if (exact != null) return exact;
    final parts = loc.split(':');
    final fileLine = '${parts[0]}:${parts[1]}';
    final type = w.runtimeType.toString().split('<').first;
    final sameLine = _byFileLine[fileLine];
    if (sameLine != null) {
      final typed = sameLine.where((r) => r.widgetType == type).toList();
      if (typed.isNotEmpty) return typed;
    }
    return const [];
  }

  /// 堆疊追蹤中第一個專案位置（彈出視窗呼叫點歸屬用）。
  List<InventoryRef> popupEntriesFromStack(StackTrace st) {
    final out = <InventoryRef>[];
    final re = RegExp(r'package:com\.rsmn574\.app/(.+?\.dart):(\d+)(?::(\d+))?');
    for (final m in re.allMatches(st.toString())) {
      final file = 'lib/${m.group(1)}';
      final line = int.parse(m.group(2)!);
      for (var l = line - 1; l <= line + 1; l++) {
        final c = _byFileLine['$file:$l'];
        if (c != null) out.addAll(c.where((r) => r.kind == 'popup'));
      }
      if (out.isNotEmpty) break;
    }
    return out;
  }

  /// builder 函式內的委派元件被操作 → 呼叫端（ƒ_buildX）間接覆蓋。
  List<InventoryRef> builderCallersOf(InventoryRef inner) =>
      _builderByMethod['${inner.file}#${inner.method}'] ?? const [];

  void record(InventoryRef ref, Attempt a) {
    attempts.putIfAbsent(ref.id, () => []).add(a);
  }

  /// 往上走 element 樹，把外層的「共用元件實例」標記為間接覆蓋。
  void markAncestors(Element el, Attempt a) {
    final seen = <String>{};
    el.visitAncestorElements((anc) {
      for (final r in entriesFor(anc.widget)) {
        if (r.kind == 'usage' && seen.add(r.id)) {
          record(r, Attempt(
            outcome: a.outcome == Outcome.fail ? Outcome.fail : Outcome.passIndirect,
            action: '內部元件：${a.action}',
            page: a.page,
            suite: a.suite,
            detail: a.detail,
          ));
        }
      }
      return true;
    });
  }

  void finding(Finding f) => findings.add(f);

  static String outcomeOf(List<Attempt> list) {
    const order = [Outcome.fail, Outcome.warn, Outcome.pass, Outcome.passIndirect, Outcome.skip];
    for (final o in order) {
      if (list.any((a) => a.outcome == o)) return o.label;
    }
    return 'skip';
  }

  Map<String, Object?> toJson(String suite, Map<String, Object?> extra) => {
        'suite': suite,
        'generatedAt': DateTime.now().toIso8601String(),
        'visitedPages': visitedPages.toList()..sort(),
        'results': {
          for (final e in attempts.entries)
            e.key: {
              'status': outcomeOf(e.value),
              'attempts': [for (final a in e.value.take(12)) a.toJson()],
            }
        },
        'findings': [for (final f in findings) f.toJson()],
        'unmatchedLocalWidgets': unmatchedLocalWidgets,
        ...extra,
      };

  /// 寫出本次結果。主機端寫檔，實機端印 log。
  void flush(String suite, Map<String, Object?> extra) {
    final json = toJson(suite, extra);
    final text = const JsonEncoder.withIndent('  ').convert(json);
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final dir = Directory('test/reports/results')..createSync(recursive: true);
      File('${dir.path}/$suite.json').writeAsStringSync(text);
    } else {
      // 實機：分段輸出，由 scripts/run_interactive_tests 擷取。
      final compact = jsonEncode(json);
      const chunk = 800;
      // 用 print（同步）而非 debugPrint（有節流、非同步，測試結束時佇列會被丟棄）。
      final total = (compact.length / chunk).ceil();
      for (var i = 0; i < compact.length; i += chunk) {
        // ignore: avoid_print
        print('@@INTERACTION_RESULT@@$suite@@${i ~/ chunk}@@'
            '${compact.substring(i, (i + chunk).clamp(0, compact.length))}');
      }
      // ignore: avoid_print
      print('@@INTERACTION_RESULT_END@@$suite@@$total');
    }
  }

  void reset() {
    attempts.clear();
    findings.clear();
    visitedPages.clear();
    unmatchedLocalWidgets.clear();
  }
}

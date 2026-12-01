// 合併自動化互動測試結果 → 回填盤點清單並產生測試報告。
//
// 執行（於專案根目錄）：
//   dart run tool/interactive_scanner/bin/merge_results.dart [裝置 log 檔...]
//
// 輸入：
//   test/reports/interactive_inventory.json（scan.dart 產生）
//   test/reports/results/*.json（主機端 flutter test 產生）
//   選填：實機 integration_test 的 log（含 @@INTERACTION_RESULT@@ 分段）
// 輸出：
//   test/reports/interactive_inventory.json / .md（Test Status 回填）
//   test/reports/interactive_test_report.md（總結、失敗清單、未覆蓋原因）
import 'dart:convert';
import 'dart:io';

const statusLabel = {
  'pass': '✅ 通過',
  'pass_indirect': '✅ 通過（間接）',
  'warn': '⚠️ 通過（有警告）',
  'fail': '❌ 失敗',
  'skip': '⏭️ 略過',
};

const statusRank = {'fail': 0, 'warn': 1, 'pass': 2, 'pass_indirect': 3, 'skip': 4};

void main(List<String> args) {
  final invFile = File('test/reports/interactive_inventory.json');
  if (!invFile.existsSync()) {
    stderr.writeln('找不到 interactive_inventory.json，請先執行 scan.dart');
    exit(2);
  }
  final inv = jsonDecode(invFile.readAsStringSync()) as Map<String, dynamic>;
  final entries = (inv['entries'] as List).cast<Map<String, dynamic>>();

  // 讀取結果
  final runs = <Map<String, dynamic>>[];
  final resultsDir = Directory('test/reports/results');
  if (resultsDir.existsSync()) {
    for (final f in resultsDir.listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      runs.add(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
    }
  }
  for (final log in args) {
    runs.addAll(_parseDeviceLog(_readLog(File(log))));
  }
  if (runs.isEmpty) {
    stderr.writeln('沒有任何測試結果（test/reports/results/*.json）。');
    exit(1);
  }

  final status = <String, String>{};
  final details = <String, List<Map<String, dynamic>>>{};
  final visited = <String>{};
  final findings = <Map<String, dynamic>>[];
  final noFixture = <String, int>{};
  final unmocked = <String>{};
  final blocked = <String>{};
  final platformCalls = <String, int>{};
  var totalActions = 0;
  final suites = <String>[];
  for (final run in runs) {
    suites.add('${run['suite']}');
    visited.addAll((run['visitedPages'] as List).cast<String>());
    findings.addAll((run['findings'] as List).cast<Map<String, dynamic>>());
    unmocked.addAll(((run['unmockedChannels'] as List?) ?? const []).cast<String>());
    blocked.addAll(((run['blockedSockets'] as List?) ?? const []).cast<String>());
    totalActions += (run['totalActions'] as int?) ?? 0;
    for (final r in ((run['networkRequests'] as List?) ?? const []).cast<Map<String, dynamic>>()) {
      if (r['rule'] == '(無 fixture)') {
        final u = Uri.tryParse('${r['url']}');
        final key = u == null ? '${r['url']}' : '${u.host}${u.path}';
        noFixture.update(key, (v) => v + 1, ifAbsent: () => 1);
      }
    }
    (run['platformCalls'] as Map?)?.forEach((k, v) => platformCalls.update('$k', (x) => x + (v as int), ifAbsent: () => v as int));
    final results = (run['results'] as Map).cast<String, dynamic>();
    for (final e in results.entries) {
      final s = (e.value as Map)['status'] as String;
      final prev = status[e.key];
      if (prev == null || statusRank[s]! < statusRank[prev]!) status[e.key] = s;
      details.putIfAbsent(e.key, () => []).addAll(((e.value as Map)['attempts'] as List).cast<Map<String, dynamic>>());
    }
  }
  final visitedNames = visited.map((v) => v.split(':').last).toSet();

  // 回填
  final byStatus = <String, int>{};
  final byFeature = <String, Map<String, int>>{};
  final uncovered = <Map<String, dynamic>>[];
  for (final e in entries) {
    final id = e['id'] as String;
    final s = status[id];
    String label;
    if (s != null) {
      label = statusLabel[s]!;
      final d = details[id]!;
      final first = d.firstWhere((a) => a['outcome'] == s, orElse: () => d.first);
      e['testResult'] = {
        'status': s,
        'action': first['action'],
        'page': first['page'],
        if (first['detail'] != null) 'detail': first['detail'],
        if (first['effects'] != null) 'effects': first['effects'],
        if (first['screenshot'] != null) 'screenshot': first['screenshot'],
        'attempts': d.length,
      };
    } else {
      final reason = _uncoveredReason(e, visitedNames);
      label = '⬜ 未覆蓋：$reason';
      e['testResult'] = {'status': 'uncovered', 'reason': reason};
      uncovered.add(e);
    }
    e['testStatus'] = label;
    final key = s ?? 'uncovered';
    byStatus.update(key, (v) => v + 1, ifAbsent: () => 1);
    byFeature.putIfAbsent(e['feature'] as String, () => {}).update(key, (v) => v + 1, ifAbsent: () => 1);
  }
  final covered = entries.length - uncovered.length;
  inv['testSummary'] = {
    'mergedAt': DateTime.now().toIso8601String(),
    'suites': suites,
    'total': entries.length,
    'covered': covered,
    'coverage': entries.isEmpty ? 0 : covered / entries.length,
    'byStatus': byStatus,
    'totalActions': totalActions,
    'visitedPages': visited.toList()..sort(),
  };
  invFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(inv));
  _writeInventoryMd(inv, entries);
  _writeReport(inv, entries, byStatus, byFeature, uncovered, findings, visited, noFixture, unmocked, blocked,
      platformCalls, details, totalActions);
  stdout.writeln('已回填 ${entries.length} 筆；覆蓋 $covered（${(covered * 100 / entries.length).toStringAsFixed(1)}%）；'
      '${byStatus.entries.map((e) => '${e.key}=${e.value}').join('、')}');
}

/// 讀取實機 log：支援 UTF-8 與 UTF-16LE（Windows PowerShell 的 Tee-Object 預設）。
String _readLog(File f) {
  final b = f.readAsBytesSync();
  if (b.length >= 2 && b[0] == 0xFF && b[1] == 0xFE) {
    final units = <int>[for (var i = 2; i + 1 < b.length; i += 2) b[i] | (b[i + 1] << 8)];
    return String.fromCharCodes(units);
  }
  return utf8.decode(b, allowMalformed: true);
}

List<Map<String, dynamic>> _parseDeviceLog(String text) {
  final chunks = <String, Map<int, String>>{};
  final re = RegExp(r'@@INTERACTION_RESULT@@(\w+)@@(\d+)@@(.*)$', multiLine: true);
  for (final m in re.allMatches(text)) {
    chunks.putIfAbsent(m.group(1)!, () => {})[int.parse(m.group(2)!)] = m.group(3)!;
  }
  final out = <Map<String, dynamic>>[];
  for (final e in chunks.entries) {
    final c = e.value;
    try {
      out.add(jsonDecode((c.keys.toList()..sort()).map((k) => c[k]).join()) as Map<String, dynamic>);
    } on FormatException {
      stderr.writeln('⚠️ 實機結果 ${e.key} 不完整（收到 ${c.length} 段），略過；請重跑實機測試。');
    }
  }
  return out;
}

String _uncoveredReason(Map<String, dynamic> e, Set<String> visited) {
  final risks = (e['risks'] as List).cast<String>();
  if (risks.contains('camera') || e['widgetType'] == 'MobileScanner') return '需實機相機（主機端無法模擬）';
  final pages = {e['page'] as String, ...(e['appearsIn'] as List).cast<String>()};
  final reached = pages.any(visited.contains);
  final kind = e['kind'];
  if (kind == 'popup') {
    return reached ? '所在頁面已探索，但觸發此彈出視窗的條件未成立（需特定資料／錯誤狀態）' : '所在頁面未到達';
  }
  if (kind == 'map') return '地圖物件未建立（需定位／資料）';
  if (!reached) {
    return '頁面未到達（${pages.take(3).join('/')}；需資料、登入或特定入口）';
  }
  return '頁面已到達但元件未顯示（條件式渲染、需資料或在未展開的區塊）';
}

String _cell(Object? s) => '$s'.replaceAll('|', '\\|').replaceAll('\n', ' ');

void _writeInventoryMd(Map<String, dynamic> inv, List<Map<String, dynamic>> entries) {
  final sum = inv['testSummary'] as Map<String, dynamic>;
  final md = StringBuffer()
    ..writeln('# 台灣通互動元件盤點報告')
    ..writeln()
    ..writeln('> 清單：`dart run tool/interactive_scanner/bin/scan.dart`（${inv['generatedAt']}）')
    ..writeln('> 測試狀態：`dart run tool/interactive_scanner/bin/merge_results.dart`（${sum['mergedAt']}）')
    ..writeln()
    ..writeln('## 摘要')
    ..writeln()
    ..writeln('| 項目 | 數量 |')
    ..writeln('|---|---|')
    ..writeln('| 掃描檔案（lib/，排除產生檔） | ${inv['scannedFiles']} |')
    ..writeln('| 互動元件項目總數 | ${inv['total']} |');
  (inv['byKind'] as Map).forEach((k, v) => md.writeln('| 類別 `$k` | $v |'));
  md
    ..writeln('| 待人工確認（行為無法由原始碼判斷） | ${inv['needsManualReview']} |')
    ..writeln('| 已自動化測試覆蓋 | ${sum['covered']}（${((sum['coverage'] as num) * 100).toStringAsFixed(1)}%） |');
  (sum['byStatus'] as Map).forEach((k, v) => md.writeln('| 狀態 `$k` | $v |'));
  md
    ..writeln()
    ..writeln('類別說明：`callback` 事件回呼；`inherent` 不需回呼的內建互動（輸入、捲動、選單、返回鍵…）；'
        '`popup` 彈出視窗／提示呼叫點；`usage` 共用元件在各頁面的實例；`builder` 自訂 builder 函式呼叫端；`map` 地圖 Marker 等。')
    ..writeln()
    ..writeln('## 明細（依 Feature 分組）')
    ..writeln();
  final features = entries.map((e) => e['feature'] as String).toSet().toList()..sort();
  for (final f in features) {
    final list = entries.where((e) => e['feature'] == f).toList();
    md
      ..writeln('### $f（${list.length}）')
      ..writeln()
      ..writeln('| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |')
      ..writeln('|---|---|---|---|---|---|---|---|---|');
    for (final e in list) {
      final flag = e['needsManualReview'] == true ? ' ⚠️待人工確認' : '';
      final risks = (e['risks'] as List);
      final risk = risks.isEmpty ? '' : ' `${risks.join(',')}`';
      md.writeln('| `${e['id']}` | ${e['feature']} | ${_cell(e['page'])} | ${e['widgetType']} | '
          '${_cell(e['widgetName'])} | ${e['interaction']} | `${e['callback']}` | '
          '${_cell(e['expectedBehavior'])}$risk$flag | ${_cell(e['testStatus'])} |');
    }
    md.writeln();
  }
  File('test/reports/interactive_inventory.md').writeAsStringSync(md.toString());
}

void _writeReport(
  Map<String, dynamic> inv,
  List<Map<String, dynamic>> entries,
  Map<String, int> byStatus,
  Map<String, Map<String, int>> byFeature,
  List<Map<String, dynamic>> uncovered,
  List<Map<String, dynamic>> findings,
  Set<String> visited,
  Map<String, int> noFixture,
  Set<String> unmocked,
  Set<String> blocked,
  Map<String, int> platformCalls,
  Map<String, List<Map<String, dynamic>>> details,
  int totalActions,
) {
  final sum = inv['testSummary'] as Map<String, dynamic>;
  final md = StringBuffer()
    ..writeln('# 台灣通全 App 互動元件自動化測試報告')
    ..writeln()
    ..writeln('- 產生時間：${sum['mergedAt']}')
    ..writeln('- 測試套件：${(sum['suites'] as List).join('、')}')
    ..writeln('- 執行動作數：$totalActions；探索頁面／彈出視窗：${visited.length}')
    ..writeln()
    ..writeln('## 1. 覆蓋率總覽')
    ..writeln()
    ..writeln('| 指標 | 數值 |')
    ..writeln('|---|---|')
    ..writeln('| 互動元件項目 | ${entries.length} |')
    ..writeln('| 已被自動化操作 | ${sum['covered']}（${((sum['coverage'] as num) * 100).toStringAsFixed(1)}%） |');
  for (final s in ['pass', 'pass_indirect', 'warn', 'fail', 'skip', 'uncovered']) {
    md.writeln('| ${statusLabel[s] ?? '⬜ 未覆蓋'} | ${byStatus[s] ?? 0} |');
  }
  md
    ..writeln()
    ..writeln('> 「間接」：此項目本身不是點擊目標，而是其內部元件被操作（共用元件實例、builder 函式呼叫端、'
        '地圖 Marker、同檔 SnackBar／Toast）。')
    ..writeln()
    ..writeln('### 依 Feature')
    ..writeln()
    ..writeln('| Feature | 總數 | 通過 | 間接 | 警告 | 失敗 | 未覆蓋 | 覆蓋率 |')
    ..writeln('|---|---|---|---|---|---|---|---|');
  final features = byFeature.keys.toList()..sort();
  for (final f in features) {
    final m = byFeature[f]!;
    final total = m.values.fold(0, (a, b) => a + b);
    final cov = total - (m['uncovered'] ?? 0);
    md.writeln('| $f | $total | ${m['pass'] ?? 0} | ${m['pass_indirect'] ?? 0} | ${m['warn'] ?? 0} | '
        '${m['fail'] ?? 0} | ${m['uncovered'] ?? 0} | ${(cov * 100 / total).toStringAsFixed(0)}% |');
  }

  md
    ..writeln()
    ..writeln('## 2. 失敗（崩潰／例外）')
    ..writeln();
  final fails = entries.where((e) => (e['testResult'] as Map)['status'] == 'fail').toList();
  if (fails.isEmpty) md.writeln('無。');
  for (final e in fails) {
    final r = e['testResult'] as Map;
    md.writeln('- `${e['id']}`（${e['page']}，${e['widgetName']}）：${r['action']} → ${_cell(r['detail'])}'
        '${r['screenshot'] != null ? ' [截圖](${r['screenshot']})' : ''}');
  }

  md
    ..writeln()
    ..writeln('## 3. 警告')
    ..writeln();
  final warns = entries.where((e) => (e['testResult'] as Map)['status'] == 'warn').toList();
  if (warns.isEmpty) md.writeln('無。');
  for (final e in warns) {
    final r = e['testResult'] as Map;
    md.writeln('- `${e['id']}`（${e['page']}）：${_cell(r['detail'])}');
  }

  md
    ..writeln()
    ..writeln('## 4. 其他發現')
    ..writeln();
  final grouped = <String, List<Map<String, dynamic>>>{};
  for (final f in findings) {
    grouped.putIfAbsent(f['category'] as String, () => []).add(f);
  }
  const catLabel = {
    'crash': '操作崩潰',
    'async-error': '未處理的非同步例外',
    'dispose-error': '頁面卸載時例外',
    'duplicate-route': '快速連點重複建立頁面',
    'popup-empty': '彈出視窗無內容',
    'popup-barrier': '彈出視窗點背景未關閉',
    'popup-reopen': '彈出視窗無法再次開啟',
    'crawler': '爬蟲本身例外',
  };
  if (grouped.isEmpty) md.writeln('無。');
  for (final g in grouped.entries) {
    if (g.key == 'crash') continue; // 已列於第 2 節
    final uniq = <String>{};
    md.writeln('### ${catLabel[g.key] ?? g.key}（${g.value.length}）');
    md.writeln();
    for (final f in g.value) {
      final msg = '${f['message']}'.split('\n').take(3).join(' ⏎ ');
      if (!uniq.add(msg)) continue;
      md.writeln('- [${f['page']}] ${_cell(msg)}');
      if (uniq.length >= 25) {
        md.writeln('- …（共 ${g.value.length} 筆，完整內容見 results/*.json）');
        break;
      }
    }
    md.writeln();
  }

  final dead = entries.where((e) {
    final r = e['testResult'] as Map;
    return r['status'] == 'pass' && '${r['detail']}'.contains('無可觀察的變化');
  }).toList();
  md
    ..writeln('### 點擊後無可觀察變化（${dead.length}）')
    ..writeln()
    ..writeln('畫面文字、路由、網路、外部動作、偏好設定都沒有變化。可能是空回呼、只收鍵盤、或需特定資料才生效；建議人工確認。')
    ..writeln();
  for (final e in dead.take(60)) {
    md.writeln('- `${e['id']}`（${e['page']}，${e['widgetName']}）預期：${_cell(e['expectedBehavior'])}');
  }

  md
    ..writeln()
    ..writeln('## 5. 未覆蓋項目（${uncovered.length}）')
    ..writeln();
  final byReason = <String, List<Map<String, dynamic>>>{};
  for (final e in uncovered) {
    byReason.putIfAbsent('${(e['testResult'] as Map)['reason']}', () => []).add(e);
  }
  for (final r in byReason.entries.toList()..sort((a, b) => b.value.length.compareTo(a.value.length))) {
    md.writeln('### ${r.key}（${r.value.length}）');
    md.writeln();
    final byPage = <String, List<String>>{};
    for (final e in r.value) {
      byPage.putIfAbsent('${e['feature']} / ${e['page']}', () => []).add('`${e['id']}`');
    }
    for (final p in byPage.entries) {
      md.writeln('- **${p.key}**（${p.value.length}）：${p.value.take(8).join('、')}${p.value.length > 8 ? '…' : ''}');
    }
    md.writeln();
  }

  md
    ..writeln('## 6. 資料與 API 隔離')
    ..writeln()
    ..writeln('- HTTP：全部由 `test/interaction/support/fixtures.dart` 回應；正式 API 從未被呼叫。')
    ..writeln('- dart:io HttpClient：換成假 HttpClient，同樣由 fixtures 回應（實機也一樣）。')
    ..writeln('- 原始 Socket（MySQL 等）：一律阻擋（${blocked.length} 個目的地被擋下）。')
    ..writeln('- 平台外掛：由總攔截器回應；外部動作（網址、分享、Toast、通知）只記錄不執行。')
    ..writeln();
  if (noFixture.isNotEmpty) {
    md
      ..writeln('### 未提供 fixture 的端點（回 404，可補 fixture 提高覆蓋）')
      ..writeln();
    for (final e in noFixture.entries.toList()..sort((a, b) => b.value.compareTo(a.value))) {
      md.writeln('- `${e.key}` × ${e.value}');
    }
    md.writeln();
  }
  if (blocked.isNotEmpty) {
    md
      ..writeln('### 被阻擋的直接連線')
      ..writeln();
    for (final b in blocked.take(20)) {
      md.writeln('- `$b`');
    }
    md.writeln();
  }
  if (unmocked.isNotEmpty) {
    md
      ..writeln('### 以預設值回應的平台通道')
      ..writeln();
    for (final c in unmocked) {
      md.writeln('- `$c`');
    }
    md.writeln();
  }
  md
    ..writeln('### 外部動作紀錄（前 30）')
    ..writeln();
  for (final e in (platformCalls.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(30)) {
    md.writeln('- `${e.key}` × ${e.value}');
  }
  md
    ..writeln()
    ..writeln('## 7. 已探索頁面／彈出視窗（${visited.length}）')
    ..writeln()
    ..writeln((visited.toList()..sort()).map((v) => '`$v`').join('、'))
    ..writeln()
    ..writeln('## 8. 重新產生')
    ..writeln()
    ..writeln('```powershell')
    ..writeln('dart run tool/interactive_scanner/bin/scan.dart')
    ..writeln('flutter test test/interaction/app_crawl_test.dart')
    ..writeln('dart run tool/interactive_scanner/bin/merge_results.dart')
    ..writeln('```');
  File('test/reports/interactive_test_report.md').writeAsStringSync(md.toString());
}

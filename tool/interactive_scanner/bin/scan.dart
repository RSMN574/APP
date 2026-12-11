// 台灣通互動元件靜態盤點。
//
// 執行（於專案根目錄）：
//   dart run tool/interactive_scanner/bin/scan.dart
//
// 產出：
//   test/reports/interactive_inventory.json  完整清單（機器可讀）
//   test/reports/interactive_inventory.md    盤點報告（人工閱讀）
//   test/interaction/generated/inventory_index.g.dart
//       執行期比對用索引：自動化爬蟲以 Flutter debug 模式的 widget 建立位置
//       （file:line:column）對回清單 ID，用來計算「實際被操作過」的覆蓋率。
//
// 掃描規則（不依名稱清單猜測，而是追蹤事件回呼）：
//   1. 任何建構子呼叫帶有 on* 互動回呼（onTap/onPressed/onChanged/…），
//      每個「元件 × 回呼」各成一筆；同一元件有多種操作會拆成多筆。
//   2. 不需回呼即可互動的元件（輸入框、捲動容器、TabBar、Tooltip、
//      ExpansionTile、PopupMenuButton、AppBar 返回鍵、地圖…）各成一筆。
//   3. 彈出呼叫（showDialog/showModalBottomSheet/日期時間選擇器/SnackBar/
//      Toast/QuickAlert…）各成一筆，對應 Dialog/BottomSheet 測試。
//   4. 專案自訂互動元件在每個使用位置另記一筆「實例」，
//      確保共用元件在不同頁面的實際使用情境都被追蹤。
//   5. 找不到回呼主體或無法判斷行為者，預期行為標記為「待人工確認」。
import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:path/path.dart' as p;

// ───────────────────────────── 設定 ─────────────────────────────

/// 互動回呼 → 操作類型。onChanged 依元件類型細分（見 [_interactionFor]）。
const Map<String, String> kCallbackInteraction = {
  'onTap': '點擊',
  'onTapUp': '點擊',
  'onTapDown': '點擊',
  'onPressed': '點擊',
  'onLongPress': '長按',
  'onLongPressStart': '長按',
  'onDoubleTap': '雙擊',
  'onChanged': '變更',
  'onSubmitted': '鍵盤送出',
  'onFieldSubmitted': '鍵盤送出',
  'onEditingComplete': '鍵盤送出',
  'onSelected': '選擇',
  'onSelectionChanged': '選擇',
  'onRefresh': '下拉刷新',
  'onDismissed': '滑動刪除',
  'onPageChanged': '左右滑動切頁',
  'onDestinationSelected': '底部導航切換',
  'onPanUpdate': '拖曳',
  'onPanStart': '拖曳',
  'onPanEnd': '拖曳',
  'onHorizontalDragEnd': '水平滑動',
  'onHorizontalDragUpdate': '水平滑動',
  'onVerticalDragEnd': '垂直滑動',
  'onVerticalDragUpdate': '垂直滑動',
  'onScaleUpdate': '縮放',
  'onScaleStart': '縮放',
  'onChangeEnd': '拖曳結束',
  'onChangeStart': '拖曳開始',
  'onExpansionChanged': '展開／收合',
  'onReorder': '拖曳排序',
  'onAccept': '拖放',
  'onAcceptWithDetails': '拖放',
  'onDragEnd': '拖曳',
  'onMapCreated': '地圖載入',
  'onCameraMove': '地圖縮放／拖曳',
  'onCameraIdle': '地圖縮放／拖曳',
  'onCanceled': '關閉選單',
  'onOpened': '開啟選單',
  'onClosing': '關閉面板',
  'onTabChanged': '分頁切換',
  'onStepTapped': '點擊',
  'onItemSelected': '選擇',
  'onConfirm': '確認',
  'onCancel': '取消',
  'onConfirmBtnTap': '確認',
  'onCancelBtnTap': '取消',
};

/// 不需要回呼也能互動的元件類型 → 操作類型。
const Map<String, String> kInherentInteraction = {
  'TextField': '輸入',
  'TextFormField': '輸入',
  'CupertinoTextField': '輸入',
  'SearchBar': '輸入',
  'SearchAnchor': '輸入',
  'Autocomplete': '輸入',
  'ListView': '捲動',
  'GridView': '捲動',
  'SingleChildScrollView': '捲動',
  'CustomScrollView': '捲動',
  'NestedScrollView': '捲動',
  'ScrollablePositionedList': '捲動',
  'ReorderableListView': '拖曳排序',
  'PageView': '左右滑動切頁',
  'TabBar': '分頁切換',
  'TabBarView': '左右滑動切頁',
  'ExpansionTile': '展開／收合',
  'ExpansionPanelList': '展開／收合',
  'PopupMenuButton': '開啟選單',
  'DropdownButton': '開啟選單',
  'DropdownButtonFormField': '開啟選單',
  'DropdownMenu': '開啟選單',
  'Tooltip': '長按提示',
  'InteractiveViewer': '縮放／拖曳',
  'AppMapView': '地圖縮放／拖曳',
  'DraggableScrollableSheet': '拖曳面板',
  'Dismissible': '滑動刪除',
  'BackButton': '返回',
  'CloseButton': '返回',
  'AppBar': '返回（AppBar 自動返回鍵）',
  'SliverAppBar': '返回（AppBar 自動返回鍵）',
  'RefreshIndicator': '下拉刷新',
  'Scrollbar': '捲動',
  'Draggable': '拖曳',
  'LongPressDraggable': '拖曳',
  'DragTarget': '拖放',
  'Stepper': '點擊',
  'CarouselView': '左右滑動切頁',
  'MobileScanner': '相機掃描',
};

/// 彈出／回饋呼叫 → 類型。
const Map<String, String> kPopupCalls = {
  'showDialog': 'Dialog',
  'showGeneralDialog': 'Dialog',
  'showAdaptiveDialog': 'Dialog',
  'showCupertinoDialog': 'Dialog',
  'showAboutDialog': 'Dialog',
  'showModalBottomSheet': 'BottomSheet',
  'showBottomSheet': 'BottomSheet',
  'showCupertinoModalPopup': 'BottomSheet',
  'showDatePicker': 'DatePicker',
  'showDateRangePicker': 'DatePicker',
  'showTimePicker': 'TimePicker',
  'showMenu': 'PopupMenu',
  'showSearch': 'Search',
  'showSnackBar': 'SnackBar',
  'showToast': 'Toast',
  'showLicensePage': 'Navigation',
};

/// 彈出元件的測試案例（第三階段 F）。
const Map<String, List<String>> kPopupCases = {
  'Dialog': [
    '開啟',
    '確認標題與內容',
    '點擊確認',
    '點擊取消',
    '點擊關閉',
    '點擊背景',
    '返回鍵關閉',
    '再次開啟',
    '驗證狀態',
  ],
  'BottomSheet': [
    '開啟',
    '確認標題與內容',
    '點擊選項',
    '下滑關閉',
    '點擊背景',
    '返回鍵關閉',
    '再次開啟',
    '驗證狀態',
  ],
  'DatePicker': ['開啟', '選擇日期', '取消', '返回鍵關閉', '再次開啟', '確認選擇狀態'],
  'TimePicker': ['開啟', '選擇時間', '取消', '返回鍵關閉', '再次開啟', '確認選擇狀態'],
  'PopupMenu': ['開啟', '確認選項數量', '選擇第一個選項', '選擇其他選項', '點擊背景關閉', '再次開啟'],
  'Search': ['開啟', '輸入', '選擇結果', '返回'],
  'SnackBar': ['顯示', '內容正確', '自動消失', '動作按鈕'],
  'Toast': ['顯示', '內容正確'],
  'Navigation': ['開啟', '返回'],
};

/// 各操作類型的測試案例（第三階段 A–G）。
const Map<String, List<String>> kInteractionCases = {
  '點擊': ['存在', '可見', '可操作', '點擊', '等待動畫與非同步完成', '驗證結果', '無崩潰', '操作前後截圖'],
  '長按': ['存在', '長按', '驗證結果', '無崩潰'],
  '雙擊': ['存在', '雙擊', '驗證結果', '無崩潰'],
  '輸入': [
    '正常輸入',
    '空白輸入',
    '中文輸入',
    '英文輸入',
    '數字輸入',
    '特殊字元',
    '超長輸入',
    '清除輸入',
    '鍵盤送出',
    '錯誤格式輸入',
  ],
  '鍵盤送出': ['輸入後送出', '空白送出', '無崩潰'],
  '切換': ['切換前狀態', '執行操作', '狀態改變', '再次操作', '恢復原狀', 'Provider 狀態', '持久化保存'],
  '滑桿': ['拖曳', '數值改變', '拖回', '無崩潰'],
  '開啟選單': [
    '開啟',
    '確認選項數量',
    '選擇第一個選項',
    '選擇其他選項',
    '關閉',
    '再次開啟',
    '確認選擇狀態',
    '無資料情況',
  ],
  '選擇': ['開啟', '確認選項數量', '選擇第一個選項', '選擇其他選項', '再次開啟', '確認選擇狀態'],
  '捲動': ['上下滑動', '左右滑動（若可）', '捲到底', '捲回頂端', '無崩潰'],
  '左右滑動切頁': ['向左滑', '向右滑', '確認頁面切換', '無崩潰'],
  '下拉刷新': ['下拉', '等待刷新完成', '無崩潰'],
  '展開／收合': ['展開', '收合', '再次展開'],
  '分頁切換': ['切換每個分頁', '切回原分頁', '確認狀態保留'],
  '底部導航切換': ['切換每個目的地', '快速連續切換', '確認頁面狀態保留'],
  '返回': ['返回上一頁', '再次進入'],
  '返回（AppBar 自動返回鍵）': ['返回上一頁', '系統返回鍵', '再次進入'],
  '地圖縮放／拖曳': ['縮放', '拖曳', '無崩潰'],
  '滑動刪除': ['滑動', '驗證移除', '無崩潰'],
};

/// 回呼內容含以下關鍵字時標記風險，爬蟲會把這類操作排到該頁最後執行。
final Map<String, RegExp> kRiskPatterns = {
  'destructive': RegExp(
    r'delete|remove|clear|signOut|logout|reset|wipe|deleteAccount|刪除|清除|登出',
    caseSensitive: false,
  ),
  'external': RegExp(
    r'launchUrl|launch\(|canLaunch|Share\.|SharePlus|openAppSettings|openLocationSettings|url_launcher',
  ),
  'exit': RegExp(r'SystemNavigator\.pop|exit\('),
  'permission': RegExp(
    r'requestPermission|Geolocator\.request|checkPermission',
  ),
  'camera': RegExp(r'MobileScanner|ImagePicker|pickImage'),
  // 會關閉目前頁面的動作（返回鍵、對話框按鈕）：排在最後，關閉後爬蟲會重新進入。
  'closes': RegExp(r'\.pop\(|maybePop\(|popUntil\('),
};

// ───────────────────────────── 資料模型 ─────────────────────────────

class Entry {
  Entry({
    required this.feature,
    required this.file,
    required this.line,
    required this.column,
    required this.page,
    required this.enclosingClass,
    required this.widgetType,
    required this.widgetName,
    required this.interaction,
    required this.callback,
    required this.expected,
    required this.kind,
    required this.cases,
    required this.risks,
    required this.navTargets,
    required this.needsReview,
    this.usageOf,
    this.callbackLine,
    this.method = '',
  });

  late String id;
  final String feature;
  final String file;
  final int line;
  final int column;
  final String page;
  final String enclosingClass;
  final String widgetType;
  final String widgetName;
  final String interaction;
  final String callback;
  final String expected;

  /// callback | inherent | popup | usage
  final String kind;
  final List<String> cases;
  final Set<String> risks;
  final List<String> navTargets;
  final bool needsReview;
  final String? usageOf;
  final int? callbackLine;

  /// 所在方法（builder 函式歸屬用）。
  final String method;
  List<String> appearsIn = const [];

  Map<String, Object?> toJson() => {
    'id': id,
    'feature': feature,
    'page': page,
    'enclosingClass': enclosingClass,
    'enclosingMethod': method,
    'appearsIn': appearsIn,
    'file': file,
    'line': line,
    'column': column,
    if (callbackLine != null) 'callbackLine': callbackLine,
    'widgetType': widgetType,
    'widgetName': widgetName,
    'interaction': interaction,
    'callback': callback,
    'expectedBehavior': expected,
    'kind': kind,
    if (usageOf != null) 'usageOf': usageOf,
    'testCases': cases,
    'risks': risks.toList()..sort(),
    'navTargets': navTargets,
    'needsManualReview': needsReview,
    'testStatus': '未測試',
  };
}

// ───────────────────────────── 掃描器 ─────────────────────────────

late Map<String, String> l10nZh;
late String projectRoot;

/// 每個檔案中的類別宣告（含方法），供回呼解析與頁面判斷。
final Map<String, ClassDeclaration> classDecls = {};
final Map<String, String> classFile = {};
final Map<String, String> stateToWidget = {}; // _FooState → Foo
final Set<String> pageClasses = {}; // 含 Scaffold 或被導航推入的類別
final Map<String, Set<String>> classInstantiates = {}; // A 在 build 內建立 B
final Map<String, Set<String>> routeTargets = {}; // 路由名稱 → 頁面類別
final Map<String, String> constStrings = {}; // AppRoutes.bus → 'bus'

void main(List<String> args) {
  projectRoot = args.isNotEmpty ? args.first : Directory.current.path;
  final libDir = Directory(p.join(projectRoot, 'lib'));
  if (!libDir.existsSync()) {
    stderr.writeln('找不到 lib/，請於專案根目錄執行。');
    exit(2);
  }
  l10nZh = _loadArb(p.join(projectRoot, 'lib', 'l10n', 'app_zh.arb'));

  final files =
      libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => !_isGenerated(f.path))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  final parsed = <String, (CompilationUnit, LineInfo, String)>{};
  for (final f in files) {
    final content = f.readAsStringSync();
    final result = parseString(
      content: content,
      path: f.path,
      featureSet: FeatureSet.latestLanguageVersion(),
      throwIfDiagnostics: false,
    );
    final rel = p.relative(f.path, from: projectRoot).replaceAll('\\', '/');
    parsed[rel] = (result.unit, result.lineInfo, content);
  }

  // 第一輪：收集類別、State 對應、頁面類別、類別間建立關係。
  for (final MapEntry(key: rel, value: (unit, _, _)) in parsed.entries) {
    for (final decl in unit.declarations.whereType<ClassDeclaration>()) {
      final name = decl.name.lexeme;
      classDecls[name] = decl;
      classFile[name] = rel;
      final sup = decl.extendsClause?.superclass;
      if (sup != null && sup.name.lexeme == 'State') {
        final arg = sup.typeArguments?.arguments.firstOrNull;
        if (arg is NamedType) stateToWidget[name] = arg.name.lexeme;
      }
      for (final f in decl.members.whereType<FieldDeclaration>()) {
        if (!f.isStatic) continue;
        for (final v in f.fields.variables) {
          final init = v.initializer;
          if (init is SimpleStringLiteral)
            constStrings['$name.${v.name.lexeme}'] = init.value;
        }
      }
      final collector = _CtorCollector();
      decl.accept(collector);
      classInstantiates[name] = collector.names;
      if (collector.names.contains('Scaffold')) {
        pageClasses.add(stateToWidget[name] ?? name);
      }
    }
  }
  for (final (unit, _, _) in parsed.values) {
    unit.accept(_RouteCollector());
  }
  for (final targets in routeTargets.values) {
    pageClasses.addAll(targets);
  }

  // 第二輪：產生清單。
  final entries = <Entry>[];
  final sitesWithCallbacks = <String>{}; // file:line:col
  for (final MapEntry(key: rel, value: (unit, lineInfo, src))
      in parsed.entries) {
    final v = _InventoryVisitor(rel, unit, lineInfo, src);
    unit.accept(v);
    entries.addAll(v.entries);
    sitesWithCallbacks.addAll(v.callbackSites);
  }

  // 第三輪：專案自訂互動元件在每個使用位置另記一筆「實例」。
  final interactiveClasses = _computeInteractiveClasses(entries);
  for (final MapEntry(key: rel, value: (unit, lineInfo, src))
      in parsed.entries) {
    final v = _UsageVisitor(
      rel,
      unit,
      lineInfo,
      src,
      interactiveClasses,
      sitesWithCallbacks,
    );
    unit.accept(v);
    entries.addAll(v.entries);
  }

  // 頁面出現位置（類別 → 會用到它的頁面）。
  final appearsIn = _computeAppearsIn();
  for (final e in entries) {
    final owner = e.enclosingClass;
    final pages = {...?appearsIn[owner]};
    if (pageClasses.contains(e.page)) pages.add(e.page);
    e.appearsIn = pages.toList()..sort();
  }

  _assignIds(entries);
  _writeOutputs(entries, files.length);
}

bool _isGenerated(String path) {
  final n = path.replaceAll('\\', '/');
  return n.endsWith('.g.dart') ||
      n.endsWith('.freezed.dart') ||
      n.contains('/l10n/app_localizations') ||
      n.endsWith('firebase_options.dart');
}

Map<String, String> _loadArb(String path) {
  final f = File(path);
  if (!f.existsSync()) return {};
  final raw = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final e in raw.entries)
      if (!e.key.startsWith('@') && e.value is String) e.key: e.value as String,
  };
}

String featureOf(String rel) {
  final parts = rel.split('/');
  if (parts.length > 2 && parts[1] == 'features') return parts[2];
  if (parts.length > 2) return 'shared:${parts[1]}';
  return 'app';
}

/// 取得「建構子呼叫」的型別名稱；非建構子（小寫方法）回傳 null。
(String type, Token token)? ctorTypeOf(AstNode node) {
  if (node is InstanceCreationExpression) {
    final t = node.constructorName.type;
    return (t.name.lexeme, t.name);
  }
  if (node is MethodInvocation) {
    final target = node.target;
    final name = node.methodName.name;
    if (target == null && _isTypeName(name)) {
      return (name, node.methodName.token);
    }
    // Foo.named(...)：target 為大寫識別字。
    if (target is SimpleIdentifier &&
        _isTypeName(target.name) &&
        !_isTypeName(name)) {
      return (target.name, target.token);
    }
    // prefix.Foo(...)
    if (target is SimpleIdentifier &&
        !_isTypeName(target.name) &&
        _isTypeName(name)) {
      return (name, node.methodName.token);
    }
  }
  return null;
}

bool _isTypeName(String s) {
  final n = s.startsWith('_') ? s.substring(1) : s;
  return n.isNotEmpty &&
      n[0].toUpperCase() == n[0] &&
      n[0].toLowerCase() != n[0];
}

ArgumentList? argsOf(AstNode node) => switch (node) {
  InstanceCreationExpression n => n.argumentList,
  MethodInvocation n => n.argumentList,
  _ => null,
};

Expression? namedArg(ArgumentList args, String name) {
  for (final a in args.arguments) {
    if (a is NamedExpression && a.name.label.name == name) return a.expression;
  }
  return null;
}

class _CtorCollector extends RecursiveAstVisitor<void> {
  final Set<String> names = {};
  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    names.add(node.constructorName.type.name.lexeme);
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final t = ctorTypeOf(node);
    if (t != null) names.add(t.$1);
    super.visitMethodInvocation(node);
  }
}

/// 收集 `routes: {'name': (ctx) => Page()}` 與 `AppRoutes.x` 常數對應。
class _RouteCollector extends RecursiveAstVisitor<void> {
  @override
  void visitNamedExpression(NamedExpression node) {
    if (node.name.label.name == 'routes' &&
        node.expression is SetOrMapLiteral) {
      for (final el in (node.expression as SetOrMapLiteral).elements) {
        _collect(el);
      }
    }
    super.visitNamedExpression(node);
  }

  void _collect(CollectionElement el) {
    if (el is MapLiteralEntry) {
      final key = el.key.toSource();
      final c = _CtorCollector();
      el.value.accept(c);
      final pages = c.names
          .where(
            (n) => !const {
              'ChangeNotifierProvider',
              'Provider',
              'MultiProvider',
            }.contains(n),
          )
          .toSet();
      routeTargets.putIfAbsent(key, () => {}).addAll(pages);
    } else if (el is IfElement) {
      _collect(el.thenElement);
      if (el.elseElement != null) _collect(el.elseElement!);
    }
  }
}

Set<String> _computeInteractiveClasses(List<Entry> entries) {
  final interactive = <String>{};
  for (final e in entries) {
    interactive.add(e.enclosingClass);
    final w = stateToWidget[e.enclosingClass];
    if (w != null) interactive.add(w);
  }
  var changed = true;
  while (changed) {
    changed = false;
    for (final MapEntry(key: cls, value: uses) in classInstantiates.entries) {
      final widget = stateToWidget[cls] ?? cls;
      if (interactive.contains(widget)) continue;
      if (uses.any(interactive.contains)) {
        interactive
          ..add(widget)
          ..add(cls);
        changed = true;
      }
    }
  }
  return interactive;
}

/// 類別 → 會（直接或間接）建立它的頁面。
Map<String, Set<String>> _computeAppearsIn() {
  final parents = <String, Set<String>>{};
  for (final MapEntry(key: cls, value: uses) in classInstantiates.entries) {
    final owner = stateToWidget[cls] ?? cls;
    for (final u in uses) {
      parents.putIfAbsent(u, () => {}).add(owner);
    }
  }
  final result = <String, Set<String>>{};
  Set<String> pagesFor(String cls, Set<String> seen) {
    if (result.containsKey(cls)) return result[cls]!;
    if (!seen.add(cls)) return {};
    final widget = stateToWidget[cls] ?? cls;
    final out = <String>{};
    if (pageClasses.contains(widget)) out.add(widget);
    for (final parent in parents[widget] ?? const <String>{}) {
      out.addAll(pagesFor(parent, seen));
    }
    return out;
  }

  for (final cls in classDecls.keys) {
    result[cls] = pagesFor(cls, {});
  }
  return result;
}

// ───────────────────────────── 行為推論 ─────────────────────────────

class Behavior {
  Behavior(this.text, this.risks, this.navTargets, this.needsReview);
  final String text;
  final Set<String> risks;
  final List<String> navTargets;
  final bool needsReview;
}

final _pushBuilder = RegExp(
  r'(?:MaterialPageRoute|CupertinoPageRoute|PageRouteBuilder|[A-Z]\w*Route)(?:<[^>]*>)?\(\s*'
  r'(?:[^;]*?)(?:builder|pageBuilder)\s*:\s*\([^)]*\)\s*(?:=>|\{[^{}]*?return)\s*(?:const\s+)?([A-Z]\w*)',
);
const _routeWrappers = {
  'Scaffold',
  'Container',
  'Padding',
  'ChangeNotifierProvider',
  'MultiProvider',
  'Provider',
  'Builder',
  'FutureBuilder',
  'StreamBuilder',
  'Consumer',
  'SafeArea',
  'ChangeNotifierProvider.value',
  'BlocProvider',
  'Material',
  'Theme',
  'MediaQuery',
  'Directionality',
};
final _pushNamed = RegExp(
  r'''pushNamed(?:<[^>]*>)?\(\s*(?:context\s*,\s*)?([\w.'"/]+)''',
);
final _pushReplacementNamed = RegExp(
  r'''push(?:Replacement|AndRemoveUntil)Named\(\s*(?:context\s*,\s*)?([\w.'"/]+)''',
);
final _providerCall = RegExp(
  r'(?:context\.read<(\w+)>\(\)|Provider\.of<(\w+)>\([^)]*\)|\b(\w*[Pp]rovider|\w*ViewModel|\w*[Vv]m))\s*\.\s*(\w+)\s*\(',
);
final _l10nRef = RegExp(
  r'(?:of\([^)]*\)!?|\blocalizations|\bl10n|\bloc|\bstrings|\bAppLocalizations\.of\(\w+\)!?)\s*\.\s*(\w+)\b',
);

Behavior describeCallback(
  Expression cb,
  ClassDeclaration? cls,
  CompilationUnit unit, {
  required String callbackName,
  required String widgetType,
}) {
  String? body;
  var delegated = false;
  var emptyBody = false;
  var methodName = '';

  Expression e = cb;
  if (e is ConditionalExpression) {
    // cond ? fn : null → 依條件啟用
    final a = e.thenExpression, b = e.elseExpression;
    e = a is NullLiteral ? b : a;
  }
  if (e is FunctionExpression) {
    body = e.body.toSource();
    if (e.body is BlockFunctionBody &&
        (e.body as BlockFunctionBody).block.statements.isEmpty) {
      emptyBody = true;
    }
  } else if (e is SimpleIdentifier ||
      e is PrefixedIdentifier ||
      e is PropertyAccess) {
    final name = switch (e) {
      SimpleIdentifier s => s.name,
      PrefixedIdentifier pi => pi.identifier.name,
      PropertyAccess pa => pa.propertyName.name,
      _ => '',
    };
    methodName = name;
    final m = _findMethod(cls, unit, name);
    if (m != null) {
      body = m;
    } else {
      delegated = true;
    }
  } else {
    body = e.toSource();
  }

  if (delegated) {
    return Behavior(
      '委派：執行使用端傳入的 `$methodName`（行為見各使用位置的「實例」項目）',
      {},
      const [],
      false,
    );
  }
  if (body == null) {
    return Behavior('待人工確認：無法取得回呼內容', {}, const [], true);
  }
  if (emptyBody) {
    return Behavior('待人工確認：空回呼（無動作）', {}, const [], true);
  }

  // 展開一層同類別方法呼叫，讓 `onTap: () => _openDetail(x)` 也能看到導航。
  final expanded = StringBuffer(body);
  for (final m in RegExp(r'\b(_?\w+)\s*\(').allMatches(body)) {
    final inner = _findMethod(cls, unit, m.group(1)!);
    if (inner != null && inner != body) expanded.write('\n$inner');
  }
  final src = expanded.toString();

  final parts = <String>[];
  final nav = <String>{};
  for (final m in _pushBuilder.allMatches(src)) {
    var t = m.group(1)!;
    if (_routeWrappers.contains(t)) {
      // builder: (_) => ChangeNotifierProvider(create: ..., child: Metro())
      final tail = src.substring(m.end, (m.end + 600).clamp(0, src.length));
      final child = RegExp(
        r'(?:child|home)\s*:\s*(?:const\s+)?([A-Z]\w*)',
      ).firstMatch(tail);
      t = child?.group(1) ?? t;
    }
    if (!_routeWrappers.contains(t)) nav.add(t);
  }
  for (final m in [
    ..._pushNamed.allMatches(src),
    ..._pushReplacementNamed.allMatches(src),
  ]) {
    final key = m.group(1)!;
    final targets = _resolveRoute(key);
    nav.addAll(targets.isEmpty ? ['route:$key'] : targets);
  }
  if (nav.isNotEmpty) parts.add('導航至 ${nav.join('、')}');
  if (RegExp(r'Navigator\.(?:of\([^)]*\)\.)?push|\.push\(').hasMatch(src) &&
      nav.isEmpty) {
    parts.add('導航至新頁面（目的地需人工確認）');
  }
  for (final MapEntry(key: call, value: kind) in kPopupCalls.entries) {
    if (src.contains('$call(') || src.contains('$call<')) parts.add('開啟 $kind');
  }
  if (src.contains('QuickAlert.show')) parts.add('開啟 QuickAlert 對話框');
  if (RegExp(r'\.pop\(|maybePop\(').hasMatch(src)) {
    parts.add(
      src.contains('pop(true)') ||
              src.contains('pop(option)') ||
              RegExp(r'pop\(\w').hasMatch(src)
          ? '關閉並回傳結果'
          : '關閉目前頁面／對話框',
    );
  }
  for (final m in _providerCall.allMatches(src)) {
    final prov = m.group(1) ?? m.group(2) ?? m.group(3);
    parts.add('呼叫 $prov.${m.group(4)}()');
  }
  if (src.contains('setState(')) parts.add('更新頁面狀態（setState）');
  if (RegExp(r'\w+(Notifier|Controller)\.value\s*=').hasMatch(src))
    parts.add('更新選取值（ValueNotifier）');
  if (RegExp(
    r'_?(toggle|select|switch|set)\w*\(',
    caseSensitive: false,
  ).hasMatch(src)) {
    parts.add('更新選取／切換狀態');
  }
  if (RegExp(
    r'\.animateTo\(\d\)|tabController',
    caseSensitive: false,
  ).hasMatch(src))
    parts.add('切換分頁');
  if (RegExp(r'\.text\s*=|\.clear\(\)').hasMatch(src)) parts.add('變更輸入框內容');
  if (RegExp(
    r'animateTo|jumpTo|animateToPage|jumpToPage|animateCamera|moveCamera',
  ).hasMatch(src)) {
    parts.add('捲動／移動畫面或地圖');
  }
  if (src.contains('launchUrl') || src.contains('launch(')) parts.add('開啟外部連結');
  if (src.contains('Share.') || src.contains('SharePlus')) parts.add('開啟分享面板');
  if (src.contains('Clipboard.setData')) parts.add('複製到剪貼簿');
  if (src.contains('unfocus')) parts.add('收起鍵盤');
  if (RegExp(
    r'\b_?(fetch|load|refresh|reload|search|query|get)\w*\(',
    caseSensitive: false,
  ).hasMatch(src)) {
    parts.add('載入／查詢資料');
  }
  if (RegExp(
    r'prefs|SharedPreferences|setString|setBool|setInt',
  ).hasMatch(src)) {
    parts.add('寫入偏好設定');
  }

  final risks = <String>{
    for (final MapEntry(key: k, value: re) in kRiskPatterns.entries)
      if (re.hasMatch(src)) k,
  };
  final dedup = parts.toSet().toList();
  if (dedup.isEmpty) {
    final call = RegExp(r'(_?[a-z]\w*)\s*\(').firstMatch(body);
    if (call != null &&
        !const {
          'if',
          'for',
          'while',
          'switch',
          'return',
          'print',
          'debugPrint',
        }.contains(call.group(1))) {
      return Behavior(
        '執行 `${call.group(1)}()`（實際效果待人工確認）',
        risks,
        const [],
        true,
      );
    }
    final short = body.replaceAll(RegExp(r'\s+'), ' ');
    return Behavior(
      '待人工確認：${short.length > 80 ? '${short.substring(0, 80)}…' : short}',
      risks,
      const [],
      true,
    );
  }
  return Behavior(dedup.join('；'), risks, nav.toList(), false);
}

List<String> _resolveRoute(String key) {
  String norm0(String x) {
    final c = constStrings[x];
    if (c != null) return "'$c'";
    return x.replaceAll('"', "'");
  }

  final k = norm0(key);
  for (final MapEntry(key: rk, value: pages) in routeTargets.entries) {
    if (norm0(rk) == k) return pages.toList();
  }
  for (final MapEntry(key: rk, value: pages) in routeTargets.entries) {
    final norm = rk.replaceAll('"', "'");
    if (norm == k) return pages.toList();
    // AppRoutes.bus ↔ 'bus'
    final last = k.split('.').last;
    if (norm.split('.').last == last) return pages.toList();
    if (norm == "'$last'") return pages.toList();
  }
  return const [];
}

String? _findMethod(ClassDeclaration? cls, CompilationUnit unit, String name) {
  if (cls != null) {
    for (final m in cls.members) {
      if (m is MethodDeclaration && m.name.lexeme == name)
        return m.body.toSource();
    }
  }
  for (final d in unit.declarations) {
    if (d is FunctionDeclaration && d.name.lexeme == name) {
      return d.functionExpression.body.toSource();
    }
  }
  return null;
}

// ───────────────────────────── 名稱推論 ─────────────────────────────

String widgetNameOf(AstNode ctor, ArgumentList args, String type) {
  String? fromExpr(Expression? e, [int depth = 0]) {
    if (e == null || depth > 4) return null;
    if (e is SimpleStringLiteral) return e.value;
    if (e is StringInterpolation)
      return e.toSource().replaceAll(RegExp(r"^['\x22]|['\x22]$"), '');
    final src = e.toSource();
    final l10n = _resolveL10n(src);
    if (l10n != null) return l10n;
    final icon = RegExp(r'Icons\.(\w+)').firstMatch(src);
    final t = ctorTypeOf(e);
    final inner = argsOf(e);
    if (t != null && inner != null) {
      if (t.$1 == 'Text' || t.$1 == 'SelectableText') {
        final first = inner.arguments.firstOrNull;
        if (first != null && first is! NamedExpression)
          return fromExpr(first, depth + 1);
      }
      if (t.$1 == 'Icon' && icon != null) return 'Icon(${icon.group(1)})';
      for (final key in [
        'title',
        'label',
        'text',
        'child',
        'icon',
        'leading',
      ]) {
        final r = fromExpr(namedArg(inner, key), depth + 1);
        if (r != null) return r;
      }
      for (final a in inner.arguments.whereType<Expression>()) {
        if (a is NamedExpression) continue;
        final r = fromExpr(a, depth + 1);
        if (r != null) return r;
      }
    }
    if (icon != null) return 'Icon(${icon.group(1)})';
    if (e is SimpleIdentifier ||
        e is PrefixedIdentifier ||
        e is PropertyAccess) {
      return '{${src.length > 40 ? src.substring(0, 40) : src}}';
    }
    return null;
  }

  for (final key in [
    'key',
    'tooltip',
    'semanticLabel',
    'semanticsLabel',
    'heroTag',
  ]) {
    final v = namedArg(args, key);
    if (v != null) {
      final s =
          RegExp(r'''['"]([^'"]+)['"]''').firstMatch(v.toSource())?.group(1) ??
          _resolveL10n(v.toSource());
      if (s != null) return key == 'key' ? 'Key($s)' : s;
    }
  }
  for (final key in [
    'title',
    'label',
    'text',
    'child',
    'icon',
    'labelText',
    'hintText',
    'decoration',
    'hint',
    'subtitle',
    'leading',
    'selectedIcon',
    'content',
  ]) {
    final r = fromExpr(namedArg(args, key));
    if (r != null) return r;
  }
  // decoration: InputDecoration(hintText: ...)
  final positional = args.arguments
      .where((a) => a is! NamedExpression)
      .firstOrNull;
  final r = fromExpr(positional);
  if (r != null) return r;
  return '(未命名 $type)';
}

String? _resolveL10n(String src) {
  for (final m in _l10nRef.allMatches(src)) {
    final v = l10nZh[m.group(1)!];
    if (v != null) return v.replaceAll('\n', ' ');
  }
  return null;
}

// ───────────────────────────── 主要訪客 ─────────────────────────────

class _ScopeTracker extends RecursiveAstVisitor<void> {
  _ScopeTracker(this.rel, this.unit, this.lineInfo, this.src);
  final String rel;
  final CompilationUnit unit;
  final LineInfo lineInfo;
  final String src;
  ClassDeclaration? currentClass;
  String currentMethod = '';

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    final prev = currentMethod;
    currentMethod = node.name.lexeme;
    super.visitMethodDeclaration(node);
    currentMethod = prev;
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    final prev = currentMethod;
    currentMethod = node.name.lexeme;
    super.visitFunctionDeclaration(node);
    currentMethod = prev;
  }

  String get enclosingClass => currentClass?.name.lexeme ?? '(top-level)';
  String get page => stateToWidget[enclosingClass] ?? enclosingClass;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final prev = currentClass;
    currentClass = node;
    super.visitClassDeclaration(node);
    currentClass = prev;
  }

  (int, int) loc(Token t) {
    final l = lineInfo.getLocation(t.offset);
    return (l.lineNumber, l.columnNumber);
  }
}

class _InventoryVisitor extends _ScopeTracker {
  _InventoryVisitor(super.rel, super.unit, super.lineInfo, super.src);
  final List<Entry> entries = [];
  final Set<String> callbackSites = {};

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _handle(node);
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (ctorTypeOf(node) != null) {
      _handle(node);
    } else {
      _handlePopupCall(node);
      // 自訂 builder 函式（`_buildCard(onTap: ...)`、`appBarActionButton(...)`）
      // 本身不是 widget 建構子，但呼叫端傳入的回呼才是真正的使用者行為。
      if (node.argumentList.arguments.any(
        (a) =>
            a is NamedExpression &&
            kCallbackInteraction.containsKey(a.name.label.name) &&
            a.expression is! NullLiteral,
      )) {
        _handle(node, builder: true);
      }
    }
    super.visitMethodInvocation(node);
  }

  void _handle(AstNode node, {bool builder = false}) {
    final t = builder
        ? (
            'ƒ${(node as MethodInvocation).methodName.name}',
            node.methodName.token,
          )
        : ctorTypeOf(node)!;
    final type = t.$1;
    final args = argsOf(node)!;
    final (line, col) = loc(t.$2);
    final name = widgetNameOf(node, args, type);
    var hadCallback = false;

    for (final a in args.arguments.whereType<NamedExpression>()) {
      final cbName = a.name.label.name;
      if (!kCallbackInteraction.containsKey(cbName)) continue;
      if (a.expression is NullLiteral) continue;
      // 只有建構子層級的回呼才算互動（排除非 widget 的 model 類別）。
      if (_nonWidgetTypes.contains(type)) continue;
      hadCallback = true;
      final interaction = _mapElements.contains(type)
          ? '點擊地圖 $type'
          : _interactionFor(cbName, type);
      final b = describeCallback(
        a.expression,
        currentClass,
        unit,
        callbackName: cbName,
        widgetType: type,
      );
      entries.add(
        Entry(
          feature: featureOf(rel),
          file: rel,
          line: line,
          column: col,
          page: page,
          enclosingClass: enclosingClass,
          widgetType: type,
          widgetName: name,
          interaction: interaction,
          callback: cbName,
          expected: b.text,
          kind: builder
              ? 'builder'
              : (_mapElements.contains(type) ? 'map' : 'callback'),
          cases:
              kInteractionCases[interaction] ??
              kInteractionCases[_baseInteraction(interaction)] ??
              const ['執行操作', '驗證結果', '無崩潰'],
          risks: b.risks,
          navTargets: b.navTargets,
          needsReview: b.needsReview,
          method: currentMethod,
          callbackLine: lineInfo.getLocation(a.offset).lineNumber,
        ),
      );
    }
    if (hadCallback) callbackSites.add('$rel:$line:$col');

    final inherent = kInherentInteraction[type];
    if (inherent != null) {
      // 已由 onChanged 記錄為「輸入」的輸入框仍需獨立的輸入測試案例集。
      final already = entries.any(
        (e) =>
            e.file == rel &&
            e.line == line &&
            e.column == col &&
            e.interaction == inherent,
      );
      if (!already && !_skipInherent(type, args)) {
        entries.add(
          Entry(
            feature: featureOf(rel),
            file: rel,
            line: line,
            column: col,
            page: page,
            enclosingClass: enclosingClass,
            widgetType: type,
            widgetName: name,
            interaction: inherent,
            callback: '(內建)',
            expected: _inherentExpected(type),
            kind: 'inherent',
            cases: kInteractionCases[inherent] ?? const ['執行操作', '無崩潰'],
            risks: type == 'MobileScanner' ? {'camera'} : {},
            navTargets: const [],
            needsReview: false,
            method: currentMethod,
          ),
        );
        callbackSites.add('$rel:$line:$col');
      }
    }
  }

  bool _skipInherent(String type, ArgumentList args) {
    // 明確停用捲動的容器不列入。
    final physics = namedArg(args, 'physics')?.toSource() ?? '';
    if ((type == 'ListView' ||
            type == 'GridView' ||
            type == 'SingleChildScrollView') &&
        physics.contains('NeverScrollableScrollPhysics')) {
      return true;
    }
    if (type == 'AppBar' || type == 'SliverAppBar') {
      final imply = namedArg(args, 'automaticallyImplyLeading')?.toSource();
      if (imply == 'false') return true;
    }
    return false;
  }

  void _handlePopupCall(MethodInvocation node) {
    final name = node.methodName.name;
    String? kind = kPopupCalls[name];
    if (node.target?.toSource() == 'QuickAlert' && name == 'show')
      kind = 'Dialog';
    if (kind == null) return;
    final (line, col) = loc(node.methodName.token);
    final title = _popupTitle(node);
    final b = describeCallback(
      node,
      currentClass,
      unit,
      callbackName: name,
      widgetType: kind,
    );
    entries.add(
      Entry(
        feature: featureOf(rel),
        file: rel,
        line: line,
        column: col,
        page: page,
        enclosingClass: enclosingClass,
        widgetType: kind,
        widgetName: title ?? '(${node.target?.toSource() ?? ''}$name)',
        interaction: kind == 'SnackBar' || kind == 'Toast' ? '顯示提示' : '彈出視窗',
        callback: name,
        expected: kind == 'SnackBar' || kind == 'Toast'
            ? '顯示 $kind 提示訊息${title != null ? '「$title」' : ''}'
            : '開啟 $kind${title != null ? '「$title」' : ''}；${b.needsReview ? '內容按鈕見同頁各項目' : b.text}',
        kind: 'popup',
        cases: kPopupCases[kind] ?? const ['開啟', '關閉'],
        risks: b.risks,
        navTargets: b.navTargets,
        needsReview: false,
        method: currentMethod,
      ),
    );
  }

  String? _popupTitle(MethodInvocation node) {
    String? found;
    node.argumentList.accept(_FirstTitleFinder((s) => found ??= s));
    return found;
  }
}

class _FirstTitleFinder extends RecursiveAstVisitor<void> {
  _FirstTitleFinder(this.onFound);
  final void Function(String) onFound;
  @override
  void visitNamedExpression(NamedExpression node) {
    final n = node.name.label.name;
    if (n == 'title' || n == 'content' || n == 'text') {
      final src = node.expression.toSource();
      final s =
          RegExp(r'''['"]([^'"$]{1,40})['"]''').firstMatch(src)?.group(1) ??
          _resolveL10n(src);
      if (s != null) {
        onFound(s);
        return;
      }
    }
    super.visitNamedExpression(node);
  }
}

const _mapElements = {
  'Marker',
  'Polyline',
  'Circle',
  'Polygon',
  'InfoWindow',
  'GroundOverlay',
};

const _nonWidgetTypes = {
  'Timer',
  'Future',
  'Stream',
  'StreamController',
  'TextEditingController',
  'ScrollController',
  'PageController',
  'AnimationController',
  'TabController',
  'FocusNode',
  'ValueNotifier',
  'Completer',
  'MaterialPageRoute',
  'PageRouteBuilder',
  'DialogRoute',
};

String _interactionFor(String cb, String type) {
  if (cb == 'onChanged') {
    if (const {
          'TextField',
          'TextFormField',
          'CupertinoTextField',
          'SearchBar',
        }.contains(type) ||
        type.contains('Search') ||
        type.contains('Input') ||
        type.contains('TextField')) {
      return '輸入';
    }
    if (const {
      'Switch',
      'SwitchListTile',
      'Checkbox',
      'CheckboxListTile',
      'Radio',
      'RadioListTile',
      'CupertinoSwitch',
      'RadioGroup',
    }.contains(type)) {
      return '切換';
    }
    if (type == 'Slider' || type == 'RangeSlider') return '滑桿';
    if (type.contains('Dropdown') ||
        type.contains('Picker') ||
        type.contains('Segmented')) {
      return '選擇';
    }
  }
  if (cb == 'onSelected' && (type.contains('Chip'))) return '切換';
  if ((cb == 'onChangeEnd' || cb == 'onChangeStart') && type.contains('Slider'))
    return '滑桿';
  return kCallbackInteraction[cb]!;
}

String _baseInteraction(String i) => i.startsWith('返回') ? '返回' : i;

String _inherentExpected(String type) => switch (type) {
  'TextField' ||
  'TextFormField' ||
  'CupertinoTextField' ||
  'SearchBar' ||
  'SearchAnchor' ||
  'Autocomplete' => '可輸入文字並顯示；各類輸入不崩潰',
  'ListView' ||
  'GridView' ||
  'SingleChildScrollView' ||
  'CustomScrollView' ||
  'NestedScrollView' ||
  'ScrollablePositionedList' ||
  'Scrollbar' => '可上下（或左右）捲動，捲動中不崩潰',
  'PageView' || 'TabBarView' || 'CarouselView' => '左右滑動切換頁面',
  'TabBar' => '點擊分頁切換內容',
  'ExpansionTile' || 'ExpansionPanelList' => '點擊展開／收合內容',
  'PopupMenuButton' ||
  'DropdownButton' ||
  'DropdownButtonFormField' ||
  'DropdownMenu' => '點擊開啟選單並可選擇項目',
  'Tooltip' => '長按顯示提示文字',
  'InteractiveViewer' => '雙指縮放與拖曳',
  'AppMapView' => '地圖可縮放、拖曳，Marker 可點擊',
  'DraggableScrollableSheet' => '上下拖曳展開／收合面板',
  'Dismissible' => '左右滑動移除項目',
  'BackButton' || 'CloseButton' => '返回上一頁',
  'AppBar' || 'SliverAppBar' => '可返回時顯示返回鍵並返回上一頁',
  'RefreshIndicator' => '下拉觸發重新整理',
  'ReorderableListView' => '長按拖曳排序',
  'Draggable' || 'LongPressDraggable' => '可拖曳',
  'DragTarget' => '接受拖放',
  'MobileScanner' => '開啟相機掃描條碼（需實機）',
  _ => '可互動',
};

/// 專案自訂互動元件的使用位置（實例）。
class _UsageVisitor extends _ScopeTracker {
  _UsageVisitor(
    super.rel,
    super.unit,
    super.lineInfo,
    super.src,
    this.interactive,
    this.callbackSites,
  );
  final Set<String> interactive;
  final Set<String> callbackSites;
  final List<Entry> entries = [];

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _handle(node);
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (ctorTypeOf(node) != null) _handle(node);
    super.visitMethodInvocation(node);
  }

  void _handle(AstNode node) {
    final t = ctorTypeOf(node)!;
    final type = t.$1;
    if (!classDecls.containsKey(type)) return; // 只看專案自訂類別
    if (!interactive.contains(type)) return;
    if (stateToWidget.containsKey(type)) return;
    // 只記錄在 widget 類別的 build 情境中建立的實例；
    // 頁面本身（Scaffold 類別）在路由表中的建立屬於導航，不在此列。
    if (pageClasses.contains(type) &&
        (enclosingClass == '(top-level)' || _inRoutesMap(node))) {
      return;
    }
    final (line, col) = loc(t.$2);
    if (callbackSites.contains('$rel:$line:$col')) return;
    final args = argsOf(node)!;
    final isPage = pageClasses.contains(type);
    entries.add(
      Entry(
        feature: featureOf(rel),
        file: rel,
        line: line,
        column: col,
        page: page,
        enclosingClass: enclosingClass,
        widgetType: type,
        widgetName: widgetNameOf(node, args, type),
        interaction: isPage ? '頁面內嵌（實例）' : '共用元件實例',
        callback: '(實例)',
        expected: isPage
            ? '於 $page 內嵌 $type，其互動元件在此情境下皆可操作'
            : '在 $page 中使用 $type；其內部互動元件（見 ${classFile[type]}）在此頁面情境可正常運作',
        kind: 'usage',
        cases: const ['存在', '可見', '內部互動元件逐一操作', '無崩潰'],
        risks: {},
        navTargets: const [],
        needsReview: false,
        usageOf: type,
        method: currentMethod,
      ),
    );
  }

  bool _inRoutesMap(AstNode node) {
    AstNode? n = node.parent;
    while (n != null) {
      if (n is NamedExpression && n.name.label.name == 'routes') return true;
      if (n is MethodDeclaration) return false;
      n = n.parent;
    }
    return false;
  }
}

// ───────────────────────────── 輸出 ─────────────────────────────

void _assignIds(List<Entry> entries) {
  entries.sort((a, b) {
    final c = a.file.compareTo(b.file);
    if (c != 0) return c;
    final l = a.line.compareTo(b.line);
    if (l != 0) return l;
    final k = a.column.compareTo(b.column);
    if (k != 0) return k;
    return a.callback.compareTo(b.callback);
  });
  final seen = <String, int>{};
  for (final e in entries) {
    final stem = p.basenameWithoutExtension(e.file);
    final feature = e.feature.replaceAll('shared:', '');
    final cb = e.callback
        .replaceAll(RegExp(r'[()\s]'), '')
        .replaceAll('內建', 'inherent')
        .replaceAll('實例', 'usage');
    var id = '$feature.$stem.L${e.line}C${e.column}.${e.widgetType}.$cb';
    final n = seen.update(id, (v) => v + 1, ifAbsent: () => 0);
    if (n > 0) id = '$id.$n';
    e.id = id;
  }
}

String _mdCell(String s) => s.replaceAll('|', '\\|').replaceAll('\n', ' ');

void _writeOutputs(List<Entry> entries, int fileCount) {
  final reportsDir = Directory(p.join(projectRoot, 'test', 'reports'))
    ..createSync(recursive: true);
  final now = DateTime.now().toIso8601String();

  final byKind = <String, int>{};
  final byInteraction = <String, int>{};
  final byFeature = <String, int>{};
  for (final e in entries) {
    byKind.update(e.kind, (v) => v + 1, ifAbsent: () => 1);
    byInteraction.update(e.interaction, (v) => v + 1, ifAbsent: () => 1);
    byFeature.update(e.feature, (v) => v + 1, ifAbsent: () => 1);
  }
  final review = entries.where((e) => e.needsReview).length;

  final json = {
    'generatedAt': now,
    'generator': 'tool/interactive_scanner/bin/scan.dart',
    'scannedFiles': fileCount,
    'total': entries.length,
    'needsManualReview': review,
    'byKind': byKind,
    'byInteraction': byInteraction,
    'byFeature': byFeature,
    'pages': (pageClasses.toList()..sort()),
    'routes': {for (final e in routeTargets.entries) e.key: e.value.toList()},
    'entries': [for (final e in entries) e.toJson()],
  };
  File(
    p.join(reportsDir.path, 'interactive_inventory.json'),
  ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));

  // Markdown
  final md = StringBuffer()
    ..writeln('# 台灣通互動元件盤點報告')
    ..writeln()
    ..writeln(
      '> 由 `dart run tool/interactive_scanner/bin/scan.dart` 自動產生（$now）。',
    )
    ..writeln(
      '> 測試狀態由 `dart run tool/interactive_scanner/bin/merge_results.dart` 依自動化測試結果回填。',
    )
    ..writeln()
    ..writeln('## 摘要')
    ..writeln()
    ..writeln('| 項目 | 數量 |')
    ..writeln('|---|---|')
    ..writeln('| 掃描檔案（lib/，排除產生檔） | $fileCount |')
    ..writeln('| 互動元件項目總數 | ${entries.length} |')
    ..writeln('| 事件回呼（callback） | ${byKind['callback'] ?? 0} |')
    ..writeln('| 內建互動（輸入／捲動／選單…） | ${byKind['inherent'] ?? 0} |')
    ..writeln('| 彈出視窗／提示（popup） | ${byKind['popup'] ?? 0} |')
    ..writeln('| 共用元件實例（usage） | ${byKind['usage'] ?? 0} |')
    ..writeln('| 待人工確認 | $review |')
    ..writeln()
    ..writeln('### 依操作類型')
    ..writeln()
    ..writeln('| 操作 | 數量 |')
    ..writeln('|---|---|');
  for (final e
      in (byInteraction.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value)))) {
    md.writeln('| ${e.key} | ${e.value} |');
  }
  md
    ..writeln()
    ..writeln('## 明細（依 Feature 分組）')
    ..writeln();
  final features = byFeature.keys.toList()..sort();
  for (final f in features) {
    final list = entries.where((e) => e.feature == f).toList();
    md
      ..writeln('### $f（${list.length}）')
      ..writeln()
      ..writeln(
        '| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |',
      )
      ..writeln('|---|---|---|---|---|---|---|---|---|');
    for (final e in list) {
      final flag = e.needsReview ? ' ⚠️' : '';
      final risk = e.risks.isEmpty ? '' : ' `${e.risks.join(',')}`';
      md.writeln(
        '| `${e.id}` | ${e.feature} | ${_mdCell(e.page)} | ${e.widgetType} | '
        '${_mdCell(e.widgetName)} | ${e.interaction} | `${e.callback}` | '
        '${_mdCell(e.expected)}$risk$flag | 未測試 |',
      );
    }
    md.writeln();
  }
  md
    ..writeln('## 圖例')
    ..writeln()
    ..writeln('- ⚠️：無法從原始碼確認行為，需人工確認。')
    ..writeln(
      '- `destructive`／`external`／`exit`／`permission`／`camera`：風險標記；'
      '爬蟲把這類操作排在同頁最後，外部動作（網址、分享、相機）以 mock 攔截。',
    )
    ..writeln(
      '- 「共用元件實例」：專案自訂元件在某頁面中的使用位置；'
      '其內部互動元件被操作時，所有外層實例會一併記為已測試。',
    );
  File(
    p.join(reportsDir.path, 'interactive_inventory.md'),
  ).writeAsStringSync(md.toString());

  // 執行期索引
  final genDir = Directory(
    p.join(projectRoot, 'test', 'interaction', 'generated'),
  )..createSync(recursive: true);
  final g = StringBuffer()
    ..writeln(
      '// GENERATED by tool/interactive_scanner/bin/scan.dart — 請勿手動修改。',
    )
    ..writeln('// ignore_for_file: lines_longer_than_80_chars')
    ..writeln()
    ..writeln("import '../support/inventory_ref.dart';")
    ..writeln()
    ..writeln('const List<InventoryRef> kInventory = <InventoryRef>[');
  String q(String s) =>
      "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$').replaceAll('\n', ' ')}'";
  for (final e in entries) {
    g.writeln(
      '  InventoryRef(${q(e.id)}, ${q(e.file)}, ${e.line}, ${e.column}, '
      '${q(e.widgetType)}, ${q(e.callback)}, ${q(e.kind)}, ${q(e.interaction)}, '
      '${q(e.page)}, ${e.risks.isEmpty ? 'false' : 'true'}, ${q(e.method)}, '
      '<String>[${e.navTargets.map(q).join(', ')}], ${q(e.usageOf ?? '')}),',
    );
  }
  g.writeln('];');
  File(
    p.join(genDir.path, 'inventory_index.g.dart'),
  ).writeAsStringSync(g.toString());

  stdout.writeln(
    '掃描 $fileCount 個檔案，產生 ${entries.length} 筆互動元件項目'
    '（callback ${byKind['callback'] ?? 0}、inherent ${byKind['inherent'] ?? 0}、'
    'popup ${byKind['popup'] ?? 0}、usage ${byKind['usage'] ?? 0}、builder ${byKind['builder'] ?? 0}、map ${byKind['map'] ?? 0}；待人工確認 $review）。',
  );
}

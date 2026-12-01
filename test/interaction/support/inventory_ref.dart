/// 互動元件清單的執行期索引項目（由 scanner 產生的 inventory_index.g.dart 使用）。
class InventoryRef {
  const InventoryRef(
    this.id,
    this.file,
    this.line,
    this.column,
    this.widgetType,
    this.callback,
    this.kind,
    this.interaction,
    this.page,
    this.risky,
    this.method,
    this.nav,
    this.usageOf,
  );

  final String id;

  /// 專案相對路徑，例如 `lib/features/bus/pages/bus_page.dart`。
  final String file;
  final int line;
  final int column;
  final String widgetType;

  /// `onTap`、`onChanged`…；內建互動為 `(內建)`，實例為 `(實例)`。
  final String callback;

  /// callback | inherent | popup | usage | builder | map
  final String kind;
  final String interaction;
  final String page;
  final bool risky;

  /// 所在方法（builder 函式的呼叫端歸屬用）。
  final String method;

  /// 靜態分析推得的導航目的地頁面類別。
  final List<String> nav;

  /// usage 項目：被使用的自訂元件類別。
  final String usageOf;

  String get locationKey => '$file:$line:$column';
}

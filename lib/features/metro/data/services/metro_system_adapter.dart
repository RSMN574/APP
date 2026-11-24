import '../model/metro_board_models.dart';
import '../model/metro_models.dart';

/// 後端捷運目錄 ↔ TDX 的轉接（Adapter）。
///
/// 後端目錄（`/api/metro/v2/catalog`）的營運商代碼與 TDX OAS 的 `RailSystem` 列舉不完全相同：
///
/// | 後端目錄 | TDX RailSystem | 系統 |
/// |---|---|---|
/// | `NTMCC` | `NTMC` | 新北捷運 |
/// | `MG` | `TRTCMG` | 貓空纜車 |
///
/// 其餘（TRTC、KRTC、TYMC、TMRT、KLRT、NTDLRT、NTALRT）相同。未經轉換直接用目錄代碼查 TDX，
/// 上述兩個系統會被判定為「不支援」而永遠沒有到站資料。
///
/// 捷運頁與附近站點（NearStation）都透過這裡建立看板查詢目標，不各自處理欄位差異。
abstract final class MetroSystemAdapter {
  static const Map<String, String> _catalogToTdx = {'NTMCC': 'NTMC', 'MG': 'TRTCMG'};

  /// 目錄營運商代碼 → TDX RailSystem。
  static String tdxRailSystem(String catalogOperator) => _catalogToTdx[catalogOperator] ?? catalogOperator;

  /// 一個實體站（可能有多個站碼，例如 R10／BL12）的所有看板查詢目標。
  static List<MetroBoardTarget> targetsFor(MetroCatalog catalog, MetroStationGroup group) {
    return [
      for (final uid in group.stationUids)
        if (catalog.stationByUid[uid] case final st?)
          MetroBoardTarget(
            system: tdxRailSystem(st.operator),
            stationId: st.code,
            // 目錄的路線 uid（TRTC-BL）對應 TDX LineID（BL）。
            lineIds: {
              for (final lu in st.lineUids)
                if (catalog.lineByUid[lu] case final line?) line.id,
            },
          ),
    ];
  }
}

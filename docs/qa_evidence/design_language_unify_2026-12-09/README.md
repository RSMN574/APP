# 第三十八批證據：各頁設計語言統一（2026-12-09）

## 盤點方式

- `inventory.py`：掃描 `lib/`（排除 `l10n/`、`design_system/`、`.g.dart`），逐檔計數原生
  `AppBar`／`Card`／`ListTile`／`SnackBar`／`AlertDialog`+`showDialog`／`showModalBottomSheet`／
  `ExpansionTile` 與寫死的圓角、間距、字級、顏色；依「原生元件 × 5 + 顏色 + 字級」排序，列出前 60 檔。
- `inventory_before.txt`：改動前；`inventory_after.txt`：改動後（同一腳本）。
- `gate_before.json`／`gate_after.json`：`python scripts/design_system_gate.py --json`。

## 優先順序（使用者最常看到 → 少看到）

1. 公車：路線動態頁（`bus_time_page`）、公車首頁收藏／搜尋（`bus_page`）、站牌頁（`bus_stop_info_page`）
2. 附近站點（首頁第一個分頁，`nearby_stations_page`）
3. 共用元件：地圖定位鈕、車站收藏鈕、熱更新提示
4. 通勤頁（`commute_page`）、天氣卡、機場航班卡、停車、充電、計程車、交通快訊、會員
5. 未處理（原因見 roadmap 第三十八批「未做」）：火車／高鐵頁與車站對話框（其他 session 範圍）、
   里程頁（其他 session 進行中）、`route_planning_page`／`traffic_page`／捷運 widgets／
   `app_update_section`（檔案未格式化，改動需整檔 format）、時速表（深色儀表板需另行設計）

## 截圖

主機測試的字型是 Ahem 方塊，截圖無法比對視覺；前後差異以元件盤點與 widget 測試佐證。
實機（MI 9）前後截圖：**待外部驗證**。

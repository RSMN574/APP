# 互動元件盤點（UI_COMPONENT_INVENTORY）

- 日期：2026-12-10
- 工具：`tool/interactive_scanner`（analyzer AST，掃描 Button／IconButton／FAB／GestureDetector／InkWell／ListTile／PopupMenu／Dropdown／TabBar／Switch／Checkbox／Radio／Slider／TextField／PageView／ExpansionTile／自訂元件／地圖 Marker 等）＋主機爬蟲 `test/interaction/app_crawl_test.dart`
- 執行：`scripts/run_interactive_tests.ps1 -Screenshots none`，log 在 `docs/qa_evidence/play_release_audit_2026-12-10/interactive_host.log`，完整逐項結果在 `test/reports/interactive_test_report.md`
- 限制：主機爬蟲的 HTTP 由 fixtures 回應，不連正式 API；「通過」代表點擊後有可觀察的反應且沒有例外，**不代表資料正確**

## 1. 總覽

| 指標 | 2026-11-24 | 2026-12-10 |
|---|---|---|
| 互動元件 | 899 | **1113** |
| 已自動操作 | 365（40.6%） | **472（42.4%）** |
| ✅ 通過 | 250 | 316 |
| ✅ 通過（間接） | 108 | 138 |
| ⚠️ 有警告 | 6 | 11 |
| ❌ 失敗 | 0 | **7** |
| ⬜ 未驗證 | 534 | **641** |
| 未處理的非同步例外 | 1 | **16** |
| 點擊後無可觀察變化 | — | 32 |

依 Feature 的明細見 `test/reports/interactive_test_report.md` 第 1 節。覆蓋率最低：附近站點 33%、捷運 30%、設計系統元件 22%（大多只在 Debug 的元件展示頁）、診斷 22%、啟動 18%。

## 2. 失敗（7）

| ID | 元件 | 結果 | 判定 |
|---|---|---|---|
| `bus.route_planning_page.L700C28.ListTile.onTap` | 路線規劃「選擇路線」對話框的路線項目 | `FormatException: Invalid radix-10 number`：`int.parse(id)`，RouteID 不是純數字就丟例外 | 潛在問題 → AUD-03（P3；正式資料 RouteID 全為數字） |
| `nearby_stations.nearby_stations_page.L550C26.GestureDetector.onVerticalDragUpdate` | 附近頁面板拖曳把手 | `ScrollController attached to multiple scroll views` | **真問題（爬蟲重現一次，手動 3 種情境未重現）→ AUD-04** |
| `startup.startup_gate.L29C14`、`app.main.L580C20`、`app.main.L638C23`、`app.main.L638C41` | 根元件的「內部元件」 | 點擊 → null | 爬蟲歸因：根元件把子元件的失敗算到自己身上，非獨立問題 |
| `app.main.L722C22.NearbyStationsPage.usage` | 附近頁實例 | 元件被遮住 | 同上（由把手失敗連帶） |

## 3. 警告（11）與人工判讀

| 元件 | 爬蟲訊息 | 人工判讀 |
|---|---|---|
| YouBike 搜尋框（`bike_default_content.L240`） | 輸入任何文字 → `RenderFlex overflowed by 446 pixels` | **真問題 → AUD-06**（鍵盤彈出時首頁 YouBike 面板溢位） |
| 公車路線頁選單「公車資訊」 | 預期導頁，實際只出現對話框 | **真問題 → AUD-02**（對話框內容是「功能開發中」） |
| YouBike 站點頁附近公車站 | 未導航 | 刻意：站點縣市無法判斷時不可點（無箭頭） |
| 臺鐵車次查詢 | 未導航 | 刻意：輸入空白／格式錯誤顯示提示列 |
| 首頁交通格（L209） | 預期公車，實際航空 | 爬蟲預期錯置（同一 builder 的不同實例） |
| 我的 → 帳號 | 預期 user，實際登入頁 | 正確：未登入導向登入頁 |
| 登入、註冊、公車動態、交通頁的返回 | 返回失敗 | 爬蟲在對話框／外部頁上按返回，人工確認返回鍵正常 |

## 4. 原始碼掃描（規範 §3.3）

| 類型 | 結果 | 判定 |
|---|---|---|
| 空回呼 `() {}` | 全部在 `design_system_gallery.dart`（僅 Debug 註冊，Release 不可達） | 通過 |
| **通勤「新增行程」按鈕** | `commute_page.dart:173` `onPressed: () { // TODO }` | **真問題 → AUD-01**：按鈕可按、沒有任何反應 |
| **公車頁「接駁車」分頁** | `bus_page.dart:1051` 顯示「功能開發中」 | **真問題 → AUD-02** |
| **公車路線頁「公車資訊」** | `bus_time_page.dart:907` 對話框「功能開發中」 | **真問題 → AUD-02** |
| 附近頁第二頁「開發中」 | 火車／高鐵分頁的第二頁佔位文字 | 目前火車／高鐵卡片推新頁，不切換到第二頁，判定不可達；列 P3 觀察 |
| 計程車「車資預估尚未開放」 | 有說明且提供前往 Uber 的替代操作 | 可接受（已揭露） |

## 5. 點擊後無可觀察變化（32）

大部分是刻意設計或爬蟲無法觀察：委派給使用端的設計系統元件、收起鍵盤的 `GestureDetector`、地圖縮放（假地圖不回報相機）、需要資料才有反應的按鈕（機場前後日期、里程清除在無紀錄時）。需人工實機確認的 4 項：`transit_alert_center`「查看全部」、天氣「重試」、忘記密碼「寄送重設連結」（空白欄位時應顯示驗證訊息）、速度表「記錄」。列入實機清單。

## 6. 未驗證（641）原因

| 原因 | 數量 |
|---|---|
| 頁面已到達，但元件需特定資料或未展開的區塊才出現 | 453 |
| 只在 Debug 的設計系統展示頁 | 約 90 |
| 彈出視窗觸發條件未成立（錯誤／特定資料） | 21 |
| 其他頁面未到達（捷運站群組面板、Picker、登入後狀態等） | 約 70 |
| 地圖物件未建立（需定位） | 4 |
| 需實機相機 | 2 |

**結論**：規範要求「無反應元件 0」在 Phase 2 **不達標**（AUD-01、AUD-02，Phase 3 已修；互動清單重掃為 1116 筆），且 641 個元件沒有自動化證據，需靠實機與既有 Widget 測試補足。

# 全 App 互動元件自動化測試系統

目標：專案中**所有**可互動的 UI 元件都列入清單，並由自動化測試像真實使用者一樣操作，
以 widget 的實際建立位置量測「真的被操作過」的覆蓋率，而不是自行宣告。

## 架構

```
lib/**/*.dart ──(analyzer AST)──▶ tool/interactive_scanner/bin/scan.dart
                                   ├─ test/reports/interactive_inventory.json / .md   清單（第二階段）
                                   └─ test/interaction/generated/inventory_index.g.dart 執行期索引
test/interaction/app_crawl_test.dart（主機）／integration_test/interactive_crawler_test.dart（實機）
   └─ support/crawl_suite.dart   起點：導覽頁、4 個底部分頁、15 個具名路由、17 個深層頁面、離線／500 情境
      ├─ app_harness.dart        與 main() 相同的 Provider 組合（不初始化 Firebase）
      ├─ platform_fakes.dart     外掛總攔截器、假定位／安全儲存／sqflite、假 Google Maps 平台
      ├─ network_isolation.dart  http／dart:io HttpClient → fixtures；Socket（MySQL）一律阻擋
      ├─ fixtures.dart           台中 300 路、台鐵／高鐵站、YouBike 等最小資料集
      ├─ crawler.dart            探索、各類測試套件、導航與彈出視窗檢查、截圖
      └─ coverage.dart           建立位置 → 清單 ID、結果累積與輸出
   ▶ test/reports/results/*.json
tool/interactive_scanner/bin/merge_results.dart
   ▶ 回填清單 Test Status、test/reports/interactive_test_report.md
```

## 第一、二階段：清單如何產生

掃描器不依元件名稱清單猜測，而是在 AST 上追蹤所有帶 `on*` 互動回呼的建構子／函式呼叫
（`onTap`、`onPressed`、`onChanged`、`onSelected`、`onSubmitted`、`onLongPress`、`onRefresh`、
`onDismissed`、`onPageChanged`、`onDestinationSelected`、`onCameraMove`… 共 40 餘種），再加上：

| 類別 `kind` | 內容 |
|---|---|
| `callback` | 元件 × 回呼，同一元件有多種操作時拆成多筆 |
| `inherent` | 不需回呼即可互動：輸入框、捲動容器、TabBar、Tooltip、ExpansionTile、PopupMenu、Dropdown、AppBar 返回鍵、AppMapView（台灣通地圖 SDK）、DraggableScrollableSheet… |
| `popup` | `showDialog`、`showModalBottomSheet`、日期／時間選擇器、SnackBar、Toast 呼叫點 |
| `usage` | 專案自訂互動元件在每個頁面中的使用位置（同一共用元件在不同頁面分別記錄） |
| `builder` | 自訂 builder 函式（`_buildCard(onTap: …)`）的呼叫端 |
| `map` | 地圖 Marker 等地圖物件的點擊回呼 |

每筆有唯一 ID：`<feature>.<檔名>.L<行>C<欄>.<元件型別>.<回呼>`。預期行為由回呼內容推論
（導航目的地、開啟的彈出視窗、Provider 呼叫、setState、外部連結、偏好設定寫入…），
推論不出來或為空回呼者標記「待人工確認」。

驗證：掃描結果與 `grep` 找到的 `on*:` 位置逐行比對，394/394 全部收錄。

## 第三、四階段：爬蟲如何操作

1. 由起點進入頁面後，走訪 element 樹，只挑「由 `lib/` 建立、且位置在清單中」的元件；
   以 hit test 確認目標未被對話框 barrier 或上層頁面遮住，並找出「第一個命中的就是目標本身」的點擊座標。
2. 依元件類型執行測試套件：

| 類型 | 套件 |
|---|---|
| 點擊 | 存在／可見／可操作 → 點擊 → 有上限的等待 → 觀察結果 → 例外檢查 → 截圖 |
| 輸入 | 正常、空白、中文、英文、數字、特殊字元、超長（600 字）、錯誤格式（emoji／零寬字元）、鍵盤送出、清除 |
| 切換 | 切換前值 → 切換 → 值改變 → 再切換 → 恢復；偏好設定差異（持久化） |
| 選單 | 開啟 → 選項數量 → 選第一項 → 再開選其他項 → 再開以返回鍵關閉；空選單記錄為「無資料」 |
| 滑桿／捲動／PageView／下拉刷新／Dismissible／DraggableSheet | 對應方向的拖曳、fling |
| TabBar／NavigationBar | 逐一切換、切回；底部導航另做快速連續切換 |
| AppMapView | 經假平台送出相機移動、Marker 點擊、地圖點擊事件（與真實外掛同一路徑） |

3. 觀察結果：路由推入／關閉、SnackBar、畫面文字指紋、API 請求、外部動作（網址、分享、Toast、通知、剪貼簿）、
   偏好設定寫入。與靜態推得的導航目的地比對，不符者記為警告。點擊後什麼都沒變的元件列為「無可觀察變化」。
4. 新頁面：遞迴探索（深度上限 3），再以 **AppBar 返回鍵** 返回並驗證；**再次進入**；**快速連點兩次**檢查是否重複建立頁面。
5. 彈出視窗：記錄標題與內容、**點背景**、**返回鍵**、**再次開啟**，再逐一操作視窗內的按鈕（按鈕把視窗關掉時自動重開，上限 8 次）。
   視窗以 `NavigatorObserver` 推入時的堆疊追蹤對回 `showDialog` 呼叫點。
6. 防護：已執行動作集合與已探索頁面跨起點共用、每頁 120 動作、總計 1,500 動作、
   每個建立位置最多 8 個實例；`FlutterError` 與未處理非同步例外逐動作攔截，單一元件失敗不中斷。

## 第五階段：資料與 API 隔離

- `package:http`：`http.runWithClient` 注入 `MockClient`，依 `fixtures.dart` 規則回應；
  無規則者回 404 並列入報告「未提供 fixture 的端點」。
- `dart:io HttpClient`：`HttpOverrides.global` 換成假 HttpClient（`support/fixture_http_client.dart`），同樣由 fixtures 回應；圖片請求回 1×1 透明 PNG。實機上引擎驅動的程式碼不在測試 zone 內，`package:http` 會走這條路，所以主機與實機得到相同資料。
- 原始 `Socket`：`IOOverrides` 一律拒絕（App 已不直連 MySQL，此規則防止回歸）。
- TDX：App 不持有 Token（由後端代理處理），fixtures 直接回應 `{SERVICE_URL}/api/tdx/...` 代理網址。
- Firebase：不初始化；Auth 使用 `UnavailableAuthRepository`。
- 外掛：`TestDefaultBinaryMessenger.allMessagesHandler` 總攔截；定位固定在台中市政府。
- 錯誤情境：`offline_*`（所有 HTTP 丟 `SocketException`）、`server_error_*`（所有 HTTP 回 500）。

## 執行

實機前請先解鎖 MI 9、開發者選項開啟「保持喚醒狀態」：螢幕關閉時 Android 不繪製畫面，測試會停在等待下一幀。

```powershell
./scripts/run_interactive_tests.ps1
```

```powershell
./scripts/run_interactive_tests.ps1 -Device f4d57688 -Screenshots failures
```

選項（`--dart-define`）：`CRAWL_SCREENSHOTS=none|pages|failures|all`、`CRAWL_ONLY=tab0_home,route_bus`、
`CRAWL_MAX_DEPTH`、`CRAWL_MAX_ACTIONS_PER_ROUTE`、實機 `CRAWL_REAL_PLUGINS=true`。

## 目前結果（2026-11-21，主機端）

842 筆中 302 筆被實際操作（35.9%）：通過 211、間接 79、警告 9、略過 1、失敗 2；未覆蓋 540。
未覆蓋多數為「頁面已到達但元件未顯示」（419）：需特定資料（捷運站點選取、收藏、登入後狀態、航班查詢結果…）。
提高覆蓋的方式：依報告第 5 節逐頁補 fixtures／種子資料，或新增 `deep_*` 起點。

## 已知限制

- 主機端字型為測試字型，截圖中文字顯示為方塊；版面與狀態仍可判讀。實機截圖需用 `flutter drive`。
- 公車路線列表來自後端 `/api/bus/*`，fixtures 只提供少量路線；路線／站牌等深層頁面改由 `deep_*` 起點以 fixtures 參數直接進入。
- sqflite：主機端為記憶體 SQLite（`support/memory_sqflite.dart`，fake async 中檔案 I/O 不會完成），並種入台中 300／301／紅 1 路線；實機為保護手機上的資料維持空結果假通道。收藏、歷史等需另加種子資料。
- 相機（`MobileScanner`）、原生地圖手勢、系統權限對話框需實機手動驗證。
- 「間接」覆蓋（共用元件實例、builder 呼叫端、Marker、同檔 SnackBar／Toast）代表內部元件被操作，
  不保證每個呼叫端傳入的參數組合都被走過。

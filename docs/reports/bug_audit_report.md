# 全專案 Bug 稽核報告

更新：2026-11-24 ｜ 分支：`feature/i18n-design-system`（未 commit）｜ 稽核範圍：`lib/` 243 個 Dart 檔、22 個 feature

## 0. 開發前準備

**實際讀取的 Skill**（`C:/Users/趙瑋凱/.agents/skills`，共 26 個資料夾）：
- 本次：`dart-fix-runtime-errors`（只攔截 `Exception`、不攔截 `Error`；null safety）、`dart-run-static-analysis`、`dart-add-unit-test`、`dart-generate-test-mocks`（建構子注入；本專案沿用手寫 fake 與 fixtures，**未新增 mockito 依賴**）。
- 同日稍早已讀：`flutter-apply-architecture-best-practices`、`flutter-build-responsive-layout`、`flutter-fix-layout-issues`、`flutter-use-http-package`、`flutter-add-widget-test`、`flutter-add-integration-test`。
- 沒有 Firebase、UI/UX、Performance 專屬的 Skill。

**專案規範**：
- `AGENTS.md`、`CLAUDE.md` 不存在；
- 讀了 `README.md`（問題回報使用 GitHub Issues，作為「問題回饋」的目標）與 `docs/testing/interactive_ui_testing.md`（爬蟲、掃描、合併流程）。

**Git**：
- 分支 `feature/i18n-design-system`（不是 master）；
- `git worktree list` 另有一個屬於其他分支的 worktree，未觸碰；
- 工作區已有前幾批未 commit 的修改與暫存，全部保留；
- 沒有執行 reset、clean、commit 或 push。

## 1. 方法

| 方法 | 內容 | 證據 |
|---|---|---|
| 正式資料探針（實機） | MI 9 直接呼叫各 Repository 與服務，連到正式後端、TDX、MySQL，每個來源只呼叫一次 | `integration_test/live_data_probe_test.dart`、`build/live_probe*.log` |
| 靜態分析 | `flutter analyze`：逐一檢視 warning，包括永遠成立的條件、dead code、多餘的轉型 | 69 → 67 warning，0 error |
| 錯誤吞噬掃描 | 搜尋 `catch` 區塊內 `return []`、`{}`、`null`，共 21 處，逐一判斷是否被 UI 誤判成「沒有資料」 | 本報告第 3 節 |
| 資源與生命週期掃描 | 所有 `Timer.periodic`、`getPositionStream`、`.listen(` 是否會取消、背景時是否暫停 | 本報告第 4 節 |
| 互動爬蟲 | 899 個互動元件，40 個起點，主機端 fixtures | `test/reports/interactive_test_report.md` |
| 實機整合情境 | MI 9 執行 `integration_test/app_scenarios_test.dart` 14 個情境（fixtures，不連正式 API） | 第 1 次 12/14（B20、B21，都是測試工具問題）→ 修正後 **14/14**；`build/device_scenarios2.log`、`device_scenarios3.log` |
| 響應式掃描 | 36 頁 × 5 種裝置設定，執行期錯誤也算失敗 | `test/responsive/responsive_sweep_test.dart` |

## 2. Bug 清單（已修正）

| # | 嚴重度 | Bug | 原因 | 影響範圍 | 修正 |
|---|---|---|---|---|---|
| B1 | **P1** | 行車資訊頁在正式版顯示**捏造的路況**：固定的「國道1號 23.6k 施工 1.8 km」、「圓山交流道 1.2 km」、CMS 文字；沒有 GPS 時捏造時速 `70 + 秒數 % 20`；**每 5 秒在時速 < 75 時跳出紅色事故警示**；按鈕寫著「重新整理（示範）」 | 示範程式（`_loadMockData`）沒有移除 | 所有開啟行車資訊的駕駛 | 移除假資料與定時器；事件改用 TDX 國道即時事件（`TrafficProvider`，與「高速公路道路事件資訊」頁共用快取）；沒有資料來源的「最近交流道」「CMS」卡片移除；沒有 GPS 時速度顯示「—」 |
| B2 | **P1** | 離線或伺服器錯誤時，多個頁面顯示「**沒有資料**」而不是錯誤與重試 | 資料層 `catch` 後回傳空值：`fetchFreewayRoadEvent`、`getNearTrainStation`、`getBusStopOfRoute`（另外還在資料層跳寫死中文的 Toast）、`getBusRouteWithId`、`fetchTrainStationFacility` | 路況、附近頁台鐵分頁、公車路線站序、從收藏或通勤開路線、台鐵車站設施 | 改為 `rethrow`；呼叫端都已有錯誤畫面（`FutureBuilder.hasError`、ViewModel 的錯誤狀態、`try/catch`）。快取層（`TtlFutureCache`、`RequestCache`）會移除失敗項目，所以重試有效 |
| B3 | **P1** | 台鐵「依車次查詢」在網路錯誤時顯示「**查無此車次資訊**」 | `TraTrainService.fetchTrain` 任何錯誤都回傳 `null`；查詢頁的 `catch` 也顯示「查無此車次」 | 台鐵車次查詢、車次時刻頁 | 空結果才回傳 `null`（真的查無）；錯誤一律拋出；查詢頁顯示錯誤類型訊息；時刻頁區分「查無車次」（不可重試）與「載入失敗」（可重試） |
| B4 | P2 | 設定頁「評分我們」「問題回饋」「關於我們」「開發者設定」**點了沒反應** | 全是 `// TODO` 空回呼 | 設定頁 | 問題回饋 → 開啟 GitHub Issues（與 README 一致）；關於我們 → 顯示 App 名稱與版本；評分我們（以 GitHub Releases 發布，沒有商店頁）與開發者設定（沒有目標頁）→ 移除 |
| B5 | P2 | 個人頁「歷史行程」**點了沒反應** | `onTap` 沒有 `history` 分支；App 也不保存過去行程 | 個人頁 | 移除 |
| B6 | P2 | 通知頁「⋮」、城市打卡頁「切換地圖模式」**點了沒反應** | 空函式 | 通知、城市打卡 | 移除 |
| B7 | P2 | 機場「緊急聯絡」顯示電話但**無法撥打**；交通資訊項目有漣漪和箭頭但沒有動作 | `onTap: () {}` | 航空頁 | 緊急聯絡改為撥號（`tel:`）；交通資訊項目改為不可點並移除箭頭；機場選擇外框移除假漣漪 |
| B8 | P2 | 開啟外部連結失敗時**未處理例外**，或沒有任何回饋 | 直接呼叫 `launchUrl`：Android 上可能丟 `PlatformException`（爬蟲在個人頁實測到）；公車路線圖連結失敗時直接 `throw`；YouBike 導航在 `canLaunchUrl` 為 false 時無聲失敗 | 個人頁問卷、首頁 YouBike 導航、捷運地圖連結、公車路線圖、設定頁 Release | 新增共用 `openExternalLink`：回傳 false 或丟例外時都顯示提示 |
| B9 | P2 | 充電站詳情：即時狀態失敗或缺少站點代碼時，**未處理例外**，頁面停在空白 | `initState` 中未 await 的 `_mergeConnectors` 沒有錯誤處理 | 充電站詳情 | 即時狀態失敗時退回顯示靜態充電槍資料（既有設計），不拋例外 |
| B10 | P2 | 附近頁切換分頁時，地圖 Marker 載入失敗成為**未處理非同步例外** | `_handleTabSelectChange` 掛在 listener 上，沒有人 await | 附近頁 | 攔截 `Exception` 並記錄 non-fatal；清單區由 `FutureBuilder` 顯示錯誤 |
| B11 | P2 | 行車資訊頁 GPS（每移動 1 公尺更新）**背景仍持續** | 沒有生命週期處理 | 電量、GPS 使用 | `LifecycleAware`：背景停止，回前景重新開始；背景超過 1 分鐘重抓事件 |
| B12 | P2 | 台鐵車次時刻頁每 60 秒呼叫 TDX，**背景仍持續** | 用 `Timer.periodic`，沒有生命週期處理 | TDX 額度、電量 | 改用 `PeriodicRefresher` 並註冊 `LifecycleCoordinator` |
| B13 | — | ~~App 啟動時就請求機場資料~~ **誤判，已撤回** | 原以為 `ProviderSetup` 中的 `AirportProvider()..loadAirports()` 會在啟動時執行；實測（暫時還原舊程式量測）證實 `ChangeNotifierProvider` 預設延遲建立，只在第一次進入航空頁時才請求 | — | 已還原為原本行為；新增 `test/audit/startup_requests_test.dart` 固定「啟動 0 次、進入航空頁 1 次」 |
| B14 | P3 | 個人頁「版本資訊」提供「複製 token」（FCM 推播 Token） | 測試用功能沒有限制 | 隱私 | 只在 Debug／QA 版提供；正式版只顯示版本 |
| B15 | P3 | 速度表「記錄」在尚未取得 GPS 時點了沒反應 | 只處理有位置的情況 | 速度表 | 顯示「定位中…」提示 |
| B16 | 測試 | 主機測試中航空頁永遠「載入失敗」，成功狀態從未被測試 | fixture 的 `transportRoute` 是物件，正式資料是陣列 | 測試可信度 | 修正 fixture；響應式掃描的航空頁成功狀態在 5 種設定下都通過 |
| B17 | 測試 | 互動報告合併工具失敗（exit 255） | 上一批把響應式掃描結果（陣列）放進爬蟲結果資料夾 | 報告產生 | 改輸出到 `test/reports/responsive/` |
| B18 | 本次自身 | 行車資訊修正後 `setState(() => _events = future)` 回傳 Future | 箭頭函式回傳了賦值結果 | 行車資訊頁 | 改成區塊寫法（爬蟲發現） |
| B19 | **P1** | 臺鐵車站時刻表、車次即時位置失敗時顯示「沒有班次」「沒有即時資料」；車次時刻頁的「即時資料無法取得」狀態**永遠不會出現** | `fetchStationTimetable`、`fetchTrainLiveBoard` 在 `catch`（與非 200）時回傳 `[]` | 臺鐵車站頁、車次時刻頁 | 改為拋出；車站頁有錯誤畫面，車次時刻頁進入 `'error'` 狀態 |
| B20 | 測試 | 實機上「離線」情境在結束後失敗：模擬離線的 `SocketException` 變成未處理的非同步錯誤 | 測試用的假 `HttpClientRequest` 在 `close()` 失敗時同時讓 `done` 帶著錯誤完成，但 `IOClient` 只等 `close()`，`done` 沒人監聽。App 本身的錯誤已正確處理（畫面顯示錯誤與重試） | 實機測試可信度 | `done` 先 `ignore()` 再帶錯誤完成（`test/interaction/support/fixture_http_client.dart`） |
| B21 | 測試 | 實機上「設定」情境失敗：點問題回饋出現「無法開啟連結」 | 實機的 url_launcher_android 走 pigeon 通道；假平台對所有 pigeon 呼叫回傳 null，`launchUrl` 的回傳型別是非 null 的 bool，因此丟 `PlatformException(null-error)`。主機走舊的 method channel，所以主機通過。這也證明 B8 的失敗提示在實機上有效 | 實機測試可信度 | 假平台對 `url_launcher_android.UrlLauncherApi` 回傳 `true`（`test/interaction/support/platform_fakes.dart`） |

上一輪（統一錯誤處理）已修正、本次再驗證：充電站在 build 中 `setState`、台鐵車次時刻 null 轉型、7 處畫面顯示原始錯誤。

## 3. 「錯誤吞成空資料」逐項判斷（21 處）

| 位置 | 判斷 |
|---|---|
| `get_traffic.dart`、`get_data.dart` 的 `getNearTrainStation`／`getBusStopOfRoute`／`getBusRouteWithId`／`fetchTrainStationFacility`、`tra_train_service.dart` | ❌ 會被誤判成空資料 → **已修正**（B2、B3） |
| `ev_station_repository.dart:33`（即時充電槍狀態）、`ev_station_page.dart`（`_fetchChargingPoints`） | ⚠️ 失敗時退回顯示靜態資料，是可接受的降級；但沒有標示「即時狀態無法取得」→ 未處理（P3） |
| `metro_station_board_repository.dart:64` | ✅ 部分來源失敗時記錄 `partialErrors`，全部失敗才拋出，屬於設計 |
| `api_cache.dart:79`、`bus_schedule_repository.dart:190` | ✅ 讀取快取失敗視為沒有快取，會再向網路請求 |
| `weather_repository.dart:92`、`bike_prediction_service.dart:119`、`taxi_provider.dart:116` | ⚠️ 天氣與預測是輔助資訊，失敗時隱藏區塊；未逐一確認畫面是否標示 → 未處理（P3） |
| `tra_liveboard_service.dart`（車次即時位置）、`tra_schedule_service.dart`（車站時刻表） | ❌ 失敗被顯示成「沒有即時資料」「沒有班次」→ **已修正**（B19）；`tra_station_service.dart:110`（路網線段）失敗時只是地圖沒有線條，屬裝飾性降級，未變更 |
| `bus_page.dart:251`、`bus_time_page.dart:273`、`nearby_stations_page.dart:1479`、`bus_stop_time_formatter.dart:191`、`get_data.dart`（已註解的舊程式） | 頁面層的單項解析或格式化失敗的回退；不影響整頁狀態 |

## 4. 生命週期與資源

| 項目 | 結果 |
|---|---|
| `Timer.periodic`（9 處） | 公車站牌、公車到站、公車路線 ViewModel、捷運看板：已有 `LifecycleAware`／`PeriodicRefresher`。**台鐵車次時刻（B12）、行車資訊（B1 移除）已修正**。速度表行程計時屬工具功能，離開頁面時取消。Token 每 55 分鐘更新，屬全域設計 |
| GPS 串流（2 處） | 行車資訊（B11 已修正）；速度表在離開頁面時取消（背景持續記錄屬此工具的用途，未變更） |
| `.listen(`（5 處） | Auth、FCM、Logger 為 App 層級的訂閱；FCM 的訂閱在 `disposeFirebaseMessagingListeners` 取消 |

## 5. 尚未修正

| 嚴重度 | 項目 |
|---|---|
| P0（延續） | App 直連 MySQL（APK 內含連線資訊），需要後端 API |
| P2 | 多數頁面沒有「重新整理時保留舊資料」「離線快取」「資料可能過期」的統一狀態，見 `data_loading_audit.md` |
| P3 | 充電站即時狀態失敗時，沒有標示「即時狀態無法取得」 |
| P3 | 67 個 analyzer warning（未使用的元素、多餘的 null 檢查等），屬既有程式碼 |
| 測試環境 | 爬蟲在附近頁仍有 1 個未處理例外：`DATABASE_HOST is not configured`（`StateError`，只發生在沒有設定的測試環境；依 Skill 規範不攔截 `Error`） |

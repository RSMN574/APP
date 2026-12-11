# Final Code Review（最終程式碼審查）

日期：2026-12-11　分支：`feature/i18n-design-system`（未 commit）　範圍：`lib/` 全部、`test/`、`scripts/`、全部 Markdown 文件

## 1. 文件審查（Markdown 與程式一致性）

### 已修正（文件落後於程式）

| 文件 | 問題 | 修正 |
|---|---|---|
| `CLAUDE.md` | 設計 Token 寫在 `lib/const/`；實際來源已移到 `lib/design_system/foundations/` | 改為 foundations，`lib/const` 註明為相容層；warning 數 45、`use_build_context_synchronously` 27（2026-12-11 稽核後實測） |
| `docs/testing/interactive_ui_testing.md` | 仍寫 GoogleMap、QuickAlert、MySQL socket、App 持有 TDX Token | 改為 AppMapView；移除 QuickAlert；App 不持 Token，fixtures 回應 `{SERVICE_URL}/api/tdx/...`；公車路線來自後端 `/api/bus/*` |
| `tool/interactive_scanner/bin/scan.dart` | 地圖元件名稱仍是 `GoogleMap` | 改 `AppMapView` |
| `docs/firebase/analytics_event_catalog.md` | 描述已刪除的 `AppAnalytics` 與舊事件名稱 | 全部改寫為新事件目錄 |
| 隱私權政策（md／html／App 內） | 未說明可關閉使用統計 | 補充並更新日期 |

### 未修正（列管，不影響上架）

| 類型 | 文件 | 說明 |
|---|---|---|
| 重複 | `docs/design_system.md` vs `docs/design/design_system.md` | 內容重疊，建議保留 `docs/design/` 版 |
| 重複 | `docs/reports/performance_audit*` vs `docs/PERFORMANCE_AUDIT.md`；`docs/reports/ui_ux_audit*` vs `docs/UI_UX_AUDIT.md`；`docs/reports/firebase_integration_report.md` vs `docs/firebase/firebase_integration_report.md` | 舊版與新版並存 |
| 過時 | 2026-11-19～12-10 的歷史報告 | 仍提到已移除技術（MySQL 直連、Google Maps、TokenManager）；屬歷史紀錄，不改寫 |
| 過時 | `docs/PAGE_INVENTORY.md` | 路線規劃頁（`RoutePlanner`）列為可用，但 UI 沒有入口；第 43 批新頁面未列入 |
| 過時 | `GIT_CONVENTION` §33／§35 | 與目前分支流程不符 |

## 2. 架構

| 項目 | 結論 |
|---|---|
| MVVM／分層 | feature-first `data/{model,services,repositories,state,pages,widgets}` 大致一致。超大頁面（`nearby_stations_page.dart`、`train_page.dart`、`bus_page.dart`）仍有業務邏輯在 State 內，屬既有技術債 |
| Provider | 集中在 `ProviderSetup.getProviders`，延遲建立；`startup_requests_test` 鎖住啟動請求數（本次通過） |
| Repository／資料來源 | App 不直連 MySQL、不持 TDX Token（`release_audit.py` 檢查通過）；資料庫類端點都走 `BackendClient` |
| 依賴 | 移除未使用的 `quickalert`、`animated_custom_dropdown`、`fluttertoast`（lock 只少這 3 個） |
| Analytics | 新增 `lib/core/analytics/`，取代 `lib/firebase/analytics_service.dart`（見 `FIREBASE_ANALYTICS_INTEGRATION.md`） |

## 3. 問題與修正

| ID | 等級 | 問題 | 修正 | 回歸測試 |
|---|---|---|---|---|
| AUD-03 | P3 | 路線規劃 `int.parse(RouteID)` 非數字會丟例外；清單載入失敗只 print、畫面永遠轉圈 | `tryParse`；載入失敗顯示 `AppErrorView`（可重試）、空清單顯示 `AppEmptyState` | `final_audit_fixes_test.dart` |
| — | P2 | 路線規劃內含假資料（101／202／33 路示範站牌）與寫死「Taichung」 | 移除假資料與未使用方法；改用目前選取城市；選站失敗以 SnackBar 顯示 `ErrorMapper` 文字 | 同上 |
| AUD-04 | P2 | 附近頁面板 ScrollController 同時掛在多個捲動區，拖曳丟出例外 | 只有可見頁使用面板 controller，其他頁用獨立 controller | 同上（修正前會失敗） |
| AUD-05 | P2 | 無 YouBike 的縣市仍顯示「請選擇站點」 | 顯示「{縣市}沒有 YouBike 站點」 | 同上 |
| AUD-06 | P2 | YouBike 搜尋無結果時鍵盤彈出溢位 | 可捲動＋最小高度 | 同上 |
| AUD-07 | P2 | 公車站牌搜尋離線／500 時無提示、Timer 回呼未攔截例外 | 攔截 `Exception`，搜尋框下方顯示 `AppErrorView(compact)` 可重試 | 同上（修正前會失敗） |
| AUD-08 | P2（部分） | 圖示按鈕缺 tooltip | 設定、更多選項、速度記錄補 tooltip | 同上 |
| AUD-10 | P3 | Release 版 `print()`（含請求網址） | 新增 `devLog`（只在 debug 輸出），替換 bootstrap、收藏、分享、FCM、路況、天氣等；刪除無用 print | grep 確認 `lib/` 只剩 `startup_metrics.dart` 1 處（刻意保留） |
| AUD-12 | P3（工具） | `qa_check.ps1` format 步驟命令列過長 | 每 40 檔分批 | PowerShell 解析 0 錯誤；**完整 qa_check 未執行** |
| AUD-13 | P2 | 附近頁初始化 marker 失敗時未攔截的 `SocketException` | 攔截並 `recordNonFatal` | `stability_stress_test.dart` 取消 skip 後通過 |
| — | P2 | 高鐵「熱門車站」chip 以名稱比對，「高雄」對不到左營、重複 | 改用站代碼（台北 1000、台中 1040、左營 1070、板橋 1010、桃園 1020） | 同上 |
| — | P3 | 陳舊 TODO（SQL、i18n、base URL 註解） | 移除或改為正確說明 | — |
| ANA-02 | P2 | Analytics：52 處未命名 `MaterialPageRoute`（公車、路線頁等）不會產生 `screen_view`（Release 實機 logcat 發現） | `AnalyticsRouteObserver` 對未命名頁面路由在第一幀後取頁面 Widget 型別名稱（`BusTime` → `bus_time`），不呼叫 builder、無副作用 | `analytics_service_test.dart` unnamed page routes |
| ANA-03 | P3 | Analytics：從「我的」點「首頁」，分頁動畫經過「附近」「行程」也各記一次 `screen_view`（實機 logcat） | 改在點擊導覽列／外部切換時只記錄目的分頁 | `final_audit_fixes_test.dart` ANA-03（修正前會失敗：`[nearby, profile, commute, home]`） |
| ANA-04 | P3 | Analytics：畫面去重以「同名 1 秒內」判斷，home → profile → home 在 1 秒內時第二次 home 被丟掉；camelCase 結果碼（`permissionDenied`）變成 `permissiondenied` | 只略過「連續」重複的同一畫面；`code()` 把 camelCase 轉成 snake_case | `analytics_service_test.dart` |
| UI-01 | P2 | 實機：「解鎖成就：初來乍到」提示在各頁底部停留數分鐘、遮住內容。原因：Flutter 3.35 起有 action 的 SnackBar 預設 `persist=true` | `showAppSnackBar` 預設到時關閉；螢幕閱讀器開啟時才保留 | `test/design_system/snackbar_persist_test.dart`（修正前會失敗） |
| AUD-14b | **P1** | Release 實機（已授權的冷啟動／升級安裝）：城市為臺中市，但首頁地圖（含 YouBike 模式）停在臺北、沒有藍點。logcat：`taiwantong_maps: 地圖初始化失敗：MapBridgeException: 地圖頁重新載入`。地圖頁在啟動中重新載入，SDK 以 HomeMap 建立時的初始位置（臺北）重新 init 並再呼叫 `onMapCreated`，首頁已標記「移動過」不再置中；首頁自己取得的定位也沒寫回 `LocationProvider`，藍點不出現 | `onMapCreated` 每次都重新置中；定位同步到 HomeMap 的 `initialPosition`；`LocationProvider` 沒有座標時寫入首頁取得的定位 | `home_map_center_test.dart` 新增「地圖頁重新載入後回到使用者位置＋藍點」（修正前相機停在 25.033） |
| ANA-01 | P2 | Analytics：後端 200 但 JSON 壞掉被記成 `api_error status_code=200` | 只有狀態碼 ≥400 才算 `api_error` | `network_error_matrix_test.dart`（修正前會失敗） |

## 4. 程式品質掃描結果

| 項目 | 結果 |
|---|---|
| `flutter analyze` | 0 error；warning 45（皆為既有：unused、unnecessary cast／null 檢查）；`use_build_context_synchronously` 27（全在 `lib/`：路線規劃 12、通勤 5、高鐵 3…） |
| 例外處理 | 新改程式只攔截 `Exception`；失敗拋出、不回傳空資料（`data_error_propagation_test` 通過） |
| dispose | 本次新增的 ValueNotifier／Timer／ScrollController 都在 `dispose` 釋放 |
| 空回呼 | grep `onPressed/onTap: () {}`：只在設計系統展示頁（`design_system_gallery.dart`，Debug 專用）出現 |
| 硬編碼設定 | 移除路線規劃寫死的 Taichung；`design_system_gate.py` 無退步（motion.raw 35→34） |
| Debug 程式 | `print` → `devLog`；`startup_metrics.dart` 的 print 為刻意保留的啟動量測輸出 |

## 5. 未修正（列管）

| 等級 | 項目 |
|---|---|
| P3 | AUD-11 淺色模式部分文字對比 3.1～4.0:1（需調整品牌 Token，影響全 App 視覺，建議單獨一批） |
| P3 | 無障礙探針：首頁根節點點擊無標籤；「臺中市」下拉點擊區域不足 48dp |
| P3 | 長分頁標籤「按出發地和目的地查詢」截斷；高鐵結果日期膠囊截斷、「座位 17:00」標籤語意不清 |
| P3 | YouBike「自行車道」chip 在部分機型被導覽列遮住一半 |
| 技術債 | 27 處 `use_build_context_synchronously`、超大頁面拆分 |
| P3 | Release logcat 仍有診斷用 `debugPrint`（`[LIFECYCLE]`、`[startup]`、`[bootstrap]`、`[replace]`、`[ArrivalReminder]`）；已確認不含網址、Token、Authorization |
| P3 | 捷運頁功能卡片標題在 MI 9 被截成「路…」 |

P0：0；P1：0（本次發現 1 個 P1：AUD-14b，已修正並有回歸測試）。

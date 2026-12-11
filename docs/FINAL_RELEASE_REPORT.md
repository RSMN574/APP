# Final Release Report（正式發布前最終報告）

日期：2026-12-11　分支：`feature/i18n-design-system`（**未 commit、未 push**）　裝置：Xiaomi MI 9（`f4d57688`，Android 11）

## 判定：**NOT_VERIFIED**

程式與建置層面沒有阻斷問題：

- P0 0 個。
- P1 0 個（本次發現 1 個 P1：AUD-14b，已修正並有回歸測試）。
- Release AAB 與 APK 都已產出；APK 已在實機以正式資料運作，0 crash／0 ANR。

但規格要求的下列驗證**沒有完成**，依「不得將未驗證功能標記為通過」，不能判定為 READY 或 READY_WITH_WARNINGS：

| 缺少的驗證 | 原因 | 補完後 |
|---|---|---|
| Release 實機登入／註冊 | 需要帳號密碼，依規定不代為輸入；主機只以 fake 測試 | 使用者在 Release 版登入、登出、同步一次 |
| Firebase Console DebugView 實際收到事件 | 需要 Console 權限；目前證據是裝置端 `FA-SVC Logging event`（除錯模式下即時上傳） | 開 DebugView 看到 `screen_view`、`feature_used` 等 |
| 22 縣市在實機逐一切換操作 | 實機只驗證臺中市；22 縣市以正式後端 API 探測（248 項）與主機測試涵蓋 | 抽測北／南／東／離島各 1 個縣市 |

使用者補完前兩項、且結果正常時，可改判 **READY_WITH_WARNINGS**（剩餘 P2／P3 已列於 §15）。Play Console 申報（Data Safety、內容分級、權限聲明）屬上架流程，同樣待外部驗證。

## 1. 已閱讀 Markdown 文件數量

84 份（不含 `build/`）：git 追蹤 43、未追蹤 41。

- 其中與程式對照並修正 5 份（`CLAUDE.md`、`docs/testing/interactive_ui_testing.md`、`docs/firebase/analytics_event_catalog.md`、隱私權政策 md／html）。
- 2026-11-19～12-10 的歷史報告只檢查是否過時，不改寫。

## 2. 已檢查程式碼檔案數量

`lib/` 360 個 Dart 檔、`test/`＋`integration_test/` 135 個，以及 `scripts/`、`tool/interactive_scanner`。

檢查方式：

- `dart analyze lib test`；
- `release_audit.py`、`design_system_gate.py`；
- grep（`print`、空回呼、硬編碼城市、`catch (_)`）；
- 逐檔閱讀 Analytics、錯誤處理、地圖、首頁、路線規劃、附近頁、YouBike、公車搜尋。

## 3. 文件與程式碼不一致

| 狀態 | 項目 |
|---|---|
| 已修正 | `CLAUDE.md` 設計 Token 位置（`lib/const` → `lib/design_system/foundations`）；互動測試文件仍寫 GoogleMap／QuickAlert／MySQL／App 持 Token；掃描器元件名 `GoogleMap`；Analytics 事件目錄描述已刪除的 `AppAnalytics`；隱私權政策未說明可關閉使用統計 |
| 列管 | `docs/design_system.md` 與 `docs/design/design_system.md` 重複；`docs/reports/` 與 `docs/` 根目錄的效能／UI／Firebase 報告新舊並存；`PAGE_INVENTORY.md` 未列第 43 批新頁面、路線規劃頁沒有 UI 入口卻列為可用；`GIT_CONVENTION` §33／§35 與現行流程不符 |

詳見 `FINAL_CODE_REVIEW.md` §1。

## 4. 已檢查頁面數量

- `*_page.dart` 共 40 個，分布在 25 個 feature。
- 主機爬蟲實際到達 40 個頁面／彈出視窗（`test/reports/results/host.json`，2026-12-11 22:06）。
- 響應式掃描 29 個頁面 × 5 種視窗。
- Release 實機操作：首頁、附近、公車（搜尋＋路線）、捷運、火車、YouBike、我的、設定。

## 5. 已檢查互動元件數量

互動元件清單（analyzer AST，`tool/interactive_scanner`）共 **1213** 筆。

| 範圍 | 數量 |
|---|---|
| 主機爬蟲實際操作 | 269 筆（449 次動作） |
| 由情境測試與 widget 測試涵蓋 | 其餘的一部分（未逐筆對照） |
| 實機整合情境 | 14 項 |

## 6. 通過及失敗元件數量

主機爬蟲 269 筆：

| 結果 | 數量 |
|---|---|
| 通過 | 184 |
| 間接通過 | 77 |
| 警告 | 8 |
| **失敗** | **0** |

其他指標：

- findings 0。
- 被擋下的 socket 0。
- 未模擬通道 2（爬蟲報告中列出，不影響結果）。

清單中其餘約 944 筆，本次**沒有**逐筆由爬蟲點擊，不列為通過。

## 7. 各縣市測試結果

方法：`scripts/city_service_probe.py`，22 縣市，對正式後端唯讀 GET。

| 指標 | 結果 |
|---|---|
| 探測數 | 248 |
| PASS | 238 |
| FAIL | 10，全部是預期的 HTTP 400：基隆／臺南／連江沒有公車票價資料；6 個縣市沒有 YouBike；台灣好行後端資料沒有 `name` 欄位 |
| 延遲 | 中位數 509 ms、P95 939 ms |

- 實機正式資料探針 35／35 ok。
- 實機只操作臺中市（見判定）。
- 詳見 `FINAL_CITY_SERVICE_AUDIT.md`。

## 8. 各交通服務測試結果

| 服務 | 主機 | 線上探測 | Release 實機 |
|---|---|---|---|
| 公車（路線、即時到站、車輛位置、票價） | ✅ | ✅ 22 縣市 | ✅ 臺中 300 搜尋與路線 |
| 捷運 | ✅ | ✅ | ✅ 臺北捷運路網、122 站 |
| 臺鐵／高鐵 | ✅ | ✅ | ✅ 火車頁開啟／返回（未查詢車次） |
| YouBike | ✅ | ✅（6 縣市無 YouBike → 顯示「沒有站點」） | ✅ 臺中站點與聚合 |
| 停車、充電站 | ✅ | ✅ | 未實機操作 |
| 路況、通阻 | ✅（情境：國道事件來自 TDX） | — | 實機整合情境 ✅ |
| 航空、天氣 | ✅ | 探針 ✅ | 未實機操作 |

## 9. API 連線及錯誤測試結果

`test/audit/network_error_matrix_test.dart` 共 32 項全部通過，涵蓋：

- 入口：後端 `BackendClient` 與 TDX 代理 `TdxApiClient`。
- 錯誤：401、403、404、429、500、DNS 失敗、逾時、壞 JSON。

每種錯誤都會：

- 拋出例外，不回傳空資料；
- 對應固定的 `ErrorCode`；
- 畫面文字不含網址或回應內容；
- 產生對應的 Analytics 事件。

其他相關測試：

- 空資料與「查無資料」可區分：`data_error_propagation_test.dart`。
- 離線顯示可重試的錯誤、恢復後重新載入：主機與實機共用情境。

詳見 `FINAL_API_CONNECTIVITY_AUDIT.md`。

## 10. UI/UX 問題及修復結果

| 已修正 | 數量 | 項目 |
|---|---|---|
| P1 | 1 | AUD-14b 首頁／YouBike 地圖在地圖頁重新載入後停在臺北、沒有藍點 |
| P2 | 6 | UI-01 解鎖成就提示不消失；AUD-04 面板捲動例外；AUD-05 無 YouBike 縣市文案；AUD-06 YouBike 搜尋溢位；AUD-07 公車站牌搜尋錯誤無提示；高鐵熱門車站 chip |
| P3 | 1 | AUD-03 路線規劃載入失敗永遠轉圈 |
| P2（部分） | 1 | AUD-08 圖示按鈕 tooltip |

| 未修正（P3） | 項目 |
|---|---|
| 對比 | AUD-11：淺色模式部分文字對比 3.1～4.0:1 |
| 點擊區域 | 「臺中市」下拉不足 48dp；首頁根節點可點擊但無標籤 |
| 截斷 | 長分頁標籤、高鐵日期膠囊、捷運功能卡片「路…」 |
| 遮擋 | YouBike「自行車道」chip 被三鍵導覽列遮住一半 |

以下自動化檢查全部通過：

- 響應式掃描：overflow、字級 1.3／2.0、SafeArea、橫向、平板。
- golden。
- 設計系統棘輪（無退步）。

詳見 `FINAL_UI_UX_AUDIT.md`。

## 11. Firebase Analytics 整合檔案

| 檔案 | 內容 |
|---|---|
| `lib/core/analytics/analytics_service.dart` | `AnalyticsService`：`initialize`、`logScreenView`、`logEvent`、`logFeatureUsage`、`logSearch`、`logCitySelection`、`logApiError`、`setAnalyticsCollectionEnabled`；去重、錯誤節流（每分鐘 10 個）、定位節流；sink 例外隔離；`AnalyticsRouteObserver` |
| `lib/core/analytics/analytics_events.dart` | 事件名稱常數 |
| `lib/core/analytics/analytics_parameters.dart` | 參數名稱、`cityCodeOf`（來自 `TaiwanCity`）、`code()`（snake_case）、隱私清理 |
| `lib/main.dart` | 初始化、observer、底部分頁 `_logTabScreen` |
| 設定頁 | 「傳送使用統計」開關，持久化 |
| `AndroidManifest.xml` | 預設停用收集，`initialize()` 讀完使用者設定後才啟用 |
| 文件 | `FIREBASE_ANALYTICS_INTEGRATION.md`、`docs/firebase/analytics_event_catalog.md`、隱私權政策 |

- 沿用既有 Firebase 專案，沒有修改 Firebase 設定。
- 取代舊的 `lib/firebase/analytics_service.dart`。

## 12. Analytics 事件清單

共 27 個事件：

- **App 與畫面**：`app_open`、`screen_view`、`app_update`、`app_error`、`feature_used`。
- **公車**：`bus_search`、`bus_route_view`、`bus_stop_view`。
- **YouBike**：`youbike_search`、`youbike_station_view`。
- **其他交通與地圖**：`mrt_search`、`route_search`、`timetable_view`、`map_interaction`、`location_request`、`city_selected`、`favorite_action`、`navigation_start`。
- **搜尋**：`search`、`search_result`、`search_empty`。
- **錯誤**：`api_error`、`network_error`、`data_load_failed`。
- **設定與權限**：`theme_changed`、`permission_result`。

實機 logcat 已看到 11 個：

- `app_open`、`screen_view`、`feature_used`；
- `bus_search`、`search`、`search_result`、`bus_route_view`；
- `permission_result`、`location_request`、`theme_changed`；
- 自動事件 `user_engagement`。

其餘事件由主機測試驗證。所有事件的參數都**不含**：

- 搜尋文字、站名、座標；
- Token、帳號、Email。

## 13. Firebase DebugView 驗證結果

| 項目 | 結果 |
|---|---|
| 裝置端（`debug.firebase.analytics.app` 除錯模式＋`FA-SVC` logcat） | ✅ 事件與參數符合目錄；城市只出現 `TXG` |
| 關閉使用統計 | ✅ 0 事件，強制停止重開與覆蓋安裝後仍為關閉；重新打開後恢復 |
| Debug 建置 | 主機測試確認 Debug 預設不收集；**Debug 建置的實機 DebugView 未執行** |
| Firebase Console DebugView 畫面 | **待外部驗證**（需要 Console 權限） |
| GA4 自訂維度 | **待外部驗證**（需在 Console 建立） |

- 驗證後已還原：除錯屬性設為 `.none.`、log tag 改回 INFO、`stayon` 改回 false。
- 證據：`docs/qa_evidence/final_release_audit_2026-12-11/device/fa_logcat_0{1,2,3}_*.txt`。
- 詳見 `FIREBASE_ANALYTICS_TEST_REPORT.md`。

## 14. Release AAB 建置結果

| 產出 | 結果 | 證據 |
|---|---|---|
| `flutter build appbundle --release` | 22:09 產出 71,972,049 bytes（72.0 MB）。Flutter 回報「failed to strip debug symbols」：建置機 SDK 路徑含空白，與 12-10 相同。已檢查 AAB 內原生庫已精簡、符號在 `BUNDLE-METADATA` | `build_aab_final.log` |
| `flutter build apk --release` | 90.8 MB，安裝於 MI 9 並完成 §8、§13 的實機驗證 | `build_apk_final.log` |

中途有一次 APK 建置失敗（`build_apk_2.log`）：原因是與 `flutter test` 同時執行。單獨重建後成功，不是程式問題。

### 本次執行的檢查

| 檢查 | 結果 |
|---|---|
| `dart analyze lib test` | 0 error；lib warning 45（全部既有） |
| `flutter test`（第 6 次全套） | **1413 通過、0 失敗、0 skip** |
| 實機 `app_scenarios_test` | 14／14（在 UI-01、ANA-02～04、AUD-14b 修正**之前**執行，之後未重跑） |
| 實機 `live_data_probe_test` | 35／35 |
| `release_audit.py` | 0 FAIL、0 WARN、3 MANUAL |
| `design_system_gate.py` | 通過 |
| 完整 `qa_check.ps1` | **未執行**（各步驟已個別執行） |

## 15. 尚未解決的問題

| 等級 | 項目 | 狀態 |
|---|---|---|
| — | Release 登入、Console DebugView、22 縣市實機逐一操作 | 待外部驗證（見判定） |
| — | Play Console：Data Safety（申報 Analytics 收集「App 互動」與「當機記錄」、可選擇停用）、內容分級、權限聲明；託管的隱私權政策網頁需重新部署 | 待外部驗證 |
| — | 多版本 Android／模擬器 | 未執行（只有 MI 9） |
| — | 實機整合情境在最後幾項修正後未重跑 | 建議上架前再跑一次 |
| P3 | AUD-11 淺色對比；點擊區域；長標籤與日期膠囊截斷；捷運功能卡片截斷；YouBike chip 遮擋 | 列管 |
| P3 | Release logcat 仍有診斷用 `debugPrint`（`[LIFECYCLE]`、`[startup]` 等），已確認不含網址或 Token | 列管 |
| P3 | 建置機 AAB strip 警告（SDK 路徑含空白） | 環境問題 |
| 後端 | 靜態資料代理只快取 30 秒；本機 server 1.1.0 落後正式 1.2.1 | 待在 1.2.1 原始碼調整 |
| 技術債 | 27 處 `use_build_context_synchronously`；超大頁面拆分 | 列管 |

**測試機注意事項**：執行整合測試時，Flutter 因簽章不同自動解除安裝 Release 版，裝置上的 App 資料已被清除。這是測試機，沒有使用者資料。

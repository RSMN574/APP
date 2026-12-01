# 修正摘要

更新：2026-11-24 ｜ 分支：`feature/i18n-design-system` ｜ **未 commit、未 push** ｜ Bug 編號對應 `bug_audit_report.md`

## 1. 修改檔案

### 程式（`lib/`）

| 檔案 | 修正項目 | 原因 | 風險 | 驗證方式 |
|---|---|---|---|---|
| `features/traffic/data/pages/traffic_page.dart` | B1、B11、B18：移除示範假資料、5 秒定時器與自動紅色警示；事件改用 TDX；移除沒有資料來源的卡片；GPS 依生命週期暫停；修正 `setState` 回傳 Future | 正式版顯示捏造的路況；背景持續 GPS | **畫面變動**：少了「最近交流道」「CMS」兩張卡片，事件標題改為「國道即時事件」 | 整合情境 traffic 與 network；爬蟲；響應式掃描 |
| `features/traffic/data/services/get_traffic.dart` | B2：失敗改為拋出 | 失敗被顯示成「沒有事件」 | 呼叫端必須處理錯誤（兩個頁面都已處理） | `data_error_propagation_test` |
| `database/get_data.dart` | B2：`getNearTrainStation`、`getBusStopOfRoute`、`getBusRouteWithId`、`fetchTrainStationFacility` 改為拋出；移除資料層寫死中文的 Toast；日誌 sanitize | 失敗被顯示成「沒有資料」 | 呼叫端已逐一確認有錯誤處理；快取層不快取失敗 | 爬蟲、整合情境、全部測試 |
| `features/railway/data/services/tra/tra_train_service.dart` | B3：空結果才回 `null`，錯誤拋出 | 網路錯誤顯示「查無此車次」 | 低 | `data_error_propagation_test`（3 項） |
| `features/railway/data/services/tra/tra_liveboard_service.dart`、`tra_schedule_service.dart` | B19：失敗改為拋出 | 「無法取得」被顯示成「沒有班次／沒有即時資料」 | 呼叫端已有錯誤畫面與 `'error'` 狀態 | 全部測試、爬蟲 |
| `features/railway/data/pages/train_page.dart` | B3：車次查詢錯誤顯示錯誤類型訊息 | 同上 | 低 | 爬蟲 |
| `features/railway/data/pages/train_schedule_page.dart` | B3、B12：區分「查無車次」與「載入失敗」；60 秒輪詢改用 `PeriodicRefresher`，背景暫停 | 背景持續呼叫 TDX | 低 | 響應式掃描（車次時刻頁 5 種設定） |
| `features/railway/data/repositories/railway_repository.dart` | 更新 `traTrain` 的文件註解 | 行為改變 | 無 | — |
| `features/settings/data/pages/settings_page.dart` | B4：問題回饋 → GitHub Issues；關於我們 → AboutDialog；移除評分我們、開發者設定 | 空回呼 | **畫面變動**：支援區由 4 項變 2 項 | 整合情境 settings |
| `features/settings/data/widgets/app_update_section.dart` | B8：改用 `openExternalLink` | `PlatformException` 未處理 | 低 | `external_link_test` |
| `core/utils/external_link.dart`（新增） | B8：共用開啟外部連結，失敗時提示 | 多處各自處理不完整 | 低 | `external_link_test`（3 項） |
| `features/profile/data/pages/info_pages.dart` | B5、B8、B14：移除歷史行程；問卷連結失敗提示；複製 Token 僅限 Debug／QA | 空按鈕；例外；隱私 | **畫面變動**：功能列由 3 個變 2 個 | 爬蟲 |
| `features/home/data/pages/home.dart`、`features/metro/data/widgets/metro_station_sheet.dart`、`features/bus/data/pages/bus_time_page.dart` | B8：YouBike 導航、捷運地圖連結、公車路線圖改用 `openExternalLink` | 無聲失敗或直接 `throw` | 低 | 爬蟲 |
| `features/notification/data/pages/notification_page.dart` | B6：移除空的「⋮」 | 空函式 | 畫面少一個按鈕 | 爬蟲 |
| `features/profile/data/pages/taiwan_cities_page.dart` | B6：移除空的「切換地圖模式」 | 空回呼 | 同上 | 爬蟲 |
| `features/airport/data/pages/airport_page.dart` | B7：緊急聯絡可撥號；交通資訊項目不可點並移除箭頭；移除假漣漪 | 空回呼 | 撥號需要裝置支援（manifest 已宣告 `tel` queries） | 爬蟲 |
| `features/ev_charging/data/pages/ev_station_page.dart` | B9：即時狀態失敗時退回靜態資料，不拋例外 | 未處理例外 | 低 | 爬蟲（`deep_ev_station_detail`） |
| `features/nearby_stations/data/pages/nearby_stations_page.dart` | B10：分頁切換時攔截 Marker 載入失敗 | 未處理非同步例外 | 低 | 爬蟲 |
| `features/tools/data/pages/speedometer_page.dart` | B15：尚未定位時點「記錄」顯示提示 | 無回饋 | 低 | 爬蟲 |
| `l10n/app_zh.arb`、`app_en.arb` | 新增 `trafficFreewayLiveEvents`、`commonViewAllCount`、`commonOpenLinkFailed`（以 `scripts/l10n_merge.py` 加入；中英文各 1,666 個 key） | 新字串 | 無 | `flutter gen-l10n` |
| `main.dart` | 曾改為延遲載入機場資料，**實測後撤回**，無淨變更 | 誤判（B13） | 無 | `startup_requests_test` |

### 測試與工具

| 檔案 | 內容 |
|---|---|
| `integration_test/live_data_probe_test.dart`（新增） | 實機正式資料探針（`LIVE_PROBE=true` 才執行） |
| `test/audit/data_error_propagation_test.dart`（新增） | 失敗必須拋出，不可變成空資料（6 項） |
| `test/audit/startup_requests_test.dart`（新增） | 啟動請求固定（1 項） |
| `test/core/utils/external_link_test.dart`（新增） | 開啟連結的成功與兩種失敗（3 項） |
| `test/interaction/support/scenarios.dart` | 新增 3 個整合情境 |
| `test/interaction/support/fixtures.dart` | 新增國道事件、臺鐵單一車次；修正機場 `transportRoute` 形狀（B16） |
| `test/interaction/support/fixture_http_client.dart`、`platform_fakes.dart` | B20：假請求失敗時不留下未處理的 `done` 錯誤；B21：實機 url_launcher 的 pigeon 通道回傳 `true` |
| `test/interaction/support/crawl_suite.dart` | 充電站詳情起點補上 `StationID`（與正式資料一致） |
| `test/responsive/responsive_sweep_test.dart` | 結果改輸出到 `test/reports/responsive/`（B17）；可選的錯誤堆疊輸出 |
| `test/reports/*` | 重新掃描、爬蟲並合併的互動元件報告 |

### 報告（`docs/reports/`）

`bug_audit_report.md`、`data_loading_audit.md`、`ui_ux_audit.md`、`interaction_test_report.md`、`performance_audit.md`、`bug_fix_summary.md`、`future_optimization_roadmap.md`（新增本次的短、中、長期段落）。

## 2. 整體驗證

| 項目 | 結果 |
|---|---|
| `flutter test` | **555 / 555** 通過 |
| `flutter analyze` | 0 error、67 warning（稽核前 69） |
| 互動爬蟲 | 40/40 起點通過；互動元件失敗 0 |
| 響應式掃描 | 180/180（含航空頁成功狀態） |
| 實機正式資料探針 | 29/29 |
| 實機整合情境（MI 9） | 第 1 次 12/14 → 修正測試工具（B20、B21）後 **14/14** |

## 3. 風險與注意

- **畫面變動**（刻意的）：
  - 行車資訊少了 2 張捏造資料的卡片；
  - 設定支援區、個人功能列、通知頁、城市打卡頁各少了無作用的入口。
- **行為變動**：多個資料層函式失敗時改為拋出。已逐一確認呼叫端：`FutureBuilder.hasError`、ViewModel 的錯誤狀態、`try/catch`、`_liveDataStatus = 'error'`。若有遺漏的呼叫端，會變成未處理例外，而不是顯示「沒有資料」。爬蟲與全部測試沒有發現這種情況。
- 沒有搬移或刪除任何檔案；沒有升級任何依賴。

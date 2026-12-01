# 台灣通 QA Bug 清單（Phase 2 診斷）

- 診斷日期：2026-11-19
- 分支：`qa/beta-release`（基準 commit `6334698`，另含使用者未提交的工作樹修改）
- 基準狀態：`flutter analyze` 850 個 issue（0 error / 62 warning / 788 info）；`flutter test` 24/24 通過
- 驗證裝置：Xiaomi MI 9（Android 11, `f4d57688`）

> 修復狀態欄於各 Phase 完成後更新；最終結果彙整在 `docs/qa_beta_release_report.md`。

## 分級統計

| 等級 | 數量 | Bug ID |
|---|---|---|
| P0 | 2 | B01, B02 |
| P1 | 6 | B03, B04, B05, B06, B07, B22 |
| P2 | 8 | B08 ~ B15 |
| P3 | 6 | B16 ~ B21 |
| P2（修復期間新發現） | 1 | B24 |
| P3（修復期間新發現） | 1 | B23 |

---

## P0

### B01 — 資料庫帳密與 API 金鑰被編譯進 APK（重大安全問題）
- **問題描述**：App 直接以 `mysql_client` 連線 MySQL；`DATABASE_HOST/USER/PASSWORD` 以 `--dart-define` 編譯進 APK。`lib/secure_storage/secure_storage.dart` 也寫死一組 API key 字串（已在 git 歷史中）。
- **重現條件**：解壓 release APK 後對 `libapp.so` 執行 `strings`，即可取得 dart-define 常數。
- **發生位置**：`lib/config/app_config.dart`、`lib/database/mysql_connection_manager.dart`、`lib/database/get_data.dart`、`lib/secure_storage/secure_storage.dart:30`
- **Log**：無（屬設計問題）。
- **根本原因**：用戶端直接存取資料庫，缺少後端 API 層；`--dart-define` 不是加密機制。
- **修復方案**：本次不重寫後端（遵守「不大幅重構」）。短期：DB 帳號降為唯讀、限制來源 IP、輪替密碼；中期：Node.js 後端改提供唯讀 REST API，App 移除 MySQL 直連。
- **狀態**：**未修復，需人工處理**（需後端與帳號輪替）。列為 Beta 發布風險。
- **驗證方式**：移除直連後，`strings libapp.so | grep DATABASE` 應無結果。

### B02 — 建置機 C 槽僅剩 4.2 GB，Release/Profile build 曾因磁碟空間不足失敗
- **問題描述**：`.tmp_work/qa/build_profile_baseline.txt` 記錄 `java.io.IOException: 磁碟的空間不足`。
- **根本原因**：`android/gradle.properties` 設定 `-XX:+HeapDumpOnOutOfMemoryError`，Gradle OOM 時在 `android/` 留下 1.7 GB 的 `java_pid12080.hprof`；`build/` 佔 2.8 GB。
- **修復方案**：移除 heap dump 旗標（避免再次產生）；hprof 與 `build/` 依規範**不由自動化刪除**，請人工確認後清理。
- **狀態**：已移除旗標；檔案保留待人工處理。

## P1

### B03 — 啟動流程在 `runApp` 前等待網路與權限，弱網路時白等 20 秒以上
- **問題描述**：`main()` 先 `await AppInitializer.initialize()` 才 `runApp`，其中依序等待 FCM 權限對話框、FCM `getToken()`、bootstrap 路線同步（HTTP，timeout 20s）與 JSON 解析。
- **重現條件**：飛航模式或弱網路冷啟動；Android 13+ 首次安裝時通知權限對話框出現在原生 Splash 上，使用者未回應前畫面不會進入 Flutter。
- **發生位置**：`lib/main.dart:72-198, 257-268`
- **根本原因**：非必要服務放在啟動關鍵路徑上。
- **修復方案**：只保留 `AppProvider.load`、`CityProvider.load`、`Firebase.initializeApp` 與錯誤處理在關鍵路徑；FCM、到站提醒、Token 預取、bootstrap 改為首幀後背景執行。
- **驗證方式**：profile build 冷啟動 `am start -W` TotalTime 與首幀時間前後比較（見報告 C 節）。

### B04 — GPS 定位縣市轉換錯誤，縣（County）一律變成 `Unknown city`
- **問題描述**：TDX `GeoLocating/District` 回傳英文代碼（例：`HsinchuCounty`、`ChanghuaCounty`、`NewTaipei`），但 `cityNameConverter` 只認得 `Hsinchu County`（含空白）等寫法。
- **重現條件**：在新竹縣（121.01, 24.83）實測 API 回傳 `{"City":"HsinchuCounty"}` → `cityNameConverter` 回傳 `Unknown city` → `CityProvider.setCity('Unknown city')`。
- **發生位置**：`lib/main.dart:440`、`lib/core/utils/convert.dart:6-60`
- **根本原因**：沒有以 TDX City 代碼為唯一識別的統一轉換表。
- **修復方案**：新增 `TaiwanCity` 統一城市目錄（中文名 ↔ TDX 代碼 ↔ AuthorityID），`cityNameConverter` 改用此目錄，並對無效城市安全回退。
- **驗證方式**：Unit test 覆蓋 22 縣市雙向轉換與 `HsinchuCounty` 等實際 API 值。

### B05 — YouBike 在新北市、新竹市、嘉義市、新竹縣查不到任何站點
- **問題描述**：`BikeProvider` 先 `cityNameConverter('新北市')` 得到 `New Taipei`，`convertCityCode` 找不到 `new taipei` 對應而回傳 `NEW TAIPEI` 作為 AuthorityID 查詢 → 0 筆。
- **發生位置**：`lib/features/youbike/state/bike_provider.dart:56`、`lib/core/utils/convert.dart:214`
- **根本原因**：同 B04，兩套轉換表不一致。
- **修復方案**：同 B04 統一目錄，並讓 `convertCityCode` 接受中文名與含空白英文名。
- **驗證方式**：Unit test `convertCityCode(cityNameConverter('新北市')) == 'NWT'`。

### B06 — 城市選擇不會保存，每次啟動都被重設（GPS 覆蓋使用者選擇）
- **問題描述**：`CityProvider` 僅存在記憶體，預設 `臺北市`；啟動後 GPS 定位直接覆蓋。公車、停車、充電頁各自維護城市狀態。
- **發生位置**：`lib/const/regular_class.dart:20-28`、`lib/main.dart:417-446`、`lib/features/bus/pages/bus_page.dart:794-802`
- **根本原因**：缺少持久化與單一城市來源。
- **修復方案**：`CityProvider` 加入 SharedPreferences 持久化、驗證與回退；GPS 只在使用者從未選擇城市時套用；公車頁切換城市同步回 `CityProvider`。

### B07 — Crashlytics 錯誤分級錯誤且漏收啟動期錯誤
- **問題描述**：`FlutterError.onError` 在 Firebase/FCM/Token 之後才註冊，啟動期錯誤不會上報；所有 Flutter framework error（含 RenderFlex overflow）皆以 **fatal** 上報；Debug 期間也會上報，污染正式數據；沒有 App 版本/城市/功能模組等 custom key 與 breadcrumb。
- **發生位置**：`lib/main.dart:141-182`
- **修復方案**：新增 `AppErrorHandler` 統一錯誤分類、去重、custom keys、breadcrumb；`runZonedGuarded` + `PlatformDispatcher.onError` + Isolate error listener；Debug 預設關閉收集。

### B22 — 附近站牌頁固定查詢「臺中市」（Phase 3 修復時新發現）
- **問題描述**：`nearby_stations_page.dart` 5 處寫死 `"Taichung"`（站牌群組、到站資訊、路線資料、加入收藏）。
- **重現條件**：在臺中以外的縣市開啟「附近站牌」→ 點選站牌 → 到站資訊為空或錯誤路線。
- **發生位置**：`lib/features/nearby_stations/pages/nearby_stations_page.dart:184, 1670, 1959, 2090, 2095`
- **根本原因**：開發期間以臺中測試後未改回城市狀態。
- **修復方案**：改用 `CityProvider.tdxCode`（目前城市的 TDX 代碼）。
- **驗證方式**：`grep '"Taichung"'` 為 0；實機切換城市後查看附近站牌。

## P2

### B08 — 公車歷史動態 `$top` 參數無限累加
- **問題描述**：全域變數 `sum` 在 `getBusStopOfRoute` 每次查詢都累加且從不歸零，`BusDetailPage` 用它當歷史 API 的 `$top`，查看越多路線，請求筆數越大。
- **發生位置**：`lib/database/get_data.dart:17, 334`、`lib/features/bus/pages/bus_time_page.dart:2223`
- **修復方案**：每次查詢路線前將 `sum` 歸零。

### B09 — 站牌到站查詢錯誤被吞掉，UI 顯示「無資料」而非錯誤
- **發生位置**：`lib/features/bus/data/get_station_info.dart:61-64`（`catch` 後回傳 `[]`），URL 另含多餘的 `$t` 參數。
- **修復方案**：移除 `$t`；錯誤改為 rethrow 由上層顯示錯誤/重試。

### B10 — `use_build_context_synchronously` 55 處
- **風險**：非同步後使用已卸載的 `BuildContext` 可能拋出 `Looking up a deactivated widget's ancestor is unsafe`。
- **位置**：`route_planning_page.dart`、`commute_page.dart`、`nearby_stations_page.dart`、`settings_page.dart` 等。
- **狀態**：本次優先修正啟動路徑與新功能；其餘列入後續清單（不影響 Beta 阻斷）。

### B11 — 首頁底部導覽 `_pages` 清單在 `initState` 中建立後從未使用
- **位置**：`lib/main.dart:449, 464-469`，另 `_navIconController` 未 dispose（記憶體洩漏）。

### B12 — Release 簽章檔不存在時，連 Debug build 也會失敗
- **位置**：`android/app/build.gradle`（`throw GradleException("Missing android/key.properties…")` 位於 `android {}` 評估階段）
- **影響**：CI 無法在沒有簽章機密的情況下執行 `assembleDebug`。
- **修復方案**：只在 release 任務需要時檢查；debug 不受影響。正式簽章設定不變。

### B13 — `AppPerformance.measure` 在 Trace 啟動失敗時會讓業務邏輯一起失敗
- **位置**：`lib/firebase/performance_service.dart`
- **修復方案**：Trace 失敗時降級為直接執行 action。

### B14 — Firebase Performance Android Gradle plugin 未套用（經評估：不需修改）
- **評估**：`firebase_performance` Flutter plugin 的自訂 Trace 與 SDK 內建 `_app_start` 不需要 Gradle plugin；Gradle plugin 只負責替 Java/Kotlin 的 OkHttp/HttpURLConnection 自動插樁，而 App 的 API 由 Dart `http` 發出，不會被插樁。
- **結論**：維持現狀，改以自訂 Trace（`bus_schedule_api`、`app_startup`）量測。

### B15 — 每日班表 API 的 RouteName 路徑參數為「包含」比對
- **問題描述**：實測 `DailyStopTimeTable/City/Taoyuan/1` 回傳 `16`、`T102` 等路線；`Kaohsiung/紅3` 回傳 `紅35`、`紅31` 等 19 筆。
- **修復方案**：新功能一律加上 `$filter=RouteID eq '{id}'`，避免顯示其他路線班表。

## P3

| ID | 問題 | 位置 | 處理 |
|---|---|---|---|
| B16 | `logging`、`path`、`collection` 未列在 pubspec 直接相依 | `lib/main.dart:61` 等 | 加入 pubspec |
| B17 | 正式路由仍註冊測試頁 `AppRoutes.test` | `lib/main.dart:349` | 僅 Debug 註冊 |
| B18 | `TokenManager` 假設 Token 1 小時過期，未使用伺服器回傳期限 | `lib/database/token_manager.dart` | 記錄，不影響功能 |
| B19 | 302 處 deprecated API（`withOpacity`、`SvgPicture.color` 等） | 多檔 | 列入技術債 |
| B20 | 220 處寫死 `Colors.white/black` | `speedometer.dart`、`commute_page.dart` 等 | 深色模式 Phase 修正主要頁面 |
| B21 | Splash 強制最短 1100 ms | `lib/features/startup/state/startup_provider.dart:24` | 縮短並以實測比較 |
| B23 | release/profile 會把 FCM Token（裝置識別碼）印到 logcat | `lib/firebase/fcm.dart:116` | 只在 Debug 輸出 |

### B24 — 正式版「我的」頁顯示推播測試功能「觸發通知」（P2，實機測試時發現）
- **位置**：`lib/pages.dart:240-247`
- **影響**：Beta/正式使用者可觸發測試推播；違反「測試功能不得出現在正式介面」。
- **修復**：以 `AppDiagnostics.enabled`（Debug 或 `QA_DIAGNOSTICS=true`）包住。

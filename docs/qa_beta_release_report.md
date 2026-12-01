# 台灣通 QA / Beta 發布報告

- 日期：2026-11-19
- 分支：`qa/beta-release`（基準 `6334698` + 使用者原有未提交修改）；**未 commit、未 push**
- 版本：1.1.0+22 → **1.1.1+23**
- 驗證環境：Windows 11 / Flutter 3.38.5 / Dart 3.10.4 / AGP 8.9.3 / Gradle 8.11.1 / Kotlin 2.2.20 / JDK 17；實機 Xiaomi MI 9（Android 11）
- 詳細 Bug 清單：[`docs/qa_bug_list.md`](qa_bug_list.md)

---

## A. Bug 分析

共 **24 個**：P0 ×2、P1 ×6、P2 ×9、P3 ×7。

| ID | 級 | 問題 | 根本原因 | 修改檔案 | 結果 |
|---|---|---|---|---|---|
| B01 | P0 | MySQL 帳密、API key 編進 APK | App 直連 DB，dart-define 非加密；release `libapp.so` 實測可找到 DB host | — | **未修復**，需後端/帳號輪替（見 F） |
| B02 | P0 | 建置機磁碟/記憶體不足，build 失敗 | Gradle `HeapDumpOnOutOfMemoryError` 留下 1.7 GB hprof；系統 commit 記憶體僅剩 ~3 GB | `android/gradle.properties` | 已修（移除旗標、降低 heap、Kotlin in-process）；經同意刪除 hprof、停掉閒置 daemon |
| B03 | P1 | 啟動前等待 FCM 權限、Token、bootstrap（20s timeout） | 非必要工作放在 `runApp` 前 | `lib/main.dart`、`startup_provider.dart` | 已修，見 C 節數據 |
| B04 | P1 | GPS 縣市 → `Unknown city` | TDX 回 `HsinchuCounty`，轉換表不認得 | `lib/core/city/taiwan_city.dart`（新）、`convert.dart`、`main.dart` | 已修，unit test |
| B05 | P1 | YouBike 新北/新竹/嘉義查無站點 | `New Taipei` → AuthorityID `NEW TAIPEI` | `convert.dart` | 已修，22 縣市全數測試 |
| B06 | P1 | 城市不保存、GPS 覆蓋使用者選擇 | 無持久化、多處各自維護城市 | `regular_class.dart`、`main.dart`、`bus_page.dart` | 已修，unit + 整合 + 實機（升級後保留） |
| B07 | P1 | Crashlytics 漏收啟動錯誤、UI 錯誤全算 fatal、Debug 污染資料 | handler 註冊太晚、無分類 | `lib/core/error/app_error_handler.dart`（新）、`crashlytics_reporter.dart`（新） | 已修，實機驗證上報 |
| B22 | P1 | 附近站牌 5 處寫死 `Taichung` | 開發時測試值未移除 | `nearby_stations_page.dart` | 已修 |
| B08 | P2 | 歷史動態 `$top` 無限累加 | 全域 `sum` 不歸零 | `get_data.dart` | 已修 |
| B09 | P2 | 站牌 ETA 錯誤被吞成「無資料」 | `catch` 回傳 `[]`、多餘 `$t` | `get_station_info.dart` | 已修（部分失敗保留成功資料，全失敗才拋錯） |
| B10 | P2 | `use_build_context_synchronously` 55 處 | 非同步後使用 context | 多檔 | **未處理**（列技術債） |
| B11 | P2 | `_pages` 未使用、AnimationController 未 dispose | — | `main.dart` | 已修 |
| B12 | P2 | 無 `key.properties` 時 debug 也無法建置 | 檢查放在設定階段 | `android/app/build.gradle` | 已修；release 仍強制正式簽章 |
| B13 | P2 | `AppPerformance.measure` 失敗會連帶業務失敗 | Trace 例外未隔離 | `performance_service.dart` | 已修，unit test |
| B14 | P2 | Perf Gradle plugin 未套用 | — | — | 評估後不需修改（Dart http 不會被插樁） |
| B15 | P2 | 班表 RouteName 路徑為模糊比對 | TDX 行為 | 班表 data source | 已處理（`$filter=RouteID`） |
| B24 | P2 | 正式版顯示「觸發通知」測試功能 | 未以建置模式區隔 | `pages.dart` | 已修 |
| B16 | P3 | `logging/path/collection` 未宣告 | 依賴傳遞相依 | `pubspec.yaml` | 已修 |
| B17 | P3 | 測試路由在正式版註冊 | — | `main.dart` | 已修 |
| B18 | P3 | Token 假設 1 小時過期 | — | — | 未改（不影響功能） |
| B19 | P3 | 302 處 deprecated API | — | — | 未處理 |
| B20 | P3 | 220 處寫死 `Colors.white/black` | — | `bus_time_page.dart`（部分） | 部分修正 |
| B21 | P3 | Splash 強制 1100 ms | — | `startup_provider.dart` | 改 450 ms |
| B23 | P3 | release 把 FCM Token 印到 logcat | — | `fcm.dart` | 已修，實機確認不再輸出 |

## B. 自動化測試

| 項目 | 指令 | 結果 |
|---|---|---|
| 相依 | `flutter pub get` | ✅ |
| 格式 | `dart format --output=none --set-exit-if-changed .` | ❌ 既有程式 124/242 檔未格式化（基準為 136 檔）；**本次新增檔案全數通過**。CI 改為只檢查變更檔，避免一次性大量格式差異 |
| 靜態分析 | `flutter analyze` | ✅ 0 error（850 → 837 issues；warning 74 → 74、`depend_on_referenced_packages` 6 → 0） |
| Unit + Widget | `flutter test` | ✅ **82/82**（基準 24/24；新增 58） |
| Integration（實機 MI 9） | `flutter test integration_test -d f4d57688` | ✅ **2/2** |
| Android Debug Build | 整合測試時建置 | ✅ |
| Android Profile Build | `flutter build apk --profile` | ✅ |
| Android Release Build | `flutter build apk --release` | ✅（第 1 次因 `GeneratedPluginRegistrant` 仍含 integration_test 失敗、第 2 次因 Crashlytics mapping 上傳 HTTP 503 失敗，重試成功；見 F 注意事項） |

測試分佈（82 項）：
- Unit 約 68：城市目錄/轉換/CityProvider 持久化（14）、AppErrorHandler 分類/去敏/去重/AppPerformance（11）、班表 Model 與真實 TDX fixture（8）、班表 Repository 快取 TTL/去重/失敗保留/空回應/損壞快取/不支援城市（12）、班表 Provider（4）、主題與既有測試。
- Widget 約 14：班表頁 載入/成功/不支援/空/離線重試/深淺色 × 2 倍字級 × 360dp/英文、狀態元件、導覽、公車列表、轉乘格。
- Integration 2：全新安裝 → 導覽 → 選城市（保存驗證）→ 公車搜尋 300 → 真實 API 班表 → 深色模式（即時+保存）→ 重新讀取持久化狀態；離線/API 失敗不崩潰並可重試。

覆蓋率（`flutter test --coverage`，僅計測試載入的 61 個檔案）：19.7%；新功能 `bus_daily_timetable` 95%、`bus_schedule_repository` 95%、`bus_schedule_provider` 87%、`bus_schedule_page` 82%、`taiwan_city` 87%、`app_error_handler` 78%。全專案（214 檔）覆蓋率更低，未全面量測。

可重複執行：
- 本機：`scripts/qa_check.ps1`（`-Build`、`-Device <id>` 選項），報告輸出到 `build/qa_reports/<時間>/`。
- CI：`.github/workflows/flutter_ci.yml`（Push/PR：分析 → 測試 → Debug/Release 建置；測試失敗不建置；上傳 log；不 commit/push；release 需設定 secrets，缺少時自動略過）。

## C. 效能分析

量測方式：MI 9 實機、arm64 profile build、`am start -W -S` 冷啟動各 7 次取中位數；Dart 端以 `main()` 為 0 記錄。修改前 APK 由同一份原始碼快照建置，只額外加入相同的計時輸出。原始資料：`docs/qa_evidence/startup_profile_*.json`。

| 指標 | 修改前 | 修改後 | 改善 |
|---|---|---|---|
| App 啟動（`am start` TotalTime） | 2439 ms | 1645 ms | −33% |
| Flutter 首幀 | 1244 ms | 214 ms | −83% |
| 首頁首次顯示 | 2404 ms | 704 ms | −71% |
| 首頁可互動（定位/城市完成） | 3585 ms | 1866 ms | −48% |
| 記憶體 PSS（啟動後中位數） | 699 MB | 699 MB | 持平 |

Release 版（升級後實機一次）：首幀 77 ms、首頁 561 ms、可互動 1463 ms。

| API / 解析 | 數據 |
|---|---|
| Firebase 初始化 | 180–224 ms（仍在關鍵路徑） |
| bootstrap（路線同步） | 0.8–2.7 s（已移出關鍵路徑；首次安裝 5.7 s） |
| TDX DailyStopTimeTable | 臺中 300：17 KB／179 ms；桃園 1：790 KB／352 ms；高雄 紅3（未過濾）1.1 MB／391 ms |
| 班表 JSON 解析（桌機 JIT） | 17 KB 1.7 ms；790 KB 20.8 ms；1.1 MB 27.2 ms → 超過 32 KB 改在背景 isolate |

主要瓶頸與結論：
1. 舊流程首幀前等待 Firebase + FCM + Token + bootstrap；改為首幀後背景執行。
2. 剩餘關鍵路徑主要是 Firebase 初始化（約 200 ms）與 Google Map 首次繪製。
3. PSS 約 700 MB 偏高，主要來自 Google Map 與首頁同時建立的頁面；建議後續以 DevTools memory profiler 分析（本次未處理）。
4. 慢速網路：未做網路節流實測（不更動裝置系統設定）；改善後 bootstrap/FCM/Token 不再阻塞首頁，弱網路不會再出現 20 秒白畫面。

## D. 功能修改

- **上次城市記憶**：`CityProvider`（SharedPreferences `last_city`）統一管理；無效/損壞值回退預設並清除；GPS 只在使用者未選過城市時套用且不保存；公車頁切換同步回全域；附近站牌改用目前城市。實機升級後城市保留（臺中市）。
- **啟動動畫**：原生 Splash 背景與 Flutter Splash 色彩一致（淺 `#F3F8FF`／深 `#071A36`，含 Android 12+ 與舊版），Flutter Splash 最短 450 ms。
- **深色模式**：Light/Dark/System 三模式既有實作保留並加上 Analytics；深色背景改 OLED 近黑 `#0B0B0D`，卡片/Dialog/BottomSheet 逐層提亮（測試驗證階層與 WCAG 對比）；公車「下一班資訊」與「歷史動態」頁改用主題色。**其餘 200+ 處寫死顏色未全面處理**。
- **公車班表**：路線頁「⋮ → 班表」。依官方 OAS 實作，城市/路線取自使用者選擇，不寫死臺中 300；不支援城市明確提示；顯示方向、站牌、首末班、班次數、下一班、適用日期與更新時間；頁首固定標示「非即時預估」；適用日期非今天時警示（實測臺中資料為前一天、高雄為 3 個月前）。文件：[`docs/tdx_bus_daily_stop_timetable_analysis.md`](tdx_bus_daily_stop_timetable_analysis.md)。實機截圖：`docs/qa_evidence/bus_schedule_release_dark.png`。
- **Firebase 錯誤監控**：`AppErrorHandler` + `CrashlyticsErrorReporter`、`AppAnalytics` 事件集中管理、`AppPerformance` 自訂 Trace、Debug/QA 專用診斷頁。
- **後台監控**：後端不在本 repo，提出最小可行方案 [`docs/backend_monitoring_mvp.md`](backend_monitoring_mvp.md)，**未實作**。

## E. Firebase 狀態

| 服務 | 設定 | 實際驗證 | 備註 |
|---|---|---|---|
| Crashlytics | ✅ 已整合（Gradle plugin 2.8.1、SDK 20.0.6） | ✅ 裝置端：非致命、FlutterError(fatal)、原生測試 Crash 皆 `successfully enqueued to DataTransport`（`docs/qa_evidence/crashlytics_device_log.txt`）。⚠️ Console 顯示需人工確認（內建瀏覽器未登入 Google） | custom keys：app_version、build_number、build_mode、city、feature、error_category；breadcrumb；1 分鐘去重；去除 Token/URL 查詢字串/Email。Debug 預設不收集 |
| Analytics | ✅ SDK 已整合 | ⚠️ 事件已埋點但未在 DebugView 驗證 | 事件：app_open、city_changed、bus_route_search、bus_stop_view、bus_schedule_view、transit_route_search、navigation_start、theme_changed、api_error、app_feature_error（+ 既有事件）。不含個資、座標、URL |
| Performance | ✅ SDK 已整合 | ⚠️ Trace 建立程式已測試，Console 未確認 | `app_startup`（含 first_frame/home_visible/home_interactive 等 metric）、`bus_schedule_api` |
| App Distribution | CLI 已登入、App 已註冊 | ❌ **未發布**（依您的指示） | 測試群組需在 Console 建立 |
| Test Lab | 未設定 | ❌ | Spark 方案有每日免費額度；超出需 Blaze |
| Remote Config | 未使用 | — | 建議未來用於班表功能開關 |

費用/設定區分：Crashlytics、Analytics、Performance、App Distribution、Remote Config 為免費；Analytics 需在專案啟用 Google Analytics（Crashlytics breadcrumb 與 Performance 部分功能依賴）；Test Lab 有免費額度，超出需 Blaze 方案付費。

## F. Beta 發布狀態

| 項目 | 結果 |
|---|---|
| APK 路徑 | `build/app/outputs/flutter-apk/app-release.apk`（備份：`.tmp_work/qa2/apk/taiwanpass-1.1.1+23-release.apk`） |
| APK 大小 | 83.9 MB（87,968,082 bytes） |
| SHA-256 | `4c53b9132b7c0de5569fcf5dda0207f6ffa553be5803d3f24e8412e9cfe188a4` |
| Package / Version | `com.rsmn574.app`／1.1.1 (23) |
| 簽章 | 正式金鑰 `CN=Nick Chao`，SHA-256 `a00beeda…6d46`，與既有 release 相同 |
| Debug 洩漏檢查 | 非 debuggable；QA 診斷頁與測試通知在 release 中被移除（`libapp.so` 無相關字串） |
| 安裝測試 | ✅ 經您同意先解除安裝 debug 版 → 安裝 1.1.0 (22) release → **覆蓋安裝 1.1.1 (23)**：`firstInstallTime` 保留、導覽完成狀態保留、本機路線快取 ETag 保留（bootstrap 回 304）、正常啟動並可開啟班表 |
| App Distribution | ❌ 未發布（依指示） |

> 注意：上面這個 APK 建置於 B24/B23 修正之後；之後只做了 `convert.dart` 的純格式還原（邏輯不變）。正式發布前建議用 `scripts/qa_check.ps1 -Build` 重建一次。

### 尚需人工處理

1. **B01 安全問題（發布前強烈建議）**：DB 帳號改唯讀並限制來源、輪替密碼與 `secure_storage.dart` 中的 API key；規劃後端 API 取代 App 直連 MySQL。
2. **App Distribution 發布**（確認後執行）：
   ```
   firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk --app 1:373390971154:android:078a101437356abd51e3cb --groups "<群組別名>" --release-notes-file docs/beta_release_notes.md
   ```
3. 在 Firebase Console 確認 Crashlytics 已出現 `QA non-fatal test`、`QA FlutterError test`、`FirebaseCrashlyticsTestCrash`（2026-11-19 20:05–20:07），並確認 Analytics DebugView／Performance Trace。
4. Google Maps API key（Manifest）請在 Cloud Console 限制為 `com.rsmn574.app` + 簽章 SHA-1。
5. CI：在 GitHub 設定 `ANDROID_KEYSTORE_BASE64`、`ANDROID_KEY_PROPERTIES`、`DART_DEFINES_JSON`、`GOOGLE_SERVICES_JSON` secrets。
6. 已知建置注意事項：剛跑完 integration test 後的第一次 release build 可能因 `GeneratedPluginRegistrant.java` 仍含 `integration_test` 而失敗，重跑即會以 release 模式重新產生；Crashlytics mapping 上傳遇 503 時重試即可。
7. 清理（未自動執行）：`.tmp_work/qa2/`（量測腳本、APK、TDX 回應與暫存 Token）、`D:\qa_before_build\`（基準建置副本，約 2 GB）、`coverage/`（已加入 `.gitignore`）、`build/`。
8. 未完成項目：B10（55 處 context 跨 async）、全面深色模式色彩、deprecated API、設定頁「開發者設定」項目實為無功能 TODO、記憶體 700 MB 分析、慢速網路實測。

### 本次對使用者環境的操作紀錄

- 經同意：停止閒置 Gradle/Kotlin daemon、刪除 `android/java_pid12080.hprof` 與 2 個 `hs_err_pid*.log`；測試手機解除安裝 debug 版（本機資料已清除）、暫時開啟 USB 保持喚醒（已還原）。
- 整合測試清除了 App 的 SharedPreferences（模擬全新安裝）；位置權限選擇「本次執行允許」；暫時開啟 Crashlytics debug log 屬性（已還原）。
- `build/app/outputs/flutter-apk/` 中 11/17 的舊 APK 已被新建置覆蓋（建置產物）；舊版 1.1.0 (22) 已由原始碼快照重建於 `.tmp_work/qa2/apk/`。

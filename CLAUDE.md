# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

台灣通（Taiwan Transit）：Flutter Android App，整合公車、捷運、臺鐵、高鐵、航空、YouBike、停車、路況、充電站、天氣。使用者以中文溝通，回覆請用中文。

## 指令

工具鏈：Flutter 3.38.5 / Dart 3.10.4（CI 固定此版本）、AGP 8.9.3、Kotlin 2.2.20、targetSdk 36（Android 15 強制 edge-to-edge）。

```powershell
flutter run --dart-define-from-file=dart_defines.json          # 後端／DB／Token／天氣金鑰皆由 dart-define 提供
flutter analyze                                                # CI 只讓 error 失敗；warning 目前 45 個為既有（2026-12-11）
flutter test                                                   # 全部主機測試（不連正式 API）
flutter test test/features/nearby_stations/nearby_metro_test.dart          # 單一檔案
flutter test test/audit/data_error_propagation_test.dart --plain-name "offline throws"  # 單一測試
flutter test integration_test/app_scenarios_test.dart -d f4d57688           # 實機整合情境（MI 9，需先解鎖）
flutter test integration_test/live_data_probe_test.dart -d f4d57688 --dart-define-from-file=dart_defines.json --dart-define=LIVE_PROBE=true   # 實機正式資料探針
powershell -ExecutionPolicy Bypass -File scripts\qa_check.ps1 [-Online] [-Build] [-Device f4d57688] [-FailFast]   # 上架前檢查，報告在 build\qa_reports\<時間>
eport.md
python scripts/design_system_gate.py [--update-baseline]      # 硬編碼顏色／字級／動畫棘輪（只能減少）
python scripts/release_audit.py [--online]                    # 機密、ARB、Manifest、地圖 SDK、22 縣市公車探測
./scripts/run_interactive_tests.ps1 [-Device f4d57688]         # 互動元件盤點 → 爬蟲 → 合併報告
```

- CI（`.github/workflows/flutter_ci.yml`）只對**本次變更的** Dart 檔做 `dart format` 檢查；不要整檔或全專案 format 既有檔案（會產生大量無關差異）。
- `dart_defines.json` 含正式憑證：不可印出內容、不可 commit。App 只讀 `SERVICE_URL`、天氣與 Places 金鑰（`AppConfig`）；不再有 TDX Token 或 Token 服務金鑰。

## 必守規則（歷史事故）

- **l10n**：`pubspec.yaml` 有 `flutter: generate: true`，`pub get/add`、`run`、`build` 都會由 ARB 重產 `lib/l10n/app_localizations*.dart`。
  - **絕對不要執行** `test/extract_i18n.dart`、`test/replace_with_l10n.dart`（會以重編號的 `text_N` 整份覆寫 `app_zh.arb`）。
  - 執行 pub get/add 前先確認 `app_zh.arb` 與 `app_en.arb` 的 key 數一致，不一致就停下來問使用者。
  - 新增字串一律用 `python scripts/l10n_merge.py batch.json`（同時寫入 zh 範本與 en，同 key 不同內容會報錯）。程式內用 `context.l10n.xxx`（`core/localization/l10n.dart`）。
- **Git**：不直接改 master（目前工作分支 `feature/i18n-design-system`）、不自動 commit/push、不 `reset --hard`/`clean`、不刪分支或 worktree；遇到不明的既有修改先辨識歸屬。
- **建置機資源很少**（C 槽常 < 6 GB、可用記憶體約 3 GB）：一次只跑一個 Gradle build；大型副本放 D 槽。
- **實機 MI 9（`f4d57688`）**有指紋鎖：鎖屏時 App 無法繪製、整合測試會卡住。請使用者解鎖，不要代按系統權限對話框。量測時用 `adb shell svc power stayon usb`，結束後改回 `false`。
- **報告延續**：每一批優化完成後，在 `docs/reports/architecture_optimization_roadmap.md` 追加「第 N 批」表格（項目／狀態／內容／證據），不要另開新的總報告。證據放 `docs/qa_evidence/<主題>_<日期>/`。
- 不可宣稱未執行的測試已通過；需要 Firebase Console、TDX 權限、實機或外部服務才能驗證的項目，要標示「待外部驗證」。

## 架構

### 目錄與分層

`lib/features/<feature>/data/{model,services,repositories,state,pages,widgets}` 是 feature-first 的 Extended MVVM：

- **Service**：呼叫 API 或資料庫。
- **Repository**：對外的資料入口。
- **state/**：`ChangeNotifier` 的 Provider／ViewModel。
- **pages、widgets**：畫面。

`lib/core/` 放跨 feature 的基礎設施。設計 Token 在 `lib/design_system/foundations/`（共用元件在 `lib/design_system/components/`，新程式 import `design_system/design_system.dart`）；`lib/const/` 同名檔只是轉出的相容層：

- `app_design_tokens.dart`：`AppSpacing`、`AppRadius`、`AppSizes`、`AppMotion`、`AppTypography`；
- `app_colors.dart`：`context.appColors`；
- `transit_brand_colors.dart`：交通品牌色。品牌色當文字色時，要用 `TransitBrandColors.readableOn`。

### DI 與啟動

- 所有 Provider 集中在 `lib/main.dart` 的 `ProviderSetup.getProviders`。`ChangeNotifierProvider` 預設**延遲建立**：`create: (_) => X()..load()` 只會在第一次被讀取時執行，不會在啟動時執行。`test/audit/startup_requests_test.dart` 鎖定了啟動時的請求數。
- App Check 在首頁可互動之後才啟動（`StartupMetrics.homeInteractive`）。

### 資料來源（兩種）

1. **TDX**：`database/tdx_api_client.dart`（`getRaw`／`get`）。呼叫端照舊傳 TDX 網址，client 改寫成後端代理 `{SERVICE_URL}/api/tdx/{basic|advanced|historical}/...`（查詢字串原樣保留），**不帶 Authorization**；Token、快取（依資料類型 TTL：即時 20 秒、時刻表 10 分、靜態 6 小時…）與請求合併都在後端（server `services/tdxProxyService.js`、`routes/tdx.js`）。`TokenManager` 已移除，不要再讓 App 持有 TDX Token。新增 TDX 路徑若不在後端白名單／TTL 規則內，要同步改後端。
   - 臺鐵／高鐵車站：`BootstrapService` 啟動時以 ETag 下載 `/api/rail/{tra|hsr}/stations` 存進 SQLite（`database/rail_station_store.dart`，表 `rail_station`）；`fetchTraStationRows()`、`ThsrStationService.fetchStations()` 讀本地，本地沒有資料才即時下載（失敗拋出）。
2. **後端**（`AppConfig.serviceUrl`）：`/bootstrap`、`/api/metro/v2/*`、`/api/airports`、`/api/train`、`/api/predict`，以及取代 MySQL 直連的唯讀端點 `/api/bus/*`、`/api/rail/*`、`/api/bike/stations`、`/api/parking/offstreet`、`/api/ev/*`。

- **App 不直連 MySQL**（2026-12-01 第二期完成，已移除 `mysql_client`／`mysql1`／`DATABASE_*`）。不要再加回資料庫連線；需要新的資料庫查詢時，先在後端（另一個資料夾 `C:\Users\趙瑋凱\Documents\server`，Node/Express，**不是本 repo**，規格見該處 `docs/phase1_mysql_endpoints.md`）新增參數化端點。
- 資料庫類端點一律經 `core/network/backend_client.dart` 的 `BackendClient`：失敗拋 `BackendException`，`getJsonOrNull`／`getRowOrNull` 把 404 當查無資料。
- 後端 mysql2 會把 JSON 欄位解析成物件、int 回數字；`BackendClient.legacyRow` 轉回 `mysql_client` 的全字串形狀，讓既有 `json.decode(row['X'])` 解析不用改（過渡層）。新程式可直接讀 `getJson` 的物件。
- 測試 fixtures（`test/interaction/support/fixtures.dart`）的後端規則要用 mysql2 形狀（JSON 欄位是物件；`HSR_Station` 名稱／座標是字串）。

### 城市

- `core/city/taiwan_city.dart` 的 `TaiwanCity` 是城市的**單一來源**，包含 `tdxCityName`（例如 `Taichung`）、`cityCode`（`TXG`）、`supporting(CityTransportType)` 與顯示順序。
- TDX 和後端用 `tdxCityName`；MySQL 和 YouBike `AuthorityID` 用 `cityCode`（經 `convertCityCode`）。不要另外寫城市對照表。

### 錯誤處理（統一規範）

- **失敗必須拋出，不可回傳 `[]`、`null` 或空 Map**，否則 UI 會誤判成「沒有資料」。
  - 這是稽核中最常見的 bug（B2、B3、B19），由 `test/audit/data_error_propagation_test.dart` 守住。
  - 「查無資料」和「載入失敗」必須能區分。
- 錯誤會轉換成 `AppException`／`ErrorCode`（`core/error/`）。
- 畫面一律用 `AppErrorView(error:, onRetry:, compact:)` 顯示；文字由 `ErrorMapper.message` 產生。不可把原始例外或 Token 顯示在畫面上。
- 非致命錯誤用 `AppErrorHandler.recordNonFatal`，它會先經過 `sanitize`。
- 只攔截 `Exception`，不攔截 `Error`。

### 狀態、快取、生命週期

- `core/state/load_state.dart` 的 `LoadState<T>`／`ViewState` 支援 initial、loading、success、empty、error。錯誤時可以保留上次成功的資料（`LoadState.error(previous)`）。
- `RequestCache`（`core/network`）和 `TtlFutureCache` 會合併同時發出的請求，而且**不快取失敗結果**。
- 定時刷新和 GPS 必須跟著生命週期暫停：
  - 實作 `LifecycleAware` 並註冊到 `LifecycleCoordinator`；
  - 或使用 `PeriodicRefresher`，背景時暫停，回前景超過 `staleAfter` 就立即更新。

### 地圖（台灣通地圖 SDK）

- 一律用 `taiwantong_maps`（`packages/taiwantong_maps`，自 `Documents/bus-planner/flutter/taiwantong_maps` 同步；修改要回寫上游）。**不要再加回 `google_maps_flutter` 或 Maps API 金鑰**（`release_audit.py`、`design_system_gate.py` 會擋）。
- 畫面只用 `core/widgets/map/app_map_view.dart` 的 `AppMapView`（或舊包裝 `core/widgets/map.dart` 的 `map`）：負責深淺色、目前位置藍點（由 `LocationProvider` 呼叫 `setMyLocation`）、地圖頁載入失敗的 `AppErrorView`、外部連結、Marker 聚合（`clusteredMarkers`，取代 ClusterManager）。
- 地圖頁是 WebView 載入 `{AppConfig.mapServerUrl}/sdk/v1/embed.html`（預設 `SERVICE_URL/bus-planner`，可用 `MAP_SERVER_URL` 覆寫）。主機測試用 `test/interaction/support/fake_map_platform.dart` 模擬地圖頁。
- SDK 不支援：地圖 padding、Marker rotation／anchor 比例、衛星圖；自訂圖示用 `BitmapDescriptor.bytes`（可給像素 anchor）。

### UI 慣例

- 頂部列一律用 `core/widgets/app_custom_bar.dart` 的 `AppCustomBar`／`AppCustomSliverBar`；返回鍵只在可以返回時才顯示。不要直接用 `AppBar`。
- 開啟外部連結用 `core/utils/external_link.dart` 的 `openExternalLink`：它會處理 `PlatformException`，失敗時也會提示。
- 附近站點頁第一頁的公車、捷運、火車列表，共用 `features/nearby_stations/data/widgets/nearby_station_card.dart` 的 `NearbyStationCard`。

## 測試基礎設施

- `test/helpers/test_app.dart`：`buildTestApp`，含主題、語系與 l10n。
- `test/interaction/support/`：測試共用的模擬環境。
  - `app_harness.dart`：與 `main()` 相同的 Provider 組合，但不初始化 Firebase。
  - `network_isolation.dart`、`fixture_http_client.dart`：HTTP 由 `fixtures.dart` 的規則回應，MySQL socket 一律阻擋。可用 `NetworkLog.offline`／`serverError` 模擬離線和 500。
  - `platform_fakes.dart`：攔截所有外掛與 pigeon 通道，並用 `PlatformLog` 記錄。實機上的 url_launcher 走 pigeon 通道，與主機不同。
  - `scenarios.dart`：整合情境，主機（`test/integration_scenarios_test.dart`）與實機（`integration_test/app_scenarios_test.dart`）共用。
- 互動元件清單由 `tool/interactive_scanner`（analyzer AST）產生，見 `docs/testing/interactive_ui_testing.md`。改了互動元件後，重跑掃描，`test/interaction/generated/inventory_index.g.dart` 才會更新。
- `test/responsive/responsive_sweep_test.dart` 以多種尺寸、文字縮放和語系掃描主要頁面，有任何 overflow 或執行期錯誤就失敗。

## 本機可用的 Skill

來源有三處：
- `C:\Users\趙瑋凱\.agents\skills`：dart、flutter、android 開頭的 skill；
- 外掛 skill：`dart-flutter:*`、`flutter:*`、`superpowers:*`、`ui-design-review:*`、`mobile-release-check:*` 等；
- `C:\Users\趙瑋凱\.claude\skills`：`ui-ux-pro-max`、Android 原生類。

依任務挑選：

| 任務 | Skill |
|---|---|
| 除錯、根因分析 | `superpowers:systematic-debugging`、`mattpocock-skills:diagnosing-bugs`、`engineering:debug`、`dart-fix-runtime-errors` |
| 宣稱完成前驗證 | `superpowers:verification-before-completion`（配合上方「不可宣稱未執行的測試已通過」） |
| 靜態分析、lint | `dart-run-static-analysis`、`flutter:lint-and-style-config`（只參考規則說明；本專案用 `flutter_lints`，不要換成 very_good_analysis） |
| 非同步安全 | `flutter:async-safety`：`mounted` 檢查、`unawaited`、Timer 和 Subscription 的釋放，對應 `flutter analyze` 目前 27 處（2026-12-11 稽核後） `use_build_context_synchronously` |
| 錯誤與載入狀態 UI | `flutter:ui-states-and-feedback`（對照 `LoadState`、`AppErrorView`） |
| 寫測試 | `dart-add-unit-test`、`flutter-add-widget-test`、`flutter-add-integration-test`、`flutter:testing-strategy`、`superpowers:test-driven-development`。`dart-generate-test-mocks` 只參考注入方式：本專案用手寫 fake 與 fixtures，不加 mockito |
| Golden、無障礙測試 | `flutter:widget-golden-and-a11y-testing`（`test/goldens/` 已存在） |
| 覆蓋率 | `dart-collect-coverage` |
| 架構、分層 | `flutter-apply-architecture-best-practices` |
| Widget 拆分 | `flutter:widget-composition`：拆解 `nearby_stations_page.dart`、`train_page.dart` 等超大檔 |
| 版面、overflow、響應式 | `flutter-fix-layout-issues`、`flutter-build-responsive-layout`、`flutter:adaptive-layout` |
| 效能 | `flutter:flutter-performance`（`select`、`const`、`compute`、圖片解碼尺寸）、`android-profiler`、`anr-audit-and-fix` |
| 啟動流程 | `flutter:app-startup-and-bootstrap`：只參考 `FlutterError.onError`、`PlatformDispatcher.onError` 的順序與首幀，DI 仍用 `ProviderSetup` |
| HTTP、JSON、原生介面 | `flutter-use-http-package`、`flutter-implement-json-serialization`、`flutter:service-boundary-and-native` |
| 表單與輸入 | `flutter:forms-and-input`（登入、註冊、搜尋框、車次輸入） |
| 通知、到站提醒 | `flutter:local-notifications-scheduler`（`arrival_reminder_task.dart`） |
| 匯出、備份 | `flutter:data-export-and-restore` |
| Dart 語法 | `dart-use-pattern-matching`、`flutter:dart3-idioms-and-coding-standards` |
| 命名、文件 | `flutter:naming-conventions`、`flutter:dartdoc-conventions`、`dart-write-documentation` |
| l10n | `flutter-setup-localization`、`flutter:i18n-rtl-l10n`（仍須遵守上方 l10n 規則：用 `l10n_merge.py`，不要動 `l10n.yaml` 的範本設定） |
| 設計系統、Token | `flutter:design-system-structure`（對照 `lib/design_system/foundations/` 的 Token 與 `AppColors`） |
| UI 美化、設計審查 | `ui-ux-pro-max`、`ui-design-review:review`、`ui-design-review:polish`、`ui-design-review:compare`、`design:design-critique` |
| 文案、無障礙 | `design:ux-copy`、`design:accessibility-review`、`flutter:accessibility-as-code` |
| 動畫、觸覺回饋 | `flutter:motion-and-haptics`（遵守 `AppMotion.of` 的減少動態設定） |
| 依賴管理 | `dart-resolve-package-conflicts`、`flutter:dependency-hygiene`（升級前先遵守 l10n 規則） |
| CI | `flutter:ci-pipeline-and-gates`（`.github/workflows/flutter_ci.yml`） |
| 發佈、上架 | `mobile-release-check:mobile-check`、`mobile-release-check:mobile-release`、`flutter:release-and-store-shipping`、`play-policy-insights`、`r8-analyzer`（`android/app/proguard-rules.pro`） |
| Android 安全 | `android-permissions-security`、`android-intent-security`、`claude-security:claude-security`（掃描漏洞，例如 MySQL 直連、金鑰） |
| 程式審查、精簡 | `code-review`、`simplify`、`security-review` |
| 規劃大型改動 | `superpowers:writing-plans`、`superpowers:brainstorming`、`engineering:architecture` |
| 報告圖表、PDF | `dataviz`、`anthropic-skills:pdf`（`docs/reports/`） |

**與本專案衝突、只參考原則的 skill**

以下 skill 預設使用 Riverpod、go_router、sealed `Result`、Drift 等，本專案都沒有採用。本專案用 Provider＋`ChangeNotifier`、Navigator、`AppException`／`ErrorCode`、sqflite。不要照搬它們的程式碼，也不要因此新增套件：

- `flutter:flutter-architecture`
- `flutter:state-management-riverpod`
- `flutter:scaffold-feature-module`
- `flutter:navigation-and-routing`、`flutter-setup-declarative-routing`
- `flutter:error-handling-typed-results`
- `flutter:persistence-drift`
- `flutter:project-structure-and-packages`

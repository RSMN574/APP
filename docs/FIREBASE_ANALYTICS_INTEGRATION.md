# Firebase Analytics 整合說明

日期：2026-12-11　分支：`feature/i18n-design-system`（未 commit）

沿用既有 Firebase 專案與設定（`android/app/google-services.json`、`firebase_options.dart` 未修改；沒有新建 Firebase 專案）。

## 1. 架構

```
lib/core/analytics/
├── analytics_service.dart     AnalyticsService（單一入口）、AnalyticsSink、FirebaseAnalyticsSink、AnalyticsRouteObserver
├── analytics_events.dart      AnalyticsEvents：事件名稱常數與登記表（all、errorEvents）
└── analytics_parameters.dart  AnalyticsParams：參數名稱、sanitize、code、cityCodeOf、bucket
```

- 呼叫端一律用 `AnalyticsService.instance.xxx`，不直接碰 `FirebaseAnalytics`。
- `AnalyticsSink` 是實際送出的後端：正式為 `FirebaseAnalyticsSink`（`Firebase.apps` 為空時 no-op），測試換成假實作。
- 舊的 `lib/firebase/analytics_service.dart`（`AppAnalytics`）已刪除，原有呼叫處全部改用新服務（`grep firebase/analytics_service` 無結果）。
- 錯誤事件不在各 Provider 各自送：`AppErrorHandler` 去重後透過 `onErrorRecorded` 通知 `AnalyticsService`，由它分類成 `network_error`／`api_error`（只有 HTTP 狀態碼 ≥400，ANA-01）／`data_load_failed`／`app_error`。結果碼等列舉值一律轉成 snake_case（`permissionDenied` → `permission_denied`，ANA-04）。這樣每個錯誤只在原本就會記錄 Crashlytics 非致命錯誤的地方產生一次事件，不會變成「每個 API 請求一個事件」。

## 2. 介面（規格對照）

| 規格方法 | 實作 |
|---|---|
| `initialize()` | 讀偏好設定、套用收集開關、掛上錯誤事件、檢查版本更新（`app_update`）。`main.dart` `initializeCritical` 在 Firebase 初始化後呼叫 |
| `logScreenView()` | 畫面代碼；只略過 1 秒內**連續**重複的同一畫面（離開又回來仍會記錄，ANA-04）。`AnalyticsRouteObserver` 處理具名路由；未命名的 `PageRoute` 在第一幀後取頁面 Widget 型別名稱轉 snake_case（`BusTime` → `bus_time`，ANA-02），對話框不記錄；首頁底部分頁由 `main.dart` `_logTabScreen` 在點擊導覽列／外部切換時只記錄目的分頁（ANA-03） |
| `logEvent()` | 名稱必須在 `AnalyticsEvents.all`；參數經 `sanitize`；去重／節流 |
| `logFeatureUsage()` | `feature_used` |
| `logSearch()` | `search` ＋ `search_result`／`search_empty`（只送類型、城市代碼、結果區間） |
| `logCitySelection()` | `city_selected`（`city_code` 由 `TaiwanCity` 轉換） |
| `logApiError()` | `api_error`（固定 API 代碼＋狀態碼） |
| `setAnalyticsCollectionEnabled()` | 寫入 SharedPreferences `analytics_collection_enabled`，並呼叫 Firebase `setAnalyticsCollectionEnabled` |

另有交通事件方法：`logBusSearch`、`logBusRouteView`、`logBusStopView`、`logYouBikeSearch`、`logYouBikeStationView`、`logMrtSearch`、`logRouteSearch`、`logTimetableView`、`logMapInteraction`、`logLocationRequest`、`logPermissionResult`、`logFavoriteAction`、`logNavigationStart`、`logThemeChanged`。完整事件與參數見 `docs/firebase/analytics_event_catalog.md`。

## 3. 行為

| 項目 | 行為 |
|---|---|
| Debug | 預設**不收集**（`isCollecting=false`，Firebase 收集關閉），避免污染正式數據；Debug 會在 log 印出將送出的事件。要在 DebugView 驗證時加 `--dart-define=ANALYTICS_DEBUG=true` |
| Release | 依使用者設定，預設開 |
| 關閉開關 | 設定頁「傳送使用統計」。關閉後所有方法直接返回，並呼叫 Firebase `setAnalyticsCollectionEnabled(false)`；下次啟動仍為關閉 |
| 啟動前 | `AndroidManifest.xml` 設 `firebase_analytics_collection_enabled=false`：在 `initialize()` 讀到使用者設定之前，Firebase 不會自動送任何資料 |
| 自動畫面追蹤 | `google_analytics_automatic_screen_reporting_enabled=false`，改由 `AnalyticsRouteObserver` 送固定代碼，避免 Activity 名稱無意義、重複 |
| 去重 | 相同事件＋參數 1 秒內只送一次 |
| 錯誤節流 | 錯誤事件同一來源 1 分鐘一次；全部錯誤事件每分鐘最多 10 筆 |
| 定位 | `location_request` 同一結果 5 分鐘一次 |
| 不影響功能 | 所有方法以 `_guard` 攔截 `Exception`；Firebase 未初始化時為 no-op |

## 4. 隱私

- 參數白名單式清理（`AnalyticsParams.sanitize`）：只送整數與代碼字串（`[A-Za-z0-9_.-]`，≤100 字）。中文、空白、`@`、`/`、`:` 都會被拒絕，因此搜尋文字、站名、地址、Email、網址、Token、Authorization 不可能送出；`double`（座標）一律丟棄，看起來像座標的字串也丟棄。
- `blockedKeys`：`lat`、`lng`、`email`、`phone`、`name`、`uid`、`token`、`authorization`、`url`、`query`、`search_term`、`keyword`、`station_name`、`stop_name` 等，不論值為何都移除。
- 不呼叫 `setUserId`、`setUserProperty`；不送帳號、Email、電話。
- 城市只送 `TaiwanCity.cityCode`；結果數只送區間。
- 隱私權政策（`docs/legal/privacy_policy_{zh,en}.{md,html}`、App 內 `legalPrivacyDataBody`）已補充：功能使用事件只含代碼，可在設定關閉。最後更新日改為 2026-12-11。

### Data Safety（Play Console）建議申報

| 類別 | 資料 | 收集／分享 | 用途 | 選填 |
|---|---|---|---|---|
| 應用程式活動 | 應用程式互動（功能使用事件） | 收集 | 數據分析 | 是（可在設定關閉） |
| 應用程式資訊與效能 | 當機紀錄、診斷 | 收集 | 數據分析 | 否 |
| 裝置或其他 ID | Firebase 安裝 ID／廣告 ID | 收集 | 數據分析 | — |

「待外部驗證」：需由開發者在 Play Console 實際填寫並與以上一致；隱私權政策網頁需重新部署 HTML。

## 5. 是否需要同意畫面

本 App 不投放廣告、不跨 App 追蹤，統計只含匿名代碼並提供設定頁關閉，依目前的 Play 政策與台灣個資法，採「預設開、可關閉（opt-out）＋隱私權政策揭露」。若日後要在歐盟上架，需改為取得同意前不收集（Consent Mode）。此為政策判斷，非法律意見。

## 6. 測試

| 測試 | 內容 |
|---|---|
| `test/core/analytics/analytics_service_test.dart`（18 項） | 事件名稱規則、規格事件齊全；sanitize（中文、座標、Email、網址、double、blocked key）；城市代碼；搜尋不送文字；Release 預設開、關閉後不送且持久化；Debug 不收集、`ANALYTICS_DEBUG` 才收集；1 秒去重；錯誤節流（同來源／每分鐘 10 筆）；定位 5 分鐘；`AppErrorHandler` 錯誤分類轉事件；sink 丟例外不影響 App；路由畫面名稱與 observer |
| `test/audit/network_error_matrix_test.dart`（新增 16 項） | 後端與 TDX 代理在 401／403／404／429／500／DNS／逾時／壞 JSON 時產生的事件與狀態碼；參數不含主機名稱或回應內容。這組測試抓到「200 但 JSON 壞掉被記成 `api_error status_code=200`」並已修正 |
| `test/features/settings/settings_page_design_system_test.dart` | 設定頁開關：關閉後 `isCollecting=false`，再打開恢復 |
| `test/firebase/firebase_integration_test.dart` | Firebase 未初始化時所有事件 no-op、不丟例外 |

實機與 DebugView 驗證見 `docs/FIREBASE_ANALYTICS_TEST_REPORT.md`。

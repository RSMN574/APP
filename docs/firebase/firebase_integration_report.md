# Firebase 整合報告

更新：2026-11-24 ｜ 分支：`feature/i18n-design-system`（未 commit）

## 1. 專案與設定（已用實際專案核對）

| 項目 | 值 | 核對方式 |
|---|---|---|
| 專案 | `taiwanpass-734ec` | `firebase apps:list --project taiwanpass-734ec`（CLI 已登入，可讀取） |
| Android App | `1:373390971154:android:078a101437356abd51e3cb`（`com.rsmn574.app`） | 與 `firebase.json`、`lib/firebase_options.dart`、`android/app/google-services.json` 一致 |
| iOS App | `1:373390971154:ios:ff56a2692cc6dd3d51e3cb` | 已在專案中註冊，但 repo **沒有** `GoogleService-Info.plist`。iOS 尚未建置過，未驗證 |
| Gradle | google-services 4.5.0、Crashlytics plugin 2.8.1、Firebase BoM 34.15.0 | `android/settings.gradle`、`android/app/build.gradle` |

本次沒有產生或修改任何 Firebase 設定檔，也沒有變更專案 ID。

## 2. 初始化（無重複初始化）

| 位置 | 行為 |
|---|---|
| `AppInitializer.initializeCritical`（`lib/main.dart`） | 只在 `Firebase.apps.isEmpty` 時初始化，5 秒逾時；吞掉 `duplicate-app`（Android 原生端可能已先建立 `[DEFAULT]`）。接著依序：Crashlytics 回報器 → **App Check 啟用（本次新增）** → 註冊 FCM 背景 handler |
| `AppInitializer.initializeDeferred` | 首幀後執行：Crashlytics 版本資訊、**Remote Config（本次新增）**、FCM 權限與 Token。各項獨立，單一失敗不影響其他項目 |
| `firebaseMessagingBackgroundHandler`（`lib/firebase/fcm.dart`） | 背景 isolate 需要自行初始化。**已修正**：原本 `Firebase.initializeApp()` 沒帶 options、也沒防重複；現改為 `DefaultFirebaseOptions.currentPlatform` 並加上 `Firebase.apps.isEmpty`／`duplicate-app` 防護 |
| 其他 | 全專案只有上述兩處呼叫 `initializeApp`（已用 grep 確認） |

## 3. 各服務狀態

| 服務 | 套件版本 | 狀態 | 內容 | 證據／未驗證 |
|---|---|---|---|---|
| Analytics | firebase_analytics 11.6.0 | ✅ 強化 | 事件名稱集中在 `AnalyticsEvents`，舊的 5 個事件也納入。新增 `sanitizeParameters` 作為隱私防線（移除座標、Email、網址、Token、`double`）。公車取消收藏改送 `favorite_action`（原本誤用 `transport_feature_opened`）。附近頁捷運分頁送 `transport_feature_opened(feature: nearby_metro)` | `docs/firebase/analytics_event_catalog.md`；單元測試 4 項。⏳ DebugView 實際收到事件：未驗證 |
| Crashlytics | firebase_crashlytics 4.3.10 | ✅ 既有 | 透過 `AppErrorHandler` 的 `ErrorReporter` 介面接入。debug 預設不收集（`--dart-define=CRASHLYTICS_DEBUG=true` 才開）；custom keys 有 app_version、build_number、build_mode | 本次未變更。⏳ Console 收到測試崩潰：未驗證 |
| Performance | firebase_performance 0.10.1+10 | ✅ 既有 | 自訂 trace：`app_startup`、`bus_schedule_api`（`AppTraces`）。名稱只用固定代碼 | 沒有 `firebase-perf` Gradle plugin，因此**沒有**自動 HTTP 監控。⏳ Console 數據：未驗證 |
| App Check | firebase_app_check 0.3.2+10（**新增**） | ⚠️ 用戶端完成 | release 用 Play Integrity／DeviceCheck，debug 與 profile 用 Debug provider，開啟 Token 自動更新。Firebase 初始化後立刻啟用，失敗只記錄不影響啟動 | 單元測試 2 項。**未完成（需專案擁有者在 Console 操作）**：①登記 Play Integrity 與 release SHA-256 ②登記 debug token ③觀察指標後才開啟 Firestore／Storage 強制驗證 |
| Auth | firebase_auth 5.7.0 | ✅ 既有 | Firebase 未初始化時改用 `UnavailableAuthRepository` | 本次未變更 |
| FCM | firebase_messaging 15.2.10 | ✅ 修正 | ①背景 handler 的初始化（見第 2 節）②**重複通知**：App 在背景時，帶 `notification` 的訊息由 Android 系統顯示，原 handler 會再顯示一次；現在只自行顯示「僅 data 且有標題或內容」的訊息，空白訊息不顯示 ③debug 日誌不再印出完整 FCM Token | 單元測試 3 項。⏳ 實機推播：未驗證 |
| Remote Config | firebase_remote_config 5.5.0（**新增**） | ⚠️ 用戶端完成 | `AppRemoteConfig`：App 內預設值等於目前行為，取值會做範圍檢查。參數 `nearby_metro_limit`（預設 5，範圍 1–20）已接到 NearStation 捷運分頁。fetch 間隔：release 12 小時、開發 5 分鐘 | `firebase remoteconfig:get` 顯示 Console 範本**沒有任何參數**（version undefined），App 目前全部用預設值。沒有代為發布範本 |
| Storage／Firestore | 既有 | — | 里程頁 Repository 延遲取得 Firestore（先前已修正未初始化崩潰） | `firestore.rules`、`storage.rules` 本次未變更 |
| App Distribution | — | ❌ 未設定 | 沒有 Gradle plugin 或 CLI 設定，也沒有發布過任何版本 | 發布需要專案擁有者同意。指令範例見第 5 節 |
| Test Lab | — | ❌ 未設定 | 沒有 Robo 或 instrumentation 設定 | 需要 gcloud（本機未安裝）。見第 5 節 |

## 4. 相依變更

```
flutter pub add firebase_app_check:^0.3.2+10 firebase_remote_config:^5.5.0
```

- 先以 `--dry-run` 確認：只新增 6 個套件（兩個主套件與各自的 platform_interface、web），**既有套件版本全部不變**（firebase_core 維持 3.15.2）。
- 執行前後的 ARB key 數都是 1653 = 1653。

## 5. 待專案擁有者執行（本次未代為執行）

1. **App Check**：Console › App Check › Android App。
   - 選擇 Play Integrity，並登記 release 簽章的 SHA-256。
   - debug 版啟動後，從 logcat 取得 debug token，登記到「管理偵錯權杖」。
   - 先觀察「已驗證要求」比例，再逐一對 Firestore 和 Storage 開啟強制驗證。
2. **Remote Config**：在 Console 建立 `nearby_metro_limit`（Number）。不建立也沒關係，App 會使用預設值 5。
3. **App Distribution**（需要同意後才發布）：
   ```
   flutter build apk --release --dart-define-from-file=dart_defines.json
   firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk --app 1:373390971154:android:078a101437356abd51e3cb --groups <testers>
   ```
4. **Test Lab**（需要安裝 gcloud）：
   ```
   gcloud firebase test android run --type robo --app build/app/outputs/flutter-apk/app-release.apk --device model=<model>,version=<api>
   ```
5. **Analytics**：在 Console 把 `city`、`feature`、`source` 註冊成自訂維度。

## 6. 驗證紀錄

| 項目 | 結果 |
|---|---|
| 單元測試 `test/firebase/firebase_integration_test.dart` | 10/10 通過 |
| 全部測試 | 345/345 通過 |
| `flutter analyze` | 0 error，69 warning（與本批之前相同） |
| `flutter build apk --debug --dart-define-from-file=dart_defines.json` | ✅ 成功（Gradle 164 秒，exit 0）。App Check 與 Remote Config 原生端編譯正常 |
| 實機（MI 9，debug APK） | ✅ `FirebaseInitProvider: initialization successful`；`DebugAppCheckProvider` 印出 debug secret（報告不記錄其值），表示 App Check 已在 Firebase 初始化後啟用。Flutter 日誌沒有 `App Check 啟用失敗` 或 `remote_config 初始化失敗`，也沒有 FATAL。⏳ Remote Config 的 fetch 是否真的到達伺服器：沒有 Console 參數可比對，未驗證 |

# Firebase Analytics 測試報告

日期：2026-12-11　裝置：Xiaomi MI 9（Android 11）　建置：Release APK（`--dart-define-from-file=dart_defines.json`，正式 Firebase 專案，未修改設定）
證據：`docs/qa_evidence/final_release_audit_2026-12-11/device/`（logcat 只保留事件行，已遮蔽 screen_id／session_id）

驗證方式：`adb shell setprop debug.firebase.analytics.app com.rsmn574.app`（Firebase 除錯模式，事件即時上傳並出現在 DebugView）＋ `log.tag.FA`／`FA-SVC` VERBOSE，從 logcat 讀 `Logging event`。

## 1. 主機測試

| 檔案 | 項目 | 結果 |
|---|---|---|
| `test/core/analytics/analytics_service_test.dart` | 18 項：事件命名、規格事件齊全、隱私清理、城市代碼、camelCase 代碼、搜尋不送文字、開關（Release 預設開／關閉不送且持久化）、Debug 不收集、去重、連續畫面去重、錯誤節流、定位節流、錯誤分類、sink 例外隔離、路由名稱、未命名頁面路由、observer | ✅ |
| `test/audit/network_error_matrix_test.dart` | 16 項：後端／TDX × 8 種錯誤 → 事件與狀態碼，參數不含主機或回應內容 | ✅ |
| `test/audit/final_audit_fixes_test.dart` ANA-03 | 底部分頁只記錄目的分頁 | ✅ |
| `test/features/settings/settings_page_design_system_test.dart` | 設定頁開關 → 停止／恢復收集 | ✅ |
| `test/firebase/firebase_integration_test.dart` | 未初始化 Firebase 時 no-op | ✅ |

## 2. Release 實機（logcat）

### 2.1 首次安裝啟動（開關預設開）

| 時間 | 紀錄 |
|---|---|
| 18:12:16.127 | `App measurement disabled via the manifest`（讀到使用者設定前不收集） |
| 18:12:16.337 | `Setting app measurement enabled (FE): true`（`initialize()` 套用設定） |
| 18:12:16.672 | `screen_view` `home` |
| 18:12:16.679 | `app_open` |
| 18:12:21.374 | `permission_result` `permission_type=notification, result=granted` |
| 18:12:44.825 | `location_request` `result=permissiondenied`（權限對話框尚未回應時；之後已改為 `permission_denied`，ANA-04） |

### 2.2 功能操作

| 操作 | 事件 |
|---|---|
| 公車 → 搜尋 300 → 路線 | `feature_used bus_page`、`bus_search city_code=TXG result_bucket=1-5`、`search`／`search_result search_type=bus_route city_code=TXG`、`feature_used bus_time`、`bus_route_view city_code=TXG` |
| 最終版：首頁 → 我的 → 首頁 → 公車 → 捷運 → YouBike → 火車 | `screen_view home`、`app_open`、`location_request success`、`permission_result granted`、`screen_view profile`、`screen_view home`、`feature_used bus_page`、`screen_view bus`、`screen_view home`、`screen_view metro`、`feature_used metro`、`screen_view home`、`screen_view train`、`screen_view home` |

| 最終建置（22:09，含 AUD-14b 修正）：在首頁、我的、設定、公車之間切換，設定中切到淺色再還原「跟隨系統」 | 15 個 `Logging event`：`screen_view` 10（`profile`、`settings_page`、`home`、`bus`…，分頁切換只記目的分頁）、`feature_used` 2（`nearby_fastest`、`bus_page`）、`theme_changed` 2（`mode=light`、`mode=system`）、`user_engagement` 1（自動）；`fa_logcat_03_final_build.txt` |

參數中沒有搜尋文字（「300」）、站名、座標、帳號；城市只出現 `TXG`。

### 2.3 關閉開關

| 步驟 | 結果 |
|---|---|
| 設定 → 傳送使用統計 → 關 | `Setting app measurement enabled (FE): false` |
| 關閉後操作公車頁、搜尋 | 0 個 `Logging event`；Firebase 記錄 `Event not sent since app measurement is disabled` |
| 強制停止後重新啟動 | `App measurement disabled by setAnalyticsCollectionEnabled(false)`，沒有 `app_open`、`screen_view` |
| 覆蓋安裝新版 | 仍為關閉，0 事件 |
| 重新打開 | `Setting app measurement enabled (FE): true`，事件恢復 |

### 2.4 實機發現並修正

| ID | 問題 | 修正 |
|---|---|---|
| ANA-02 | 52 處未命名 `MaterialPageRoute`（公車、捷運、火車…）不產生 `screen_view` | observer 取頁面 Widget 型別名稱；實機確認 `bus`、`metro`、`train` |
| ANA-03 | 分頁動畫經過的中間分頁也記錄 `screen_view` | 只記錄目的分頁；實機確認 `profile → home` |
| ANA-04 | 畫面去重會丟掉 1 秒內「離開又回來」的畫面；camelCase 結果碼 | 只略過連續重複；snake_case |

## 3. Debug 建置

主機測試驗證：Debug（`kDebugMode`）預設 `isCollecting=false` 並呼叫 Firebase `setAnalyticsCollectionEnabled(false)`；加 `--dart-define=ANALYTICS_DEBUG=true` 才收集。Debug 建置的實機 DebugView 驗證**未執行**。

## 4. 待外部驗證

| 項目 | 原因 |
|---|---|
| Firebase Console DebugView 實際收到事件 | 需要 Console 權限；本報告以裝置端 `FA-SVC Logging event`（已上傳排程）為證據 |
| GA4 自訂維度（`city_code`、`feature_name`…） | 需在 Console 建立 |
| Play Console Data Safety 申報與隱私權政策網頁更新 | 需開發者帳號；建議內容見 `FIREBASE_ANALYTICS_INTEGRATION.md` §4 |

## 5. 結論

Release 實機確認：事件名稱與參數符合目錄、無個人資料、關閉後不再送出且跨重啟與升級保持、Analytics 不影響功能（關閉／開啟過程 App 正常、無例外）。

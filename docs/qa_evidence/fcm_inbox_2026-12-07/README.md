# 訊息頁（通知中心）沒有顯示推播：調查與修正（2026-12-07）

裝置：Xiaomi MI 9（`f4d57688`，Android 11），安裝版本 2026-12-03 18:56 的 debug APK。

## 通知路徑（程式追蹤）

| 情境 | 接收 | 寫入 | 讀取／刷新 |
|---|---|---|---|
| 前景 | `FirebaseMessaging.onMessage`（`setupForegroundMessageHandler`） | `notificationRecordFor` → `DatabaseHelper.insertNotification`（`notifications.db`），並由 `flutter_local_notifications` 顯示 | 同 isolate 寫入發出 `DatabaseHelper.changes`，已載入的 `NotificationProvider` 重新讀取 |
| 背景／關閉 | `firebaseMessagingBackgroundHandler`（背景 isolate） | 同一張表（帶 `notification` 的訊息由系統顯示，App 不重複顯示） | 訊息頁開啟時讀取；回前景（`LifecycleAware.onAppForeground`）重新讀取 |
| 點通知開啟 | `getInitialMessage`／`onMessageOpenedApp` | 只記 log（已由背景 handler 寫入） | — |

sqflite Android 原生端以 static map 共用 single-instance 連線，背景 isolate 與主 isolate 讀寫同一個連線。

## 證據

| 檢查 | 結果 | 檔案 |
|---|---|---|
| 實機資料庫內容 | 6 筆，全部是 2026-12-01 19:13–19:21 寫入（前景「測試」、背景「測試-背景2」、關閉「測試-關閉」×4）；之後沒有新資料 | `db_on_device.txt` |
| 實機打開訊息頁（目前安裝版本） | 6 筆全部顯示，最新在前 → **讀取與顯示正常** | `inbox_current_build.png` |
| 主機重現（真實 `DatabaseHelper`＋SQLite FFI → Provider → 頁面） | 寫入的推播會顯示 | `test/features/notification/notification_page_test.dart` |
| 實機 logcat 07:47–18:32 | 期間**沒有任何推播送達本 App**（無 `c2dm.intent.RECEIVE` 給 `com.rsmn574.app`）；18:25 App 被 shell 強制停止並重新安裝／啟動（另一個工作階段的建置） | `logcat_app_process.txt` |
| MIUI 自啟動限制 | 同一段 log 中，未允許「自啟動」的 App（例如 Telegram）在行程不在時，FCM 廣播被 MIUI 擋下（`process is not permitted to auto start` → `result=CANCELLED`），系統列與 App 都收不到 | `logcat_miui_autostart_sample.txt` |

## 根因與修正

1. **已確認並修正**：訊息頁讀取失敗時顯示「暫無新通知」，與真的沒有通知無法區分；`NotificationProvider` 錯誤時丟掉已載入的列表。
   改為：沒有資料時顯示 `AppErrorView`（重試），已有資料時保留列表並在上方顯示精簡錯誤；錯誤保留上次成功的資料（`LoadState.error(previous:)`）。
2. **無法在本次重現**「已收到的推播沒有寫入」：12-01 的修正（背景 handler 不再直接 return）在實機已寫入前景、背景、關閉三種情境，目前版本也能讀出並顯示。
   仍可能讓推播「看起來沒進訊息頁」的情況（皆非程式碼缺陷）：
   - 用 `flutter run`／帶 debugger 啟動的行程：FCM 背景引擎以 `--start-paused` 建立，背景推播不會寫入（12-01 證據已記錄）。
   - MIUI 未允許自啟動且 App 行程已被滑掉／強制停止：推播整個被系統擋下（系統列也不會出現）。
   - 安裝新 APK 後尚未開過 App：FCM 不會送達被停止的 App。

## 待外部驗證

- 以桌面圖示啟動目前版本後，由 Firebase Console 送測試推播（前景、背景、滑掉）各一則，確認寫入與顯示。本次使用者未送出推播，**待外部驗證**。

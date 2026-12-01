# FCM 推播寫入「訊息」頁：實機驗證（2026-12-01）

裝置：Xiaomi MI 9（`f4d57688`），debug APK（`--dart-define-from-file=dart_defines.json`），由 Firebase Console「傳送測試訊息」發送（notification 訊息）。

## 修正內容

- 背景／關閉時收到的推播原本不寫入資料庫（`firebaseMessagingBackgroundHandler` 遇到帶 `notification` 的訊息直接 return），訊息頁因此看不到 Firebase 通知。
- 改為前景、背景都經 `notificationRecordFor` 寫入；僅含 data 的訊息也會寫入。
- 訊息列表改為最新在前；開著的訊息頁收到寫入事件或回前景時重新讀取。

## 結果

| 情境 | 狀態 | 證據 |
|---|---|---|
| 前景收到 | 通過 | 19:13:11.940 `broadcast received` → 19:13:11.995 寫入（`db_after_foreground.txt`） |
| 背景收到（Home 回桌面） | 通過 | 19:17:27 進入 paused → 19:17:29.579 收到 → 19:17:29.741 由背景 isolate 寫入（`db_after_background.txt`） |
| App 已關閉（滑掉）收到 | 待外部驗證 | MIUI 滑掉後可能整個停掉背景行程，使用者決定暫不測 |
| 點通知回 App 後訊息頁排序／刷新 | 待使用者確認 | 主機測試 `notification_provider_test.dart` 已涵蓋刷新 |

## 注意：debug 啟動參數造成的假失敗

第一次背景測試（19:14:55）未寫入。該行程是帶 debugger extras 啟動的，FCM 背景引擎以
`--start-paused` 建立，背景 isolate 停在等待 debugger，log 為
`Background isolate already started.` / `Service has not yet started, messages will be queued.`。
以桌面圖示方式重新啟動後（背景引擎 `args: []`、`BackgroundService started!`）即正常。
用 `flutter run` 啟動時測背景推播會遇到同樣情況，不代表正式版行為。

`logcat.txt` 只含 flutter 與 FCM 相關 tag；FCM Token 值未寫入任何證據檔。

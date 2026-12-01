# Firebase 整合報告（摘要）

完整內容見 [`docs/firebase/firebase_integration_report.md`](../firebase/firebase_integration_report.md)，事件目錄見 [`docs/firebase/analytics_event_catalog.md`](../firebase/analytics_event_catalog.md)。

- 專案 `taiwanpass-734ec`：設定檔已用 Firebase CLI 和實際專案核對，兩者一致。
- 初始化：主程式只初始化一次並防重複；FCM 背景 isolate 的初始化已修正為帶 options 並防重複。
- 本次新增：App Check 用戶端（release 用 Play Integrity、debug 用 debug provider）與 Remote Config（App 內預設值即目前行為）。
- 本次修正：
  - FCM 背景重複通知；
  - debug 日誌印出完整 FCM Token；
  - Analytics 取消收藏事件誤用。
- 本次強化：Analytics 參數隱私過濾。
- 需專案擁有者在 Console 操作：
  - App Check 註冊與強制驗證；
  - Remote Config 參數；
  - App Distribution；
  - Test Lab。
- 未驗證：Console 端（DebugView、Crashlytics、Performance）是否真的收到資料；實機推播。

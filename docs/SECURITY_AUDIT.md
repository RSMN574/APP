# 安全性與 Firebase 稽核（SECURITY_AUDIT）

- 日期：2026-12-10
- 證據：`scripts/release_audit.py`（`build/qa_reports/20261210-191110/release_audit.log`，0 FAIL）、`docs/qa_evidence/release_gate_2026-12-08/merged_permissions.txt`、原始碼掃描

## 1. 檢查結果

| 項目（規範 §10） | 結果 | 說明 |
|---|---|---|
| 不存在硬編碼 Secret | ✅ | 原始碼沒有 Google API 金鑰或私鑰；`dart_defines.json`、`key.properties` 未入版控；舊版寫死的 API Key 已刪（第 1 批） |
| 不直連資料庫 | ✅ | 第 18 批起移除 MySQL 直連與資料庫帳密（原 P0 B01 已解決） |
| TDX Token | ✅ | App 不持有 Token，由後端代理（第 27 批）；`tdx_api_client_test` 確認不轉送 Authorization |
| HTTPS | ✅ | `SERVICE_URL` 為 HTTPS；Manifest 未開明文 HTTP |
| Release 設定 | ✅ | 未設 debuggable、R8 開啟、正式簽章設定；Debug 測試頁只在 `kDebugMode` 註冊 |
| 權限最小化 | 🟡 | 合併後權限：定位（粗／精）、相機、通知、前景服務（含定位）、精確鬧鐘、開機啟動、震動、WakeLock，以及 Firebase 帶入的 `AD_ID`、`ACCESS_ADSERVICES_*`。精確鬧鐘與定位前景服務需在 Play Console 申報（見 Google Play 報告） |
| 匯出元件 | ✅ | 只有主 Activity `exported="true"`（MAIN／LAUNCHER） |
| 錯誤訊息不外洩 | ✅ | `ErrorMapper` 只輸出在地化文字；`AppErrorHandler.sanitize` 去除 Token、查詢字串、Email；網路矩陣測試確認畫面文字不含網址與回應內容 |
| 敏感資料不寫入 Log | 🟡 **AUD-10** | 36 處 `print()` 在 Release 也會輸出到 logcat：`bootstrap_service.dart` 印出完整請求網址與狀態；`bike_provider.dart` 印出城市；`fcm.dart`、`favorite_feature.dart` 等 |
| Token 儲存 | ✅ | Firebase Auth 自行管理；本機敏感值用 `flutter_secure_storage`（`lib/secure_storage/secure_storage.dart`） |
| 登出後狀態 | 🟡 | `signOut` 交給 Firebase Auth；里程與足跡的本機紀錄刻意保留（第 37 批已記錄的設計）。刪除帳號會刪雲端 `flight_records`／`rail_records`（第 35 批修正）。實機登出流程 ⏳ |
| API Key 不當成伺服器保護 | 🟡 | 中央氣象署開放資料金鑰經 dart-define 編入 App（用戶端金鑰，任何人可從 APK 取出，屬該服務的設計）；後端唯讀端點靠速率限制保護（預設每分鐘 300） |

## 2. 待外部驗證（需 Console 權限）

| 項目 | 位置 |
|---|---|
| Firebase Authentication 在 Release 簽章下可登入（SHA-1／SHA-256 已登錄） | Firebase Console、實機 Release |
| App Check 強制模式 | Firebase Console |
| Crashlytics 收到 Release 當機（含 R8 mapping 上傳） | Firebase Console |
| Firestore 安全規則：使用者只能讀寫自己的 `users/{uid}/**` | Firebase Console（規則不在本 repo） |
| 舊 Google Maps API 金鑰已在歷史 commit 曝光 → 應在 Google Cloud Console 停用 | Google Cloud Console |

## 3. 結論

沒有 P0／P1 安全問題。P3：Release 版 `print()` 輸出（AUD-10）。Firebase 相關五項需 Console 權限確認，標「待外部驗證」。

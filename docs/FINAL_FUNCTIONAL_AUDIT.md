# Final Functional Audit（功能測試）

日期：2026-12-11　分支：`feature/i18n-design-system`（未 commit）　裝置：Xiaomi MI 9（`f4d57688`，Android 11）

## 1. 執行摘要

| 測試 | 指令 | 結果 | 證據 |
|---|---|---|---|
| 靜態分析 | `dart analyze lib test` | 0 error；lib warning 45（皆既有） | — |
| 全部主機測試 | `flutter test` | **1413 通過、0 失敗、0 skip**（AUD-14b 修正後最後一次） | `docs/qa_evidence/final_release_audit_2026-12-11/flutter_test_summary.txt` |
| 實機整合情境 | `flutter test integration_test/app_scenarios_test.dart -d f4d57688` | **14／14 通過**（7 分 12 秒）。注意：在 UI-01、ANA-02～04 修正**之前**執行；之後的修正由主機全套與 Release 實機操作驗證，未重跑實機整合情境 | `app_scenarios.log` |
| 實機正式資料探針 | `integration_test/live_data_probe_test.dart`（`LIVE_PROBE=true`） | **35／35 ok** | `live_data_probe.log` |
| 全縣市線上探測 | `scripts/city_service_probe.py` | 248 項：238 PASS、10 預期 400 | `city_probe/` |
| Release 稽核 | `python scripts/release_audit.py` | 0 FAIL、0 WARN、3 MANUAL（Play Console 權限申報） | — |
| 設計系統棘輪 | `python scripts/design_system_gate.py` | 通過，無退步 | — |
| Release AAB | `flutter build appbundle --release` | 最終版 22:09，72.0 MB 產出；Flutter 回報 strip 檢查失敗（建置機 SDK 路徑含空白；已檢查 AAB 內原生庫已精簡、符號在 `BUNDLE-METADATA`，與 12-10 相同） | `build_aab_final.log` |
| Release APK | `flutter build apk --release` | 最終版 90.8 MB，安裝於 MI 9 | `build_apk_final.log` |
| Release 實機 | 見 §4 | 見 §4 | — |

當天共跑 6 次全套：
- 第 1 次：2 項 golden 失敗（法律頁因隱私條文新增一句，差異只在新增段落）→ 更新 golden。
- 第 2 次：1408 全過。
- 第 3、4 次：實機發現 UI-01／ANA-03 後修正，`footprint_startup_test` 原本假設提示永不消失、ANA-03 新測試受畫面去重影響 → 分別修正測試假設與 ANA-04。
- 第 5 次：1412 全過。
- 第 6 次：AUD-14b 修正並新增回歸測試後，1413 全過（`exit=0`）。

## 2. 實機整合情境（14 項）

| 情境 | 結果 |
|---|---|
| 啟動動畫完成後才顯示首頁 | ✅ |
| GPS 在其他城市 → 自動切換並保存 | ✅ |
| 手動選城市在本次使用中維持；長時間背景後恢復 GPS | ✅ |
| 地圖定位按鈕移到使用者位置 | ✅ |
| 捷運：GPS 最近車站 → 車站面板（TDX 資料） | ✅ |
| 附近頁捷運分頁：最近車站與到站 | ✅ |
| 路況：國道事件來自 TDX，無假資料 | ✅ |
| 離線：顯示可重試的錯誤（不是「沒有資料」），恢復後重新載入 | ✅ |
| 設定：問題回報安全開啟 GitHub Issues、關於頁版本、無死入口 | ✅ |
| 生命週期：公車、公車到站（即時）、捷運、路線規劃、YouBike 背景→前景 | ✅ 5 項 |

## 3. UI 互動（主機）

- 互動元件清單 1213 筆（`tool/interactive_scanner`）；`test/interaction/` 爬蟲與情境在完整測試中通過。
- 本次新增回歸測試：`test/audit/final_audit_fixes_test.dart`（8 項：AUD-04／05／06／07×2／08、路線規劃錯誤重試、高鐵熱門車站）、`stability_stress_test.dart` 取消 skip。
- 網路錯誤 401／403／404／429／500／逾時／DNS／壞 JSON／空資料：`FINAL_API_CONNECTIVITY_AUDIT.md`。

## 4. Release 實機驗證（MI 9，正式資料）

| 項目 | 結果 | 證據（`device/`） |
|---|---|---|
| 首次安裝 → 導覽 → 定位權限（使用者按「僅在使用中允許」） | ✅ 城市自動判斷臺中市，地圖在使用者位置 | `01_home.png` |
| 公車：搜尋 300 → 路線（深色） | ✅ 臺中 300（靜宜大學→臺中車站） | `02`、`03` |
| 捷運：臺北捷運路網圖、122 站資料 | ✅；功能卡片標題截斷「路…」（P3） | `07_metro.png` |
| 火車 | ✅ 開啟、返回 | `09_train.png` |
| **首頁地圖（已授權冷啟動）** | ❌→✅ 發現 AUD-14b（地圖頁重新載入後停在臺北、無藍點）。修正後冷啟動 3 次：1 次截圖確認在臺中且有藍點，另 2 次未截圖（地圖在 WebView 內，UI 樹讀不到）；這 3 次都**沒有**再發生地圖頁重新載入，重新載入路徑由主機測試 `home_map_center_test` 驗證 | `10`（修正前）、`11`（修正後） |
| YouBike 模式 | ❌→✅ 修正前停在臺北；修正後顯示臺中站點與聚合 | `08`（前）、`12`（後） |
| 背景 30 秒 → 回前景 | ✅ 回到原頁、無 FATAL／ANR、無 Flutter 錯誤 | `13_resume_after_30s.png` |
| 淺色模式 | ✅ 首頁、公車頁正常；之後還原為「跟隨系統」 | `14`～`16` |
| 深色模式 | ✅（系統深色，整個驗證過程） | `02`、`07` |
| 「解鎖成就」提示 | ❌→✅ 修正前停留數分鐘遮住各頁（UI-01）；修正後到時關閉 | `02`（前）、`06`（後） |
| Analytics | ✅ 見 `FIREBASE_ANALYTICS_TEST_REPORT.md` | `fa_logcat_*.txt` |
| Crash／ANR | 0（logcat 無 FATAL EXCEPTION／ANR） | — |
| logcat 敏感資訊 | 無網址、Token、Authorization（仍有診斷用 debugPrint，P3） | — |

注意：驗證過程中執行整合測試時，Flutter 因簽章不同自動解除安裝 Release 版，裝置上的 App 資料被清除（測試機，無使用者資料）。

## 5. 未驗證

| 項目 | 原因 |
|---|---|
| 登入／註冊（Firebase Auth）在 Release 實機 | 需要使用者帳號密碼，依規定不代為輸入；主機以 fake 測試 | 
| 22 縣市逐一在實機切換操作 | 只實機驗證臺中市；其他縣市以 API 探測與主機測試涵蓋 |
| 多版本 Android／模擬器 | 本機只有 MI 9（Android 11） |
| 完整 `scripts/qa_check.ps1` | 未執行（各步驟已個別執行） |

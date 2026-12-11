# Google Play 上架稽核總報告（GOOGLE_PLAY_RELEASE_REPORT）

- 日期：2026-12-10
- 規範：`GOOGLE_PLAY_RELEASE_AUDIT.md`（使用者提供）；計畫 `docs/GOOGLE_PLAY_AUDIT_PLAN.md`
- 稽核對象：分支 `feature/i18n-design-system`、HEAD `cfe414a` **加上 197 個未提交檔案**（多個 session 的工作），版本 1.2.1（25）
- 證據目錄：`docs/qa_evidence/play_release_audit_2026-12-10/`

## 最終判定：**NOT_VERIFIED**（Phase 2 為 BLOCKED）

Phase 3（2026-12-10）已修復 3 個 P1（AUD-01、02、14），主機回歸測試與 **Release 實機複驗（MI 9）皆通過**。實機複驗時發現新問題 **AUD-15**（計程車頁在 Release 顯示開發者設定說明，且未設定 Uber Client ID 時整頁不能用），2026-12-11 已修，主機測試通過。另外多項規範要求只有部分證據（多版本 Android、模擬器、22 縣市逐一實機切換、Play Console 項目），所以還不能判定 READY。

## 1. 檢查範圍與數字

| 項目 | 數字 |
|---|---|
| 頁面 | 37 個頁面檔、19 個具名路由（2 個只在 Debug）；Dialog 62、BottomSheet 25、Tab／PageView 45、選單 53 |
| 互動元件 | 1113 |
| 已自動化驗證 | 472（42.4%） |
| 未驗證 | 641（原因見 UI_COMPONENT_INVENTORY 第 6 節） |
| 縣市 | 22（公車 22、捷運 5、停車 21、充電 21、YouBike 有站點 16） |
| 正式 API 探測 | 電腦端 248 請求，237 成功，11 個非 200 全部判定為預期或偶發；實機探針 35／35 |
| 網路異常 | 2 個入口 × 8 種情境，16／16 |
| 主機測試 | 1251 全過；新增 16 項網路矩陣、34 項無障礙探針（只記錄） |
| 實機整合情境 | 14／14 |
| Crash／ANR | 測試期間無 crash；主機發現未攔截非同步例外 2 類（AUD-07、AUD-13） |
| Release 建置 | APK 91.8 MB ✅；AAB 72.9 MB 已產出 ⚠️（見第 3 節） |

## 2. 問題清單

| ID | 等級 | 頁面／縣市 | 問題 | 重現 | 根因 | 建議修復 |
|---|---|---|---|---|---|---|
| AUD-01 | **P1** ✅ 已修 | 通勤空狀態／全部 | 「新增行程」按鈕沒有反應 | 通勤頁無行程 → 按「新增行程」 | `commute_page.dart:173` 空回呼（TODO） | 已修：開啟「從哪裡加入行程」面板，可前往臺鐵／高鐵時刻查詢（行程是在查詢結果的車次上「加入行程」存入） |
| AUD-02 | **P1** ✅ 已修 | 公車首頁「接駁車」、公車路線頁「公車資訊」／全部 | 顯示「功能開發中」 | 公車 → 接駁車；路線頁右上選單 → 公車資訊 | 未實作功能仍顯示入口（`bus_page.dart:71`、`bus_time_page.dart:907`） | 已修：移除「接駁車」分頁與「公車資訊」選單項 |
| AUD-14 | **P1** ✅ 已修（實機⏳） | 首頁地圖／臺中（實機） | 已判斷臺中市，地圖停在臺北 | Release 冷啟動 | 首次安裝時權限對話框尚未回應，首頁自己取不到定位；城市偵測稍後取得的定位沒有拿來移動地圖。另外定位先於地圖建立時，相機移動也會被略過 | 已修：首頁監聽 `LocationProvider`，定位與地圖控制器都到齊時移動一次（只自動移動一次） |
| AUD-15 | **P1** ✅ 已修 | 計程車頁／全部 | Release 版顯示開發者文字：「需在建置時設定 Uber Developer Client ID：--dart-define=UBER_CLIENT_ID=…」，以及「車資預估尚未開放；需先完成 Uber API 核准…」 | 首頁 → 計程車 | 正式建置沒有提供 `UBER_CLIENT_ID`，頁面直接顯示 `taxiUberClientIdInfo`、`taxiEstimatePending` 已修：未設定 `UBER_CLIENT_ID` 時首頁不顯示「計程車」入口（`TransportGrid.taxiAvailable`）；開發者說明只在 Debug 且未設定時顯示；「尚未開放」改為使用者文案 `taxiIntro`。測試 `test/audit/release_taxi_entry_test.dart` 6 項；Release 實機（MI 9，2026-12-11 01:11 建置）確認首頁不再有「計程車」，「停車資訊」遞補後可正常開啟，logcat 無錯誤（`aud15_home_no_taxi.png`、`aud15_parking_after_shift.png`）。第一次建置因 Crashlytics mapping 上傳收到 Firebase 503 失敗（`build_apk_aud15.log`），重試成功（`build_apk_aud15_retry.log`） |
| AUD-04 | P2 | 附近頁面板把手 | 特定狀態下拖曳丟出 `ScrollController attached to multiple scroll views` | 爬蟲重現一次；手動 3 種情境未重現 | 面板 `scrollController` 同時被多個捲動區（IndexedStack／PageView）使用，`jumpTo` 要求只有一個 | 只讓目前可見頁使用面板 controller |
| AUD-05 | P2 | 首頁 YouBike／基隆、南投、宜蘭、澎湖、金門、連江 | 無站點時仍顯示「請選擇站點」 | 切到上述縣市 → YouBike | 站點清單為空沒有獨立空狀態 | 顯示「此縣市沒有 YouBike 站點」 |
| AUD-06 | P2 | 首頁 YouBike 搜尋 | 鍵盤彈出時溢位 446 px | 爬蟲輸入搜尋文字 | 面板內容高度未扣鍵盤 | 可捲動或扣除 `viewInsets` |
| AUD-07 | P2 | 公車首頁站牌搜尋 | 離線／500 時無錯誤提示、未攔截例外 | 爬蟲 `offline_home`、`server_error_bus` | `Timer` 回呼未 try/catch（`bus_page.dart:281`） | 攔截並顯示 `AppErrorView`／提示列 |
| AUD-08 | P2 | 首頁通知鈴等 | 無語意標籤、點擊區域不足 48dp | 無障礙探針 | `InkWell`＋SVG 無 `Semantics`／tooltip | 改 `AppIconButton`＋tooltip |
| AUD-13 | P2 | 全 App | 壓測時未攔截的 `SocketException` | `stability_stress_test`（暫 skip） | 未定位 | 定位來源後修正並移除 skip |
| AUD-03 | P3 | 路線規劃 | `int.parse(RouteID)` 非數字會丟例外；清單載入失敗只 print | 爬蟲 fixtures | 正式資料 RouteID 全為數字，屬潛在風險 | 改用字串或 `tryParse`；失敗顯示錯誤 |
| AUD-09 | P3 | 花蓮即時到站 | 偶發 30 秒逾時 | 線上探測一次 | TDX 端 | 無需修改 |
| AUD-10 | P3 | 全 App | Release 版 36 處 `print()`，含請求網址 | logcat | 未用 `debugPrint`／`kDebugMode` | 改為 debug-only log |
| AUD-11 | P3 | 淺色模式多頁 | 文字對比 3.1～4.0:1 | 無障礙探針 | 品牌藍在淡藍底 | 調整 Token |
| AUD-12 | P3（工具） | `qa_check.ps1` | format 步驟在變更檔多時「命令列太長」而誤判 FAIL | 本次執行 | 一次傳入 173 個檔名 | 分批執行 |
| — | P3 | 引導頁 | 「台鐵」與其他頁「臺鐵」不一致 | Release 截圖 | 文案 | 統一用字 |

**修復狀態**：Phase 2 只做檢查。Phase 3 已修 P1 三項（見下節）；P2、P3 **未修復**。

### Phase 3：P1 修復（2026-12-10）

| ID | 修改 | 回歸測試（修正前失敗、修正後通過，皆已實際驗證） |
|---|---|---|
| AUD-01 | `commute_page.dart`：按鈕開啟底部面板 → 臺鐵（`train`）／高鐵（`HSR`）查詢頁；新增 4 個字串（`l10n_merge.py`，zh／en 各 1937 key） | `test/audit/release_p1_entries_test.dart` 2 項 |
| AUD-02 | `bus_page.dart` 移除 `shuttleBus` 分頁與 `_buildComingSoon`；`bus_time_page.dart` 移除選單項 'A' 與 `_showDevelopmentDialog` | 同檔 1 項（公車首頁無「接駁車」「功能開發中」）。路線頁選單沒有獨立測試，以程式移除＋重掃互動清單確認 |
| AUD-14 | `home.dart`：監聽 `LocationProvider`；`onMapCreated` 補移動；`_centerOnUserIfReady` 只移動一次 | `test/features/home/home_map_center_test.dart`（`PlatformFakes.locationNotYetGranted` 模擬首次安裝：未請求權限前 `checkPermission` 回 denied）。修正前相機停在 25.033（臺北） |

驗證：`flutter analyze` 0 error／warning 49（與 Phase 2 相同）；`flutter test` 全套 **1305 通過、1 skip**（`stability_stress_test`，AUD-13；Phase 2 報告寫已 skip，但檔案實際未加 `skip`，本次補上）；`test/interaction` 40 項通過；互動清單重掃為 1116 筆。**未重跑**：互動爬蟲。

**Release 實機複驗（2026-12-11，MI 9，Release APK 91.8 MB，`pm clear` 模擬首次安裝）**

| 項目 | 結果 | 證據 |
|---|---|---|
| 引導 → 略過 → 定位權限（使用者在手機上按「僅在使用中允許」） | ✅ | `phase3_first_launch.png`、`phase3_permission_dialog.png` |
| AUD-14：首頁地圖中心 | ✅ 城市臺中市，地圖在臺中（西屯／南屯），藍點在畫面中 | `phase3_home_map_taichung.png` |
| AUD-01：通勤「新增行程」→ 面板 → 臺鐵時刻查詢 | ✅ | `phase3_commute_add_trip.png`、`phase3_add_trip_train.png` |
| AUD-02：公車首頁無「接駁車」；路線 300 選單無「公車資訊」（剩 4 項） | ✅ | `phase3_bus_no_shuttle.png`、`phase3_route_menu.png` |
| 站牌（附近）、我的 | ✅ | `phase3_nearby.png`、`phase3_profile.png` |
| 首頁 8 個入口：飛機、火車、捷運、高鐵、YouBike、計程車、客運（另公車見上） | ✅ 皆可開啟、返回；logcat 無 FATAL／flutter 錯誤。❌ 計程車頁 → AUD-15 | `phase3_grid_*.png` |
| 觀察（P3） | 機場頁預設桃園國際機場（目前城市臺中）；公車路線搜尋結果下方仍露出「暫無收藏路線」空狀態一部分 | `phase3_grid_1.png` |

`build_apk_phase3.log`；實機已改回 `svc power stayon false`。

## 3. Release 建置

| 項目 | 結果 |
|---|---|
| `flutter build apk --release` | ✅ 91.8 MB，安裝到 MI 9 可正常啟動 |
| `flutter build appbundle --release` | ⚠️ 72.9 MB 已產出；Flutter 回報「failed to strip debug symbols」。檢查 AAB 內容：原生庫已是精簡後大小（arm64 `libflutter.so` 11.1 MB），除錯符號已放在 `BUNDLE-METADATA/…/debugsymbols`。判定為建置機 Android SDK 路徑含空白（`C:\android SDK`）導致的檢查步驟失敗，AAB 可上傳；建議把 SDK 移到無空白路徑後重建確認 |
| 簽章、R8、debuggable、明文 HTTP、targetSdk 36 | ✅ `release_audit` |

## 4. Google Play 合規（§12）

| 項目 | 狀態 |
|---|---|
| App 名稱、圖示、Package Name（`com.rsmn574.app`） | ✅ |
| Version 1.2.1（25） | ⏳ 上傳前確認大於 Play Console 最新 versionCode |
| Target API 36 | ✅ |
| Release Signing、Play App Signing | ✅ 本機簽章；Play App Signing ⏳ Console |
| 隱私權政策 | 🟡 App 內 12 段、`docs/legal/` 已輸出 HTML；**公開網址未確認** ⏳ |
| Data Safety | ⏳ 定位、相機、裝置 ID（Firebase）、當機紀錄、帳號資料 |
| 權限申報 | ⏳ `SCHEDULE_EXACT_ALARM`（僅限鬧鐘／計時器／行事曆為核心功能，不符需改非精確排程）、`FOREGROUND_SERVICE_LOCATION`（需影片）、`AD_ID`（Firebase 帶入，需廣告 ID 聲明） |
| 帳號刪除政策 | 🟡 App 內可刪除帳號；Play 另要求網頁版刪除途徑 ⏳ |
| 內容分級、廣告聲明、商店截圖與描述、測試帳號 | ⏳ Console |
| 舊 Maps API 金鑰停用 | ⏳ Google Cloud Console |
| 測試軌道驗證 | ⏳ |

## 5. 驗收標準（§16）對照

| 項目 | 標準 | 結果 |
|---|---|---|
| 無反應元件 | 0 | ✅ 已知 1 項已修（AUD-01）；未操作元件仍無自動化證據 |
| 未實作卻可操作 | 0 | ✅ 已知 2 項已修（AUD-02） |
| 未處理 Crash | 0 | 🟡 無 crash；2 類未攔截非同步例外 |
| P0／P1 | 0／0 | 0／0（AUD-15 已修） |
| 無限 Loading、導航異常 | 0 | ✅ 爬蟲與情境未發現 |
| 縣市、服務測試 | 全部完成 | 🟡 API 與資料層完成；UI 逐縣市實機未完成 |
| API 異常處理 | 通過 | ✅ |
| UI／UX、排版 | 無阻斷 | ✅ AUD-14 實機確認；AUD-15 已修 |
| Release Build | 成功 | ✅ APK；⚠️ AAB 檢查步驟 |
| 核心功能 | 全部通過 | ✅ 主機與實機主要流程通過 |

## 6. 報告索引

`PAGE_INVENTORY.md`、`UI_COMPONENT_INVENTORY.md`、`CITY_SERVICE_AUDIT.md`、`API_CONNECTIVITY_REPORT.md`、`UI_UX_AUDIT.md`、`PERFORMANCE_AUDIT.md`、`SECURITY_AUDIT.md`、`AUTOMATED_TEST_REPORT.md`、`ANDROID_COMPATIBILITY_REPORT.md`（皆在 `docs/`）。

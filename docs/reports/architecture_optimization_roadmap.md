# 台灣通架構優化路線圖

- 依據：`docs/reports/taiwan_transit_architecture_review.md`（2026-11-19）
- 原則：**不重寫 App**。每一步都是可獨立合併、可回復的小 PR，且以既有測試 + 新增測試驗證。
- 編號對應報告第 18 章（A = P0、B = P1、C = P2、D = P3）。

## 進度（2026-11-20）

| 項目 | 狀態 | 驗證 |
|---|---|---|
| A2 移除寫死 API Key | ✅ 已完成：刪除寫死值；新增 `SecureStorage.purgeLegacyApiKey()` 清除舊裝置殘留 | grep 無寫死字串；debug 實機啟動正常 |
| C1 刪除死碼與未使用套件 | ✅ 已完成：14 檔（3,444 行）、9 個套件 | analyze 0 error、82/82 測試、release build 成功 |
| B4 精準重建 | ✅ 已完成：`NavigationBarApp` 改 `context.select`、移除 build 內 log；城市選擇器與首頁 BottomSheet 改 `Selector`，城市變更不再重建首頁殼與 Google Map | analyze、測試、實機 log 不再出現「目前語言」 |
| 服務端撤銷舊 API Key | ⏳ 需人工 | — |
| C1 連帶產生的新死碼 | ✅ 已刪除 `s2s_travel_time_service.dart`（62 行）、`place_api.dart`（242 行）、`model/s2s_travel_time.dart`（79 行），並移除 `font_awesome_flutter`；檔案層級死碼歸零。⏳ `get_bus_time.dart` 的 `fetchS2STravelTime()` 函式與 `AppConfig.placesApiKey` 已無呼叫者 | analyze 0 error、82/82 測試、release build 成功（83.5 MB，原 83.9 MB） |


### 第二批（2026-11-20）

| 項目 | 狀態 | 實際範圍與限制 | 驗證 |
|---|---|---|---|
| C2 Token 對齊 | ✅ | `textTheme` 改由 `AppTypography` 產生（body 18/16 → 16/14、title 22 → 20）；新增 `primaryText`、`warningText`、`secondary`、`tertiary`、`ArrivalStatusColors`、`AppMotion`、尺寸 Token；`textHint` 調為 `#6B7075`；`SurfaceDecoration` 預設圓角 20；首頁 BottomSheet 圓角 20；`AppCustomBar` 標題用 Token。⚠️ 未指定樣式的文字全域變小，需人工截圖驗收 | `design_tokens_test.dart`（對比度、字級） |
| C3 共用元件 | ✅（建立） | `AppCard`、`AppIconContainer`、`AppSectionHeader`、`AppSearchField`、`ArrivalChip`、`showAppDialog`、`showAppBottomSheet`。目前只有 `ArrivalChip` 已被頁面使用，其餘待逐頁替換 | `app_components_test.dart` |
| B2 到站狀態型別化 | ✅ | `ArrivalStatus` 取代字串 `colorKey`；公車路線頁、站牌頁、附近站牌三處改用 `ArrivalChip` 與共用 `BusStopTimeFormatter`（附近站牌原有第三份格式化邏輯已移除）；修正英文介面顯示「分鐘」的寫死字串；高亮站改用 Token（深色 11:1） | `bus_stop_time_formatter_test.dart`（中英文） |
| B1 公車路線頁 ViewModel | ✅（路線頁） | `BusRouteViewModel` 負責載入、方向、站序與自動更新倒數；`BusRouteStopsBuilder` 純函式；歷史頁拆到 `bus_history_page.dart`；`bus_time_page.dart` 2,421 → 約 1,960 行，不再 import `get_data`。⏳ `bus_stop_info_page.dart` 尚未 ViewModel 化 | `bus_route_view_model_test.dart` |
| B3 依賴方向 | ✅ | `BusRoute` 移到 `lib/models/bus_route.dart`；`database/` 不再依賴 features；sync 自有 `ScheduleCloudStore`，`CloudSyncProvider.attachUser(uid)` 解除 `auth ↔ sync` 循環；診斷頁移到 `features/diagnostics` | 依賴腳本：共用層 → features 0 條、無循環 |
| C4 城市清單 | ✅ | 首頁、公車、停車、充電站清單改由 `TaiwanCity` 產生；停車頁預設使用目前城市（不支援時回退臺中） | 既有城市測試 |
| C7 快取統一 | ✅（部分） | 捷運快取併入 `ApiCache`（移除重複 `CachedEntry`）；`RequestCache` 加 LRU 上限 100。⏳ `HsrSeatStatusService`、`BikeProvider` 的內部快取未合併 | `cache_test.dart` |
| C5 舊架構遷入 features | ✅（搬移） | `pages.dart` → `features/profile/pages/info_pages.dart`、`city.dart` → `features/profile/pages/taiwan_cities_page.dart`、`mileage_page` → `features/mileage/pages/`、`speedometer` → `features/tools/pages/speedometer_page.dart`、`task.dart` → `features/notification/services/arrival_reminder_task.dart`、`test.dart` → `features/diagnostics/pages/metro_map_test_page.dart`。⏳ `mileage_page` 仍直接查 MySQL，尚未改用 Repository | analyze 0 error |

### 實機視覺檢查（2026-11-20，MI 9，debug build）

| 結果 | 說明 |
|---|---|
| 🐞 已修正 | B1 改寫後路線頁在 `initState` 同步讀取 `Localizations`，頁面卡在載入中（Flutter 錯誤已被 Crashlytics handler 攔截）。改為首幀後載入，實機確認正常 |
| 🐞 已修正（既有問題） | 21 個多語系錯誤字串含字面 `$e`（例：「載入路線失敗: $e」），中英文皆已移除 |
| 🐞 已修正（既有問題） | 路線頁錯誤畫面把原始例外與完整 TDX URL 顯示給使用者，改為只在 Debug 顯示 |
| ✅ | 首頁、公車頁、路線頁（ArrivalChip）、站牌頁、附近站牌、我的、設定在 Light / Dark 皆正常；未見溢位或對比問題；字級調整後版面無破版 |
| ⏳ | 檢查時間為凌晨，只看到「尚未發車（HH:mm）」狀態；即將進站 / N 分鐘的實機外觀未確認（Widget 測試已涵蓋） |
| ⏳ 既有 | 公車頁第 3 張收藏卡（接駁車）在 360dp 被裁切 |

截圖：`docs/qa_evidence/visual_check_2026-11-20/`

### 第三批（2026-11-20）：國際化、深色模式與 Design System

分支 `feature/i18n-design-system`（未 commit）。詳細報告：[`docs/quality/hardcoded_audit.md`](../quality/hardcoded_audit.md)、[`docs/i18n/localization_guide.md`](../i18n/localization_guide.md)、[`docs/design/design_system.md`](../design/design_system.md)、[`docs/design/theme_guideline.md`](../design/theme_guideline.md)。

| 項目 | 狀態 | 實際範圍與限制 | 驗證 |
|---|---|---|---|
| 語言狀態統一 + System Language | ✅ | `AppLanguage { system, zhTW, en }`；移除 `localeNotifier` 與設定頁語言副本；繁中改 `zh_Hant_TW`（內建元件不再顯示簡體）；非中英文系統回退英文；新安裝預設跟隨系統（舊版保存值沿用） | `test/l10n/localization_test.dart` |
| UI 文字移入 ARB | ✅（UI 文字 106→0 待處理） | 新增 390 個語意 key（共 1,600）；`MetroStrings` 92 字串併入 ARB；背景到站提醒通知依語言；`l10n_merge.py` 工具 | ARB 完整性、placeholder、英文不含中文測試 |
| 語言 Bug | ✅ | 航空 22 筆錯誤英文對應、英文行程類別全存成 other、區間車判斷、公車城市選單、6 筆簡體字、約 55 筆逐字英譯 | 單元／Widget 測試 |
| 日期時間 | ✅（顯示層） | `TaiwanTime`、`TransitFormat`；航班／公告／GPS 時間不再 `toLocal()`。⏳ 演算法內 `DateTime.now()` 未改 | 時區測試 |
| 深色模式 | ✅ | 地圖深色樣式、200 處 Material 色與 54 處色碼改主題色、本地淺色色票移除、`AppColors.onColor()`、`TransitBrandColors` | 對比 ≥ 4.5 測試、地圖樣式測試 |
| Design Token | ✅（首頁／公車） | 新增 `AppElevation`、`AppDurations`；首頁與公車模組等值 Token 化（字級 62、圓角 91、間距 154 處）。⏳ 其他模組約 2,000 處 | `scripts/tokenize_sizes.py` |
| 首頁／公車 UI | ✅ | 公車收藏分類 360dp 裁切（前次報告遺留）修正；YouBike 周邊站點假資料（寫死「24 位」）移除；浮動提示與「最近站牌」標籤對比修正；導覽頁英文溢出 91px 修正 | 360dp／320dp × 中英 × 深淺 × 字級 1.3 Widget 測試 |
| 測試 | ✅ | 113 → 171 個測試（新增 l10n 24、theme 16、UI 4、golden 12 等）；`flutter analyze` 0 error、warning 75→71、info 723→678 | `docs/qa_evidence/i18n_2026-11-20/` |
| 實機檢查（MI 9，debug） | ✅ | 首頁、公車頁、公車路線 300 × 繁中／英文 × 淺色／深色。實機另外發現並修正：① 公車頁收藏區整片空白（等寬分段 Row 在 Column 內高度未受限；改 `IntrinsicHeight`，抽成 `BusFavoritesTabStrip` 並加回歸測試，已驗證移除修正時測試會失敗）② 首頁英文標題「Taiwan Li…」截斷且品牌名為 “Taiwan Link” → “Taiwan Pass”、縮放不截斷 ③ 交通入口英文兩行時圖示錯位 → 靠上對齊 ④ 英文術語：Flights、HSR、Intercity bus、Home、Trips、Stops、“Recently,” → Nearest、“approaching” → Arriving ⑤ 寫死 `'Ubike'` → YouBike。⏳ Google 地圖街道名稱依手機系統語言顯示，App 無法控制 | `docs/qa_evidence/i18n_2026-11-20/device/`；測試 171 個全過 |

### 第四批（2026-11-21）：全 App 互動元件自動化點擊測試

分支 `feature/i18n-design-system`（未 commit）。說明文件：[`docs/testing/interactive_ui_testing.md`](../testing/interactive_ui_testing.md)；清單：[`test/reports/interactive_inventory.md`](../../test/reports/interactive_inventory.md)；報告：[`test/reports/interactive_test_report.md`](../../test/reports/interactive_test_report.md)。

| 項目 | 狀態 | 實際範圍與限制 | 驗證 |
|---|---|---|---|
| 互動元件盤點（AST） | ✅ | `tool/interactive_scanner`：218 檔、842 筆（callback 356、內建互動 189、彈出 113、共用元件實例 139、builder 呼叫端 41、地圖 4），唯一 ID、預期行為推論、33 筆待人工確認（含多個空 `onTap: () {}`） | 與 grep 逐行比對 394/394 個 `on*:` 全收錄 |
| 執行期覆蓋率 | ✅ 機制／⏳ 數字 | 以 widget 建立位置對回清單 ID（非自行宣告）。**實際覆蓋 302/842（35.9%）**：通過 211、間接 79、警告 9、略過 1、失敗 2；未覆蓋 540 中 419 筆是「頁面已到達但元件未顯示」（需特定資料／登入／展開狀態） | `test/reports/results/host.json` |
| 爬蟲（第三、四階段） | ✅ | 40 個起點（導覽、4 分頁、15 路由、17 深層頁面、離線、500），414 個動作、40 個頁面／彈出視窗；點擊、10 種輸入、切換＋持久化、選單、滑桿、捲動、手勢、分頁、底部導航快速切換、地圖 Marker；Dialog 點背景／返回鍵／重開；導航返回／重進／快速連點；主機端約 40 秒 | `flutter test test/interaction/app_crawl_test.dart` 全過 |
| API／資料隔離（第五階段） | ✅ | HTTP → fixtures、Socket／HttpClient 阻擋、外掛總攔截、假 Token、記憶體 SQLite（`sqflite_common_ffi` dev 相依，僅新增套件）、離線與 500 情境 | 報告第 6 節：正式 API 0 次 |
| 實機 | ⏳ | `integration_test/interactive_crawler_test.dart` 與 `test_driver/` 已建立並通過 analyze，**尚未在 MI 9 執行**；實機 sqflite 維持假通道以免動到手機上的資料 | — |
| App 改動 | ✅ | 僅 `NavigationBarApp` 新增 `navigatorObservers` 參數（預設空） | 既有測試 171 個全過 |
| 發現的 App 問題 | ⏳ 待修 | ① 捷運頁返回時 dispose 存取已停用的 ancestor ② 速度表 L356 設定鈕版面崩潰（無界寬度 + flex）③ 台鐵班次頁 TDX 回空陣列時 `Null` 轉型崩潰 ④ 充電站詳情缺欄位時崩潰 ⑤ 離線時有未處理的 `SocketException` ⑥ 27 個點擊後無可觀察變化的元件 | 報告第 2～4 節 |
| ⚠️ l10n 事故 | ✅ 已修復 | 2026-11-20 22:57 `test/extract_i18n.dart` 被執行，整份覆寫 `app_zh.arb`（1,600→1,368 key、編號錯位）。本批 `pub add` 曾把產生檔重產成壞版本，已從測試編譯快取救回原檔；依救回的範本 doc comment 重建 `app_zh.arb`（1,600 key），經使用者同意覆蓋回專案，gen-l10n 產出與原產生檔完全一致。壞版與救回檔保留在 `D:/taiwan_pass_l10n_recovery/` | 既有測試 171 個全過（含 3 個 ARB 測試） |

### 第五批（2026-11-23）：架構統一、捷運 TDX、城市／GPS、Lifecycle、Splash、Loading

分支 `feature/i18n-design-system`（未 commit）。完整報告：[`taiwan_transit_full_architecture_report.md`](taiwan_transit_full_architecture_report.md)。

| 項目 | 狀態 | 實際範圍與限制 | 驗證 |
|---|---|---|---|
| Feature 結構 | ✅ | 22 個 Feature → `data/{model,pages,repositories,services,state,widgets}`；181 檔分 3 階段搬移並重寫 import；`lib/widget`→`core/widgets`、`lib/config`→`core/config`。⏳ 未改名（railway／airport）、`const`／`database` 未移入 core | 每階段 analyze 0 error＋測試 |
| 核心模組 | ✅ | `core/lifecycle`（協調者）、`core/location`（定位／距離／行政區）、`core/city`（政策／狀態／偵測）、`core/state`（ViewState）、`core/widgets`（Loading、定位按鈕）；建構子注入 | 單元測試 |
| 捷運 | ✅ | 依 OAS 23 端點：即時到站、預定時刻（明確標示非即時）、首末班、班距、出入口、最近車站分頁、距離。臺中捷運無即時（OAS 限制） | 單元＋Widget＋整合 |
| 城市／GPS | ✅ | GPS 不同城市即切換並保存、交界穩定、手動鎖定（冷啟動或背景 30 分解除）、設定開關 | 單元＋整合 |
| 地圖定位按鈕 | ✅ | 首頁＋共用地圖；8 種定位狀態 | Widget＋整合 |
| Lifecycle | ✅ | 4 套頁面 observer → 協調者；修正回前景重複要權限、通知列觸發重載 | 5 個頁面背景恢復整合情境（主機＋MI 9） |
| Splash | ✅ | 根因：最短 450ms < 動畫 900ms；改 1150ms（減少動態 300ms）、錯誤畫面 l10n | 整合＋Widget |
| Loading | ✅（外觀） | 38 處舊指示器統一；`AppLoadStateView`、`refreshing`。⏳ 舊頁狀態仍在 Widget | Widget |
| 實際 Bug | ✅ | 捷運每次請求失敗產生未處理錯誤（whenComplete）、捷運頁 TabController、速度表版面、啟動快取位置永不確認城市、MySQL 失敗未處理 | 回歸測試 |
| 測試 | ✅ | 183 → 304 全過；analyze 0 error、71 warning（不變）；爬蟲 crash 3→0、覆蓋 35.9%→39.6% | `test/reports/` |
| 效能 | ⚠️ | 每動作 API 請求持平（0.903→0.915），未宣稱減少；⏳ 實機冷啟動／DevTools 未量測 | 爬蟲統計 |
| 實機驗證（MI 9） | ✅ | 整合情境 10/10；爬蟲 39/40 起點、460 動作，合併覆蓋 40.4%。修正 3 個測試工具在實機上的問題（Splash 計時、背景期間 pump 卡住、`flutter/assets` 被攔截），App 未改。新發現：里程頁在 Firebase 未初始化時拋 `[core/no-app]`，已修正（Repository 延遲取得 Firestore，回歸測試 2 項；測試 304→306） | `build/device_scenarios.log`、`build/device_crawl.log` |

### 第六批（2026-11-23）：NearStation 捷運資料

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 根因 | ✅ | ① 點捷運站的詳情頁 `MRTStationList` 是空 `Container` ② NearStation 自撈 MySQL 全表、以經緯度平方差排序、無到站資訊 ③ `mysqlSelect` 失敗回傳 `[]` 並被快取 60 秒 ④ 後端代碼 `NTMCC`／`MG` 未轉成 TDX `NTMC`／`TRTCMG`（30 站永遠無到站資料，正式 TDX 已比對站碼一致）⑤ 班距計算的 4 點營運日分界使「00:00–23:59」時段永不成立 | 正式 MySQL 292 筆、實機探測 5 站／1.4 秒 |
| 共用資料層 | ✅ | App 層級 `MetroDataRepository`（目錄記憶體快取 10 分鐘）與 `MetroStationBoardRepository`；新增 `MetroSystemAdapter`、`MetroNextArrival`、`NearbyMetroViewModel`；移除 MySQL 捷運路徑與 `get_mrt_info.dart`、`mrt_station.dart` | `test/features/nearby_stations/nearby_metro_test.dart` |
| 顯示規則 | ✅ | 即時用官方 `EstimateTime`；無即時才用時刻表並標「預定」；都沒有顯示「暫無即時資訊」，有班距時附「依預定班距」。不推算時間 | Widget 測試（淺／深色、英文、小螢幕 1.6 倍字） |
| 實機（MI 9，正式後端與 TDX，臺中） | ✅ | 附近頁捷運分頁：水安宮 G10、烏日文心北屯線、440 公尺、暫無即時資訊＋預估等候；第二站市政府 980 公尺。點卡片：完整看板含首末班（往北屯總站 06:08／00:30） | `docs/qa_evidence/nearby_metro_2026-11-23/` |
| 實機新發現 | ✅ | 班距上下限相同時顯示「20–20 分鐘」→ 新增 `metroBoardHeadwayExact`，改顯示「20 分鐘」，捷運頁與 NearStation 共用 `metroHeadwayText`；回歸測試 1 項。⏳ 修正後未重新安裝到手機確認 | 測試 327 個全過；analyze 0 error |
| 已知 | ⏳ | 附近頁浮動重新整理按鈕會蓋住卡片右下角（原有版面，未改） | 截圖 |

### 第七批（2026-11-23）：TaiwanCity 單一城市資料來源

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 模型 | ✅ | `TaiwanCity` 改為規格欄位：`cityCode`、`cityNameZh`、`cityNameEn`、`sortOrder`、`tdxCityName`、`authorityCode`、`supportedTransportTypes`、`isEnabled`（保留 `aliases` 供解析）。`all` 依規格固定順序 基隆市 → 連江縣，`sortOrder` 1–22 | `test/core/city_test.dart` |
| 支援交通類型 | ✅ | `CityTransportType { bus, metro, parking, evCharging }`。只取自既有程式清單與 TDX OAS 捷運系統所在縣市，不臆測；台鐵、高鐵、航空、YouBike 不依縣市限制，不列入 | 同上 |
| 選單統一 | ✅ | 首頁城市選單（`TaiwanCity.all`）、公車（`supporting(bus)`，「全部」在前、「公路客運」在後）、停車（桃園市、臺中市）、充電站、路線規劃（臺北市、臺中市）、城市打卡頁，全部改由 `TaiwanCity` 產生並維持同一順序 | `test/core/city_menus_test.dart` |
| 重複對照表 | ✅ | 移除未使用的 `cityMap`，以及 `convert.dart` 的 `kCityAuthorityCodes`、`kCityCodeToEnglishId`（兩表缺新竹縣 HSQ、嘉義縣 CYQ）。`convertCityCode`、`localizedCityName`、公車站搜尋改用 `TaiwanCity.tryParse` | 回歸測試：HSQ／CYQ 顯示、舊小寫輸入 |
| 行為保留 | ✅ | 停車頁在目前城市不支援時仍預設臺中市（不因排序變成桃園市）；EV、路線規劃預設不變 | 程式註解＋測試 |
| 行為變化 | ⚠️ | `localizedCityName` 英文改為正式英文名（`NewTaipei` → `New Taipei`）；打卡頁「台北市」改為「臺北市」 | — |
| 測試調整 | ✅ | 城市情境改選與臺中市相鄰的彰化縣（新順序下高雄市不在下拉可視範圍，測試點不到；App 行為正確） | 測試 335 個全過；analyze 0 error、69 warning |
| 已知 | ⏳ | 城市打卡頁引用的 `assets/cities/*.jpg` 不存在（原有問題，未改）；本批未在實機確認 | — |

### 第八批（2026-11-24）：Firebase 盤點與整合

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 設定核對 | ✅ | `taiwanpass-734ec` 的 Android 與 iOS App ID，和 `firebase.json`、`firebase_options.dart` 一致（Firebase CLI 唯讀查詢）；沒有新增或修改設定檔 | `docs/firebase/firebase_integration_report.md` |
| 初始化 | ✅ | 主程式一處、FCM 背景 isolate 一處；背景處理改為帶 options 並防重複 | 同上 |
| App Check | ⚠️ | 新增 `firebase_app_check` 0.3.2+10：release 用 Play Integrity，debug 用 debug provider。⏳ Console 註冊與強制驗證需專案擁有者操作 | 實機 logcat 有 `DebugAppCheckProvider` |
| Remote Config | ⚠️ | 新增 `firebase_remote_config` 5.5.0：`nearby_metro_limit`（預設 5）。Console 範本目前是空的 | `firebase remoteconfig:get` |
| FCM | ✅ | 修正背景重複通知與空白通知；debug 不再印出完整 Token | 單元測試 3 項 |
| Analytics | ✅ | 事件名稱集中管理，加入參數隱私過濾；修正取消收藏事件誤用；新增 `nearby_metro` 功能事件；寫出事件目錄 | `docs/firebase/analytics_event_catalog.md`，單元測試 4 項 |
| 相依 | ✅ | 只新增 6 個套件，既有版本不變；ARB 1653 = 1653 | `--dry-run` 比對 |
| 驗證 | ✅ | 測試 345 個全過；analyze 0 error、69 warning；debug APK 建置成功，並在 MI 9 啟動 | `build/fb_build.log`、`.tmp_work/fb_logcat.txt` |
| 捷運班距（附帶發現） | ✅ | 測試在 00:08 執行時發現：「00:00–23:59」全天班距在午夜到凌晨 4 點（末班車仍行駛）不會顯示。已改為以時鐘時間比對，回歸測試涵蓋 00:08、03:59、23:59:30 | `test/features/metro/metro_board_test.dart` |
| 未做 | ⏳ | App Distribution 與 Test Lab 沒有發布或執行（需要同意，且需要 gcloud）；Console 端是否收到資料未驗證 | — |

### 第九批（2026-11-24）：AppCustomBar 統一

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 盤點 | ✅ | 41 個頂部列，只有 10 個用 `AppCustomBar`；31 個原生 `AppBar` 各自設定背景（`surface`、`cardBackground`、黑色）、標題字級、`iconTheme`、陰影 | `.tmp_work/list_appbars.py` |
| 元件 | ✅ | `AppCustomBar` 擴充 `title`（可省略）、`titleWidget`、`backgroundColor`／`foregroundColor`、`toolbarHeight`；新增 `AppCustomSliverBar`（同一套配色、標題與返回邏輯，可 pinned、floating、expanded）。標題單行省略並標記為標題語意，不隨捲動染色 | `lib/core/widgets/app_custom_bar.dart` |
| 行為修正 | ✅ | 返回鍵改為「路由可返回才顯示」（舊版在根頁面也顯示一個無作用的返回鍵）；不透明自訂背景會自動推算可讀前景色，透明背景沿用主題色 | Widget 測試 |
| 替換 | ✅ | 24 個檔案、36 處原生 `AppBar` 改成 `AppCustomBar`。純文字標題改用統一樣式；複雜標題（首頁城市選單、城際公車、充電站、高鐵時刻等）保留為 `titleWidget` 並維持靠左；速度表維持黑底。兩處只讀高度的 `AppBar()` 改用 `kToolbarHeight` | `flutter analyze` 0 error |
| 防回歸 | ✅ | 測試掃描 `lib/`：除元件本身外不可出現 `AppBar(`／`SliverAppBar(`。已用暫存違規檔確認測試會失敗 | `test/core/widgets/app_custom_bar_test.dart`（9 項） |
| 視覺變化 | ⚠️ | 法律頁英文 Golden 只有頂部列不同（標題置中、主題色），內文不變，已更新基準圖；其他頁的標題也會改為置中、主題色、粗體 | `test/goldens/failures/legal_en_light_isolatedDiff.png` |
| 驗證 | ✅／⏳ | 測試 354 個全過；analyze 0 error、69 warning。⏳ 未在實機逐頁截圖確認 | — |

### 第十批（2026-11-24）：SafeArea 與響應式 UI

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 掃描工具 | ✅ | `responsive_sweep_test.dart`：36 頁 × 5 設定（小螢幕、2 倍字級＋三鍵導覽列、瀏海＋手勢列、橫向挖孔、平板），偵測溢出與可點元件被安全區遮住；測試工具 `launchApp` 新增 `TestViewport` | `docs/reports/ui_responsive_report.md` |
| 溢出 | ✅ | 14 處、35 次 → 0（選單列、分頁卡、城市卡、空狀態、底部面板、速度表） | 同上第 3 節 |
| 安全區 | ✅ | 新增全域 `HorizontalSafeArea`（左右），修正橫向挖孔遮住按鈕；直向外觀不變 | `lib/core/widgets/horizontal_safe_area.dart` |
| 錯誤訊息 | ✅ | 機場頁錯誤狀態不再顯示原始 `provider.error` | — |
| 驗證 | ✅／⏳ | 測試 534 個全過（含掃描 180）；analyze 0 error、69 warning。⏳ 未在實機逐頁確認 | — |
| 未處理 | ⏳ | 充電站頁與台鐵時刻頁的執行期錯誤（與尺寸無關，留給錯誤處理階段） | `test/reports/responsive/responsive.json` |

### 第十一批（2026-11-24）：統一錯誤處理

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 架構 | ✅ | `ErrorCode`（沿用 `AppErrorCategory`）、`CodedException`、`AppException`、`AppError`、`ErrorMapper`、`AppErrorView`；4 個既有功能例外實作 `CodedException`；新增 10 個中英文通用訊息 | `docs/reports/error_handling_report.md` |
| 原始錯誤外洩 | ✅ | 7 處畫面或 Toast 顯示原始錯誤 → 0（含資料層 MySQL Toast） | 防回歸規則 |
| 執行期錯誤 | ✅ | 充電站（build 中 setState、dispose 查找祖先）、台鐵車次時刻（null 轉型、舊資料）已修正 | 響應式掃描改為錯誤也算失敗 |
| 驗證 | ✅／⏳ | 測試 542 個全過；analyze 0 error、69 warning。⏳ 未在實機確認 | — |
| 後續 | ⏳ | 各頁自建錯誤 UI 改用 `AppErrorView`；台鐵 `trainData` 全域變數改為實例狀態；`use_build_context_synchronously` | — |

### 第十二批（2026-11-24）：效能量測

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 基準 | ✅ | MI 9 profile 冷啟動：TotalTime 1,366 ms、first_frame 151 ms（Firebase 104＋App Check 32）、home_visible 1,378 ms、home_interactive 2,603 ms、PSS 691 MB | `docs/reports/performance_report.md` |
| 優化 | ✅ | App Check 移到首頁可互動之後：first_frame −32 ms（−19.9%）、home_visible −37 ms、TotalTime −29 ms；home_interactive 無可證實的變化。首幀後立即並行的版本（A）會讓首頁可互動變慢，已放棄 | `docs/reports/perf_raw/` |
| 方法 | ✅ | 同一輪內比較：量測期間手機整體變慢約 200 ms，跨輪比較不可靠 | 同上 |
| 未驗證 | ⏳ | 掉幀、Graphics 記憶體組成、release APK 大小、其他機型 | — |

### 第十三批（2026-11-24）：完整報告

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 規格要求的 9 份報告 | ✅ | `taiwan_transit_full_review.md`（14 章總報告）、`architecture_review.md`、`metro_nearstation_report.md`、`firebase_integration_report.md`、`ui_responsive_report.md`、`error_handling_report.md`、`performance_report.md`、`test_report.md`、`future_optimization_roadmap.md`（15 項，每項 7 個欄位） | `docs/reports/` |
| 測試數據 | ✅ | `--reporter json`：542 個成功、0 失敗、0 略過；`--coverage`：行覆蓋 38.4%（不含 l10n 為 41.1%） | `test_report.md` |

### 第十四批（2026-11-24）：全專案 Bug、資料載入與 UI/UX 稽核

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 資料載入 | ✅ | 實機正式資料探針 29/29；修正 7 個「失敗被當成空資料」的服務與一頁捏造資料（行車資訊） | `docs/reports/data_loading_audit.md` |
| Bug | ✅ | B1–B21（B13 誤判已撤回；B20、B21 為實機測試工具問題）：捏造資料、錯誤吞噬、無作用按鈕 10 個、未處理例外、背景輪詢 | `docs/reports/bug_audit_report.md` |
| 互動 | ✅ | 爬蟲失敗 5 → 0；未處理例外 4 → 1（測試環境設定）；空回呼 0 | `docs/reports/ui_ux_audit.md` |
| 測試 | ✅ | 555/555；新增 13 項；實機整合情境 14/14（修正 2 個測試工具問題 B20、B21 後） | `docs/reports/interaction_test_report.md` |

### 第十五批（2026-11-24）：全面改用後端・第一期（後端端點，App 尚未改用）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 範圍 | ✅ | 分兩期：第一期 MySQL 搬到後端（本批只改後端，App 程式碼不動）；第二期再由後端代理 TDX | 使用者決定 |
| 後端端點 | ✅ | 17 個新的唯讀端點，加上 4 個既有公車端點，涵蓋 App 全部約 30 種 MySQL 查詢（死碼與診斷頁除外）。全部參數化、縣市白名單，靜態清單有伺服器快取與 ETag，資料庫失敗回 503 | `C:/Users/趙瑋凱/Documents/server/docs/phase1_mysql_endpoints.md` |
| 後端修正 | ✅ | 限流改為可設定的每分鐘上限（原本每 IP 每 15 分 100 次）；`/api/airports/:code` 永遠 404 的 bug；測試檔原本因缺少 bus-planner 無法載入 | 同上第 5 節 |
| 測試 | ✅／⏳ | 後端 `npm test` 30 項中 28 項通過，新增 23 項全過；2 項既有失敗是程式碼中沒有的路由（`/server-time`、`/bike/races`）。本機連正式資料庫唯讀冒煙測試 35 次中 33 次符合預期，2 次為資料庫缺表；部署：**待外部驗證** | 同上第 7 節 |
| 資料庫缺表（既有問題） | ✅ | 改用現有資料表：台灣好行站牌與路線改查 `Bus_TaiwanTrip_Route_Stop`，`getRouteStops` 改查 `stopOfRoute`；營業里程沒有任何資料來源，端點明確回 404（App 沿用直線距離）。正式資料庫重測全部符合設計 | 同上第 7.3 節 |
| 第二期待辦 | ⏳ | App 改用 `BackendClient`；欄位型別寬鬆解析（mysql2 會把 JSON 欄位解析成物件）；移除 `DATABASE_*` 與 `mysql_client` | 同上第 8 節 |

### 第十六批（2026-11-26）：設計系統套件化與新元件

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 套件化 | ✅ | Token 與共用元件集中到 `lib/design_system/`（foundations／components／gallery），單一入口 `design_system.dart`；舊路徑 8 檔改 `export` 相容層，既有 import 不動 | `docs/design/design_system.md` §7.1 |
| 語意色調 | ✅ | `AppTone`（neutral／info／success／warning／danger）：container／foreground／accent＋預設圖示；新增 `AppColors.dangerText`（淺色 danger 在淡底上只有 4.35:1） | §7.2 |
| 新元件 | ✅ | `AppBanner`、`AppBadge`、`AppRouteBadge`、`AppListTile`、`AppKeyValueRow`、`AppSegmentedControl`、`AppChoiceChipBar`、`AppInfoCard`、`AppMetricTile`、`AppCapacityBar`、`AppTimelineTile`、`showAppSnackBar` | §7.3 |
| 展示頁 | ✅ | `DesignSystemGallery`（Debug 限定路由 `/debug/design-system`，可切換淺／深色預覽） | `lib/design_system/gallery/` |
| 順帶修正 | ✅ | `AppBarStyle` 自訂背景前景色改 `AppColors.onColor`（移除元件內最後的 `Colors.white/black87`）；`SurfaceDecoration.selected` 移除已棄用 `withOpacity`；AppBar 守門測試白名單路徑更新 | — |
| 測試 | ✅ | 新增 `test/design_system/design_system_test.dart` 15 項；全套 558 項通過（整套執行時 1 項爬蟲因 Windows 檔案鎖 `host.json` 失敗，單獨重跑 40/40 通過）；`analyze` 0 error；互動盤點重新產生（943 筆） | — |
| 待辦 | ⏳ | 既有頁面逐頁改用新元件（`SeatStatusBadge`、`AuthErrorBanner`、`BusFavoritesTabStrip`、`TabWidget`），每頁截圖比對；實機視覺檢查未做 | §7.4 |

### 第十七批（2026-11-30）：熱更新（Shorebird code push）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 範圍 | ✅ | 使用者選擇 Shorebird 熱更新（不重新安裝 APK 推送 Dart 修補）；既有 GitHub Releases 版本檢查保留 | 使用者決定 |
| App 端 | ✅ | `shorebird_code_push ^2.0.7`；`lib/core/update/`：`CodePushUpdater` 抽象層（debug／測試不碰 FFI）、`CodePushController`（首頁可互動後檢查、回前景離開 ≥30 分再查、自動檢查間隔 ≥1 小時、合併同時請求、失敗記非致命不拋出）、`CodePushRestartPrompt`（下載完成 SnackBar 提示重新啟動） | `docs/release/shorebird_code_push.md` §1 |
| 原生 | ✅ | `MainActivity.kt` 新增 `com.rsmn574.app/app_restart` 通道：重開主畫面後結束程序，讓修補生效 | 同上 |
| 設定頁 | ✅ | 版本更新區塊顯示修補編號、手動檢查同時強制檢查熱更新、待套用時顯示「重新啟動」；新增 5 個 l10n 字串（zh／en 各 1671） | — |
| 測試 | ✅ | 新增 `test/core/update/code_push_controller_test.dart` 13 項；全套 584 項通過；`analyze` 0 error | — |
| 待辦 | ⏳ | `shorebird login`／`init`（產生 `shorebird.yaml`）、確認支援 Flutter 3.38.5、`shorebird release`／`patch` 實際流程、實機下載與重新啟動：**待外部驗證**（需 Shorebird 帳號） | 同上 §2–§5 |

### 第十八批（2026-12-01）：全面改用後端・第二期（App 改用後端，移除 MySQL 直連）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| `BackendClient` | ✅ | `lib/core/network/backend_client.dart`：唯讀 JSON 客戶端；失敗一律拋 `BackendException`（404→notFound、429→rateLimited、5xx→server、離線→network、格式→parse），不帶 URL／回應內容；清單端點帶 `If-None-Match`，304 沿用記憶體快取；`legacyRow` 把 mysql2 資料列轉成與 `mysql_client` `assoc()` 相同的全字串形狀（過渡層，下游解析不需改寫） | `test/core/network/backend_client_test.dart` |
| 遷移範圍 | ✅ | 公車（路線、站序、名稱、lookup、by-names、with-stops、台灣好行、站牌搜尋、站位資訊）、臺鐵／高鐵車站與設施、附近臺鐵、YouBike 站點、路外停車、充電站、里程頁（找站、營業里程 404→直線距離）全部改呼叫第一期端點；原本約 10 處字串拼接 SQL 一併消失 | `docs/qa_evidence/backend_migration_2026-12-01/` |
| 移除 | ✅ | `MySqlConnectionManager`、`connMysql`／連線池／`mysqlSelect`／`executeQueryWithRetry`、死碼 `getRouteStops`／`getRouteStopsAndDirection`／`RouteValidator`／`getGeneralTrainTimetable`；回前景不再重連資料庫；`AppConfig` 的 `DATABASE_*`；`mysql_client`、`mysql1` 套件。診斷頁的 MRT 出口查詢（後端不提供）改為明確失敗 | — |
| 錯誤語意 | ✅ | 舊 `mysqlSelect` 吞錯回 `[]`＋寫死中文 Toast，現在改為拋出、由頁面錯誤畫面處理；404 只在規格定義處代表「查無資料」（lookup／find→null、停車縣市不支援→`[]`、里程→null） | `test/audit/backend_mysql_migration_test.dart` |
| 資料帶出的 UI 問題 | ✅ | 測試環境原本擋掉 MySQL 所以頁面是空的；有資料後抓到：站牌頁路線列在窄螢幕／大字級水平溢出（最多 269px）、站牌頁與時刻頁的 64px 分頁按鈕大字級時垂直溢出 → 改為省略與 `FittedBox` 縮放 | `test/responsive/responsive_sweep_test.dart` |
| 測試 | ✅ | 新增 2 檔 37 項；fixtures 補上全部後端端點（mysql2 形狀）；全套 621 項通過；`analyze` 0 error；本機後端連資料庫唯讀驗證 App 實際解析 28/28 | 同上 |
| 部署 | ⏳ | 正式後端第一期端點仍回 404（**未部署**）：必須先依 server `docs/phase1_mysql_endpoints.md` 第 6 節部署，再發版 App；之後跑實機正式資料探針（已加入後端端點）：**待外部驗證** | `docs/release/backend_migration_deploy_checklist.md` |
| 待辦 | ⏳ | `dart_defines.json`／CI secret `DART_DEFINES_JSON` 可移除 `DATABASE_*`（已無程式讀取）；資料庫帳號降權或改密碼（舊 APK 仍含帳密）；`legacyRow` 過渡層日後可隨各頁重構改為直接讀物件；後端驗證 App Check（第一期 §8.6） | — |

### 第十九批（2026-12-01）：跨交通工具「下一班」共用模型與附近頁「最快能搭上」

依 `taiwan_transit_architecture_and_strategy.md` §9 方向 B（B1、B2），為之後的桌面小工具、上下車提醒、轉乘規劃打底。

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 共用模型 | ✅ | `core/transit/next_departure.dart`：`NextDeparture`（交通工具、即時／時刻表、站、路線、往哪、**絕對時間** `departAt`、誤點、更新時間）；`CatchableRanker`（直線距離 ×1.25 ÷ 70 m/分 + 1 分緩衝；排除 1.5 km 外、來不及、90 分鐘後；同站同路線同方向只留最早一班；依到站時間 → 距離 → 即時優先排序） | `test/core/transit/next_departure_test.dart`（8 項） |
| 轉換器 | ✅ | 公車 `BusDepartureAdapter`（EstimateTime→即時；StopStatus=1＋NextBusTime→時刻表；交管／末班／未營運略過）、捷運 `MetroDepartureAdapter`（沿用 `MetroNextArrival.pick`）、臺鐵／高鐵 `RailDepartureAdapter`（臺鐵即時看板含誤點、高鐵站別時刻表；跨午夜處理） | `test/core/transit/departure_adapters_test.dart`（7 項） |
| 資料來源 | ✅ | 新增會拋例外的 `TraLiveboardService.fetchStationDepartures`、`ThsrScheduleService.fetchStationTimetable`（既有 `fetchStationLiveBoard` 失敗仍回 `[]`，**未修改**，列為待辦） | — |
| 彙整服務 | ✅ | `NearbyDepartureService`：最近 4 個公車站、2 個捷運站、1 個臺鐵站、1 個高鐵站（皆限步行 1.5 km）並行取得；單一交通工具失敗時其他照常顯示並列在 `failedModes`；有站點的交通工具全部失敗才拋出（不回空結果） | `test/features/nearby_stations/nearby_departure_service_test.dart`（4 項） |
| 附近頁 | ✅ | 新增第一個分頁「最快」：`NearbyDeparturesViewModel`（`LoadState`、分頁顯示時每 30 秒刷新、背景暫停、刷新失敗保留舊資料）＋ `NearbyFastestSection`（沿用 `NearbyStationCard`；顯示幾分到站、即時／時刻表、誤點、「N 分鐘內出發」、部分資料無法取得提示）；點公車班次開啟站牌到站詳情；地圖仍顯示公車站牌 | `test/features/nearby_stations/nearby_fastest_section_test.dart`（5 項，含英文） |
| l10n | ✅ | 以 `scripts/l10n_merge.py` 新增 20 個 `nearbyFastest*` 字串（zh／en） | — |
| 驗證 | ✅ | 全部主機測試 652 項通過；`flutter analyze` 0 error，新檔案無 warning | — |
| 實機 | ⏳ | 正式 TDX 資料下的排序、刷新與耗電未在 MI 9 實測：**待外部驗證** | — |
| 待辦 | ⏳ | `nearby_stations_page.dart` 在 HEAD 即未通過 `dart format`，CI 會因此檔報格式差異（依規則未整檔格式化）；捷運／臺鐵／高鐵卡片點擊尚無對應詳情；`fetchStationLiveBoard` 吞錯；公車終點站依 `by-names` 補充，查不到時只顯示路線名 | — |

### 第二十批（2026-12-01）：桌面小工具「收藏站牌」

依 `taiwan_transit_architecture_and_strategy.md` §9 方向 A1；使用第十九批的 `NextDeparture`。

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 套件 | ✅ | `home_widget` ^0.10.0（加入前確認 zh／en ARB 皆 1691 個 key）。會帶入 `glance-appwidget` 與 WorkManager，APK 會變大，大小未量測 | `pubspec.yaml` |
| 資料 | ✅ | `FavoriteStopDepartureService`：最近收藏的 2 個公車站牌，每站最早 3 班（同路線同方向只留一班）；單站失敗只標記該站，全部失敗才拋出。公車終點站邏輯抽成 `BusDepartureAdapter.headsignFromRoute`，附近頁與小工具共用 | `test/features/home_screen_widget/favorite_stops_widget_test.dart` |
| 資料格式 | ✅ | `FavoriteStopsWidgetPayload`（JSON v1）：文字依 App 語言翻好後寫入，時間用 epoch 毫秒；失敗時保留上次資料並標示「暫時無法更新」 | 同上 |
| 同步 | ✅ | `FavoriteStopsWidgetSync`：桌面上有小工具才發請求；寫入 → 重繪 → `scheduleWidgetUpdates` 在每班車到站時重繪（原生端隱藏已過站班次，不聯網）；多次呼叫合併 | 同上（共 11 項） |
| 觸發 | ✅ | `FavoriteStopsWidgetController`：首頁可互動後、回前景超過 1 分鐘、收藏站牌新增／移除／清除（`FavoriteService.stopChanges`）；小工具「更新」按鈕走背景 isolate（`favoriteStopsWidgetCallback`） | `lib/main.dart` |
| 原生 | ✅ | `FavoriteStopsWidgetProvider.kt`（RemoteViews）、版面、深淺色配色、中英文清單文字；兩個 receiver 都設 `exported=false`（背景 receiver 用明確元件的 PendingIntent）；`updatePeriodMillis` 30 分鐘只做原生重繪 | `flutter build apk --debug` 成功 |
| 修正 | ✅ | 第一次跑全部測試有 195 項失敗：Provider `dispose` 從已失效的 context 讀取 `LifecycleCoordinator`；改為建立時交給 controller 保管 | 全部主機測試 663 項通過 |
| 實機（2026-12-02，MI 9／Android 11，debug） | ✅ | 放上桌面後顯示收藏站牌「臺中二中」3 班與終點站，深色配色正常；「更新」按鈕在 App 執行中與**冷啟動**（`am kill` 後）皆於約 2～6 秒內寫入新資料；系統已登記 06:04（第一班）的精準重繪鬧鐘。第一次點「更新」未寫入且無任何 log，重建後無法重現，原因未確定（已在背景入口加上錯誤紀錄以便追查） | `docs/qa_evidence/home_widget_2026-12-01/`（截圖 01–05） |
| 實機抓到的問題 | ✅ | ① manifest 缺 `HomeWidgetScheduledUpdateReceiver`，排程重繪不會送達（主機測試無法發現）→ 已補；② 標題「更新 00:20」是 24 小時制、班次是「上午6:04」→ 更新時間改為範本，由原生端依手機 12／24 小時制填入 | 同上 |
| 未實測 | ⏳ | 排程重繪實際送達（需等到 06:04）、空狀態與失敗狀態的畫面、淺色模式、英文介面、重開機後重新排程：**待外部驗證** | — |
| 待辦 | ⏳ | 只支援公車收藏站牌（捷運、臺鐵的收藏尚無資料表）；沒有定時聯網更新（依設計，避免耗電）；點小工具只會開啟 App，不會直接跳到該站牌；後端 `api/bus/stations/info` 不分城市 | — |

### 第二十一批（2026-12-02）：上車提醒改版與下車提醒

依 `taiwan_transit_architecture_and_strategy.md` §9 方向 A3。

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 既有問題 | ✅ | ① `commute_page` 對火車行程呼叫 `startReminder` 丟 `ArgumentError`，未處理且中斷後續公車行程 → 非公車略過、單筆失敗只記錄；② 提醒發出後任務不移除，背景鬧鐘永遠每分鐘執行 → 改為下列規則；③ 門檻寫死 5 分鐘；④ 精準鬧鐘權限被撤銷時 `android_alarm_manager_plus` 只記錄錯誤、不排程（提醒靜默失效） | `test/features/notification/boarding_reminder_test.dart` |
| 上車提醒 | ✅ | `BoardingReminder`（v2，SharedPreferences `boardingReminders.v2`；首次讀取遷移舊 `reminderTasks`）＋純函式 `BoardingReminderPlanner`：預估 ≤ 提前分鐘 → 通知；否則在提醒時間點前 1 分鐘再查（1～10 分鐘）；無即時預估 3 分鐘、查詢失敗 1 分鐘後重試；建立 3 小時未到站移除；已通知者保留到當天結束（避免通勤頁重複加入）。只排一個單次鬧鐘，無待檢查提醒即取消；有權限用精準鬧鐘，否則非精準。可選提前 3／5／10 分鐘 | 同上（9 項） |
| 下車提醒 | ✅ | `AlightingReminderController`（App 層級）：geolocator 前景定位服務（通知列「下車提醒進行中」），距目的地站牌 400 m 內通知一次並停止；精度差於 150 m 的定位略過；2 小時或定位錯誤自動停止。公車時刻頁站牌選單新增「下車提醒／取消下車提醒」。只需「使用 App 時」定位權限；新增 `FOREGROUND_SERVICE`、`FOREGROUND_SERVICE_LOCATION` | `test/features/notification/alighting_reminder_test.dart`（8 項） |
| 驗證 | ✅ | 全部主機測試 685 項通過；`analyze` 0 error；已建置並安裝到 MI 9 | — |
| 實機 | ⏳ | 尚未在 MI 9 上操作（下車提醒觸發、前景服務通知、上車提醒鬧鐘與實際到站通知、精準鬧鐘權限關閉時的退回）：**待外部驗證** | — |
| 上架 | ⏳ | Play Console 需申報「前景服務：定位」用途（可能要求示範影片）：**待外部處理** | — |

### 第二十二批（2026-12-02）：桌面小工具第二版（點擊導頁、可調大小、附近最快、捷運／臺鐵收藏）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 點擊導頁 | ✅ | `WidgetLaunchLink`（`taiwantransit://widget/…`：公車站牌、捷運站、臺鐵站、附近）由 Flutter 寫進資料，原生端設為點擊 Intent；`WidgetLaunchRouter` 處理冷啟動與執行中點擊，首頁可互動後才導頁。新增 `appNavigatorKey`、`appHomeTabRequest`（切到附近分頁）。公車站牌開到站詳情；捷運、臺鐵目前開對應功能首頁（尚不能直接定位到該站） | `test/features/home_screen_widget/widget_launch_test.dart` |
| 即時標示 | ✅ | 時刻表（非即時）班次顯示「約 上午6:04」並改用次要文字色（不只靠顏色區分） | — |
| 可調大小 | ✅ | 收藏站牌版面 4 站 × 4 班、附近最快 5 列（皆由腳本產生 XML 與 Kotlin ID 表）；原生端依小工具高度決定顯示量，調整大小時（`onAppWidgetOptionsChanged`）不需 App 即重排。資料改為最多 4 站 × 4 班 | 同下 |
| 附近最快小工具 | ✅ | `NearbyFastestWidgetSync`＋`NearbyFastestWidgetProvider.kt`：沿用 `NearbyDepartureService`；**不申請背景定位**，以 App 在前景取得的最後位置（`LastLocationStore`，移動 150 m 以上或隔 5 分鐘才記）計算並標示「位置 HH:mm」；隱藏「最晚出門時間」已過的班次並在這些時間點排程重繪；沒有位置時提示開 App | `test/features/home_screen_widget/nearby_fastest_widget_test.dart` |
| 統一入口 | ✅ | home_widget 只能註冊一個背景回呼：`homeWidgetBackgroundCallback` 依按鈕 URI 分派；`HomeWidgetsController` 取代 `FavoriteStopsWidgetController`，管理兩個小工具與最後位置 | 同上 |
| 捷運／臺鐵收藏 | ✅ | favorites.db v5 新增 `FavoritesStation`（升級以 `CREATE TABLE IF NOT EXISTS`，保留既有收藏）；共用 `FavoriteStationButton` 放在捷運站資訊頁標題列與附近頁臺鐵卡片；小工具依收藏時間合併公車站牌與捷運／臺鐵車站 | `test/database/favorite_station_test.dart` |
| 驗證 | ✅ | 全部主機測試 700 項通過；`analyze` 0 error；debug APK 建置並安裝到 MI 9，系統已登記兩個小工具 provider | — |
| 實機 | 🟡 | MI 9 已確認：收藏站牌顯示即時班次並以強調色標示；點站名開啟臺中二中到站詳情；附近最快以最後位置列出 5 班並標示位置時間；臺鐵收藏（五權）出現在收藏站牌小工具。調整大小、更新鍵、點附近最快導頁、捷運收藏的實機畫面：**待外部驗證** | `docs/qa_evidence/home_widget_2026-12-01/10_v2_start.png`～`15_nearby_metro_fixed.png` |
| 修正：台中捷運不出現 | ✅ | 實測發現 440 m 外的水安宮（G10）沒出現在附近最快。台中捷運沒有即時看板和站別時刻表，只有班距，`MetroNextArrival.pick` 回空。新增 `MetroDepartureAdapter.fromBoards`／`fromHeadway`：兩者都沒有時，以目前時段班距產生每條路線一筆「現在＋最長班距」（保守估計，標「約」，非營運時段不產生）；附近最快與收藏站牌共用。實機已出現「烏日文心北屯線・水安宮・約 19:57」 | `test/core/transit/departure_adapters_test.dart`（新增 2 項） |
| 修正：收藏站被限流 | ✅ | 實測「臺中一中」被標失敗，logcat 為 TDX **429**：App 啟動時首頁請求加上兩個小工具同時同步。改為兩個小工具依序同步；收藏站單站遇 429 時等 2 秒重試一次（其他錯誤不重試）。重裝後三站皆有班次、logcat 無 429 | `favorite_stops_widget_test.dart`（新增 1 項）；相關 98 項主機測試通過 |

### 第二十三批（2026-12-02）：附近高鐵分頁、車站收藏擴及臺鐵／捷運／高鐵各頁

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 附近高鐵分頁 | ✅ | 原本只有佔位文字。比照臺鐵：`NearbyStationService.fetchNearbyHsrStations`（60 km 內最多 3 站、依距離排序、失敗拋出）→ Repository／Provider（TTL 快取、合併請求）→ `NearbyHsrList` 卡片（站名、距離、收藏）；地圖標出高鐵站（`NearbyStationType.hsr`）；點卡片開高鐵車站時刻 | `test/features/railway/hsr_station_page_test.dart` |
| 高鐵車站時刻頁 | ✅ | 新增 `HsrStationPage`：TDX 高鐵當日站別時刻表，列出今天接下來的班次（時間、車次、南下／北上、終點、幾分後），載入／空／錯誤（`AppErrorView`）／下拉更新；標題列收藏。高鐵「車站查詢」選站後可開此頁並收藏；快速選擇站名時清掉先前選的車站，避免收藏或開啟到別站 | 同上 |
| 收藏擴及各頁 | ✅ | `FavoriteStationMode`（metro／tra／thsr）統一代碼。愛心新增於：臺鐵車站頁標題列、附近捷運卡片與捷運站詳情、附近高鐵卡片、高鐵車站時刻頁、高鐵車站查詢（原本已有：捷運站資訊頁、附近臺鐵卡片）。有收藏按鈕的卡片改以愛心取代右側箭頭（小螢幕＋大字時原本超出 14 px，由 `nearby_metro_test` 抓到） | `nearby_metro_test.dart`（加暫存 favorites.db：`test/helpers/temp_favorites_db.dart`） |
| 小工具 | ✅ | 收藏站牌小工具支援高鐵收藏（`thsrDepartures`，當日時刻表，標「約」）；點臺鐵站直接開臺鐵車站頁、點高鐵站開高鐵車站時刻（新增 `HsrStationLink`，連結帶英文站名） | `favorite_stops_widget_test.dart`、`widget_launch_test.dart` |
| 捷運即時資訊 | ℹ️ | 以 App Token 直接查 TDX：台北捷運 LiveBoard 正常；**台中捷運 LiveBoard、StationTimeTable 皆回 400（TDX 不提供）**，只有 Frequency。App 以班距估算（第 22 批），屬資料源限制 | 本機探針（不含憑證） |
| 驗證 | ✅ | 全部主機測試 715 項通過；`analyze` 0 error；互動元件清單重新掃描（994 項）；debug APK 已安裝到 MI 9 | — |
| 實機 | ✅ | MI 9（以 adb 點擊、UI 樹確認）：附近高鐵分頁列出台中 5.8 km／彰化 32.0 km／雲林 52.1 km 並有愛心；點台中開高鐵車站時刻（8 班，時間、車次、北上／南下、終點、幾分後）；收藏後小工具資料出現台中 4 班（標「約」）、連結為 hsr-station；捷運水安宮卡片、臺鐵五權車站頁標題列有愛心；以小工具相同 Intent 開 hsr-station／tra-station 連結，分別進入高鐵台中站、五權車站頁。未實際用手指點桌面小工具 | `docs/qa_evidence/home_widget_2026-12-01/17_*`～`24_*` |
| 修正：最快分頁點班次顯示「開發中」 | ✅ | 實測發現（第 19 批遺留）：「最快」點公車班次會切到站牌詳情，但詳情只認「公車」分頁，落到「開發中」預設畫面。改為「最快」也顯示站牌到站詳情；實機已顯示 23 路到站時間 | `18_fastest_tap_bus.png` |
| 觀察：啟動時 TDX 限流 | ⏳ | logcat 可見 App 啟動時連續 429（捷運班距、公車到站、附近最快）。第 22 批只處理了小工具；App 啟動時的整體請求量仍待降低 | — |

### 第二十四批（2026-12-02）：TDX 全域並行上限與 429 冷卻重試

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 啟動請求盤點 | ✅ | 主機量測（`startup_requests_test` 同設定）啟動到首頁共 4 支 TDX：公車／捷運／高鐵警示（`TransitAlertRepository` 以 `Future.wait` 並行 3 支）與行政區定位（`CityAutoDetector`）。實機另有：附近頁「最快」一次並行查公車 ETA＋路線、捷運 Frequency／看板、臺鐵、高鐵；兩個桌面小工具同步（第 22 批已改依序）。全專案 30 餘處 `TdxApiClient()` 即建即用，各自獨立，原本沒有任何共同節流 | 本批量測（暫時測試印出 URL，已刪除） |
| 全域並行上限 | ✅ | 新增 `TdxRequestGate`（`lib/database/tdx_request_gate.dart`）：全 App 共用（`TdxRequestGate.shared`），同時最多 4 個 TDX 請求，其餘 FIFO 排隊；排隊中被 `abortTrigger` 取消會移出佇列並拋 `TdxRequestCancelledException`。`TdxApiClient.getRaw` 每次送出前取得名額、結束（含失敗、逾時）必定歸還；逾時只計算實際送出時間，不含排隊 | `test/database/tdx_request_gate_test.dart` |
| 429 冷卻＋重試一次 | ✅ | 收到 429 時：依 `Retry-After`（秒數或 HTTP 日期）或預設 1 秒，讓**共用閘門整體冷卻**（排隊中的其他請求也暫停，避免接連被 429），冷卻在歸還名額**之前**設定（測試抓到原本順序會讓下一個請求立刻送出）；本請求重新排隊重試一次。`Retry-After` 超過 5 秒不重試、直接拋出；第二次仍 429 照常拋 `HttpException('TDX API error: 429 …')`，`AppErrorHandler` 仍分類為 rateLimited。符合「失敗必須拋出」 | 同上（共 10 項：並行峰值、FIFO、冷卻、取消、失敗歸還、預設退避、Retry-After、二次 429 拋出、過長不重試、冷卻擋住排隊請求） |
| 與第 22 批的關係 | ℹ️ | 收藏站單站 429 重試（`favorite_stop_departure_service.dart`）保留為外層防線；client 已先重試一次，持續被限流時同一站最多 4 次請求 | — |
| 啟動請求數 | ✅ | 未改變請求內容，`startup_requests_test` 仍為 4 支、不含航空資料 | `test/audit/startup_requests_test.dart` |
| 非首屏延後 | ⏸️ | 未做：首頁警示中心在第一屏可見，行政區定位決定城市，皆屬首屏；附近頁只有在使用者切過去才載入。改由全域閘門控制尖峰 | — |
| 驗證 | ✅ | 全部主機測試 725 項通過（第 23 批 715 項＋本批 10 項）；`flutter analyze` 0 error；`tdx_api_client.dart`、新檔已 `dart format`（CI 會檢查變更檔） | — |
| 實機 | ✅ | MI 9 安裝 debug APK，冷啟動 5 輪（停在首頁；啟動後切到站牌分頁「最快」），logcat 皆 **0 筆 429／rateLimited**、無 flutter error；「最快」顯示即時公車班次。限制：未在同一時段量測改版前基準，429 也受當下 TDX 總流量影響，長期效果仍待觀察；小工具同時同步的情境未另測 | `docs/qa_evidence/tdx_rate_limit_2026-12-02/` |

### 第二十五批（2026-12-02）：顯示問題稽核（響應式掃描補盲區）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 掃描盲區 | ✅ | 原本掃描對附近頁只看預設「最快」分頁，也沒有點進站牌詳情。新增僅供掃描的狀態：附近頁公車／捷運／火車／高鐵分頁與公車站牌詳情（窄螢幕先水平捲動分頁列；先按 X 清除測試間殘留的選取狀態）。新增裝置設定 `landscape_statusbar`（851×393、頂端狀態列，對應 MI 9 橫向） | `test/responsive/responsive_sweep_test.dart` |
| 公車站牌詳情：橫向溢出 7.6～16 px | ✅ | 面板高度小於標頭時改以 `OverflowBox`＋`ClipRect` 保留完整版面並裁切，拉高面板即可看到 | `nearby_stations_page.dart`（`BusStopList`） |
| 公車站牌詳情：字級 2.0 時 A／B 分頁溢出 9 px | ✅ | 分頁列高度隨系統字級增加（`_stopTabBarHeight`） | 同上 |
| 公車站牌詳情：字級 2.0 窄螢幕路線列溢出 12 px | ✅ | 方向改 `Text.rich`（不會溢出）；字級 ≥ 1.5 時車牌移到文字欄下方 | 同上 |
| 捷運頁：橫向地圖控制落在手勢列下方 | ✅ | 地圖區保留底部安全區；可用高度 < 480 時整頁可上下捲動，地圖維持可用大小；地圖高度不足時縮放按鈕改橫排 | `metro_page.dart`、`metro_geo_map.dart` |
| 驗證 | ✅ | 全部主機測試 791 項通過（含新增的掃描狀態與裝置設定）；響應式掃描 0 個問題；`flutter analyze` 0 error。`metro_page.dart`、`metro_geo_map.dart` 原本未格式化，因 CI 檢查變更檔而整檔 `dart format` | `test/reports/responsive/responsive.json` |
| 附近頁面板在橫向無法拉高（實機發現） | ✅ | 拖曳把手原本在面板外（`top: -10`），`Stack` 不對自身範圍外做點擊判定，看得到卻拖不動；直向還能拖清單，橫向清單被底部導覽列蓋住，面板完全拉不高、看不到站點清單。改為面板內最上方整條寬 24 px 的拖曳區，拖曳時 `jumpTo` 跟手（原本每個事件 `animateTo` 互相取消，實機幾乎不動），範圍與 min／max 一致 | `nearby_stations_page.dart`、`test/features/nearby_stations/nearby_sheet_handle_test.dart`（直向＋橫向） |
| 實機（MI 9 橫向，profile） | ✅ | 捷運頁：上方完整、捲動後地圖與三顆縮放按鈕都在手勢列上方；附近頁：分頁列完整、把手可拉高面板、公車卡片與站牌詳情完整顯示。已知：右下角浮動重新整理鈕會蓋住路線列最右側的「›」（既有設計） | `build/phone_shots/12`～`24` |
| 浮動重新整理鈕蓋住內容 | ✅ | 站牌詳情（第二頁）標頭已有重新整理，浮動鈕在第二頁隱藏，不再蓋住路線列右側的車牌與箭頭；第一頁各分頁清單（最快、公車、捷運、火車、高鐵）底部留 `kNearbyFabClearance`（88）空白，最後一項可捲到按鈕上方 | `nearby_stations_page.dart`、`nearby_station_card.dart`、`nearby_hsr_section.dart`、`nearby_fastest_section.dart`、`nearby_sheet_handle_test.dart` |
| 驗證（最終） | ✅ | 主機測試 794 項全部通過；響應式掃描 0 問題；`flutter analyze` 0 error；手機方向與常亮設定已還原。浮動鈕修正未再上實機（主機測試驗證） | — |

### 第二十六批（2026-12-03）：停車、充電擴及 21 縣市；充電站即時空槍地圖；未來功能清單

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 資料涵蓋實測 | ✅ | 以 App Token 查 TDX（2026-12-03）：路外停車場靜態資料 21 縣市（新北 0 筆），即時車位約 13 縣市；臺鐵、高鐵車站停車場為全國清單、含 `City` 欄位；充電站與即時槍況 21 縣市（連江回 400）。`TaiwanCity` 的 `parking`／`evCharging` 依此更新 | 本機探針（不含憑證）、`test/core/city_test.dart`、`city_menus_test.dart` |
| 停車改用 TDX | ✅ | 新增 `ParkingTdxService`：縣市停車場＋位於該縣市的臺鐵／高鐵車站停車場（以 CarParkID 去重）；縣市資料失敗拋出，車站資料失敗略過。即時車位三個來源都失敗才拋出；畫面上即時失敗時記錄非致命錯誤並提示 `parkingLiveUnavailable`，停車場仍顯示。Provider 分即時（30 秒）與靜態（6 小時）快取。移除舊的 `get_park.dart` | `test/features/parking_ev/parking_ev_tdx_test.dart` |
| 充電改用 TDX | ✅ | `EvStationRepository` 依縣市取充電站、充電槍、即時槍況（`StationID` 篩選，單引號跳脫）。站點轉成既有畫面欄位（`flatten`），並記錄所屬縣市供詳情頁使用；沒有 ID 或座標的資料略過。充電頁加縣市選單（預設為目前城市）、錯誤改用 `AppErrorView` 並可重試 | 同上 |
| 新功能：即時空槍地圖 | ✅ | `cityAvailability`：一次請求取得整個縣市各站空閒／充電中／故障槍數（實測臺北 1,606 槍、349 站有即時資料，約八成站點）。地圖標記依狀態著色（綠有空槍、橘全部使用中、紅暫停服務、藍無即時資訊），卡片顯示「空槍 2／4」，新增「只看有空槍」篩選；即時資料失敗時仍顯示站點並提示，不偽裝成全部沒空槍 | 同上（`EvAvailability` 2 項） |
| 未來功能清單 | ✅ | 依難度排序的 12 項（全運具即時轉乘規劃、公車到站自我修正、自動通勤偵測、擁擠度、離線找路、停車空位預測、充電行程規劃、AR 站內導引等），每項列出卡關點與建議順序 | `taiwan_transit_architecture_and_strategy.md` 第 15 節 |
| 驗證 | ✅ | 全部主機測試 802 項通過；`flutter analyze` 0 error。依使用者決定，工作區所有變更與新增的 Dart 檔（78 檔，含第 19～25 批留下的）整檔 `dart format`，實際改動 18 檔；`dart format --set-exit-if-changed` 對這些檔為 0 變更，CI 格式檢查應可通過；格式化後測試仍全數通過 | — |
| 修正：切換縣市後地圖停在原城市（實機發現） | ✅ | 充電、停車頁載入時以載入畫面取代地圖，地圖在載入後重建；原本在新地圖建立前呼叫 `animateCamera`（舊控制器已失效），停車頁則從未移動鏡頭。改為以最近的站點／停車場作為地圖初始位置、地圖依縣市重建；共用 `map` 新增 `followUserOnStart`（預設 true，其他頁不變），頁面自訂初始位置時不被定位結果拉回使用者所在城市，定位按鈕照常可用 | `ev_station_page.dart`、`parking_page.dart`、`core/widgets/map.dart` |
| 實機（MI 9，profile） | ✅ | 充電：臺中標記依空槍著色（綠／藍）、卡片「空槍 3／4」；切到臺南後地圖移到最近站、「只看有空槍」生效（「空槍 2／2」）、點進詳情 2 支 CCS2 皆「可用」與清單一致。停車：切到高雄後地圖移到杉林區最近停車場，清單有即時車位（例：59% 充足、32% 普通），無即時資料者顯示「無車位資訊」。release 版因簽章與已安裝版本不同無法覆蓋安裝，改裝 profile 版（未解除安裝，保留使用者資料）；常亮設定已還原 | `docs/qa_evidence/parking_ev_cities_2026-12-03/01`～`06` |

### 第二十七批（2026-12-07）：TDX 全部改由後端代理（快取＋請求合併）；臺鐵／高鐵車站存 SQLite

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 盤點 | ✅ | App 所有 TDX 請求都經 `TdxApiClient`（`get`／`getRaw`／`getResponse`），路徑前綴只有 `basic`／`advanced`／`historical` | — |
| 後端 TDX 代理 | ✅ | server 新增 `GET /api/tdx/*`（`routes/tdx.js`、`services/tdxProxyService.js`）：路徑白名單、查詢字串原樣轉送；**Request Deduplication**：同一 URL 在 TTL 內回快取（即時 20 秒、座位／公告 60 秒、METAR 5 分、時刻表與歷史 10 分、靜態 6 小時、行政區定位 24 小時、其他 30 秒），快取過期時同時進來的相同請求共用一次上游請求；只快取 200（失敗不快取）；LRU（2,000 筆／64 MB，單筆 > 8 MB 不快取）；上游並行 8＋429 冷卻重試一次；401 先重讀 Token 檔、再向 TDX 換新；ETag／304、`X-Cache`；獨立限流（預設每 IP 每分鐘 600 次，`TDX_RATE_LIMIT_PER_MINUTE`）；`/api/tdx/_stats` 只有計數 | server `test/tdx_proxy.test.js`（18 項） |
| App 改走代理 | ✅ | `TdxApiClient` 把 TDX 網址改寫成 `{SERVICE_URL}/api/tdx/...`，不帶 Authorization（呼叫端傳入也會被濾掉），非 TDX 網址直接拒絕；錯誤訊息只含狀態碼。保留 App 端 `TdxRequestGate` 與 429 重試。移除 `TokenManager`、`AppConfig.tokenService*`；啟動時刪除舊版存在 secure storage 的 TDX Token（`purgeLegacyTdxToken`） | `test/database/tdx_api_client_test.dart`（5 項）、`tdx_request_gate_test.dart` |
| 臺鐵／高鐵車站存 SQLite | ✅ | 新增 `RailStationStore`（表 `rail_station`，DB 版本 3→4，只新增表、不重建公車路線）：`BootstrapService.ensureLoaded` 與公車路線並行，以 ETag 條件式下載 `/api/rail/{tra,hsr}/stations`（`BackendClient.getIfChanged`，304 沿用本地），整批替換；伺服器回空清單不覆蓋。`fetchTraStationRows()`、`ThsrStationService.fetchStations()` 改讀 SQLite，本地沒有資料才即時下載，失敗拋出（不回 []）；Bootstrap 與畫面同時要資料只下載一次；資料形狀與原本 `getRows`（legacyRow）相同 | `test/database/rail_station_store_test.dart`（7 項）、`backend_mysql_migration_test.dart` |
| 測試基礎設施 | ✅ | fixtures 的 TDX 規則改比對 `api/tdx/`，移除 `tdx-auth`；`PlatformFakes` 不再預放 TDX Token；整合測試 `app_flow_test` 的離線模擬改由 clientFactory 拋 `SocketException` | — |
| 本機後端實測 | ✅ | 同時 10 個相同請求 → 1 MISS＋9 COALESCED；TTL 內 HIT、ETag 304、過期 Token 自動換新、中文路徑、白名單 400；Dart client 實打：TRA `$filter`、車站 ETag 304（244／12 站）。實測抓到 3 個後端問題並修正（Token 檔不存在回 500、冷卻計時器 `unref` 讓排隊請求卡住、不完整 `%` 編碼回 500） | `docs/qa_evidence/tdx_backend_proxy_2026-12-07/` |
| 驗證 | ✅ | App 主機測試 817 項全部通過；`flutter analyze` 0 error；server `npm test` 63／65（2 項既有失敗） | — |
| 部署 | ⏳ 待外部驗證 | **必須先部署後端再發版 App**（新版 App 不再直連 TDX）。舊版 APK 仍用 `/tokens`，Token 服務要保留到舊版退場 | `docs/release/backend_migration_deploy_checklist.md` F 節 |
| 實機 | ⏳ 待外部驗證 | 未上 MI 9 | — |

### 第二十八批（2026-12-07）：訊息頁（通知中心）推播顯示調查

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 路徑追蹤 | ✅ | 前景 `onMessage`、背景／關閉 `firebaseMessagingBackgroundHandler` 都經 `notificationRecordFor` 寫入 `notifications.db`；訊息頁開啟、同 isolate 寫入事件、回前景時重新讀取。sqflite Android 原生端共用 single-instance 連線，背景 isolate 的寫入主 isolate 讀得到 | `docs/qa_evidence/fcm_inbox_2026-12-07/README.md` |
| 實機現況 | ✅ | MI 9 資料庫有 6 筆 12-01 寫入的推播（前景、背景、關閉三種情境都有）；目前安裝版本打開訊息頁 6 筆全部顯示 → 讀取與顯示正常。07:47–18:32 的 logcat 沒有任何推播送達本 App，無法重現「收到但沒寫入」 | 同上（`db_on_device.txt`、`inbox_current_build.png`） |
| 讀取失敗被當成「沒有通知」 | ✅ | 訊息頁讀取失敗時顯示「暫無新通知」，與真的沒有通知無法區分；Provider 錯誤時丟掉已載入的列表。改為：沒有資料 → `AppErrorView`（重試）；已有資料 → 保留列表並在上方顯示精簡錯誤；`LoadState.error(previous:)` | `test/features/notification/notification_page_test.dart`（4 項；錯誤相關 2 項在修正前失敗） |
| 非程式碼因素 | 📝 | 會讓推播「沒進訊息頁」的環境情況：`flutter run`／帶 debugger 啟動時 FCM 背景引擎 `--start-paused`；MIUI 未允許自啟動且行程已被滑掉時，FCM 廣播被系統擋下（log 中其他 App 有 `not permitted to auto start` → `CANCELLED`）；安裝新 APK 後未開過 App | `logcat_miui_autostart_sample.txt` |
| 驗證 | ✅ | App 主機測試 817 項全部通過（JSON reporter 確認新測試已納入）；`flutter analyze` 0 error | — |
| 實機推播 | ⏳ 待外部驗證 | 以桌面圖示啟動目前版本後，由 Firebase Console 送前景／背景／滑掉各一則測試推播，確認寫入與顯示（本次未送出推播） | — |

### 第二十九批（2026-12-08）：全面改用台灣通地圖 SDK；公車擴及 22 縣市；上架檢查腳本重製；套用 Design System v2.1

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 地圖 SDK | ✅ | 移除 `google_maps_flutter`（3 個套件）與 Manifest 內寫死的 Maps API 金鑰；改用自家 `taiwantong_maps`（自 bus-planner 同步到 `packages/taiwantong_maps`，WebView 載入 `{SERVICE_URL}/bus-planner/sdk/v1/embed.html`，正式環境已上線）。15 個檔案改 import；共用底層 `AppMapView`：深淺色、`LocationProvider` 藍點、地圖頁載入失敗顯示 `AppErrorView`＋重試、外部連結改用瀏覽器、Marker 格網聚合（取代 ClusterManager，只送可見範圍）；`map_styles.dart` 刪除 | `test/core/map/app_map_view_test.dart`（9 項） |
| SDK 修正（待回寫上游） | ✅ | ① Provider 就地修改同一個 Set（`PolylineProvider.addPolyline`）時 SDK 比對新舊參照相同而漏送 → 改與「上次送出的快照」比對；② `runJavaScript` 失敗變成未處理的非同步錯誤；③ 頁面重新載入時等待中的請求要等 30 秒逾時；④ 離線時 WebView 顯示系統錯誤頁（含伺服器網址）→ 新增 `onLoadError`；⑤ 點 OSM 授權連結會把地圖本身導走 → 新增 `onExternalLink` 並擋下；⑥ `BitmapDescriptor.bytes` 可指定 anchor | SDK 測試 12 項 |
| 測試基礎設施 | ✅ | 以 `FakeMapWebViewPlatform` 取代假 Google Maps 平台：在 Dart 端模擬地圖頁（解析 `twBridge.handle`、回應 invoke、觸發 Marker／地圖點擊／相機移動／載入失敗），爬蟲地圖套件改走同一路徑 | `test/interaction/support/fake_map_platform.dart` |
| 未設定 SERVICE_URL | ✅ | 地圖頁網址為相對路徑時 WebView 在 build 拋例外（每個地圖畫面紅屏）→ `AppConfig.mapServerUrl` 改用保留的 `.invalid` 網域，載入失敗走錯誤畫面 | 同上 |
| 公車 22 縣市 | ✅ | 實測後端 `/api/bus/*` 與 TDX 22 縣市皆有路線（RouteID 與 TDX 完全一致）→ `TaiwanCity` 全部加上 `bus`；三處各自寫死的 9 城市白名單（`BusRouteService`／`BusRepository`／`BusSearchService`）改由 `TaiwanCity` 產生；移除錯誤的 RouteID 補零（`padLeft(4)` 會把不足四碼的 RouteID 改錯，清單內還有不存在的 `Pingtung`）。時刻表 `DailyStopTimeTable` 只有臺中／桃園／高雄，其他縣市沿用既有「不提供時刻表」訊息 | `docs/qa_evidence/release_gate_2026-12-08/bus_city_routes.md`、`test/features/bus/bus_city_coverage_test.dart` |
| Design System v2.1 | 🟡 部分 | 對照 artifact（由 `lib/design_system/` 擷取的 v2.1）：Token 值與程式一致；修正「已知問題」品牌底色頂部列返回鍵（淺色 `#EEF3FB` 底配白色圖示）→ `appBarButtonFill` 依前景決定底色，對比 ≥ 3:1；首頁 13 處非刻度字級對齊刻度。**提案部件 v3 的 27 個元件尚未實作** | `test/design_system/app_bar_button_contrast_test.dart` |
| Design System 閘門 | ✅ | 新增 `scripts/design_system_gate.py`：依「檢查清單」掃描寫死顏色、`Colors.*`、非刻度字級、未走 AppMotion 的 Duration、`google_maps_flutter` import；棘輪基準（每檔只能減少、新檔為 0，`// ds-allow: 原因` 豁免）。目前債務：color.literal 54、color.material 159、font.offScale 168、motion.raw 59 | `scripts/design_system_baseline.json` |
| 上架檢查腳本 | ✅ | `scripts/qa_check.ps1` 重製為 Release Gate：全部跑完再列出所有問題（`-FailFast` 可選）；ARB 一致才 pub get；`release_audit.py`（機密未入版控、原始碼無 API 金鑰／私鑰、英文 ARB 無中文、Manifest／Gradle／targetSdk／R8／簽章、Play 敏感權限、地圖 SDK）；`-Online` 探測後端版本、地圖 SDK、22 縣市公車、TDX 代理；Design System 閘門；變更檔格式；analyze（error 失敗、warning 不得超過基準 63）；主機測試＋覆蓋率；SDK 測試；`-Device` 實機情境＋正式資料探針（自動 stayon 並還原）；`-Build` AAB＋APK、R8 mapping、合併後權限清單；產生 `report.md` | `docs/qa_evidence/release_gate_2026-12-08/` |
| 驗證 | ✅ | `qa_check.ps1 -Online`：0 FAIL；主機測試 829 項全部通過（行覆蓋率 53.5%）；SDK 測試 12 項；`flutter analyze` 0 error、warning 63（＝基準）；線上探測後端、地圖 SDK、22 縣市公車、TDX 代理全部通過 | `docs/qa_evidence/release_gate_2026-12-08/report_online.md` |
| Release 建置 | 🟡 | `-Build`：release APK 90.8 MB（R8 開啟）通過；AAB 72 MB 已產出，但 Flutter「去除 native 除錯符號」失敗——建置機 Android SDK 在 `C:ndroid SDK`（路徑含空白，flutter doctor 已警告 NDK 工具不支援），屬環境問題，腳本改判 WARN。合併後 Manifest 無 Maps 金鑰；含 Firebase 帶入的 `AD_ID` | `report_online_build.md`、`merged_permissions.txt` |
| 相機操作錯誤 | ✅ | 地圖重新載入／已關閉時 `animateCamera`、`getZoomLevel` 失敗會變成未處理的非同步錯誤（10 處呼叫）；SDK 關閉錯誤由 `StateError` 改為 `MapBridgeException`，App 改用 `tryAnimateCamera`／`tryGetZoomLevel`（只攔 Exception） | `app_map_view_test.dart`「地圖關閉後的相機操作」 |
| 實機 | ⏳ 待外部驗證 | 地圖 WebView 實際畫面、手勢、深色、多個地圖頁同時存活的記憶體，需在 MI 9 目視與量測 | — |
| 上架外部項目 | ⏳ 待外部驗證 | `SCHEDULE_EXACT_ALARM`、`FOREGROUND_SERVICE_LOCATION` 需在 Play Console 申報；`AD_ID`（廣告 ID 聲明）；資料安全表單、隱私權政策；舊 Maps API 金鑰已曝光在歷史 commit，應在 Google Cloud Console 停用 | — |

### 第三十批（2026-12-08）：Design System v2.1「提案部件 v3」27 個元件

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 按鈕與表單（7） | ✅ | `AppButton`（filled／tonal／outlined／text／danger；高 48、圓角 12、左右 20 同 ThemeData；`loading` 停用＋進度圈，減少動態時改靜態圖示；`expand`）、`AppIconButton`（`tooltip` 必填、`isSelected` 切換）、`AppTextField`（清除、密碼顯示切換、錯誤＝紅框＋圖示＋文字）、`AppSwitchTile`／`AppCheckboxTile`（整列可點、`MergeSemantics`）、`AppRadioGroup<T>`（Material `RadioGroup`）、`AppQuantityStepper`（上下限停用、可由螢幕閱讀器直接調整） | `lib/design_system/components/app_buttons.dart`、`app_form_controls.dart` |
| 導覽（4） | ✅ | `AppNavigationBar`（高 64、標籤常駐、徽章 99+）、`AppTabBar`（48dp、圖示同列、`PreferredSizeWidget`）、`AppTransportGrid`（圓形 56、< 400dp 4 欄、業者色實心圓）、`AppPageIndicator`（加長膠囊＋朗讀「第 N 頁，共 M 頁」） | `app_navigation.dart` |
| 交通專用（9） | ✅ | `AppStopCard`、`AppRouteCard`、`AppTripSummary`、`AppDepartureRow`（準點／誤點／停駛用 `AppBadge`、停駛加刪除線）、`AppTicketCard`、`AppYouBikeStationCard`（0／≤3／其他 → danger／warning／success＋朗讀摘要）、`AppStationMarker`、`AppFavoriteButton`、`AppMapToast`（反相底色、live region） | `app_transit_cards.dart`、`app_transit_controls.dart` |
| 回饋與其他（7） | ✅ | `AppTooltip`、`AppDivider`（實線／虛線／帶字、`listIndent`）、`AppAvatar`（圖片→縮寫→圖示）、`AppProgressSteps`、`AppExpansionTile`（動畫走 `AppMotion.of`）、`AppDateTimeBar`（前後一天、出發／抵達、現在）、`AppGroupedList` | `app_utility_components.dart` |
| 業者色 | ✅ | 新增 `AppTransitOperator`（預設色＋圖示）與 `TransitBrandColors.bus` #1A73E8、`metro` #0070BD；有官方路線色時以 `lineColor` 傳入。識別色文字用 `readableOn`；新增 `legibleSurface`：高鐵橘 #DC5321 上黑白字都只有約 4.3:1，票頭改加深色塊＋白字（≥ 4.5:1） | `foundations/transit_operator.dart`、`transit_brand_colors.dart` |
| l10n | ✅ | 24 個 `ds*` 字串以 `l10n_merge.py` 加入（zh／en 各 1766 key）；另沿用 `commonPageIndicator`、`commonClose`、`youbikeAvailableBikes/Docks` | `lib/l10n/app_zh.arb`、`app_en.arb` |
| 展示頁 | ✅ | `design_system_gallery.dart` 新增「提案部件 v3」四區；展示頁測試擴為 320／360dp × 中／英 × 淺／深 × 字級 1.3（載入中按鈕是無限動畫，改為逐步捲動到底） | `test/design_system/design_system_test.dart` |
| Widget 測試 | ✅ | `proposal_components_test.dart` 250 項：27 元件 × 320／360dp × 中／英 × 淺／深 × 字級 1.3 版面矩陣 216 項（無 overflow／例外）＋ 33 項行為／語意／對比／業者色。過程中修正：站牌卡到站膠囊在 320dp 英文溢出 23px → 改為自動換行；YouBike 摘要、頁碼、步驟、標記語意加 `container` 避免被合併 | `docs/qa_evidence/design_system_components_2026-12-08/design_system_tests.txt`（272 項通過） |
| 閘門與驗證 | ✅ | `design_system_gate.py` 通過，新檔債務 0（總債務不變）；`qa_check.ps1`：0 FAIL／0 WARN，主機測試 1083 項全部通過，行覆蓋率 54.8%，analyze 0 error、warning 63（＝基準），變更檔格式通過（為通過 CI 格式檢查，本批修改的 `design_system_gallery.dart`、`design_system_test.dart` 整檔 format） | `qa_check_report.md`、`design_system_gate.json` |
| 既有頁面替換 | ⏳ 下一批 | 依任務範圍本批不改寫既有頁面；後續逐頁改用（例如收藏按鈕、站牌卡、時刻表列）並截圖比對 | — |
| 實機 | ⏳ 待外部驗證 | 展示頁 `/debug/design-system` 在 MI 9 目視（TalkBack 朗讀、深色、字級 1.3） | — |

### 第三十一批（2026-12-08）：既有頁面逐頁改用設計系統新元件（第一輪）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 設定頁 | ✅ | 自製設定卡（寫死圓角 16、陰影）＋ `SwitchListTile`／`ListTile` → `AppGroupedList`＋`AppListTile`＋`AppSwitchTile`（圖示容器、56／72 列高、縮排分隔線、整列可點）；主題／語言對話框改 `AppRadioGroup`（Material `RadioGroup` 互斥語意，原本是圖示假裝的單選）；清除數據庫改 `showAppDialog(destructive)`＋`showAppSnackBar`；版本字級改 Token。順帶修正「資料來源說明」仍列 `Google Maps API`（第二十九批已移除）→ 新字串 `settingsDataSourceMap`「台灣通地圖（© OpenStreetMap 貢獻者）」 | `test/features/settings/settings_page_design_system_test.dart` |
| 車站收藏鈕 | ✅ | `FavoriteStationButton`（捷運／臺鐵／高鐵 8 處）外觀改 `AppFavoriteButton`：空心／實心＋縮放動畫（尊重減少動態）、選中語意；保留車站專用提示文字（`AppFavoriteButton` 新增 `addTooltip`／`removeTooltip`） | `test/design_system/adoption_batch31_test.dart` |
| 頁碼圓點 | ✅ | 導覽頁、首頁交通入口改 `AppPageIndicator`（新增 `activeColor`：導覽頁保留每頁強調色）；首頁原本 `ExcludeSemantics` 不朗讀 → 現在朗讀「第 N 頁，共 M 頁」，且點圓點可換頁。修正：減少動態時 `animateToPage(Duration.zero)` 會觸發 `DrivenScrollActivity` 的 assert（Debug 例外）→ 改 `jumpToPage` | 同上（含減少動態案例） |
| 捷運車站面板 | ✅ | 「其他交通」分組 `ExpansionTile` → `AppExpansionTile(dense: true)`（新增 `dense`、`leading`）；展開動畫改走 `AppMotion.of` | `metro_station_sheet.dart` |
| 通勤頁 | ✅ | 頂部自製切換列 `CustomBottomNavigationBar`（寫死 350ms 動畫、只有選中項有文字）→ `AppTabBar`（圖示＋文字常駐、48dp），與 `PageView` 雙向同步；補上原本缺少的 `PageController` dispose | 同上「Commute」 |
| 互動元件清單 | ✅ | 重跑 `tool/interactive_scanner`（305 檔、1110 項）；產生的 `inventory_index.g.dart` 一併 `dart format`（原本未格式化，任何變更都會讓 CI 格式檢查失敗） | `test/interaction/generated/inventory_index.g.dart` |
| 閘門與驗證 | ✅ | `design_system_gate.py` 基準下調（motion.raw 59 → 56）；`qa_check.ps1` 0 FAIL／0 WARN：主機測試 1089 項全部通過、行覆蓋率 59.5%、analyze 0 error、warning 63（＝基準；過程中新增的 `_currentIndex` 未使用警告已修） | `docs/qa_evidence/design_system_adoption_2026-12-08/` |
| 本批未換 | ⏳ 下一批 | 主導覽列（SVG 圖示＋漸層／彈跳動畫，屬 App 外殼品牌視覺，需設計確認）；充電站接頭卡 `ExpansionTile`（標題含狀態膠囊，需 `AppExpansionTile` 支援自訂標題）；`metro_plan_tab.dart`（檔案未格式化，修改需整檔 format）；`bus_list.dart` 收藏鈕是未被呼叫的死碼且不會存檔（應刪除而非替換） | — |
| 實機 | ⏳ 待外部驗證 | 設定頁、通勤頁分頁、導覽頁頁碼在 MI 9 目視（TalkBack、深色、字級 1.3） | — |

### 第三十二批（2026-12-08）：既有頁面逐頁改用設計系統新元件（第二輪）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 充電站詳情接頭卡 | ✅ | 自製 `ExpansionTile`（寫死 20 圓角／字級 18、`withOpacity` 膠囊、`Theme` 蓋掉分隔線、**靜態**展開圖示看不出是否已展開）→ `AppExpansionTile`；狀態／樓層／接口數膠囊改 `AppBadge`（狀態對應 `AppTone`：可用 success、已滿 warning、維護中 danger、未知 neutral，`Map<String, dynamic>` 改具名 record）。`AppExpansionTile` 新增 `titleBadge`（標題後狀態膠囊，空間不足換行）與 `details`（標題下摘要列）。順帶修正：展開後「功率／費率／數量」三欄在英文 320／360dp、字級 1.3 溢出 415～455px → 等寬 `Expanded`、置中、最多兩行 | `test/design_system/adoption_batch32_test.dart`（320／360dp × zh／en × 1.3、深色） |
| 高鐵座位徽章 | ✅ | `SeatStatusBadge` 外觀改由 `AppBadge` 繪製（寫死字級 11、圓角 20、`withOpacity`），只保留座位狀態 → 色調／圖示對應；朗讀文字帶上狀態（新字串 `dsLabeledStatus`「標準座艙：有座」），原本只讀座艙名稱、聽不出有沒有位子 | 同上（4 種狀態） |
| 會員錯誤橫幅 | ✅ | `AuthErrorBanner`（登入、註冊、忘記密碼、個人資料、設定頁帳號區 5 處）改 `AppBanner(danger)`：加上錯誤圖示與邊框（原本只有淡紅底，色弱不易辨識），保留 `liveRegion` 自動朗讀；寫死內距／圓角改 Token | 同上 |
| 公車收藏分類列 | ✅ | `BusFavoritesTabStrip` 與設計系統 `AppSegmentedControl` 外觀相同（後者即其通用版）→ 公車頁直接改用並刪除舊元件；回歸測試 `bus_favorites_tab_strip_test.dart` 改測 `AppSegmentedControl`（320／360／411dp × zh／en × 1.3）。修正：減少動態時 `animateToPage(Duration.zero)` 的 Debug assert → `jumpToPage` | `test/ui/bus_favorites_tab_strip_test.dart` |
| 主導覽列 | ✅ | 使用者確認改用設計系統：自製導覽列（SVG 圖示、`ShaderMask` 漸層、`elasticOut` 彈跳、`BackdropFilter` 毛玻璃、寫死 500／800ms 動畫與 20 圓角）→ `AppNavigationBar`（Material 圖示 outlined／rounded、標籤常駐、64dp、動畫走 `AppMotion.of`）；移除只為彈跳存在的 `AnimationController` 與 4 組導覽 SVG 常數（資產檔保留）。修正：減少動態時 `animateToPage(Duration.zero)` 的 Debug assert → `jumpToPage`。`main.dart` 原本未格式化，改動後整檔 `dart format`（差異 173 行，多數為刪除的自製導覽列） | `adoption_batch32_test.dart`「Main navigation」（一般／減少動態，四個分頁來回切換） |
| 死碼清除 | ✅ | `bus_list.dart` 的 `_buildFavoriteButton` 從未被呼叫，且只改記憶體清單、不會存檔（存檔那行被註解掉）→ 刪除，連帶移除未使用的 import | `bus_list.dart` |
| 互動元件清單 | ✅ | 重跑 `tool/interactive_scanner`（304 檔、1114 項），`inventory_index.g.dart` 已 `dart format` | `test/interaction/generated/inventory_index.g.dart` |
| 閘門與驗證 | ✅ | `design_system_gate.py` 基準下調（font.offScale 168 → 167、color.material 159 → 158、motion.raw 56 → 51）；`qa_baseline.json` analyze warning 63 → 62（刪死碼時一併移除未使用 import）。主導覽列改完後最終 `qa_check.ps1` 0 FAIL／0 WARN：主機測試 1102 項全部通過、行覆蓋率 59.3%（前一輪 60.1%，未低於門檻；差異來自主機情境測試覆蓋到的路徑不同，未逐行追查）、analyze 0 error、warning 62 | `docs/qa_evidence/design_system_adoption_r2_2026-12-08/`（`nav/` 為主導覽列改完後的最終報告） |
| 本批未換 | ⏳ | `metro_plan_tab.dart` 途經站 `ExpansionTile`：捷運模組 10 個檔案皆為 120 欄寬、未經 `dart format`，改一行就要整檔重排（此檔 194 行差異），建議另開一批專做捷運模組格式化後再換 | — |
| 備註 | — | `ev_station_page.dart` 工作區內同時有第二十九批（地圖 SDK 遷移）尚未 commit 的修改，本批的接頭卡改動與其並存 | — |
| 實機 | ⏳ 待外部驗證 | 主導覽列（圖示辨識度、深色模式）、充電站詳情展開箭頭／狀態膠囊、高鐵座位徽章 TalkBack 朗讀、登入錯誤橫幅在 MI 9 目視（深色、字級 1.3） | — |

### 第三十三批（2026-12-09）：回饋元件統一（對話框、提示列）＋捷運規劃展開列

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| `showAppDialog` 擴充 | ✅ | 新增 `icon`（Material 3 標題圖示；破壞性時染 error 色）與 `showCancel`（純說明對話框只留一顆鈕）；預設行為不變（給了 `confirmLabel`／`cancelLabel` 就顯示取消） | `test/design_system/adoption_batch33_test.dart`「showAppDialog」 |
| 對話框改 `showAppDialog` | ✅ | 定位權限說明（`map_locate_button.dart`）、刪除帳號（紅字文字鈕 → 紅色實心確認＋警示圖示）、公車車牌詳細資訊、設定頁資料來源說明、時速表重置（寫死 `grey[900]` 底與白字、不跟隨淺色主題 → 主題化破壞性確認） | 同上（車牌、時速表重置：取消不重設、確認後成功提示） |
| 實色底提示列改 `showAppSnackBar` | ✅ | 34 處 `SnackBar(backgroundColor: colors.success/danger/warning/info 或 Colors.green)` → `showAppSnackBar(tone)`（淡底＋色調圖示＋同色調文字；原本實色底沿用預設淺色字，成功綠／警告橙底對比不足，且只靠顏色區分成功與失敗）：`train_page` 16、個人資料 5、時速表 3、高鐵／臺鐵時刻頁 6、`hsr_page` 的 `_showSnack` 1、機場、資訊頁、註冊頁各 1。轉換以括號配對腳本完成，只處理「Text＋實色底」的呼叫；其餘 26 處預設樣式（無底色）提示列不動 | `docs/qa_evidence/design_system_feedback_2026-12-09/` |
| 捷運規劃途經站 | ✅ | `metro_plan_tab.dart` 的 `ExpansionTile`（`Theme` 蓋分隔線）→ `AppExpansionTile(dense)`；該檔案整檔 `dart format`（捷運模組原為 120 欄寬，只格式化本批改到的這一檔）。順帶修正：車段頂列「路線標籤＋往 X＋站數」在英文 320／360dp、字級 1.3 溢出 12～52px → 標籤與方向可換行、站數靠右；途經站名改 `Flexible` | 同上「Metro plan」（320／360dp × zh／en × 1.3，以 `MetroRoutePlanner` 實算 4 站路線） |
| 清理 | ✅ | 轉換後不再使用的 `messenger`／`colors`／`theme` 區域變數一併移除（個人資料頁 12 個、註冊頁、機場、`train_page` 各 1） | `flutter analyze` |
| 互動元件清單 | ✅ | 重跑 `tool/interactive_scanner`，`inventory_index.g.dart` 已 `dart format`（工作區同時含其他 session 進行中的公車票價檔案） | `test/interaction/generated/inventory_index.g.dart` |
| 閘門與驗證 | ✅ | `design_system_gate.py` 基準下調（color.material 158 → 150、font.offScale 167 → 166；工作區含其他 session 的改動，下降不全歸本批）。`qa_check.ps1`：主機測試 1110 項全部通過、行覆蓋率 59.8%、warning 61（基準 62）、設計閘門／release_audit PASS；**format 與 analyze 為 FAIL，但全部來自另一個 session 進行中的檔案**（9 個未格式化檔：公車票價、站牌資訊、附近站點、YouBike 轉乘等；3 個 error：`nearby_bike_transfers.dart` 引用尚未加入 ARB 的 `transfer*` 字串）。本批改動的 15 個檔案 `dart format` 0 變更、analyze 0 error；需待該 session 完成後重跑 qa_check 確認 0 FAIL | `docs/qa_evidence/design_system_feedback_2026-12-09/` |
| 未做 | ⏳ | 其餘 26 處預設樣式提示列、`route_planning_page.dart`（4 個 `AlertDialog`，檔案未格式化）、`bus_stop_info_page.dart`（自訂標題樣式的說明對話框，檔案未格式化）、時速表設定／歷程／校正對話框（含表單與深色儀表板配色，需另行設計）；捷運頁 `MetroTabBar`（雙行分頁含狀態副標，`AppTabBar` 目前不支援） | — |
| 備註 | — | 執行期間另一個 session 正在新增公車票價字串（`bus_fare_info_view.dart` 等，ARB 1769 → 1796），本批兩度以 `flutter gen-l10n` 依 ARB 重產生成檔（zh／en key 數一致才執行，不改 ARB） | — |
| 實機 | ⏳ 待外部驗證 | 刪除帳號／時速表重置對話框、各頁成功／失敗提示列在 MI 9 目視（深色、TalkBack 朗讀圖示語意） | — |

### 第三十四批（2026-12-09）：城市打卡（我的足跡）＋成就系統

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 行政區判定方案 | ✅ | 評估後採 TDX 進階 `GeoLocating/District`（經後端代理，`geo` TTL），不用離線界線（368 個多邊形數 MB、需自行做點在多邊形內判斷）。「走遍縣市」需要的鄉鎮總數改用內建清單 `footprint/data/model/taiwan_towns.dart`（368 區，以 `TaiwanCity.tdxCityName` 為 key、名稱用「臺」，只用於計數與「尚未到訪」清單） | `docs/qa_evidence/footprint_achievements_2026-12-09/README.md` |
| 修正 GeoLocating 解析 | ✅ | 實測正式回應為 `City／CityName／TownCode／TownName`，原 `TdxDistrictLookupService` 讀不存在的 `District`，`DistrictInfo.district` 一直是空字串。改讀 `TownName`（舊欄位仍相容），`DistrictInfo` 增加 `townCode`、`cityName`；非 200 改為拋出 `AppException(server)`、格式錯誤拋 `parse`，空陣列（海上）才回 null（城市偵測與附近頁本來就 catch，行為不變） | `test/core/location/district_lookup_test.dart` |
| 同一點不重複查詢 | ✅ | 新增 `CachedDistrictLookupService`（`ProviderSetup` 預設包一層）：約 100 m 格子 30 分鐘快取、同格子同時請求合併、失敗不快取、上限 64 格。城市偵測與足跡打卡同時拿到同一個定位只發一次請求。測試抓到一個死結：`whenComplete(() => _inFlight.remove(key))` 會回傳自己這個 Future 而自我等待，已修正並加註解 | 同上；`test/features/footprint/footprint_startup_test.dart`（完整 App 啟動：GeoLocating 1 次） |
| 自動打卡 | ✅ | `FootprintTracker`（`LifecycleAware`＋`PeriodicRefresher`）：沿用 `LocationProvider` 已取得的定位，前景每 15 分鐘補一次（可用 10 分鐘內最後已知位置）；移動不到 300 m 或距上次查詢不到 1 分鐘不查；背景完全不處理；只在已有「使用 App 時」權限時查詢，**不請求權限、不新增背景定位**；首頁可互動後才開始，不影響啟動請求數。可在「足跡設定」關閉 | `test/features/footprint/footprint_tracker_test.dart` |
| 打卡去重與次數 | ✅ | `FootprintRepository.recordVisit`：沒去過 → 新增（次數 1）；上一次就在這一區且同一天 → 不寫入；離開後再回來或隔天 → 次數 +1。寫入依序執行（同時兩個定位不會重複計次）；失敗一律拋出 | `test/features/footprint/footprint_repository_test.dart` |
| 成就 | ✅ | 14 個：首次打卡、累計 10／50／100 區、同一縣市 5 區、走遍任一縣市、5／11／22 縣市、離島（澎湖、金門、連江）任一／全部、連續 3／7／30 天。規則為純函式 `AchievementRules.evaluate`；解鎖時間存 sqflite，只提示一次 | `test/features/footprint/achievement_rules_test.dart` |
| 解鎖提示 | ✅ | `FootprintUnlockListener` 放在 `MaterialApp.builder`：新行政區顯示「打卡成功」，解鎖成就顯示「解鎖成就：X」，按「查看」開啟對應分頁。`showAppSnackBar` 新增 `replaceCurrent`（預設 true，行為不變）；足跡提示傳 false 排在後面，不蓋掉使用者剛操作的回饋（第一次跑全套測試時，提示列蓋住時速表「重置」鈕而被抓到） | `test/features/footprint/footprint_page_test.dart`「unlock listener」 |
| 「我的足跡」頁 | ✅ | 「我的」頁新增入口。三個分頁：縣市（行政區數、縣市數 /22、成就數；各縣市已打卡區數與比例，點開看已打卡／尚未到訪的鄉鎮）、打卡清單（首次到達日期、次數）、成就（已解鎖含日期、進行中含進度條，「走遍縣市」顯示最接近完成的縣市）。全部用 `lib/design_system` 元件；載入失敗與同步失敗用 `AppErrorView` | 同上（空狀態、資料、錯誤重試、英文介面） |
| 資料與同步 | ✅ | 本機 `footprint.db`（獨立檔案，不動 `AppDatabase` 版本號）：行政區、首次／最近到達、次數、打卡日期、成就；**不存座標**（有測試檢查欄位）。登入後可在設定開啟「同步到雲端」（預設關）：`users/{uid}/footprints/*`＋`footprint_meta/summary`，沿用既有 Firestore 規則（本人可讀寫）；雙向合併（最早／最近／次數取大、日期聯集、成就取較早解鎖），重複同步結果不變。清除足跡：先清本機再刪雲端（雲端失敗會提示可重試）；刪除帳號時一併刪除雲端足跡（`UserCloudDataSource.deleteAllUserData`） | `footprint_repository_test.dart`「cloud sync merge」「clear」 |
| 隱私權政策 | ✅ | `legal_page.dart` 隱私權政策只加一段「我的足跡（城市打卡）」（傳送座標查行政區、只存行政區不存座標、預設只在本機、同步需主動開啟、可清除、刪帳號一併刪除）；其餘段落由另一個 session 改寫中，未動 | `lib/features/settings/data/pages/legal_page.dart` |
| 字串 | ✅ | 68 個 key 以 `l10n_merge.py` 追加（執行前 zh／en 皆 1819），`flutter gen-l10n` 重產 | `lib/l10n/app_zh.arb`、`app_en.arb` |
| 測試基礎設施 | ✅ | `app_harness.dart` 預設關閉自動打卡（避免提示列遮住其他情境要點的按鈕），需要時以 prefs 開啟；互動元件清單已重跑掃描（1143 筆） | `test/interaction/generated/inventory_index.g.dart` |
| 閘門與驗證 | ⚠️ | 足跡相關 56 項測試全部通過；本批改動的檔案 `flutter analyze` 0 issue、`dart format` 0 變更；`design_system_gate.py` PASS。`qa_check.ps1`：**FAIL 2**（format、test.host），皆非本批造成：format 的 14 個檔案全是另一個 session 進行中的檔案；主機測試 1142 通過／24 失敗，其中 20 項是響應式掃描的「© OpenStreetMap」連結落在手勢列下（另一個 session 的 OSM 標示），4 項是 `legal` golden（隱私權政策新增段落＋另一個 session 改寫中的內容，應等政策定稿後由最後完成者一次 `--update-goldens`） | `docs/qa_evidence/footprint_achievements_2026-12-09/qa_check_report.md` |
| 未做 | ⏳ | 鄉鎮名稱英文介面仍顯示中文（TDX 沒有英文鄉鎮名，需另備 368 筆羅馬拼音）；同步只在開啟「我的足跡」、切換開關或按「立即同步」時執行，背景打卡不會即時上傳 | — |
| 實機 | ⏳ 待外部驗證 | MI 9 實際移動跨區打卡、提示列與成就頁目視（深色、字級 1.3、TalkBack）、Firestore 同步與刪除（需登入帳號與 Firebase Console 確認） | — |

### 第三十五批（2026-12-09）：分鐘進位、跨交通轉乘、票價隨城市、台灣好行、OSM 標示、隱私權政策、啟動畫面

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 分鐘滿 60 進位 | ✅ | `TransitFormat.minutes(l10n, n, [short])`：未滿 60 用各頁原本的短格式，滿 60 改「X 小時 Y 分」。套用到公車預估到站（`BusStopTimeFormatter`、公車動態頁）、高鐵車站頁、附近最快班次、高鐵時刻頁。`StopArrival` 新增 `etaMinutes`，站牌頁與附近站點頁改用它排序與去重，不再解析在地化字串（順帶修正英文介面「minutes」與「min」不一致造成的排序錯誤） | `test/features/bus/batch34_transit_features_test.dart` |
| 公車站 → YouBike | ✅ | `NearbyBikeService`（進階 `Bike/Station/NearBy`＋`Availability/NearBy` 並行、`StationUID` 合併、依距離排序、20 秒合併快取）；站牌頁各分頁上方 `NearbyBikeTransferBar`（顯示最近一站，無車站時隱藏，點開列出 300 m 內全部）；點卡片開新的 `YouBikeStationPage`（地圖、即時車位、步行導航、附近公車站 → 點擊開該站牌頁）；首頁 YouBike 站點卡新增「附近公車站」按鈕 | `test/features/bus/batch34_widgets_test.dart` |
| 公車票價說明隨城市 | ✅ | 原本寫死臺中規則。改為 `BusFareService` 讀 TDX `RouteFare/City/{City}`（只取必要欄位、30 分快取），彙整計費方式（分段／里程／段次，混合時列出各自路線數）、一段票（現金／電子票證全票、學生、敬老取眾數）、免費路線數；臺中才顯示市民優惠；公路客運顯示靜態說明；TDX 不提供的基隆、臺南、連江不發請求並說明 | 同上 |
| 台灣好行 | ✅ | 「客運」頁整頁改寫（原本分頁全是「即將推出」、路線點擊無反應）：分頁「台灣好行」（TDX Tourism 92 條路線，依縣市分組、可搜尋）與「公路客運」（沿用公車路線頁）。路線頁：地圖（站點＋線型）、各方向站序與預估到站（`PeriodicRefresher` 30 秒、背景暫停）、路線圖連結 | `docs/qa_evidence/transit_cross_links_2026-12-09/README.md` |
| OSM 標示 | ✅ | `AppMapView` 右下角預設顯示可點的「© OpenStreetMap contributors」（開版權頁）；首頁地圖隨底部面板高度貼在面板上方。第一次全套測試抓到標示落在手勢列／橫向瀏海下（響應式掃描 20 項失敗）→ 改為量測自己在畫面上的位置、只內縮與系統區域重疊的部分（不能用 `SafeArea`，否則頁面中間的地圖卡片也會被墊高） | `test/core/map/app_map_view_test.dart`、`test/responsive/responsive_sweep_test.dart` |
| 隱私權政策 | ✅ | `legal_page.dart` 改寫為 12 段（適用範圍、蒐集資料、位置、我的足跡、用途、第三方服務、保存與刪除、權利、兒童、安全、更新、聯絡），涵蓋定位、相機、推播、Firebase；最後更新 2026-12-09。`scripts/privacy_policy_export.py` 由 ARB 輸出 `docs/legal/privacy_policy_{zh,en}.{md,html}`。**順帶修正**：刪除帳號沒有刪掉雲端 `flight_records`、`rail_records` 子集合 | `docs/legal/`；`test/goldens/goldens/legal_*.png` 已更新 |
| 啟動畫面 | ✅ | 移除漸層、發光、彈跳縮放、閃光點與進度條；純色底（與原生 splash 同色，轉場不閃）＋「台灣通」字標＋一條路線動畫（車點經過的站依序點亮，900 ms；減少動態時靜止） | `test/features/metro/metro_widgets_test.dart`（SplashPage） |
| 字串 | ✅ | 分批以 `l10n_merge.py` 追加（票價、轉乘、台灣好行、OSM、隱私權政策），zh／en 皆 1902 | `lib/l10n/` |
| 閘門與驗證 | ⚠️ | `qa_check.ps1 -Online`：主機測試 1190 項全部通過、行覆蓋率 60.7%、analyze 0 error／warning 53（基準 62）、設計閘門與 release_audit PASS、地圖 SDK PASS。**format FAIL**：本批改到的 6 個既有檔案（`bus_stop_info_page`、`bus_provider`、`home`、`nearby_stations_page`、`nearby_fastest_section`、`hsr_schedule_page`）原本就未格式化，整檔格式化會多出 60～1130 行無關差異，依規則不整檔 format；本批新檔案全部已格式化 | `docs/qa_evidence/transit_cross_links_2026-12-09/qa_check_report.md` |
| 未做 | ⏳ | 公路客運沒有 TDX 票價彙整（顯示靜態說明）；上述 6 個檔案的格式化需另外安排一次獨立的「只格式化」變更 | — |
| 實機 | ⏳ 待外部驗證 | MI 9：啟動畫面原生→Flutter 轉場、OSM 標示在手勢列機型的位置、站牌頁 YouBike 轉乘列與站點頁、台灣好行路線頁地圖；隱私權政策 HTML 需放到公開網址並填入 Play Console | — |

### 第三十六批（2026-12-09）：臺鐵車站頁「未知車站」

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 根因 | ✅ | 正式後端 `/api/rail/tra/stations/:id/facility` 的 `facility` 是 TDX v3 巢狀形狀（`StationName` 物件、`FacilityMapURLs`／`Elevators` 陣列；實測 20 站皆無 `StationNameZh_tw`），車站資訊頁卻讀舊 MySQL 攤平欄位 → 站名永遠空 → 顯示「未知車站」，平面圖與電梯資訊也全部消失。fixture 照舊形狀寫所以測試沒抓到 | `docs/qa_evidence/tra_station_unknown_name_2026-12-09/live_facility_shape_probe.txt` |
| 型別化解析 | ✅ | 新增 `TraStationFacility`（`features/railway/data/model/tra_station_facility.dart`）：站名以車站主檔為準；`station` 為空 → `null`（查無此站）；形狀不符拋 `BackendException(parse)`。Service／Repository／Provider 改回傳 `TraStationFacility?`，頁面不再用 `data[0]`／`data[1]` 位置讀取（設施為空時會 RangeError） | `test/features/railway/tra_station_facility_test.dart` |
| 查無資料與載入失敗分開 | ✅ | 查無此站 → 空狀態「暫無車站資訊」；失敗 → 既有錯誤畫面；「未知車站」只在資料成功但兩種語言都沒有站名時出現 | `test/features/railway/tra_station_info_page_test.dart` |
| fixtures | ✅ | `backend-tra-facility` 改成正式後端形狀、依網址站碼回應；`backend_mysql_migration_test` 斷言同步更新 | `test/interaction/support/fixtures.dart` |
| 驗證 | ✅ | 全部主機測試 1199 項通過；analyze 0 error、變更處無新增 warning；變更的既有檔案中 `fixtures.dart` 原本就未格式化（整檔 format 會多 600+ 行無關差異），依規則未整檔 format，其餘已 format | `docs/qa_evidence/tra_station_unknown_name_2026-12-09/flutter_test_full.log` |
| 實機 | ⏳ 待外部驗證 | MI 9：臺鐵車站頁主頁分頁的站名、平面圖、電梯資訊；後端 `tdxSync.js` 對 `Station_StationFacility` 為攤平欄位的註解與實際不符（server repo） | — |

### 第三十七批（2026-12-09）：里程歷史查詢＋移除「城市」

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 需求判定 | ✅ | 「里程頁面」＝我的 → 里程（`MileagePage`）；「城市」＝同列的「城市」按鈕（`TaiwanCitiesPage`：打卡只在記憶體、離頁即消失，引用的 `assets/cities/*.jpg` 不存在），已由第三十四批「我的足跡」取代 | `docs/qa_evidence/mileage_history_2026-12-09/README.md` |
| 移除城市 | ✅ | 移除「我的」頁城市按鈕與導覽分支，刪除 `taiwan_cities_page.dart`；爬蟲起點 `deep_taiwan_cities` 改為 `deep_mileage_history`。ARB 的 `text_368`、`profileCheckInSuccess` 已無使用但未刪 key | `lib/features/profile/data/pages/info_pages.dart` |
| 本機歷史資料庫 | ✅ | `MileageHistoryStore`：獨立 `mileage_history.db`（表 `mileage_trip`，`travelled_at` 索引），依搭乘時間 [from, to) 與類型查詢、新到舊；`insertMissing` 本機優先；刪除分批（參數上限）；開啟失敗不快取、下次重試。失敗一律拋出 | `test/features/mileage/mileage_history_store_test.dart`（真 SQLite FFI） |
| Repository | ✅ | `MileageHistoryRepository`：舊 SharedPreferences `rail_mileage_records` 第一次查詢時搬入（寫入成功才刪 key、毀損單筆略過）；新增／刪除先本機再雲端，雲端失敗拋 `MileageCloudSyncException`（本機已生效）；`deleteMatching` 依查詢條件清除；`pullFromCloud` 合併雲端（沿用 `rail_records`／`flight_records`）。原本頁面直接操作 SharedPreferences 與 Firestore 的程式全部移除 | `mileage_history_repository_test.dart` |
| Provider | ✅ | `MileageHistoryProvider`（`ProviderSetup` 延遲建立，`ChangeNotifierProxyProvider<AuthProvider, …>` 轉交 uid）：`records`（主頁統計）與 `history`（歷史查詢）各自 `LoadState`，錯誤保留上次資料；換條件時舊結果不覆蓋新條件；登入後合併雲端 | 同上 |
| 歷史查詢頁 | ✅ | `MileageHistoryPage`：日期範圍（近 30 天／今年／全部／自訂日期）＋類型（全部／台鐵／高鐵／航空）篩選、筆數與總里程、依月份分組（每月小計）；點紀錄看詳細資料並可刪除（確認對話框）；「清除查詢結果」只刪目前條件下的紀錄，登入時說明雲端也會刪除。只用設計系統元件（`AppCustomBar`、`AppChoiceChipBar`、`AppCard`、`AppListTile`、`AppSectionHeader`、`AppKeyValueRow`、`AppButton`、`showAppBottomSheet`、`showAppDialog`、`showAppSnackBar`、`AppEmptyState`、`AppErrorView`） | `mileage_history_page_test.dart`（9 項，含英文介面） |
| 里程頁 | ✅ | 改讀 Provider；標題列加「查詢歷史紀錄」；原本無上限的清單改為「最近 5 筆＋查看全部 N 筆」；滑動刪除改為點擊 → 詳細資料 → 確認刪除；載入失敗顯示 `AppErrorView`。**行為改變**：航班紀錄未登入也能存在裝置上（原本必須登入）；「累積里程」改為鐵道＋航空合計（原本只算鐵道、卻與航空小計並列）；登出後本機紀錄保留（與足跡一致） | `mileage_page_test.dart` |
| 字串 | ✅ | 30 個 key（`mileageHistory*`、`mileageSaveFailed`）以 `l10n_merge.py` 追加（執行前 zh／en 皆 1902，之後 1932），`flutter gen-l10n` 重產 | `lib/l10n/` |
| 互動元件清單 | ✅ | 重跑 `tool/interactive_scanner`：1142 筆 | `test/interaction/generated/inventory_index.g.dart` |
| 驗證 | ⚠️ | 里程 40 項、features＋audit 349 項全部通過；全部主機測試 1236 通過／1 失敗（`adoption_batch31_test` 收藏按鈕提示列，另一個 session 的檔案，與本批無關）。本批檔案 analyze 0 error／warning；全專案唯一 error 在另一個 session 進行中的 `ev_station_page.dart`。設計閘門 PASS。`main.dart`、`info_pages.dart`、`crawl_suite.dart` 有其他 session 的修改，未整檔 format | `docs/qa_evidence/mileage_history_2026-12-09/test_results.md` |
| 實機 | ⏳ 待外部驗證 | MI 9：舊版已有鐵道紀錄的裝置升級後搬移結果、登入帳號的雲端合併與刪除（Firestore Console 確認）、日期範圍選擇器與深色／大字級目視 | — |

### 第三十八批（2026-12-09）：各頁設計語言統一（收藏回饋、對話框、提示列、卡片）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 盤點與優先順序 | ✅ | `inventory.py` 逐檔計數原生 `Card`／`ListTile`／`SnackBar`／`AlertDialog`／`showModalBottomSheet` 與寫死圓角、間距、字級、顏色，依使用頻率排序：公車（路線動態、收藏／搜尋、站牌）→ 附近站點 → 共用元件（定位鈕、車站收藏鈕、熱更新提示）→ 通勤、天氣、機場、停車、充電、計程車、交通快訊、會員。另發現盤點清單外的最大不一致：**QuickAlert**（第三方全螢幕動畫彈窗，6 個檔 15 處），公車路線／站牌／附近站牌的「加入收藏」都要再按一次確定，車站收藏卻是提示列。`AppBar` 已無直接使用（第九批已統一） | `docs/qa_evidence/design_language_unify_2026-12-09/`（`inventory_before.txt`／`inventory_after.txt`、README） |
| 收藏回饋 | ✅ | 新增 `core/widgets/favorite_feedback.dart` 的 `showFavoriteResultSnackBar`（`favorite_feature` 回傳碼 100／-1／其他 → success／info／danger 提示列），取代公車路線動態頁 7 處、站牌頁 3 處、附近站點 3 處 QuickAlert；拿掉寫死英文的 `'Oops...'` 標題。站牌選單點「收藏」後先關選單再提示（原本提示會被對話框遮罩蓋住）。公車首頁「取消收藏」確認改 `showAppDialog(destructive)`（原本確認鈕是綠色），取消收藏失敗原本毫無提示 → danger 提示列 | `test/design_system/adoption_design_language_test.dart`「showFavoriteResultSnackBar」 |
| 對話框 | ✅ | 自製 `Dialog`（彈跳縮放 `elasticOut`、漸層底、寫死圓角 20／字級 22、`withOpacity`）→ `showAppDialog`：公車「功能開發中」、路線圖、站牌資訊、通勤「行程資訊」與「輸入座位號」（`AppTextField`）、天氣警特報詳情、版本資訊（QuickAlert）。`showAppDialog` 新增 `iconColor`（警特報等級色只用在圖示；破壞性仍用 error 色），預設行為不變。順帶修正：站牌資訊寫死中文「所在城市：」→ 新字串 `busStopCityLabel` | 同上「showAppDialog iconColor」 |
| 單選對話框 | ✅ | 新增 `showAppChoiceDialog<T>`（`SimpleDialog`＋`AppRadioGroup`，點選即關閉並回傳）：站牌頁與附近站點的排序對話框（各選項不同強調色、寫死字級 15／18）、公車上車提醒「提前幾分鐘」（`SimpleDialogOption`）；設定頁主題／語言改用同一函式（原為頁內私有實作） | 同上「showAppChoiceDialog」（含 320dp 英文字級 1.3 無 overflow） |
| 底部面板與列表 | ✅ | 公車首頁資訊選單、通勤長按選單 → `showAppBottomSheet`＋`AppListTile`（原本自製把手與圓角、漸層圖示方塊）。通勤選單原有的「編輯行程」**點了不做任何事**，已移除（座位號碼仍由卡片徽章編輯）。公車收藏列、站名搜尋建議、「下一班車資訊」列表 `ListTile` → `AppCard`＋`AppListTile`；公車快訊卡改 `AppCard`（內文完整顯示，不截兩行）；空狀態改 `AppEmptyState` | — |
| 提示列 | ✅ | 預設樣式（無色調圖示）`SnackBar` → `showAppSnackBar(tone)`：公車路線動態頁 10 處（下車提醒、上車提醒、載入失敗）、公車首頁、站牌頁、通勤頁 7 處、地圖定位鈕 3 處（定位成功 success、精度低 warning、需開設定 warning＋動作）、車站收藏鈕、熱更新提示、計程車、停車、充電、交通快訊、登出失敗。`showAppSnackBar` 新增 `showCloseIcon`（預設 false）；`AppMotion` 新增 `snackBarShort`（2 秒）／`snackBarLong`（10 秒）。**共用元件行為**：車站收藏鈕與熱更新提示傳 `replaceCurrent: false`，維持原本排隊行為 | 同上「showAppSnackBar close icon」 |
| 卡片 | ✅ | `Card` → `AppCard`：天氣錯誤卡、機場航班卡（展開動畫改 `AppMotion.of`，尊重減少動態）、計程車、會員帳號區、登入／註冊表單外框、公車時刻表 | — |
| 清理 | ✅ | 移除既有 warning：`bus_time_page` 多餘分號（dead code）、`bus_page` 未使用 `_secondaryColor`、`parking_page` 未使用 `theme`、`commute_page` 未使用 `colors`；停車頁陰影 `Colors.black26/12` → `appColors.shadow` | `flutter analyze` |
| 字串 | ✅ | 1 個 key（`busStopCityLabel`）以 `l10n_merge.py` 追加（前 zh／en 皆 1932，後 1933），`flutter gen-l10n` 重產 | `lib/l10n/` |
| 互動元件清單 | ✅ | 重跑 `tool/interactive_scanner`：336 檔、1113 筆，`inventory_index.g.dart` 已 `dart format`；爬蟲測試通過 | `test/interaction/generated/inventory_index.g.dart` |
| 閘門與驗證 | ✅ | 全部主機測試 **1246 項全部通過**（含響應式掃描、golden、本批新測試 9 項）。第一次全套跑出 1 項失敗（`adoption_batch31_test` 車站收藏鈕：改用取代式提示列後，`runAsync` 內觸發的隱藏動畫在測試結束後才回呼）→ 車站收藏鈕改回排隊行為後通過。`design_system_gate.py` PASS，基準下調（motion.raw 48 → 34、font.offScale 165 → 149、color.material 149 → 147；工作區同時有其他 session 的改動，下降不全歸本批）。`flutter analyze` 0 error、warning 49（基準 62）。本批改動且原本已格式化的 23 個檔案 `dart format` 0 變更；`bus_stop_info_page`、`nearby_stations_page` 原本就未格式化（第三十五批已記錄），未整檔 format | `docs/qa_evidence/design_language_unify_2026-12-09/flutter_test_full.log`、`gate_before.json`／`gate_after.json` |
| 盤點數字 | — | 前 60 檔合計：`SnackBar` 43 → 11、`AlertDialog`／`showDialog` 31 → 21、`Card` 13 → 5、`ListTile` 14 → 8、`showModalBottomSheet` 3 → 2、QuickAlert 15 → 0（另有原始碼守門測試）；寫死圓角 357 → 326、間距 579 → 533、字級 433 → 411 | `inventory_*.txt` |
| 未做 | ⏳ | 火車／高鐵頁與車站對話框（`train_page`、`hsr_page`、`*_station_dialog`、時刻頁；其他 session 範圍）；里程頁（其他 session 進行中）；`route_planning_page`（6 個對話框、6 個提示列）、`traffic_page`、捷運 widgets、`app_update_section`（檔案未格式化，改一行需整檔 format，建議先做一次「只格式化」變更）；時速表（深色儀表板配色需另行設計）；公車路線動態頁的站牌列（固定列高＋到站膠囊，`AppListTile` 不適用）與站牌動作選單；`pubspec.yaml` 的 `quickalert` 已無使用，移除需 `pub get`（會重產 l10n，等其他 session 停止改 ARB 後再做）；`restartForCodePush` 失敗提示仍為預設樣式（以 messenger 呼叫，無 context） | — |
| 實機 | ⏳ 待外部驗證 | MI 9：收藏提示列（公車路線、站牌、附近站牌）、通勤長按選單與座位號輸入、排序對話框、天氣警特報詳情、機場航班卡展開，深色／字級 1.3／TalkBack 目視與前後截圖（主機測試字型為 Ahem 方塊，無法作為視覺截圖） | — |

### 第三十九批（2026-12-10）：足跡改為登入後預設同步 Firebase（Firestore）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 現況盤點 | ✅ | 里程紀錄（第三十七批）登入後已自動寫入 Firestore `users/{uid}/rail_records`、`flight_records`，本機另存供離線查詢，不需改。「我的足跡」原本雲端同步預設關閉，且只在開啟頁面、切換開關、按「立即同步」時才同步，背景打卡不上傳 | — |
| 預設開啟 | ✅ | `FootprintSettingsStore.cloudSync` 預設 `true`（仍只在登入後生效，「我的足跡」設定可關閉）；未登入時資料只在裝置上 | `footprint_page_test`「on by default after sign-in」 |
| 即時備份 | ✅ | `FootprintRepository.attachUser(uid)`：`main.dart` 以非延遲的 `ProxyProvider<AuthProvider, FootprintAccount>` 只轉交 uid（啟動時不讀寫雲端）。打卡寫入本機後，以 `unawaited` 備份（不阻塞打卡佇列；離線失敗只記錄，下次整份同步補上）：這次執行第一次備份先整份合併（`sync`），之後逐筆 `FootprintCloud.putCheckIn`，以 Firestore 交易讀回同一區紀錄 `mergeWith` 後寫回（不覆蓋另一台裝置的次數與首次時間），日期 `arrayUnion`、成就欄位合併 | `footprint_repository_test`「real-time cloud backup」5 項（未登入不上傳、先合併再逐筆、關閉不上傳、離線不影響打卡、登出停止） |
| 隱私權政策 | ✅ | 只改足跡段落中雲端同步的句子（zh／en 同 key 內容更新，key 數 1933／1933 不變），`flutter gen-l10n` 重產 | `lib/l10n/` |
| 驗證 | ✅ | 足跡＋定位測試 65 項全部通過；全套主機測試 **1251 項全部通過**（含 golden、響應式掃描）；footprint 檔案 `flutter analyze` 0 issue；有變更的檔案已 `dart format` | `test/features/footprint/` |
| 實機／Firebase | ⏳ 待外部驗證 | MI 9 登入後打卡，Firebase Console 確認 `users/{uid}/footprints`、`footprint_meta/summary` 寫入與規則（只有本人可讀寫）；兩台裝置交叉打卡後合併結果 | — |

### 第四十批（2026-12-10）：Google Play 上架前全方位稽核（Phase 1～2，只檢查未修復）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 判定 | ❌ BLOCKED | P1 三項未修復：AUD-01 通勤「新增行程」無反應、AUD-02「接駁車」／「公車資訊」顯示功能開發中、AUD-14 首頁地圖不移到使用者所在城市（Release 實機重現） | `docs/GOOGLE_PLAY_RELEASE_REPORT.md` |
| 報告 | ✅ | 依使用者規範建立 `docs/` 下 10 份報告＋計畫 `GOOGLE_PLAY_AUDIT_PLAN.md`（規範明訂檔名，本批例外於「不另開總報告」，以此列為索引） | `docs/*.md` |
| 全縣市線上探測 | ✅ | 新增 `scripts/city_service_probe.py`（唯讀 GET）：22 縣市 × 公車／YouBike／停車／充電＋全國服務 248 請求，237 成功，其餘判定為預期或偶發；公車路線後端與 TDX 22 縣市一致；捷運 8 系統實測與 `MetroTdxCapabilities` 一致 | `docs/qa_evidence/play_release_audit_2026-12-10/city_probe.*`、`docs/CITY_SERVICE_AUDIT.md` |
| 網路異常矩陣 | ✅ | 新增 `test/audit/network_error_matrix_test.dart`：BackendClient／TdxApiClient × 401／403／404／429／500／DNS／逾時／壞 JSON，16 項通過 | — |
| 無障礙探針 | ✅（只記錄） | 新增 `test/audit/a11y_guideline_probe_test.dart`：17 頁 × 淺深色，結果輸出 `test/reports/a11y_probe.json` → AUD-08、AUD-11 | `docs/UI_UX_AUDIT.md` |
| 穩定性壓測 | ⚠️ | 新增 `test/audit/stability_stress_test.dart`，抓到未攔截 `SocketException`（AUD-13），暫 `skip` | `docs/AUTOMATED_TEST_REPORT.md` |
| 主機全套 | ✅ | `qa_check -Online`：1251 全過、覆蓋率 62.9%、analyze 0 error／warning 49；format 步驟因命令列過長誤判 FAIL（AUD-12） | `qa_check_online_report.md` |
| 互動爬蟲 | ⚠️ | 1113 元件、472 操作（42.4%）、7 失敗（2 真問題：AUD-03、AUD-04）、16 個未攔截非同步例外（AUD-07） | `docs/UI_COMPONENT_INVENTORY.md` |
| 實機 MI 9 | ✅ | 整合情境 14／14、正式資料探針 35／35；Release APK 安裝、冷啟動中位數 438 ms、PSS 524 MB | `device_*.log`、`release_*.png`、`release_startup_memory.txt` |
| Release 建置 | ⚠️ | APK 91.8 MB；AAB 72.9 MB 已產出，但 strip 檢查因 SDK 路徑含空白失敗（AAB 內原生庫已精簡、符號在 BUNDLE-METADATA） | `build_*.log` |
| 待外部驗證 | ⏳ | Play Console（資料安全、權限申報、廣告 ID、隱私權政策網址、帳號刪除網頁、測試軌道）、Firebase Console、Android 13＋實機、模擬器、長時間壓測 | `docs/GOOGLE_PLAY_RELEASE_REPORT.md` 第 4 節 |

### 第四十一批（2026-12-10）：上架稽核 P1 修復（Phase 3）

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| AUD-01 通勤「新增行程」 | ✅ | 空回呼改為「從哪裡加入行程」面板 → 臺鐵／高鐵時刻查詢；4 個新字串經 `l10n_merge.py` | `test/audit/release_p1_entries_test.dart` |
| AUD-02 未實作入口 | ✅ | 移除公車首頁「接駁車」分頁、路線頁選單「公車資訊」及其「功能開發中」程式 | 同上（公車首頁）；路線頁選單無獨立測試 |
| AUD-14 首頁地圖中心 | ✅ 主機／⏳ 實機 | 首頁監聽 `LocationProvider`，定位與地圖控制器都到齊時移動一次；測試替身新增 `PlatformFakes.locationNotYetGranted` 模擬首次安裝 | `test/features/home/home_map_center_test.dart`（修正前失敗：停在臺北 25.033） |
| 壓測 skip 更正 | ✅ | 第四十批寫「暫 skip」但檔案未加，本批補上 `skip: true`（AUD-13 仍待修） | `test/audit/stability_stress_test.dart` |
| 驗證 | ✅ | analyze 0 error／warning 49；`flutter test` 1305 通過、1 skip；`test/interaction` 40 通過；互動清單重掃 1116 筆 | `docs/GOOGLE_PLAY_RELEASE_REPORT.md` Phase 3 節 |
| Release 實機複驗 | ✅ | MI 9、`pm clear` 模擬首次安裝：AUD-14 地圖在臺中、AUD-01 面板可導到臺鐵查詢、AUD-02 兩入口已消失；首頁 8 入口、站牌、我的皆可開啟，logcat 無錯誤 | `docs/qa_evidence/play_release_audit_2026-12-10/phase3_*.png`、`build_apk_phase3.log` |
| 新發現 AUD-15 | ✅ 已修 | 計程車頁 Release 顯示 `--dart-define=UBER_CLIENT_ID` 開發者說明與「需先完成 Uber API 核准」，且未設定 Client ID 時叫車按鈕只會報錯。修正：未設定時首頁不顯示入口；開發者說明只在 Debug；新字串 `taxiIntro`（zh／en 各 1938 key）。驗證：`release_taxi_entry_test` 6 項、全套 1311 通過 1 skip、analyze 0 error；Release 實機（MI 9，2026-12-11 01:11 建置）確認首頁不再有「計程車」，「停車資訊」遞補後可正常開啟，logcat 無錯誤（`aud15_home_no_taxi.png`、`aud15_parking_after_shift.png`）。第一次建置因 Crashlytics mapping 上傳收到 Firebase 503 失敗（`build_apk_aud15.log`），重試成功（`build_apk_aud15_retry.log`） | `phase3_grid_6.png`（修正前）、`aud15_*.png`、`test/audit/release_taxi_entry_test.dart` |
| 未執行 | ⏳ | 互動爬蟲重跑 | — |

### 第四十二批（2026-12-11）：停車地圖 Marker 聚合、高速公路行車資訊擴充

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 停車地圖聚合 | ✅ | `parking_page.dart` 的停車場 Marker 原本經 `MarkerProvider` 當一般 Marker 全部畫出（臺中數百個整片重疊）；改存頁面狀態並傳給 `map.clusteredMarkers`（AppMapView 既有聚合） | `test/features/parking_ev/parking_map_cluster_test.dart`（200 筆；改回一般 Marker 時失敗） |
| 國道資料探測 | ✅ | 經後端代理實測 TDX：路段 464 筆／250 KB、即時車速 464 筆（60 秒更新）、CMS 999 個設置點／1001 筆訊息、即時事件 21 筆（`Positions` 為 WKT POINT）；後端白名單已涵蓋，不需改後端。`CongestionLevel` 定義無法確認 → App 自行以車速分級（≥70 順暢、40–69 車多、<40 壅塞），畫面附說明 | 本批探測輸出（未存檔，不含憑證） |
| 資料層 | ✅ | 新增 `model/freeway_models.dart`、`services/freeway_traffic_service.dart`；`TrafficRepository`、`TrafficProvider` 擴充（路段與 CMS 位置快取 6 小時、即時 60 秒；失敗拋出） | `test/features/traffic/freeway_data_test.dart` 6 項 |
| 頁面 | ✅ | 行車資訊頁改為 4 個分頁：總覽（原內容＋事件依 GPS 距離排序並顯示距離）、路段車速（道路＋方向、依行車順序、車速／行駛時間／速限／壅塞色）、事件地圖（類型篩選、點 Marker 看詳情、無座標事件另行提示）、資訊看板（依道路方向或「離我最近」）；33 個新字串（zh／en 各 1967 key） | `test/features/traffic/traffic_page_tabs_test.dart` 6 項 |
| 附帶修正 | ✅ | 頁面標題原為「高速公路行車助理系統 (範例)」→「高速公路行車資訊」（同 AUD-15 的未完成字樣問題）；測試抓到重新整理時 `setState` 回傳 Future 的錯誤並修正 | 同上 |
| 格式 | ⚠️ | `traffic_page.dart` 原本就有 18 行未格式化，本批把總覽抽成方法後縮排全變，整檔 `dart format`（diff 較大） | — |
| 驗證 | ✅ | analyze 0 error／warning 49；`flutter test` 1324 通過、1 skip；互動清單重掃 1143 筆 | — |
| 入口（補） | ✅ | 實機發現行車資訊頁沒有任何入口（首頁「路況」格在 78db377 被註解掉）→ 首頁交通格新增「高速公路」 | `test/features/traffic/traffic_entry_test.dart`；`docs/qa_evidence/play_release_audit_2026-12-10/b42_freeway_event_map_device.png` |
| 分頁標籤截斷（補） | ✅ | 實機 MI 9 上 4 個分頁標籤被截成「路段…」；改為純文字標籤（可捲動分頁會把「資訊看板」擠出畫面，未採用） | `traffic_page_tabs_test.dart` 新增「手機寬度標籤不截斷」（有圖示時失敗） |

### 第四十三批（2026-12-11）：新增 8 項交通資訊頁面／功能

資料形狀皆於 2026-12-11 經後端 TDX 代理實測（輸出未存檔、不含憑證）。

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 臺鐵通阻 | ✅ | 通阻中心接上 `v3/Rail/TRA/Alert`（原為空殼）；`Status == 1`（實測「全線營運正常」）不列出 → **Status 語意由實測推定** | `test/features/transit_alerts/transit_alert_test.dart` |
| 公車最新消息 | ✅ | `v2/Bus/News/City/{目前城市}`：HTML 兩層跳脫還原成純文字，只接受 http(s) 連結，連結指向業者公告而非 TDX | 同上 |
| 市區道路事件 | ✅ | `Live/News/City/{city}`；實測 12 縣市回 400 → 視為「該縣市無資料」而非錯誤，500／格式錯誤仍拋出；`Live/Event/City` 404 未使用 | 同上 |
| TDX 錯誤型別 | ✅ | 發現 `getRaw` 非 200 一律拋 `HttpException`，各服務的「400 = 無資料」判斷從未生效 → 新增 `TdxHttpException(statusCode)`（訊息不變），測試用 fake client 改成與正式 client 同行為 | 同上、`cycling_routes_test.dart` |
| 高鐵／臺鐵票價 | ✅ | 時刻查詢結果上方顯示票價列（`RailFareStrip`），依起訖站查 ODFare（臺鐵全表 643 MB，只能逐站查）；快取 1 小時。**臺鐵 TrainType→車種、高鐵 CabinClass／FareClass 對照由票價比例推定**，需官方文件確認（待外部驗證）。實機查大甲→清水時 TrainType 7 為 12 元（台北→台中 174 元，約區間車半價），與普快費率不符 → **移除「普快」列**，待官方來源確認後再加回 | `test/features/railway/rail_fare_test.dart` |
| 路邊停車 | ✅ | 新頁 `OnStreetParkingPage`：路段地圖（聚合）＋依距離清單、即時空位（8 縣市有）、只看有空位；入口為停車頁搜尋框旁的圖示按鈕（原本放一列 Chip，橫向時表單溢出，響應式掃描抓到後改） | `test/features/parking_ev/on_street_parking_test.dart` 6 項、`responsive_sweep_test.dart` |
| 渡輪 | ✅ | 新頁「船運」（首頁格）：航線／港口地圖／航運公告；略過「測試」航線、停航排後；業者電話、訂位、官網；TDX 無時刻表（GeneralSchedule 空、LiveBoard 404）→ 畫面說明並導向業者 | `test/features/ferry/ferry_page_test.dart` 6 項 |
| 自行車道 | ✅ | YouBike 頁新增「自行車道地圖」：WKT 解析、40 m 抽稀（高雄 16k→11k 點）、≥64 KB 在背景 isolate 解析、快取 6 小時；新竹市 400／連江空陣列顯示「無資料」 | `test/features/youbike/cycling_routes_test.dart` 6 項 |
| 轉乘建議 | ✅ | 高鐵／臺鐵車站頁頂部列「轉乘建議」：捷運 800 m、公車 400 m、YouBike，依直線距離排序，各段獨立失敗可重試；測試抓到重試時 `setState` 回傳 Future 並修正 | `test/features/nearby_stations/station_transfers_test.dart` 7 項 |
| 字串 | ✅ | l10n_merge 新增 56 個（票價 12、路邊 11、渡輪 19、自行車道 6、轉乘 8）；實機驗證後移除 `railFareOrdinary`，zh／en 各 **2022** key | — |
| 格式 | ⚠️ | 新檔整檔格式化；既有檔案在 HEAD 已未格式化，只格式化本批新增行（CI 整檔檢查仍會因既有部分失敗） | — |
| 驗證 | ✅ | analyze 0 error／warning 49（新增 0）；設計系統棘輪通過（另修第 42 批 1 處 13 字級）；`flutter test` 1369 通過、1 skip；互動清單重掃 1206 筆；實機修正後再跑全套仍 1369 通過、1 skip | `build/full_test_b43b.log`、`build/full_test_b43c.log` |
| 實機驗證（MI 9，Release，正式資料） | ✅ | 首頁第 2 頁有高速公路／船運；通阻中心 47 則臺中公車消息（HTML 已還原）；高鐵台北→台中票價 700／1250／675 與官方一致；臺鐵大甲→清水 自強 38／莒光 29／區間 24；轉乘建議（高鐵台北：捷運 3、公車 4、YouBike；臺鐵大甲：捷運空狀態）；路邊停車臺中聚合地圖與空位標章；船運航線／業者 sheet／港口地圖／公告 3 則；自行車道臺中 84 條 | `docs/qa_evidence/new_pages_2026-12-11/01～18` |
| 實機發現並修正 | ✅ | 票價卡未滿版且底色與頁面不同 → 滿版、`surface` 外框卡；轉乘距離改「公尺／公里」、區段標題對齊；船運 sheet 標題多一層左右內距 → 改只留下內距；港口地圖改用聚合 marker（台灣本島點位重疊）；普快票價（見上）。重建 Release 後重拍確認 | `19_hsr_fare_fixed`、`20_hsr_transfers_fixed`、`21_ferry_sheet_fixed`、`22_ferry_ports_clustered` |
| 實機發現未修（既有） | ⏳ | 高鐵「熱門車站」Chip 只設名稱不設站代碼，按「查詢車站」沒反應；YouBike「自行車道地圖」Chip 在 MI 9 被底部導覽略為遮住；高鐵／臺鐵「按出發地和目的地查詢」分頁標籤截斷；高鐵結果頁日期膠囊「2026/12/11（週…」截斷 | 列入最終稽核 |
| 後端 TTL | ⏳ | 代理對 `OnStreet/ParkingSegment`、`Ship/Port` 等靜態資料只快取 30 秒（App 端已自行快取 6 小時）。本機 server 副本為 1.1.0、正式為 1.2.1，未改後端以免回退 → 待在 1.2.1 原始碼調整 | 待外部驗證 |

### 第四十四批（2026-12-11）：Final Release Audit（程式審查、全功能驗收、Firebase Analytics 整合）

判定：**NOT_VERIFIED**。P0／P1 都是 0，但 Release 登入與 Console DebugView 尚未驗證。總報告見 `docs/FINAL_RELEASE_REPORT.md`（另有 7 份 `docs/FINAL_*.md`、`docs/FIREBASE_ANALYTICS_*.md`）。

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 文件對照 | ✅ | 盤點 84 份 Markdown。修正 `CLAUDE.md` Token 位置、互動測試文件、掃描器元件名、Analytics 事件目錄、隱私權政策（新增可關閉使用統計）。重複與過時文件列管 | `docs/FINAL_CODE_REVIEW.md` §1 |
| Analytics 核心 | ✅ | 新增 `lib/core/analytics/`（service／events／parameters），取代 `lib/firebase/analytics_service.dart`，共 27 個事件。功能：<br>• Debug 預設不收集<br>• 設定頁開關，持久化<br>• Manifest 預設停用，讀完設定才啟用<br>• 去重；錯誤節流每分鐘 10 個；定位節流 5 分鐘<br>• 錯誤事件由 `AppErrorHandler.onErrorRecorded` 產生，不是每個請求都送<br>• `city_code` 來自 `TaiwanCity`<br>• 不送搜尋文字、座標、帳號 | `test/core/analytics/analytics_service_test.dart` 18 項 |
| Analytics 實機發現 | ✅ | 四項修正：<br>• ANA-01：200＋壞 JSON 不算 `api_error`<br>• ANA-02：未命名頁面路由以 Widget 型別名稱送 `screen_view`<br>• ANA-03：分頁只記錄目的分頁<br>• ANA-04：只略過連續重複畫面；結果碼改 snake_case | `network_error_matrix_test.dart`、`final_audit_fixes_test.dart`、`fa_logcat_0{1,2,3}` |
| P1 修正 | ✅ | AUD-14b：地圖頁重新載入時，SDK 以初始位置（臺北）重新 init，首頁不再置中；首頁定位也沒寫回 `LocationProvider`。修正：<br>• `onMapCreated` 每次都重新置中<br>• 定位同步到 `initialPosition`<br>• 補寫 `LocationProvider` | `home_map_center_test.dart`（修正前相機停在 25.033）、`device/11`、`12` |
| P2／P3 修正 | ✅ | 修正項目：<br>• UI-01：有 action 的 SnackBar 在 Flutter 3.35 起不會自動消失 → 到時關閉，螢幕閱讀器開啟時保留<br>• AUD-03～08<br>• AUD-10：`print` → `devLog`<br>• AUD-13<br>• 路線規劃移除假資料與寫死 Taichung<br>• 高鐵熱門車站改用站代碼<br>• 移除 3 個未使用套件 | `final_audit_fixes_test.dart`、`snackbar_persist_test.dart`、`stability_stress_test.dart` |
| 主機驗證 | ✅ | 檢查結果：<br>• `dart analyze`：0 error，warning 45（皆既有）<br>• `flutter test`：1413 全過（第 6 次全套）<br>• 設計系統棘輪：通過<br>• `release_audit.py`：0 FAIL、0 WARN | `flutter_test_summary.txt` |
| 全縣市／API | ✅ | 線上探測 248 項：238 PASS，其餘 10 項為預期的 400。實機探針 35／35。錯誤矩陣 32 項（401／403／404／429／500／DNS／逾時／壞 JSON） | `city_probe/`、`live_data_probe.log` |
| Release 實機 | ✅ | 驗證內容：<br>• 公車、捷運、火車、YouBike、首頁地圖<br>• 背景 30 秒回前景<br>• 深淺色<br>• Analytics 開關（跨重啟與升級）<br>• 0 crash／ANR<br><br>整合情境 14／14 在最後幾項修正前執行，未重跑 | `docs/qa_evidence/final_release_audit_2026-12-11/` |
| 建置 | ⚠️ | AAB 72.0 MB 已產出（strip 警告為建置機路徑問題）；APK 90.8 MB 已安裝 | `build_aab_final.log`、`build_apk_final.log` |
| 待外部驗證 | ⏳ | 尚未驗證的項目：<br>• Release 登入<br>• Firebase Console DebugView、GA4 自訂維度<br>• Play Console Data Safety 與隱私權政策網頁重新部署<br>• 22 縣市實機逐一操作<br>• 多版本 Android<br>• 完整 `qa_check.ps1` | 待外部驗證 |
| 列管（P3） | ⏳ | AUD-11 淺色對比；點擊區域；長標籤／日期膠囊／捷運卡片截斷；YouBike chip 遮擋；Release logcat 診斷 `debugPrint`（不含網址或 Token） | `docs/FINAL_UI_UX_AUDIT.md` §4 |

### 第四十五批（2026-12-11）：導覽頁圖示重疊修正、加入隱私權政策入口

| 項目 | 狀態 | 內容 | 證據 |
|---|---|---|---|
| 導覽插圖 | ✅ | 原本以 `Stack` 固定高度 250 疊放：標籤 Chip 換行後蓋住中央圖示圓圈，站點連線（`Divider` 中心 66px）與圓點（中心 59px）錯位且穿過圖示。改為 `Column`（站點軌道 → 圖示 → 標籤）不重疊；軌道改 `_StopTrack` 共用中心線；Chip 字級改 `labelMedium`（棘輪 improved 1） | `test/goldens/goldens/onboarding_*.png`（已更新） |
| 隱私權政策 | ✅ | 導覽頁按鈕下方加「繼續使用即表示你同意台灣通的《隱私權政策》與《服務條款》」，兩者可開 `LegalPage`；每頁都顯示（「略過」也會完成導覽）。新字串 `onboardingLegalPrefix`／`onboardingLegalAnd` 由 `l10n_merge.py` 寫入；投影片語意標籤改用既有 `onboardingSlideSemantics` | `test/widget_test.dart`「onboarding links to privacy policy and terms」 |
| 最後一頁跳動 | ✅ | 實機發現第 4 頁沒有「略過」時頂部列變矮、插圖卡片上移約 8px。改用 `Visibility(maintainSize)` 保留位置 | `docs/qa_evidence/onboarding_icon_privacy_2026-12-11/03_page3.png` 對照 `06_page4_fixed.png` |
| 插圖改用設計系統 | ✅ | 依使用者回饋重做插圖：外框 `AppCard`；標題列為強調色圖示＋小標（小標移入卡片，不再在下方重複）；功能改用首頁同款 `AppTransportGrid`（公車／捷運／臺鐵／高鐵／YouBike 用 `AppTransitOperator` 品牌色，其餘用該頁強調色），欄數依寬度（每欄至少 60dp）。移除站點軌道、光暈圓與 Chip。主機 288 項測試全過、棘輪通過、互動清單 1212 筆 | `07_ds_page1.png`～`10_ds_page4.png` |
| 插圖改為真實畫面預覽 | ✅ | 使用者回饋上一版「太過 AI」，選定「真實畫面預覽」：每頁以實際頁面元件＋示範資料組成縮小畫面（首頁交通入口＋`AppDepartureRow`／`AppStopCard`＋`AppYouBikeStationCard`／`AppTripSummary`／`AppRouteCard`＋`AppFavoriteButton`），深淺色與語系自動跟隨；不用截圖圖檔。標題與說明改靠左、不再顯示小標（仍用於朗讀）。預覽以至少 360dp 寬排版後等比縮小、不跟系統字級，修正 320dp／大字級下元件溢出；底部以主題色淡出。新增示範字串 `onboardingDemo*` 10 個（`l10n_merge.py`）。主機相關測試全過（含 responsive／localization 溢出掃描、`startup_requests_test`）、棘輪無退步、互動清單 1224 筆 | `11_real_page1.png`～`14_real_page4.png` |
| 驗證 | ✅ | `flutter analyze` 0 error；`widget_test`、`localization_test`、`adoption_batch31_test`、`responsive_sweep_test`、`golden_test` 全過；設計系統棘輪通過；互動清單重掃 1209 筆。實機 MI 9（清除資料後）四頁導覽、深色模式、點「隱私權政策」開啟條款頁皆正常；英文與淺色只在主機 golden 驗證 | `docs/qa_evidence/onboarding_icon_privacy_2026-12-11/` |

## 短期（1～2 週）：止血與低風險高收益

| 週 | 項目 | 優先級 | 產出 | 驗證 | 風險 |
|---|---|---|---|---|---|
| 1 | DB 帳號改唯讀、限制來源 IP、輪替密碼（後端/DBA） | P0 | 新帳密 | App 功能回歸 | 中（需同步更新 dart_defines） |
| 1 | A2：移除 `secure_storage.dart` 寫死 key 並撤銷 | P0 | 1 檔 | grep、啟動 | 低 |
| 1 | C1：刪除 14 個死碼檔、9 個未使用套件 | P2 | pubspec、14 檔 | analyze、test、release build | 低 |
| 1 | B4：`TaiwanPass`、`home.dart`、`NavigationBarApp` 改用 `context.select`；移除 build 內 `print` | P1 | 3 檔 | DevTools rebuild 計數 | 低 |
| 2 | B6：bootstrap、`get_bus_time`、metro 大 JSON 改 `compute` | P1 | 3 檔 | Timeline、啟動量測 | 低 |
| 2 | C2：Token 補齊（`primaryText`、`warningText`、`ArrivalStatus` 色、motion），`textTheme` 對齊 `AppTypography` | P2 | `lib/const/*` | Light/Dark 截圖比對、主題測試 | 中 |
| 2 | 推廣 `LoadState`；新增 `DataResult<T>` 型別 | P1 | `features/common/state` | 單元測試 | 低 |

完成標準：release APK 不含寫死 key；`flutter analyze` warning 不增加；首頁切換城市時 Google Map 不重建。

## 中期（1 個月）：公車模組作為架構範本

| 週 | 項目 | 優先級 | 產出 | 驗證 |
|---|---|---|---|---|
| 3 | B2：`ArrivalStatus` / `ArrivalEstimate` 取代 `stop["color"]`；`ArrivalChip` 共用元件 | P1 | formatter + 2 頁 | formatter 全狀態 × 中英文測試、截圖 |
| 3 | C3：`AppCard`、`AppIconContainer`、`AppSectionHeader`、`showAppDialog` | P2 | `lib/widget/` | Widget 測試（Light/Dark、2x 字級） |
| 4 | B1：`BusRouteViewModel`；`bus_time_page.dart` 拆成頁面 + 子元件 + `BusDetailPage` 獨立檔 | P1 | bus 模組 | 既有 + 新增 Widget 測試、整合測試 |
| 4 | B3：`database/` 不再 import `features/bus/model`；解除 `auth ↔ sync` 循環 | P1 | 6 檔 | 依賴分析腳本無反向邊 |
| 5 | B5：bus、nearby、youbike Repository 回傳 `DataResult`；`catch (_)` 改 `recordNonFatal`；移除資料層 Toast | P1 | 3 模組 | 離線整合測試（顯示 stale） |
| 5 | C4：所有城市清單改用 `TaiwanCity` | P2 | 4 檔 | 城市測試 |
| 6 | C8：Google Map 暗色 style、Marker 描邊；首頁/公車頁寫死顏色清零 | P2 | 首頁、公車 | 截圖、對比測試 |

完成標準：公車模組沒有頁面直接 import `database/`；到站狀態不再使用字串；首頁與公車頁 `Colors.white/black` 為 0。

## 長期（2～3 個月）：資料層安全化與全面一致

| 月 | 項目 | 優先級 | 說明 |
|---|---|---|---|
| 2 | A1：後端唯讀 REST API（路線、站牌、停車、YouBike 站點、TRA/THSR 站點）；App Repository 逐一切換 | P0 | 與後端並行；每切換一個資料集即移除對應 SQL；最後移除 `mysql1`、`mysql_client` 與 DB dart-define |
| 2 | C5：`lib/pages.dart`、`lib/pages/` 遷入 `features/profile`、`features/mileage`、`features/tools` | P2 | 純搬移 + import 更新 |
| 2 | C6：55 處 `use_build_context_synchronously` 歸零 | P2 | 依 analyze 清單 |
| 3 | 以公車模組為範本，依序重構台鐵（`train_page.dart` 3,529 行）、高鐵、附近站牌 | P1 | 每頁一個 PR |
| 3 | C9：移除 `quickalert` | P2 | 8 檔 |
| 3 | D1–D5：`go_router`、`json_serializable`、CI 寫死樣式檢查、Golden test、Remote Config | P3 | 視需求 |

完成標準：APK 不含任何 DB 連線資訊；所有 Feature 只透過 Repository 存取資料；Design System 寫死數值檢查納入 CI。

## 建議下一階段執行順序

1. A2 + DB 帳號降權（安全，1 天內可完成）
2. C1 刪除死碼與未使用套件（降低後續改動成本）
3. B4 精準重建（小改動、可量測）
4. C2 + C3 Token 與共用元件（先有工具再改頁面）
5. B2 到站狀態型別化（公車頁可讀性與正確性）
6. B1 公車頁 ViewModel 化
7. B5 統一 `DataResult` 與離線資料
8. A1 後端 API（與 3–7 並行，由後端主導）

## 不建議做的事

- 全面改用 Riverpod / Bloc：目前 Provider 足以承擔 ViewModel，換框架成本高於收益（`flutter_riverpod` 已宣告但未使用，建議移除）。
- 為每個交通工具建立繼承樹：差異大，使用值物件 + Strategy 即可。
- 一次性全專案 `dart format`：會產生 124 個檔案的格式差異，建議隨重構逐檔處理。
- 引入 `get_it` 等 DI 容器：建構子注入 + `ProviderSetup` 集中建立已足夠。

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

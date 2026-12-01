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

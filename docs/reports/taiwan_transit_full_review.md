# 台灣通（Taiwan Pass）完整審查與修正總報告

更新：2026-11-24 ｜ 分支：`feature/i18n-design-system`（**未 commit、未 push**）｜ 裝置：Xiaomi MI 9（`f4d57688`）

本報告是總報告，各章附詳細報告連結。所有「已完成」都附程式或測試證據；沒有實際執行的項目一律標為 ⏳ 未驗證。

| 詳細報告 | 內容 |
|---|---|
| [`metro_nearstation_report.md`](metro_nearstation_report.md) | NearStation 捷運、TDX OAS、資料流 |
| [`architecture_review.md`](architecture_review.md) | 架構、OOP、尚存問題 |
| [`firebase_integration_report.md`](firebase_integration_report.md)（摘要）、[`../firebase/firebase_integration_report.md`](../firebase/firebase_integration_report.md)（完整） | Firebase |
| [`ui_responsive_report.md`](ui_responsive_report.md) | SafeArea、響應式 |
| [`error_handling_report.md`](error_handling_report.md) | 統一錯誤處理 |
| [`performance_report.md`](performance_report.md) | 實機效能量測 |
| [`test_report.md`](test_report.md) | 測試與覆蓋率 |
| [`future_optimization_roadmap.md`](future_optimization_roadmap.md) | 15 項未來目標 |
| [`architecture_optimization_roadmap.md`](architecture_optimization_roadmap.md) | 各批次逐項紀錄（第一至十二批） |

---

## 1. 專案現況

### 1.1 技術版本

| 項目 | 版本 |
|---|---|
| Flutter／Dart | 3.38.5／3.10.4 |
| Android | AGP 8.9.3、Kotlin 2.2.20、compileSdk／targetSdk 36（Android 15 起強制 edge-to-edge） |
| Firebase | core 3.15.2、analytics 11.6.0、crashlytics 4.3.10、performance 0.10.1+10、messaging 15.2.10、auth 5.7.0、storage 12.4.10；本次新增 app_check 0.3.2+10、remote_config 5.5.0；BoM 34.15.0 |
| 主要套件 | provider、google_maps_flutter、geolocator、sqflite、http；**mysql_client／mysql1（App 直連 MySQL）** |
| 資料來源 | TDX（運輸資料流通服務）、自建後端 v2（捷運目錄）、MySQL（公車、站牌） |

### 1.2 原始架構（審查開始時）

- Extended MVVM 加上 Provider：22 個 feature 位在 `lib/features/<name>/data/{model,pages,repositories,services,state,widgets}`，22 個 App 層級 Provider 由 `ProviderSetup` 注入。
- `lib/` 共 244 個 Dart 檔、66,422 行（不含 l10n）。頂層仍有 `const/`、`database/`、`models/`、`firebase/`、`secure_storage/` 等舊目錄。

### 1.3 功能模組

公車（市區、公路客運、時刻表、站牌）、捷運、台鐵、高鐵、航空、YouBike、停車、充電站、計程車、路況、附近站點（NearStation）、通知、里程、個人與設定、啟動（Splash、Onboarding）、天氣、同步、通阻公告、工具（速度表）、診斷。

### 1.4 主要問題（審查發現）

| 問題 | 嚴重度 | 本次處理 |
|---|---|---|
| NearStation 捷運沒有資料 | P0 | ✅ 修正（第 2 章） |
| 新北捷運與貓纜 30 站永遠沒有到站資料（代碼對照錯誤） | P0 | ✅ 修正 |
| 城市清單有多份，順序不一 | P1 | ✅ 統一（第 4 章） |
| App Check、Remote Config 沒有接入；FCM 背景重複通知 | P1 | ✅ 用戶端完成（第 5 章） |
| 31 個原生 AppBar 各自設定樣式 | P2 | ✅ 統一（第 6 章） |
| 35 次版面溢出、橫向挖孔遮住按鈕 | P1 | ✅ 歸零（第 7 章） |
| 7 處畫面顯示原始錯誤（含資料庫主機名稱）；2 頁執行期錯誤 | P0／P1 | ✅ 修正（第 8 章） |
| App 直連 MySQL（APK 含連線資訊） | **P0** | ⏳ 未處理，需要後端（第 13 章） |
| 大型頁面 Widget、全域變數、Singleton | P2 | ⏳ 列入路線圖 |

## 2. NearStation 捷運問題

- **原始問題**：附近頁的捷運站分頁沒有資料；點進車站畫面空白；卡片只有站名。
- **根本原因**：
  1. 詳情頁 `MRTStationList` 是空的 `Container`；
  2. NearStation 沒有接到捷運資料層，自己撈 MySQL 並用經緯度平方差排序，沒有任何到站資訊；
  3. MySQL 失敗被當成「空結果」快取 60 秒；
  4. 後端代碼 `NTMCC`、`MG` 與 TDX 的 `NTMC`、`TRTCMG` 沒有轉換；
  5. 營運日分界讓全天班距時段永遠不成立。
- **修復方式**：
  - NearStation 改用捷運頁的同一套 App 層級 `MetroDataRepository`（目錄）與 `MetroStationBoardRepository`（到站）；
  - 新增 `MetroSystemAdapter`、`MetroNextArrival`、`NearbyMetroViewModel`、`NearbyMetroStationCard`；
  - 移除 MySQL 捷運路徑。
- **API 資料來源**：後端 v2 目錄（站點、路線、轉乘）；TDX `LiveBoard`、`StationTimeTable`、`Frequency`、`FirstLastTimetable`、`StationExit`。
- **修復後驗證**：
  - 測試：`nearby_metro_test` 18 項，另有整合情境 1 個。
  - 實機（臺中）：水安宮 G10、烏日文心北屯線、440 公尺、暫無即時資訊＋官方班距；完整看板顯示首末班。截圖在 `docs/qa_evidence/nearby_metro_2026-11-23/`。
  - 實機另外發現「20–20 分鐘」顯示問題，已修正並加入測試。

## 3. 捷運即時資訊

- **OAS 分析**：依 swagger 的 RailSystem 列舉。LiveBoard 和 StationTimeTable **都不支援 TMRT（臺中）**；Frequency 支援 TRTC、TYMC、TMRT、NTMC、KRTC。支援清單集中寫在 `MetroTdxService`，不支援的組合不送請求。
- **API 清單**：`/v2/Rail/Metro/{LiveBoard,StationTimeTable,Frequency,FirstLastTimetable,StationExit}/{RailSystem}`，以站別過濾。
- **Model**：`MetroStationBoard`、`MetroLiveArrival`、`MetroUpcomingDeparture`、`MetroHeadway`、`MetroBoardTarget`、`MetroNextArrival`。
- **Repository**：`MetroStationBoardRepository`：即時資料快取 20 秒，靜態資料 6 小時（最多 200 筆），同時請求合併；部分來源失敗時記錄 `partialErrors`，全部失敗才拋 `MetroBoardUnavailable`。
- **ViewModel**：`MetroStationBoardViewModel`：每 30 秒更新即時資料，失敗時保留上次成功的資料（`LoadState.error(previous:)`），受 Lifecycle 控制。
- **NearStation 整合**：每張卡片用 `arrivalsOnly` 載入（不取首末班和出口），點進去後才載入完整看板。
- **捷運頁面整合**：捷運頁的車站面板使用同一個 Repository 與 Adapter。
- **即時資料限制**：
  - 臺中捷運只能顯示「暫無即時資訊」加上官方班距；
  - 貓纜只有首末班與出口；
  - 不推算任何時間。
- **詳細內容**：[`metro_nearstation_report.md`](metro_nearstation_report.md)

## 4. TaiwanCity

- **原始城市資料**：
  - `TaiwanCity.all`（順序不是規格要求的順序）；
  - `cityMap`（沒有被使用）；
  - `convert.dart` 的 `kCityAuthorityCodes`、`kCityCodeToEnglishId`（缺少新竹縣 HSQ、嘉義縣 CYQ）；
  - 公車、停車、充電站、路線規劃、城市打卡頁各自寫死清單。
- **城市排序**：固定為 基隆市 → 臺北市 → 新北市 → 桃園市 → 新竹市 → 新竹縣 → 苗栗縣 → 臺中市 → 彰化縣 → 南投縣 → 雲林縣 → 嘉義市 → 嘉義縣 → 臺南市 → 高雄市 → 屏東縣 → 宜蘭縣 → 花蓮縣 → 臺東縣 → 澎湖縣 → 金門縣 → 連江縣（`sortOrder` 1–22）。
- **Mapping**：
  - 欄位：`cityCode`、`cityNameZh`、`cityNameEn`、`sortOrder`、`tdxCityName`、`authorityCode`、`supportedTransportTypes`、`isEnabled`；
  - 任何寫法（中文、台／臺、TDX、三碼、英文、別名）都經 `TaiwanCity.tryParse`；
  - 刪除 3 份重複的對照表。
- **跨交通工具一致性**：
  - `CityTransportType { bus, metro, parking, evCharging }` 只取自既有清單與 OAS；
  - 所有選單改用 `TaiwanCity.all` 或 `supporting(type)`，順序一致；
  - 停車頁保留原本的預設城市（臺中市）。
- **測試**：`city_test`（28）、`city_menus_test`（2）。

## 5. Firebase

| 服務 | 整合情況 | 驗證 |
|---|---|---|
| 設定 | `taiwanpass-734ec` 的 Android 與 iOS App ID 與 `firebase.json`、`firebase_options.dart` 一致（以 Firebase CLI 唯讀查詢）；沒有產生或修改任何設定檔 | CLI |
| 初始化 | 主程式只初始化一次並防重複；FCM 背景 isolate 改為帶 options 並防重複 | 程式、實機 logcat |
| Analytics | 事件名稱集中管理；參數隱私過濾（座標、Email、網址、Token、小數值）；事件目錄 | 單元測試 4 項；⏳ DebugView |
| Crashlytics | 既有，經過 `AppErrorHandler`（sanitize、去重、分類） | ⏳ Console |
| Performance | 既有自訂 trace；沒有 HTTP 自動監控 | ⏳ Console |
| App Check | **新增**：release 用 Play Integrity，debug 用 debug provider；首頁可互動後才啟用（見第 10 章） | 實機 logcat 有 `DebugAppCheckProvider`；⏳ Console 註冊與強制驗證 |
| Auth | 既有；Firebase 不可用時改用 `UnavailableAuthRepository` | 既有測試 |
| FCM | 修正背景重複通知與空白通知；不再印出完整 Token | 單元測試 3 項；⏳ 實機推播 |
| Remote Config | **新增**：`nearby_metro_limit`（預設 5，範圍 1–20） | Console 範本為空（CLI 唯讀查詢）；⏳ |
| App Distribution、Test Lab | 未設定，**沒有發布或執行** | 需要專案擁有者同意；本機沒有 gcloud |

- **設定方式**：依賴以 `--dry-run` 確認只新增 6 個套件，既有版本不變。
- **尚未完成**：見第 13 章。
- **詳細內容**：[`../firebase/firebase_integration_report.md`](../firebase/firebase_integration_report.md)、[`../firebase/analytics_event_catalog.md`](../firebase/analytics_event_catalog.md)

## 6. AppCustomBar

- **原始 AppBar 分布**：41 個頂部列，其中 10 個用 `AppCustomBar`，31 個原生 `AppBar` 各自設定背景（`surface`、`cardBackground`、黑色）、字級、陰影、`iconTheme`。
- **統一方式**：
  - `AppCustomBar` 擴充自訂標題、背景、前景、高度；
  - 新增 `AppCustomSliverBar`；
  - 返回鍵只有在路由可返回時才顯示（修正根頁面出現無作用返回鍵的問題）；
  - 24 個檔案、36 處以轉換腳本替換：純文字標題套用統一樣式，複雜標題保留並靠左，速度表維持黑底。
- **遺漏頁面**：0。防回歸測試會掃描 `lib/`，出現原生 `AppBar(` 或 `SliverAppBar(` 就失敗；已用暫存違規檔確認會失敗。
- **最終驗證**：`app_custom_bar_test` 9 項；英文法律頁的 Golden 只有頂部列不同，已更新基準圖。⏳ 實機沒有逐頁截圖。

## 7. UI 響應式適配

- **方法**：`responsive_sweep_test`：36 頁 × 5 種設定。
  - 320×568；
  - 360×640、2 倍字級、三鍵導覽列；
  - 393×852、瀏海、手勢列、1.3 倍字級；
  - 852×393 橫向、左右挖孔；
  - 800×1280 平板。
- **SafeArea**：新增全域 `HorizontalSafeArea`（左右），解決橫向挖孔遮住按鈕；上下由 AppCustomBar、NavigationBar、各頁處理。遮擋從 9 處降到 0。
- **不同螢幕尺寸**：城市打卡頁依寬度自動決定欄數；充電站面板依螢幕高度計算最小高度。
- **字體縮放**：2.0 倍字級溢出歸零（選單列、分頁卡、城市卡、速度表）。
- **鍵盤**：⏳ **沒有測試**（掃描沒有模擬 `viewInsets`）。
- **橫向畫面**：已涵蓋在掃描中。
- **Overflow 問題**：35 次（14 處）降到 0；機場錯誤狀態同時移除原始錯誤顯示。
- **詳細內容**：[`ui_responsive_report.md`](ui_responsive_report.md)

## 8. 錯誤處理

- **錯誤分類**：`ErrorCode`，也就是既有的 `AppErrorCategory`：network、timeout、auth、server、notFound、rateLimited、parse、cancelled、unsupported、unknown。
- **統一處理架構**：
  - `CodedException`：功能例外自行宣告代碼；
  - `AppException` 和 `AppError`：記錄代碼與 `retryable`；
  - `ErrorMapper`：唯一的錯誤文字來源；
  - `AppErrorHandler`：既有的全域攔截、sanitize、Crashlytics。
- **UI 呈現**：`AppErrorView`：在地化訊息，可重試時才顯示重試鈕，可捲動，螢幕閱讀器會朗讀。7 處顯示原始錯誤的地方降到 0，包括資料層的 MySQL Toast。
- **執行期錯誤**：
  - 充電站：在 build 中 `setState`、在 dispose 中查找祖先；
  - 台鐵車次時刻：null 轉型、顯示上一班的舊資料。
  - 兩者都已修正。
- **測試結果**：`error_handling_test` 8 項（含防回歸規則）；響應式掃描改為執行期錯誤也算失敗。
- **詳細內容**：[`error_handling_report.md`](error_handling_report.md)

## 9. 架構與 OOP

- **MVVM**：View → ViewModel（`ChangeNotifier`、`LoadState`）→ Repository → Service；新程式全部遵循此分層。
- **Provider**：`ProviderSetup` 集中注入 22 個 App 層級 Provider；捷運的兩個 Repository 提升為 App 層級，讓兩個頁面共用。
- **Repository**：負責快取（`RequestCache`：TTL＋去重）、多來源合併、失敗時保留資料。
- **Service**：只包裝外部 API，不含 UI。
- **SOLID**：
  - 單一職責：`ErrorMapper`、`AppErrorView`、`TaiwanCity`；
  - 開放封閉：`AppCustomBar` 以參數擴充；
  - 介面隔離與依賴反轉：`CodedException`。
- **設計模式**：
  - Adapter：`MetroSystemAdapter`；
  - 資料來源優先序（Strategy）：`MetroNextArrival.pick`；
  - 組合：`NearbyMetroViewModel` 組合 `MetroNearbyViewModel`。
- **架構圖**：見 [`architecture_review.md`](architecture_review.md) 第 1 節（Mermaid）。
- **尚存問題**：
  - 9 個頁面超過 1,600 行；
  - 頂層全域變數（例如 `trainData`）；
  - 10 個 Singleton；
  - App 直連 MySQL；
  - `lib/` 頂層舊目錄。
  - **本次沒有搬移任何檔案**（依規則，搬移前需要先列計畫並經同意）。

## 10. 效能

- **修改前數據**（MI 9 profile，5 次冷啟動中位數）：
  - TotalTime 1,366 ms；
  - first_frame 151 ms（Firebase 104 ms＋App Check 32 ms）；
  - home_visible 1,378 ms；
  - home_interactive 2,603 ms；
  - PSS 691 MB。
- **修改後數據**（App Check 移到首頁可互動之後；同一輪對照）：
  - first_frame 161 → **129 ms（−19.9%）**；
  - home_visible −37 ms；
  - TotalTime −29 ms；
  - home_interactive +59 ms，但範圍重疊，**無法判定差異**。
  - 首幀後立即並行執行的版本 A 會讓首頁可互動變慢，已放棄。
- **效能瓶頸**：
  - 首幀前主要是 Firebase 初始化；
  - 首頁可見主要是 Splash 刻意設定的最短顯示時間；
  - 首頁可互動主要是 GPS 城市偵測；
  - 記憶體以 Graphics（377 MB）為主。
- **尚未驗證**：
  - 掉幀；
  - Graphics 記憶體組成；
  - release APK 大小；
  - 其他機型；
  - 規格第九節的 Provider 通知次數、Widget 重建、Marker 更新、GPS 頻率、背景恢復時間、Loading 動畫效能——**都沒有量測**，不宣稱改善。
- 量測期間手機整體變慢約 200 ms，因此只做同一輪內的比較。
- **詳細內容**：[`performance_report.md`](performance_report.md)

## 11. 測試

| 項目 | 結果 |
|---|---|
| Unit Test | 188 |
| Widget Test | 123 |
| 主機整合與系統測試 | 231（響應式掃描 180、互動爬蟲 40、整合情境 11） |
| 成功數 | **542** |
| 失敗數 | **0**（略過 0） |
| 覆蓋率 | 行覆蓋 **38.4%**（不含 l10n 為 41.1%）；`core/widgets` 93.5%、`features/metro` 71.7%；`features/railway` 只有 17.4% |
| 實機 | 2026-11-23：整合情境 10/10、爬蟲 39/40；NearStation 手動驗證；2026-11-24：Firebase logcat、效能量測 |
| 未測試項目 | 鍵盤、Firebase Console 端、網路恢復後自動更新、2.0 倍以上字級、實機推播、有 LiveBoard 的城市在實機上的即時顯示；新增的 NearStation 整合情境沒有在實機執行 |

詳細內容：[`test_report.md`](test_report.md)

## 12. 修改檔案清單（本次任務，2026-11-23 NearStation 起）

工作區另外有前幾批留下、尚未 commit 的搬移與修改（`git status`：145 R、38 A、33 M、12 D 等），不在此列。

### 新增

| 檔案 | 用途 |
|---|---|
| `lib/features/metro/data/services/metro_system_adapter.dart` | 後端代碼 → TDX RailSystem |
| `lib/features/nearby_stations/data/state/nearby_metro_view_model.dart` | NearStation 捷運 ViewModel |
| `lib/features/nearby_stations/data/widgets/nearby_metro_section.dart` | NearStation 捷運清單、卡片、詳情 |
| `lib/core/error/app_exception.dart`、`lib/core/error/error_mapper.dart` | 錯誤代碼、例外、對照 |
| `lib/core/widgets/app_error_view.dart` | 統一錯誤畫面 |
| `lib/core/widgets/horizontal_safe_area.dart` | 全域左右安全區 |
| `lib/firebase/app_check_service.dart`、`lib/firebase/remote_config_service.dart` | App Check、Remote Config |
| `test/features/nearby_stations/nearby_metro_test.dart`、`test/core/city_menus_test.dart`、`test/core/widgets/app_custom_bar_test.dart`、`test/core/error/error_handling_test.dart`、`test/firebase/firebase_integration_test.dart`、`test/responsive/responsive_sweep_test.dart` | 新測試 |
| `docs/reports/*.md`（本章列出的 9 份）、`docs/firebase/*.md`、`docs/qa_evidence/nearby_metro_2026-11-23/`、`docs/reports/perf_raw/` | 報告、截圖、原始量測資料 |

### 修改

| 範圍 | 檔案 | 用途 |
|---|---|---|
| 捷運 | `metro_board_models.dart`、`metro_data_repository.dart`、`metro_station_board_repository.dart`、`metro_api_v2.dart`、`metro_schedule_calculator.dart`、`metro_nearby_view_model.dart`、`metro_station_board_view_model.dart`、`metro_station_board_section.dart`、`metro_station_sheet.dart`、`metro_header.dart` | 共用資料層、`MetroNextArrival`、班距修正、`CodedException`、版面溢出 |
| NearStation | `nearby_stations_page.dart`、`nearby_stations_provider.dart`、`nearby_stations_repository.dart`、`nearby_station_service.dart`、`nearby_station_filter_service.dart` | 接上捷運資料層、移除 MySQL 捷運路徑、錯誤畫面 |
| 城市 | `taiwan_city.dart`、`city_provider.dart`、`convert.dart`、`regular_class.dart`、`bus_page.dart`、`parking_page.dart`、`ev_station_page.dart`、`route_planning_page.dart`、`taiwan_cities_page.dart`、`bus_station_service.dart` | 單一城市來源與固定順序 |
| Firebase | `main.dart`、`fcm.dart`、`analytics_service.dart`、`pubspec.yaml`、`startup_metrics.dart` | App Check、Remote Config、FCM、Analytics、啟動排程 |
| AppBar | `app_custom_bar.dart` 與 24 個頁面檔 | 統一頂部列 |
| 響應式 | `tab.dart`、`commute_page.dart`、`notification_page.dart`、`speedometer_page.dart`、`intercity_bus_page.dart`、`airport_page.dart` 等 | 溢出、可捲動空狀態 |
| 錯誤處理 | `app_error_handler.dart`、`get_data.dart`、`tdx_api_client.dart`、`bus_schedule_remote_data_source.dart`、`airport_provider.dart`、`train_page.dart`、`train_schedule_page.dart`、`traffic_page.dart` | 統一錯誤、移除原始錯誤顯示、執行期錯誤 |
| 里程 | `flight_mileage_repository.dart`、`rail_mileage_repository.dart` | Firebase 未初始化時延遲取得 Firestore |
| 多語系 | `app_zh.arb`、`app_en.arb`（以 `scripts/l10n_merge.py` 新增，各 1,663 個 key） | 新字串 |
| 測試工具 | `test/interaction/support/{app_harness,platform_fakes,scenarios}.dart`、`integration_test/app_scenarios_test.dart`、`metro_board_test.dart`、`metro_widgets_test.dart`、`city_test.dart`、`mileage_page_test.dart`、`test/goldens/goldens/legal_*.png` | `TestViewport`、新情境、基準圖 |

### 刪除（git 可還原）

| 檔案 | 原因 |
|---|---|
| `lib/database/mrt/get_mrt_info.dart`、`lib/models/mrt_station.dart` | NearStation 改用捷運資料層後不再使用 |

### 移動

無。

## 13. 未完成事項

### P0
- **App 直連 MySQL**：APK 內含連線資訊（`mysqlSelect`、`mysql_client`、`mysql1`）→ 需要後端 API 取代與資料庫帳號降權（路線圖 ⑪）。
- **App Check 強制驗證前的 Console 設定**：Play Integrity、SHA-256、debug token。要等專案擁有者完成後，才能開啟 Firestore 和 Storage 的強制驗證；在那之前，App 端沒有防護效果。

### P1
- Firebase Console 端驗證：Analytics DebugView、Crashlytics 測試崩潰、Performance 數據。
- Remote Config 在 Console 建立 `nearby_metro_limit`。
- 實機逐頁確認本次 AppBar、SafeArea、錯誤畫面的修改；新增的 NearStation 整合情境在實機上執行。
- 鍵盤彈出的響應式測試；網路恢復後自動更新的測試。
- CI workflow 在遠端實際執行並設定覆蓋率門檻。

### P2
- 台鐵 `trainData` 等全域變數改為實例狀態；大型頁面（台鐵、附近、公車時刻）拆分 ViewModel。
- 各頁自建的錯誤 UI 全面改用 `AppErrorView`；QA B10 `use_build_context_synchronously`。
- 低覆蓋率模組（台鐵 17.4%、YouBike 7.0%、機場 19.0%）補測試。
- Graphics 記憶體組成（DevTools）、release APK 大小、掉幀量測。
- `lib/` 頂層舊目錄遷入 `core/` 或 feature（先列計畫並經同意）。

### P3
- App Distribution 與 Test Lab 流程（需要同意與 gcloud）。
- RAPTOR／CSA、多模式導航（路線圖 ③④）。

## 14. 未來優化目標（技術路線圖）

| 期程 | 目標（編號對應 [`future_optimization_roadmap.md`](future_optimization_roadmap.md)） |
|---|---|
| **近期**（1–2 週，P0–P1） | ⑪ 後端 API 快取、去重與移除直連 MySQL；⑤ 離線快取與同步的基礎；⑨ CI 上線；⑦⑧ Crashlytics 與 Performance 的 Console 端落地；⑥ Remote Config 參數；⑭ 無障礙與字級（3.0 倍、點擊範圍、對比） |
| **中期**（1–2 個月，P2） | ① 多交通工具即時資料整合；② NearStation 智慧推薦；⑫ 資料版本與同步；⑬ 多語系完整性；⑩ 多裝置相容性（Test Lab）；⑮ 啟動與記憶體優化 |
| **長期**（季，P3） | ③ RAPTOR／CSA 轉乘演算法；④ 路網圖論與多模式導航 |

每項目標的目前狀況、預期效益、技術方案、依賴條件、優先級、風險與驗收標準，見路線圖文件。**沒有任何一項列為已完成**。

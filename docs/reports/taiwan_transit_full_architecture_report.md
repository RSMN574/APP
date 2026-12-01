# 台灣通 Flutter 全面架構優化與交通功能整合 — 總報告書

- 日期：2026-11-23
- 分支：`feature/i18n-design-system`（未 commit、未 push）
- 範圍：捷運功能、城市預設與 GPS、地圖定位、App Lifecycle、啟動畫面、統一 Loading、Feature 架構、OOP／SOLID、測試、效能
- 前次架構審查（現況分析細節）：[`taiwan_transit_architecture_review.md`](taiwan_transit_architecture_review.md)；本報告延續該份，不重複其內容
- 資料來源：實際程式碼、`swagger-V3-268fc230…json`（TDX「公共運輸-軌道 v2」OAS 3.0.4）、本批測試與爬蟲執行紀錄（`test/reports/`）、結構稽核腳本輸出

> 閱讀指引：每一節先寫「實際做了什麼、證據」，再寫「沒做／做不到的部分」。標示 ⏳ 者為未完成。

---

## 1. 專案概述

### 1.1 原有架構

Flutter 單一 App，`provider` 狀態管理，功能以 `lib/features/<feature>/` 分組，但各 Feature 內部子資料夾不一致（`model`／`models`、`widget`／`widgets`、`provider`／`state`、`domain`、`l10n`、`utils`、`datasources`、`repositories` 混用）；共用元件散在 `lib/widget/`、`lib/const/`、`lib/config/`、`lib/database/`。

### 1.2 技術組成

| 類別 | 使用 |
|---|---|
| 狀態 | `provider`（`ChangeNotifier`、`Selector`、`context.read/watch`） |
| 資料 | TDX API（`TdxApiClient` + `TokenManager`）、自家後端（捷運目錄、機場）、MySQL 直連（公車路線，安全性風險見前次審查 A1）、sqflite、SharedPreferences、檔案快取 `ApiCache` |
| 平台 | geolocator、google_maps_flutter、Firebase（Auth／Firestore／Crashlytics／Analytics／Performance／Messaging）、本地通知 |
| 測試 | flutter_test、integration_test、golden、互動爬蟲（前批建立） |

### 1.3 主要功能

公車（市區／公路客運、到站、班表、路線規劃）、捷運（9 個系統）、台鐵、高鐵、航空、YouBike、停車、充電站、路況、計程車、通勤、附近站牌、里程、帳號同步、設定。

---

## 2. 原始架構分析

> 方法：不以資料夾名稱判斷，以腳本實際追蹤類別大小、UI 對資料層的直接呼叫、計時器／訂閱的取消、Provider 用法（`D:/taiwan_pass_work/audit.py`，結果 `audit.json`）。

### 2.1 原始資料夾結構（Feature 子資料夾）

| Feature | 子資料夾（遷移前） |
|---|---|
| airport | data, model, pages, state |
| auth | data（datasources, repositories）, model, pages, state, widgets |
| bus | data, model, pages, services, state, widgets |
| metro | data（models）, domain, l10n, pages, state, widgets |
| mileage | models, pages, repositories |
| nearby_stations | data, models, pages, services, state, utils |
| railway | data, model, pages, provider, services（common/thsr/tra）, state, widgets |
| settings | data, models, pages, services, state, widget |
| 其餘 14 個 | data／pages／state 等不一 |
| common | state（只有 `request_cache.dart`、`load_state.dart`） |

### 2.2 MVVM 實作狀況（實測）

**結論：大部分畫面不是 MVVM，而是「大型 StatefulWidget 自己持有狀態與資料存取」。**

| 證據 | 數字 |
|---|---|
| 最大的 `State` 類別 | `_BusTimeState` 1,962 行、`BusState` 1,585、`_PlaneState` 1,551、`_TrainSchedulePageState` 1,329、`_NearbyStationsPageState` 1,322、`_CommuteState` 1,262 |
| 最大的 ChangeNotifier | `BusProvider` 343、`MetroProvider` 314、`NearbyStationsProvider` 232（Facade 性質） |
| 真正的 ViewModel（持有畫面狀態並通知） | `BusRouteViewModel`、`BusScheduleProvider`、`MetroProvider`、`StartupProvider`、`AuthProvider` |
| UI 直接呼叫資料層 | TDX 3 檔、MySQL 3 檔（commute、mileage、diagnostics）、Geolocator 5 檔、SharedPreferences 2 檔 |

### 2.3 Provider 使用狀況

`context.read` 91、`Provider.of` 32、`context.watch` 21、`context.select` 19、`Selector` 4、`Consumer` 2。根部 16 個 Provider 多為 lazy；地圖 Marker／Polyline 為全域 Provider（前次審查 7.2）。

### 2.4 Repository／Service 職責

部分 Repository 只是轉呼叫；`get_data.dart` 等全域函式同時連線、查詢與顯示 Toast（資料層出現 UI）；捷運模組（目錄、快取、路徑規劃）最接近標準分層。

### 2.5 OOP／重複實作問題（本批處理範圍內）

| 問題 | 位置 |
|---|---|
| 定位權限＋取得座標重複 6 套 | 首頁、共用地圖、計程車、速度表、路況、`widget/geolocator.dart` |
| 生命週期各頁自行實作 `WidgetsBindingObserver` | 公車到站、站牌、附近站牌、共用地圖（4 套，判斷規則不同） |
| Loading 外觀不一 | 31 處 `CircularProgressIndicator`、7 處 `LoadingAnimationWidget`、`AppLoading`、`AppLoadingView` 並存 |
| 狀態表示重複 | `LoadStatus`（common）與 `MetroLoadStatus`、各頁 bool |
| 城市規則只有一條「GPS 不覆蓋手動」 | `CityProvider.applyDetectedCity` |

### 2.6 架構缺陷與實際 Bug（本批經測試證實並修正）

| # | 缺陷 | 根因 | 證據 |
|---|---|---|---|
| B1 | 回到前景時**重複詢問定位權限** | 共用地圖在每次 `resumed`（含下拉通知列）呼叫會 `requestPermission` 的定位 | 程式碼 `widget/map.dart` 舊版 `didChangeAppLifecycleState` |
| B2 | 下拉通知列／權限對話框就整頁重新載入 | 公車到站、站牌頁把 `inactive` 當背景；回來不論多久都重抓 | 舊版 `didChangeAppLifecycleState` |
| B3 | 啟動動畫只出現一半 | `StartupProvider` 最短 450 ms，動畫縮放 900 ms／淡入 700 ms | `splash_page.dart`、`startup_provider.dart` |
| B4 | 捷運頁在載入中離開會丟例外 | `late final TabController _tabs = …` 延遲初始化，首次存取發生在 `dispose()` | 爬蟲 crash + 單獨重現的堆疊 |
| B5 | **每個失敗的捷運請求都產生一個未處理的非同步錯誤**（Crashlytics fatal） | `whenComplete(() => _inflight.remove(key))` 回傳被移除的 future，錯誤被重拋 | 獨立重現測試；回歸測試 `metro_data_repository_test.dart` |
| B6 | 速度表設定對話框版面崩潰 | `DropdownMenuItem` 內 `Flexible` 在無界寬度 | 爬蟲 crash |
| B7 | 啟動時 GPS 城市「永遠不會」切換（新規則下） | 啟動取「最後已知位置」，穩定規則要求確認，但下一次偵測要等回前景 5 分鐘 | 整合情境失敗後追查 |
| B8 | MySQL 連線失敗未處理（前批發現，本批先修） | Intercity、路線明細、站牌、通勤點擊未 catch | 實機 log |

```mermaid
flowchart LR
  subgraph 原始資料流（多數頁面）
    P[大型 StatefulWidget] -->|直接呼叫| G[get_data.dart / Geolocator / prefs]
    P -->|部分| PR[Provider Facade] --> R[Repository 轉呼叫] --> S[Service / TdxApiClient / MySQL]
    G --> DB[(MySQL / TDX)]
    S --> DB
  end
```

---

## 3. 新架構設計

### 3.1 Extended MVVM 資料流

```mermaid
flowchart TB
  V["Pages / Widgets<br/>（只渲染、轉發事件）"] -->|context.watch / select| VM["ViewModel（ChangeNotifier）<br/>LoadState&lt;T&gt; / ViewState"]
  VM -->|方法呼叫| UC["UseCase（僅有實際業務邏輯時）<br/>例：MetroScheduleCalculator、CitySelectionPolicy"]
  VM --> RI["Repository 介面"]
  UC --> RI
  RI --> RImpl["Repository 實作<br/>快取（RequestCache / ApiCache）、多來源整合、部分失敗回退"]
  RImpl --> SV["Service（無狀態）<br/>MetroTdxService、TdxDistrictLookupService、GeolocatorLocationService"]
  SV --> EXT[("TDX / 自家後端 / 平台外掛")]
```

### 3.2 Model 轉換

```mermaid
flowchart LR
  J["TDX JSON（OAS DTO）<br/>LiveBoard / StationTimeTable…"] -->|fromJson：nullable 依 OAS| D["Domain Model<br/>MetroLiveArrival / MetroStationTimetable…"]
  D -->|MetroScheduleCalculator| U["MetroUpcomingDeparture（推算的下一班）"]
  D --> B["MetroStationBoard（來源標記 live / scheduled / none）"]
  U --> B
  B --> VM["MetroStationBoardViewModel"] --> W["MetroStationBoardSection"]
```

### 3.3 Feature-based Architecture（遷移後）

所有 22 個 Feature 一律為 `lib/features/<feature>/data/{model,pages,services,state,widgets}`，另依規格 2.2「Repository 可獨立成明確的 Repository Layer」使用 `data/repositories/`。遷移後子資料夾分佈：model 10、pages 18、repositories 17、services 14、state 17、widgets 9（沒有該層的 Feature 不建立空資料夾，符合執行規則 9）。

| 舊 | 新 |
|---|---|
| `model/`、`models/`、`data/models/` | `data/model/` |
| `pages/` | `data/pages/` |
| `services/`、`domain/`、`utils/`、`data/*`（非 repository）、`data/datasources/` | `data/services/` |
| `repositories/`、檔名含 repository | `data/repositories/` |
| `state/`、`provider/` | `data/state/` |
| `widgets/`、`widget/`、`l10n/`（metro 字串轉接） | `data/widgets/` |
| `lib/widget/` | `lib/core/widgets/` |
| `lib/config/` | `lib/core/config/` |
| `features/common/state/request_cache.dart` | `lib/core/network/request_cache.dart` |

新增 core 模組：`core/lifecycle/`（協調者）、`core/location/`（定位、距離、行政區、訊息）、`core/city/`（政策、Provider、自動偵測）、`core/state/`（`LoadState`／`ViewState`）、`core/widgets/`（Loading 系統、定位按鈕）、`core/network/`。

遷移方式：腳本 `migrate.py` 先 dry-run（181 檔對照表），再分 3 階段套用（core → metro/home/bus → 其餘 19 個），每階段 `flutter analyze` 0 error 並跑測試；import 依實際路徑重新計算（含 BOM 檔案）。遷移前完整備份於 `D:/taiwan_pass_work/pre_migration_20261123_0808/`，對照表 `migration_map.json`。

⏳ 未改名：規格範例的 `train`、`thsr`、`aviation`、`route_planning` 對應現有 `railway`（台鐵＋高鐵）、`airport`、`bus/route_planning_page`。改名或拆分屬功能邊界調整，本批不做（P2）。`lib/const/`、`lib/database/`、`lib/firebase/`、`lib/models/` 尚未移入 `core/`（P2）。

### 3.4 Provider 與依賴注入

```mermaid
flowchart TB
  M["main() / ProviderSetup.getProviders(...)"] --> LC["LifecycleCoordinator（根，dispose 時釋放）"]
  M --> LS["LocationService（GeolocatorLocationService）"]
  M --> DL["DistrictLookupService（TDX GeoLocating）"]
  M --> AC["ApiCache（FileApiCache）"]
  M --> CP["CityProvider（載入上次城市）"]
  CP & LS & DL --> CD["CityAutoDetector（lazy:false，註冊到 LC）"]
  M --> R["路由 metro：MultiProvider"]
  R --> MP["MetroProvider(MetroDataRepository(cache: ApiCache))"]
  R --> MR["MetroStationBoardRepository（頁面層級快取）"]
  R --> NV["MetroNearbyViewModel(LocationService)"]
  MR --> BV["MetroStationBoardViewModel（每個車站詳情一個；dispose 時取消計時與註冊）"]
```

`ProviderSetup.getProviders` 新增可注入參數 `lifecycleCoordinator`、`locationService`、`districtLookup`、`apiCache`：正式環境用預設實作，測試注入假時鐘、假定位、記憶體快取（本批的整合測試即依此執行）。

### 3.5 SOLID 對照（本批新增／重構的類別）

| 原則 | 實作 |
|---|---|
| SRP | `CitySelectionPolicy`（純規則）／`CityProvider`（狀態＋保存）／`CityAutoDetector`（協調 I/O）分開；`MetroTdxService`（呼叫）／`MetroScheduleCalculator`（推算）／`TdxMetroStationBoardRepository`（整合＋快取） |
| OCP | 新的生命週期需求只要實作 `LifecycleAware` 並註冊，不修改協調者；支援系統差異由 `MetroTdxCapabilities` 資料表決定 |
| LSP | `LocationService`、`DistrictLookupService`、`MetroStationBoardRepository`、`ApiCache` 的假實作可直接替換（測試已驗證） |
| ISP | `LifecycleAware` 只有兩個方法；`LocationService` 不包含位置串流（需要串流的頁面另議，見 P1） |
| DIP | ViewModel 依賴介面（`MetroStationBoardRepository`、`LocationService`），由建構子注入 |

---

## 4. 捷運功能

### 4.1 OAS 分析（`/v2/Rail/Metro/*`，23 個端點）

全部端點：GET、path 參數 `RailSystem`、OData `$select/$filter/$orderby/$top/$skip`、`$format`（必填）、`health`；授權：OAS 全域 `security: TDX`（由 `TdxApiClient` 帶 Token）。**OAS 未記載更新頻率**（無 `x-` 擴充欄位），因此本報告不宣稱任何更新頻率。

| # | 規格要求的資料 | OAS 端點 | 支援系統（OAS `RailSystem` 列舉） | 結論 |
|---|---|---|---|---|
| 1 | 路線資訊 | `Line`、`Route`、`Network` | 9 系統 | ✅ 可取得（App 目前由自家後端目錄提供） |
| 2 | 車站資訊 | `Station`、`StationOfLine` | 9 系統 | ✅ |
| 3 | 車站經緯度 | `Station.StationPosition`（nullable） | 9 系統 | ✅（目錄已含） |
| 4 | 車站出入口 | `StationExit` | TRTC、KRTC、TYMC、TRTCMG、TMRT、NTMC | ✅ 部分系統 |
| 5 | 列車時刻表 | `StationTimeTable` | TRTC、KRTC、TYMC、KLRT、NTDLRT、NTALRT、NTMC（**無 TMRT**；說明：**臺北捷運無文湖線**） | ✅ 部分系統 |
| 6 | 即時列車資訊 | `LivePosition` | **只有 KLRT** | ⚠️ 幾乎無法使用 |
| 7 | 即時到站 | `LiveBoard`（`EstimateTime` 分鐘、nullable） | TRTC、KRTC、TYMC、KLRT、NTMC、NTALRT、NTDLRT（**無 TMRT**；說明：桃捷只有 A1–A21） | ✅ 部分系統 |
| 8 | 營運狀態 | `LiveBoard.ServiceStatus`（0 正常／1 尚未發車／2 交管不停靠／3 末班車已過／4 今日未營運） | 同 7 | ✅ 部分系統 |
| 9 | 異常公告 | `Alert`、`News` | Alert：9 系統 | ✅（既有 `transit_alerts` 模組使用） |
| 10 | 車站設施 | `StationFacility` | — | ✅（App 由自家後端提供設施） |
| 11 | 站間行駛時間 | `S2STravelTime` | — | ✅ 可取得，本批未使用（路徑規劃以站數計，P3） |
| 12 | 首末班車 | `FirstLastTimetable` | TRTC、KRTC、TYMC、KLRT、TMRT、NTMC、TRTCMG | ✅ |

補充：`Frequency`（班距）支援 TRTC、TYMC、TMRT、NTMC、KRTC，用於沒有即時資料時的「預估等候時間（依預定班距）」。

**無法直接取得**：臺中捷運的即時到站與站別時刻表（OAS 不支援）；可用替代為首末班車＋班距，UI 明確標示「此系統未提供即時到站資料」。

### 4.2 API 清單（本批新增使用）

| 方法 | 端點 | 查詢 | 快取 |
|---|---|---|---|
| `MetroTdxService.liveBoard` | `/v2/Rail/Metro/LiveBoard/{sys}` | `$filter=StationID eq '…'` | 20 秒 |
| `stationTimetable` | `/StationTimeTable/{sys}` | 同上 | 6 小時 |
| `firstLast` | `/FirstLastTimetable/{sys}` | 同上 | 6 小時 |
| `exits` | `/StationExit/{sys}` | 同上 | 6 小時 |
| `frequency` | `/Frequency/{sys}` | 整個系統 | 6 小時 |

不支援的系統不發請求（整合測試驗證臺中捷運不會呼叫 `LiveBoard/TMRT`）。

### 4.3 Model

`metro_board_models.dart`：`MetroLiveArrival`、`MetroServiceStatus`、`MetroStationTimetable`／`MetroTimetableEntry`／`MetroServiceDay`、`MetroFirstLast`、`MetroExit`、`MetroFrequency`／`MetroHeadway`、`MetroUpcomingDeparture`、`MetroStationBoard`（含來源 `live`／`scheduled`／`none`、部分失敗紀錄）。欄位一一對照 OAS，包含 OAS 拼錯的 `DestinationStaionID`（同時接受正確拼法）。

### 4.4 Repository

`TdxMetroStationBoardRepository`：5 個來源平行請求、各自捕捉錯誤；即時看板失敗時回退預定時刻並記錄 `partialErrors`；全部失敗才丟 `MetroBoardUnavailable`。

### 4.5 ViewModel

- `MetroStationBoardViewModel`：`LoadState<List<MetroStationBoard>>`；首次 `loading`、之後 `refreshing`（保留舊資料）；只有即時資料才每 30 秒刷新；實作 `LifecycleAware`：背景停止計時、回前景超過 30 秒立即刷新；dispose 時取消註冊（單元測試驗證）。
- `MetroNearbyViewModel`：GPS → 目錄所有實體站 → Haversine 距離排序（20 公里內、前 10 站）。

### 4.6 到站資訊（UI）

車站詳情新增「列車資訊」：

- 即時：標示「即時到站」、目的地、`N 分鐘`／「即將進站」、營運狀態文字、「即時資訊更新於 HH:mm」。
- 預定：標示「預定時刻（非即時資料）」＋「暫無即時資料」或「此系統未提供即時到站資料」，列出下一班與後續班次、預估等候（班距）。
- 首末班車、出入口（電梯／電扶梯／樓梯）。
- 車站座標、距離你多遠。

### 4.7 最近車站

捷運頁新增第 4 個分頁「附近」：最近車站卡片（距離、所屬路線、站碼）、附近其他車站、重新定位、點擊開啟車站詳情；分頁標籤副標顯示最近站名。定位失敗依狀態顯示訊息，永久拒絕／定位關閉時提供「開啟設定」。

### 4.8 資料限制

- 臺中捷運無即時到站、無站別時刻表（OAS）。
- 臺北捷運文湖線無站別時刻表（OAS 說明）。
- 國定假日：OAS 的 `ServiceDay.NationalHolidays` 只是旗標，沒有假日日曆，目前只依星期判斷（P3）。
- 營運日以凌晨 4 點為分界（00:30 的班次屬前一天），單元測試涵蓋。
- ⏳ 未以實機呼叫正式 TDX 驗證 `StationID` 與自家目錄站碼的一致性（測試全部使用 fixtures；請在實機以真實 API 抽查 TRTC、KRTC、TMRT 各一站）。

---

## 5. 城市與 GPS

### 5.1 城市選擇規則（`CitySelectionPolicy`）

1. 啟動讀取上次城市（`last_city`），無則預設城市。
2. 取得 GPS 城市：相同 → 沿用；不同 → 經穩定判斷後切換並保存（來源 `gps`）。
3. 權限被拒、定位失敗、行政區查詢失敗、GPS 不在支援縣市 → 保留目前城市。
4. 手動切換 → 立即套用並保存，啟動「手動鎖定」：本次使用期間 GPS 不覆蓋；**冷啟動**或**背景超過 30 分鐘**後解除，恢復 GPS 判斷。
5. 設定頁「依位置自動切換城市」可關閉（`city_auto_detect`，關閉時只記錄 GPS 城市）。

> 行為變更：舊規則「GPS 永遠不覆蓋上次選擇（QA B06）」依本次需求取代；對應舊測試已改寫並說明。

### 5.2 GPS 城市判斷與穩定機制

- 判斷來源：TDX 進階 API `GeoLocating/District`（官方行政區界），不是經緯度大小推估。
- 精度 > 1,500 m 或最後已知位置超過 10 分鐘 → 忽略。
- 即時定位且精度 ≤ 200 m → 一次確認。
- 其他 → 需連續 2 次偵測到同一新城市；中間若偵測回原城市，計數歸零（交界來回不累積）。
- 快取位置指出新城市時，立即取一次即時定位確認（修正 B7）。
- 不在每次 GPS 更新時判斷：只在啟動、回前景（背景 ≥ 5 分鐘）、地圖定位按鈕時觸發；並行呼叫共用同一請求。

### 5.3 城市狀態（`CityProvider`，集中管理）

`currentCity`、`lastSelectedCity`、`gpsDetectedCity`、`citySource`、`isAutoDetectEnabled`、`lastLocationUpdate`、`locationPermissionStatus`（另有 `isManualLockActive`）。既有 API（`city`、`tdxCode`、`setCity`、`hasUserSelection`）保留相容；舊位置 `const/regular_class.dart` 以 export 轉接，分階段移除。

### 5.4 城市切換流程

```mermaid
sequenceDiagram
  participant App as TaiwanPass（首幀後）
  participant D as CityAutoDetector
  participant L as LocationService
  participant G as TDX GeoLocating
  participant C as CityProvider / Policy
  App->>D: detect(requestPermission: true)
  D->>L: current(allowLastKnown: 10min)
  L-->>D: LocationFix / 失敗狀態
  alt 失敗
    D->>C: recordLocationFailure(狀態) — 保留城市
  else 成功
    D->>G: 行政區查詢
    G-->>D: City 代碼
    D->>C: applyDetection(城市, fix)
    alt 快取位置且待確認
      D->>L: current()（即時）
      D->>G: 再查一次
      D->>C: applyDetection（確認）
    end
    C-->>App: 切換則保存 last_city、通知畫面
  end
```

### 5.5 地圖定位按鈕（`MapLocateButton`）

套用在首頁地圖（跟著底部面板高度移動）與共用地圖元件（公車到站、附近站牌、停車、充電站）。流程：檢查權限 →（尚未授權時先說明用途，使用者同意才跳系統對話框）→ 取得座標 → 移動相機（保留使用者已放大的倍率，小於 15 改 16）→ 更新使用者位置與附近資料（附近站牌頁重新載入、首頁 YouBike 開啟時重載）→ 重新判斷城市（切換時提示）→ 成功／失敗提示。8 種狀態皆有處理：定位中（按鈕轉圈、重複點擊忽略）、成功、精度不足（仍移動並提示精度）、逾時、GPS 關閉／永久拒絕（提供開啟設定）、拒絕、不可用。

地圖效能：原生 `myLocationButton` 停用；定位不在 build 中觸發；共用地圖原本每次 `resumed` 都定位，改為背景 ≥ 60 秒才更新且不請求權限。⏳ Marker 差異更新、位置串流暫停屬速度表／路況頁（仍直接使用 geolocator 串流），本批未改（P1）。

```mermaid
flowchart LR
  B[MapLocateButton] -->|permissionStatus / current| LS[LocationService]
  B -->|onLocated(fix)| Map[地圖頁：animateCamera、LocationProvider、附近資料]
  B -->|detect(knownFix)| CD[CityAutoDetector] --> CP[CityProvider]
  LC[LifecycleCoordinator] -->|背景≥60s 回前景| MapState[共用地圖：靜默更新位置]
```

---

## 6. Flutter Lifecycle

### 6.1 原始問題與根因

| 問題 | 根因 |
|---|---|
| 回前景重複詢問定位權限（B1） | 共用地圖 resume 時呼叫會請求權限的定位 |
| 下拉通知列就重新載入（B2） | `inactive` 被當成背景；回來不判斷離開多久 |
| 不可見頁面也在背景回來時打 API | 每個頁面各自 observer，堆疊下層頁面也會反應 |
| 規則不一致 | 4 個頁面 4 套判斷 |

### 6.2 Lifecycle 架構

```mermaid
stateDiagram-v2
  [*] --> Foreground
  Foreground --> Foreground: inactive（來電、通知列、對話框）\n不通知
  Foreground --> Background: hidden 或 paused（第一個到達者）\nonAppBackground() 一次
  Background --> Background: hidden ↔ paused
  Background --> Foreground: resumed\nonAppForeground(背景時間)
  Foreground --> Background: detached
```

- `LifecycleCoordinator`（`AppLifecycleListener`）把各平台不同的狀態順序正規化為兩個事件；參與者實作 `LifecycleAware` 並註冊；單一參與者丟例外不影響其他人（`FlutterError.reportError`）。
- `PeriodicRefresher`：背景停止計時、回前景依 `staleAfter` 決定是否立即刷新並重啟。
- 既有 `AppLifecycleDiagnostics`（他人先前新增）保留，協調者事件也寫入其 log。

### 6.3 背景處理／前景恢復（各參與者）

| 參與者 | 背景 | 回前景 |
|---|---|---|
| 公車到站頁 | 停止自動更新、公車位置計時器 | 恢復計時；背景 ≥ 15 秒才重抓 |
| 公車站牌頁 | 停止倒數計時 | 背景 ≥ 15 秒才重抓；使用者開啟的自動更新才恢復 |
| 附近站牌頁 | — | 背景 ≥ 60 秒才重新定位並刷新 |
| 共用地圖 | — | 背景 ≥ 60 秒靜默更新位置（不請求權限） |
| 捷運車站看板 ViewModel | 停止 30 秒刷新 | ≥ 30 秒立即刷新並重啟 |
| CityAutoDetector | — | 手動鎖定 ≥ 30 分鐘解除；≥ 5 分鐘重新判斷城市 |

### 6.4 測試結果

- 單元：協調者 6 項（inactive 不算、Android 順序只通知一次、背景時間、desktop hidden、例外隔離、取消註冊）、`PeriodicRefresher` 2 項 — 全過。
- 整合（主機端，完整 App）：公車、捷運、路線規劃、公車到站（即時）、YouBike（首頁）各一個「背景 2 分鐘 → 前景」情境：頁面仍顯示、協調者已回前景、參與者數量不變（無重複或遺失訂閱）、沒有殘留整頁 Loading、無例外、公車到站在離開 2 分鐘後重抓即時資料、返回鍵仍可操作 — **5/5 通過**。
- 實機（MI 9，2026-11-23）：`integration_test/app_scenarios_test.dart` **10/10 通過**（5 分 15 秒），含上述 5 個背景恢復情境。過程中修正的都是測試工具在實機上的問題，App 程式碼未改，見 11.2。

---

## 7. Splash Screen

### 7.1 原始啟動流程與根因

```mermaid
sequenceDiagram
  participant N as Android 原生 Splash
  participant F as main()
  participant G as StartupGate / StartupProvider
  participant S as SplashPage（動畫 900ms）
  N->>F: 引擎啟動（原生 Splash 覆蓋 Firebase 初始化）
  F->>F: AppProvider/CityProvider 載入（偏好設定已讀）
  F->>G: runApp → StartupProvider.load()
  G->>S: 顯示
  Note over G: onboarding 讀取幾乎瞬間完成，<br/>最短 450ms 後即切換首頁
  G-->>S: 450ms 移除（動畫約一半：透明度 ~0.6、縮放未完成）
```

原生 Splash 顏色（`#F3F8FF`／深色 `#071A36`）與 Flutter Splash 一致，銜接沒有問題；**問題是 Flutter Splash 只停留 450 ms**，動畫被中途取代，看起來像閃一下。另外啟動錯誤畫面的文字寫死中文。

### 7.2 新啟動流程與修復

- `SplashPage.entranceDuration = 900ms`、`minimumVisible = 1150ms`（動畫播完再停留 250ms）；系統「減少動態效果」時 `300ms`。
- `StartupGate` 依 `MediaQuery.disableAnimations` 選擇最短時間；讀取設定仍有 3 秒逾時，失敗時顯示可重試的錯誤畫面（不會卡在空白畫面）；錯誤畫面改用 l10n（中英）。
- 非必要工作維持首頁後非同步（既有 `initializeDeferred`）；城市偵測在首頁首幀後、不阻塞。
- 測試：`splash → home` 整合情境（900ms 時仍顯示、1.5 秒後首頁）、Splash 淺／深色無溢位、最短時間單元測試 — 全過。

取捨：熱資料下 Flutter Splash 多停留約 700 ms（450 → 1150 ms），換取完整動畫；⏳ 實機冷啟動時間未重新量測。

---

## 8. Loading 系統

### 8.1 原始問題

31 處 `CircularProgressIndicator`、7 處 `LoadingAnimationWidget`、`AppLoading`、`AppLoadingView`／`AppEmptyView`／`AppErrorView`、`MetroLoadingView` 並存；`LoadStatus` 沒有「背景刷新」狀態，已有資料時重新整理也顯示整頁 Loading。

### 8.2 統一元件（`lib/core/widgets/app_loading.dart`）

| 元件 | 用途 |
|---|---|
| `AppLoadingIndicator`（原 `AppLoading`） | 基本動畫；減少動態效果時改進度圈 |
| `AppPageLoading`（原 `AppLoadingView`） | 整頁首次載入，含 TalkBack 朗讀 |
| `AppInlineLoading` | 局部／按鈕 |
| `AppRefreshLoading` | 已有資料時的頂端細進度條（不遮擋） |
| `AppLoadingOverlay` | `barrier: true` 阻擋操作（送出）；`false` 地圖局部指示 |
| `AppSkeleton` | 列表骨架；減少動態效果時不閃爍 |
| `AppLoadingError`（原 `AppErrorView`） | 錯誤＋重試 |
| `AppEmptyState`（原 `AppEmptyView`） | 空資料 |
| `AppLoadStateView<T>` | 依 `LoadState` 自動切換；錯誤時若有舊資料保留舊資料＋錯誤列 |

### 8.3 ViewState

`enum ViewState { initial, loading, success, empty, error, refreshing }`，由原 `LoadStatus` 整合（未另建第二套）；`LoadState.toLoading()` 有資料時自動變為 `refreshing`。

### 8.4 套用範圍

- 38 處舊指示器全部改為統一元件（22 檔，自動轉換後無需人工例外）；舊類別名稱（`AppLoadingView` 等 13 檔）全部改名，舊檔案移除，無重複別名。
- 新功能（捷運看板、附近、定位按鈕）全面使用 `LoadState` + 統一元件。
- ⏳ 多數舊頁面仍以 `FutureBuilder`／bool 自行判斷狀態，只換了外觀；改用 `AppLoadStateView` 需要先把狀態移進 ViewModel（P1，與大型 State 拆分一起做）。剩餘 `CircularProgressIndicator`／`LoadingAnimationWidget` 只在統一元件本身與診斷測試頁。

### 8.5 效能影響

`AppRefreshLoading` 讓已有資料的頁面重新整理不再整頁重建；`AppSkeleton` 單一 `AnimationController` 並在減少動態效果時停止（測試驗證無排程中的畫面）。⏳ 未以 DevTools 量測 rebuild 次數。

---

## 9. OOP 與 SOLID

### 9.1 原始問題（本批範圍）

重複的定位實作、各頁 lifecycle、全域函式式資料存取、城市規則散落、Service 內含 UI（Toast）。

### 9.2 優化方式與設計模式

| 模式 | 實際使用 | 理由 |
|---|---|---|
| Interface／DIP | `LocationService`、`DistrictLookupService`、`MetroStationBoardRepository`、`LifecycleAware` | 可替換、可測試 |
| Observer | `LifecycleCoordinator` → `LifecycleAware` 參與者 | 取代 4 套頁面 observer |
| Strategy（資料表驅動） | `MetroTdxCapabilities` | 各系統支援的 API 不同，不寫 if-else |
| Adapter | `tdxName()`、`*.fromJson`（OAS DTO → Domain） | 隔離 API 欄位（含拼錯欄位） |
| Composition | `PeriodicRefresher` 被 ViewModel 組合使用 | 不用繼承共用計時邏輯 |
| Facade／UseCase | `MetroScheduleCalculator`、`CitySelectionPolicy` | 有實際業務規則（營運日分界、穩定判斷），值得獨立 |

刻意**不**做：`TransitRepository<T>` 通用介面——公車（MySQL＋TDX）、捷運（自家目錄＋TDX）、鐵路的資料形狀與查詢維度差異大，強行共用介面會造成 LSP 問題。

### 9.3 實際改善案例

- 定位：6 套 → 1 個介面（`core/location`）＋ 3 處仍使用串流（taxi 單次定位、速度表與路況串流，P1）。
- 生命週期：4 套頁面 observer → 1 個協調者 + `LifecycleAware`（頁面 observer 剩 0；`mysql_connection_manager` 仍自用，P2）。
- 城市：單一 bool 規則 → 政策／狀態／協調三個可測試類別。

---

## 10. 效能分析

> 只列有量測依據的數字。主機端數據來自互動爬蟲（40 個起點，相同 `dart_defines.json`，fixtures 回應）。

### 10.1 API

| 指標 | 修改前 | 修改後 | 說明 |
|---|---|---|---|
| 爬蟲總請求 | 374 | 411 | 新功能新增請求：捷運目錄 24、捷運 TDX 3、城市行政區 +11 |
| 每動作請求數 | 0.903 | 0.915 | **持平**：本批未減少 API 請求 |
| 天氣、公告 | 156、135 | 156、135 | 不變 |
| 捷運不支援系統的請求 | — | 0 | 依 OAS 不發送（整合測試驗證） |
| 即時與靜態快取 | — | 20 秒／6 小時 | 同站重開不重抓靜態資料（單元測試驗證呼叫次數） |

> 前面一次 225 的數字是未帶 `dart_defines.json`（天氣停用）造成，已排除，不列為改善。

### 10.2 穩定性（爬蟲）

| 指標 | 修改前 | 修改後 |
|---|---|---|
| 崩潰（crash） | 3 | **0** |
| 爬蟲中斷 | 1 | **0** |
| 未處理非同步例外 | 3 | 2（皆為前批已知：台鐵班次 null 轉型、充電站缺欄位） |
| 互動覆蓋率 | 35.9%（302/842） | **39.6%（347/876）** |

### 10.3 啟動

Flutter Splash 最短顯示 450 → 1150 ms（刻意延長以完整播放動畫）。⏳ 實機冷啟動、首頁可互動時間未重新量測（`StartupMetrics` 已存在，可於實機跑 `integration_test/app_flow_test.dart` 取得 `startup_marks`）。

### 10.4 Widget Rebuild、記憶體、GPS、地圖

- GPS：回前景定位由「每次 resumed」改為背景 ≥ 60 秒；不在 build 中定位；並行城市偵測共用一個請求（單元測試）。
- 地圖：原生定位按鈕停用；相機只在使用者操作時移動。
- 記憶體：車站看板 ViewModel dispose 時停止計時並取消註冊（測試驗證）；捷運頁層級快取隨頁面釋放。
- ⏳ 未以 DevTools 量測 rebuild 次數、記憶體、Marker 更新成本（需實機 profile build）。

---

## 11. 測試結果

### 11.1 總計

`flutter test`（全部）：**306 個測試全部通過**（本批前 183 個；含實機驗證後補的里程頁回歸測試 2 項）。`flutter analyze`：**0 error**、71 warning（與前批相同，皆非本批新增）、703 info。

| 類別 | 新增檔案 | 內容 | 結果 |
|---|---|---|---|
| Unit | `test/core/city_test.dart`（改寫＋新增） | 城市規則 5 項、交界穩定 5 項 | ✅ |
| Unit | `test/core/city/city_auto_detector_test.dart` | 換城市、權限拒絕、離線、不支援縣市、並行共用、背景不請求權限、長背景解鎖 | ✅ 7 |
| Unit | `test/core/location/geo_distance_test.dart` | 經緯度距離 | ✅ 4 |
| Unit | `test/core/lifecycle/lifecycle_coordinator_test.dart` | 協調者、PeriodicRefresher | ✅ 8 |
| Unit | `test/core/state/load_state_test.dart` | ViewState 轉換 | ✅ 4 |
| Unit | `test/features/metro/metro_board_test.dart` | OAS 解析、時刻推算、Repository、ViewModel×2 | ✅ 20 |
| Unit | `test/features/metro/metro_data_repository_test.dart` | B5 回歸、請求去重 | ✅ 3 |
| Widget | `test/core/widgets/app_loading_test.dart` | 各狀態×淺深色、減少動態、Overlay | ✅ 13 |
| Widget | `test/core/widgets/map_locate_button_test.dart` | 成功、說明後取消、永久拒絕、精度不足、重複點擊 | ✅ 5 |
| Widget | `test/features/metro/metro_widgets_test.dart` | 即時／預定標示、臺中捷運、附近分頁、Splash | ✅ 7 |
| Integration | `test/integration_scenarios_test.dart`（＝`integration_test/app_scenarios_test.dart`） | Splash→首頁、GPS 換城市、手動＋長背景、地圖定位、捷運附近→詳情、5 個頁面背景恢復 | ✅ 10（主機端）；✅ 10（MI 9 實機） |
| Integration | 互動爬蟲（前批） | 40 起點、449 動作 | ✅ 全過，0 crash |
| Integration | 互動爬蟲（MI 9 實機，本批） | 40 起點、460 動作 | ⚠️ 39/40；1 個為已知非同步錯誤（火車時刻表 null 轉型），另發現 1 個新問題（里程頁 Firebase，見 11.3） |

### 11.2 失敗項目與原因（開發過程中，皆已處理）

| 失敗 | 原因 | 處理 |
|---|---|---|
| 城市整合情境 | 假 GPS 時間戳固定在過去，被穩定規則判為過期 | 修正測試假資料（實機為目前時間） |
| 城市整合情境（第二次） | B7：啟動用快取位置永遠不確認 | 修正 App（立即取即時定位確認） |
| 捷運整合情境 | 檔案快取 I/O 在 fake async 不會完成 | `ApiCache` 改為注入（正式環境不變） |
| 捷運整合情境 | B5 未處理錯誤 | 修正 App + 回歸測試 |
| 看板 ViewModel 錯誤測試 | 測試假設錯誤（6 小時快取仍有效時本來就該成功） | 改寫測試並補一個「快取涵蓋中斷」測試 |
| 實機：Splash 情境 | 測試假設 `pump(100ms)` 恰好前進 100 ms；實機每幀另有耗時，檢查時 Splash 已依規則關閉（實測停留約 1.2 s，符合設計） | 改用 `binding.clock` 量實際停留時間，要求 ≥ 900 ms |
| 實機：背景恢復情境（卡 5 分鐘，後續 7 個連帶失敗） | 進入 hidden／paused 後引擎停止排程畫面，`pump()` 永遠等不到下一幀 | 背景期間改用不依賴畫面的 `binding.delayed` |
| 實機：YouBike 情境 | 測試用平台假件把 `flutter/assets` 也攔截，地圖標記圖示讀不到 `AssetManifest.bin` | 實機上該通道交給真正引擎；實機入口改用同步 `debugPrint`，避免最後一個測試的錯誤訊息被截斷 |
| 實機：一次中斷 | 測試期間有人在手機上做返回手勢並從最近使用滑掉 App（logcat `SwipeUpClean`） | 重跑，期間不碰手機 |

### 11.3 未完成項目

- ✅ 實機（MI 9）：整合情境 10/10；互動爬蟲 39/40 起點（主機＋實機合併覆蓋 40.4%，354/876）。
- ⚠️ 實機爬蟲新發現：個人頁「里程」在 Firebase 未初始化時開啟即拋出 `[core/no-app]`。`flight_mileage_repository.dart`、`rail_mileage_repository.dart` 直接使用 `FirebaseFirestore.instance`，沒有像登入一樣的 `Unavailable…` 降級。互動報告的 5 個 fail 中，4 個是同一錯誤沿元件樹（InfoPages → TaiwanPass → StartupGate）向上傳遞的重複計數。✅ 已修正：兩個 Repository 改為第一次真正讀寫雲端時才取得 Firestore（未登入時頁面只用本機紀錄，不會碰 Firestore）。回歸測試 `test/features/mileage/mileage_page_test.dart`（2 項）；已確認舊寫法下兩項都以 `[core/no-app]` 失敗。⏳ 修正後尚未在實機重跑爬蟲。
- ⚠️ 實機爬蟲仍重現已知的非同步錯誤：`train_schedule_page.dart:244` null 轉型（P1）。
- ⏳ 以正式 TDX 抽查捷運站碼對應。
- ⏳ DevTools 效能量測。

---

## 12. 修改檔案清單

### 12.1 新增

| 檔案 | 用途 |
|---|---|
| `lib/core/lifecycle/lifecycle_coordinator.dart` | `LifecycleAware`、`LifecycleCoordinator`、`PeriodicRefresher` |
| `lib/core/location/location_models.dart` | 定位狀態、權限、`LocationFix`、`LocationResult`、`DistrictInfo` |
| `lib/core/location/location_service.dart` | 定位介面與 geolocator 實作 |
| `lib/core/location/district_lookup_service.dart` | TDX 行政區查詢 |
| `lib/core/location/geo_distance.dart` | Haversine |
| `lib/core/location/distance_format.dart`、`location_messages.dart` | 距離與定位訊息（l10n） |
| `lib/core/city/city_selection_policy.dart`、`city_provider.dart`、`city_auto_detector.dart` | 城市規則、狀態、自動偵測 |
| `lib/core/state/load_state.dart` | `ViewState`／`LoadState`（整合原 `LoadStatus`） |
| `lib/core/widgets/app_loading.dart` | 統一 Loading 系統（整合原 `AppLoading.dart`、`app_state_views.dart`） |
| `lib/core/widgets/map_locate_button.dart` | 地圖定位按鈕 |
| `lib/features/metro/data/model/metro_board_models.dart` | TDX 捷運 Model |
| `lib/features/metro/data/services/metro_tdx_service.dart` | TDX 捷運 Service＋支援表 |
| `lib/features/metro/data/services/metro_schedule_calculator.dart` | 時刻推算 UseCase |
| `lib/features/metro/data/repositories/metro_station_board_repository.dart` | 看板 Repository |
| `lib/features/metro/data/state/metro_station_board_view_model.dart`、`metro_nearby_view_model.dart` | ViewModel |
| `lib/features/metro/data/widgets/metro_station_board_section.dart`、`metro_nearby_tab.dart` | UI |
| 測試 11 檔（見 11.1）、`test/interaction/support/{scenarios,test_clock}.dart`、`integration_test/app_scenarios_test.dart` | 測試 |

### 12.2 修改

| 檔案 | 內容 |
|---|---|
| `lib/main.dart` | 核心服務 DI、城市偵測改用 `CityAutoDetector`、捷運路由 Provider、`ProviderSetup` 注入參數 |
| `lib/const/regular_class.dart` | 移出 `CityProvider`（export 轉接） |
| `lib/core/widgets/map.dart`（原 `lib/widget/map.dart`） | 改用 `LocationService`、協調者、定位按鈕、`onLocated` |
| `features/home/data/pages/home.dart` | 定位按鈕、`LocationService`、`GeoDistance` |
| `features/nearby_stations/data/pages/nearby_stations_page.dart` | 新定位服務、協調者、定位後刷新 |
| `features/bus/data/pages/bus_time_page.dart`、`bus_stop_info_page.dart` | 協調者（B2） |
| `features/bus/data/pages/{intercity_bus_page,bus_page,bus_stop_info_page}.dart`、`features/railway/data/pages/commute_page.dart` | MySQL 失敗處理（B8） |
| `features/metro/data/pages/metro_page.dart` | 附近分頁、TabController 初始化（B4） |
| `features/metro/data/widgets/metro_station_sheet.dart` | 看板、距離、座標 |
| `features/metro/data/state/metro_provider.dart` | 測試用 `debugSetCatalog` |
| `features/metro/data/repositories/metro_data_repository.dart` | B5 修正 |
| `features/bus/data/repositories/bus_schedule_repository.dart` | 同類寫法改為區塊（無行為變更） |
| `features/startup/data/pages/{splash_page,startup_gate}.dart` | B3、l10n |
| `features/settings/data/pages/settings_page.dart` | 自動切換城市開關 |
| `features/tools/data/pages/speedometer_page.dart` | B6 |
| 22 個頁面／元件 | 統一 Loading 元件 |
| `lib/l10n/app_zh.arb`、`app_en.arb`、產生檔 | 新增 47 個字串（1,600 → 1,647，中英一致） |
| `test/core/city_test.dart` | 依新規則改寫 |
| `test/interaction/support/*` | DI、測試時鐘、fixtures（行政區、捷運 TDX）、假定位時間戳 |

### 12.3 移除（皆已被取代、可由 git 還原）

`lib/widget/geolocator.dart`、`lib/widget/AppLoading.dart`、`lib/widget/app_state_views.dart`、`lib/features/common/state/load_state.dart`。

### 12.4 搬移

181 個檔案（對照表 `D:/taiwan_pass_work/migration_map.json`，見 3.3）。

---

## 13. 待改善項目

### P0

1. ~~實機執行整合情境與互動爬蟲~~ 已完成（2026-11-23）。~~里程頁在 Firebase 不可用時閃退~~ 已修正（延遲取得 Firestore）。
2. 以正式 TDX 抽查捷運站碼對應（TRTC／KRTC／TMRT 各一站），確認 `StationID` 與目錄 `code` 一致。
3. App 直連 MySQL（前次審查 A1，安全性）仍存在。

### P1

1. 大型 `State` 拆出 ViewModel：`_BusTimeState`（1,962 行）、`BusState`、`_PlaneState`、`_TrainSchedulePageState`，並改用 `AppLoadStateView`。
2. `LocationService` 增加位置串流（`watch()`），遷移速度表、路況、計程車的直接 geolocator 使用。
3. UI 直接呼叫 MySQL（通勤、里程、診斷頁）移入 Repository。
4. 前批已知的未處理例外：台鐵班次頁空資料 `Null` 轉型、充電站詳情缺欄位。

### P2

1. Feature 名稱對齊規格（`railway` → `train`／`thsr`、`airport` → `aviation`、路線規劃獨立）。
2. `lib/const/`、`lib/database/`、`lib/firebase/`、`lib/models/` 移入 `core/`；移除 `regular_class.dart` 的 export 轉接。
3. `mysql_connection_manager` 改用協調者；`MetroStrings` 直接用 ARB。
4. 71 個 analyzer warning。

### P3

1. 國定假日日曆（OAS `NationalHolidays` 只有旗標）。
2. 路徑規劃使用 `S2STravelTime` 估算行車時間。
3. 文湖線以 `Frequency` 顯示班距。
4. `AppSkeleton` 推廣到列表首次載入。

---

## 14. 最終結論

**架構**：所有 22 個 Feature 已遷移到統一的 `data/{model,pages,repositories,services,state,widgets}` 結構（181 檔、3 階段、每階段可編譯並通過測試）；新增 `core/lifecycle`、`core/location`、`core/city`、`core/state`、`core/widgets` 五個有實際使用者的核心模組，依賴以建構子注入。MVVM 在新功能（捷運看板、附近車站、城市、Loading）完整落實；舊的大型頁面仍是「View 持有狀態」，這是最大的剩餘技術債（P1）。

**功能完成度（對照驗收條件）**

| 驗收條件 | 狀態 |
|---|---|
| 完整分析原始架構 | ✅（第 2 節） |
| 閱讀相關 TDX OAS | ✅（第 4.1 節，23 端點） |
| 捷運頁顯示可取得的交通資訊 | ✅ 即時／預定／首末班／班距／出入口／座標／距離；臺中捷運無即時（OAS 限制） |
| 顯示最近捷運站 | ✅ |
| 城市預設使用上次紀錄 | ✅ |
| GPS 偵測不同城市時正確更新 | ✅（含交界穩定、手動鎖定規則） |
| 地圖具定位按鈕 | ✅ 首頁＋共用地圖 |
| App 背景返回後功能正常 | ✅ 主機端與 MI 9 實機各 5 個頁面情境 |
| Splash 正常顯示 | ✅ 根因已修；MI 9 實測停留約 1.2 s（≥ 900 ms 動畫） |
| 全 App 統一 Loading | ✅ 外觀與元件統一；⏳ 舊頁面狀態判斷尚未改用 `AppLoadStateView` |
| 每個 Feature 遵循指定結構 | ✅（名稱未改，見 P2） |
| OOP／SOLID 優化 | ✅ 本批範圍（第 9 節） |
| Unit／Widget／Integration Test | ✅ 主機端 306 個全過；✅ MI 9 整合情境 10/10 |
| 完整 Markdown 總報告 | ✅ 本文件 |

**尚存風險**：真實權限對話框時序與真實 TDX 站碼未驗證（實機測試仍用假定位與 fixtures）；MySQL 直連；大型頁面仍難測試。**建議下一步**：先完成 P0 的實機驗證，再依 P1 從 `BusTime` 開始以本批的捷運模組為範本拆分 ViewModel。

---
title: 台灣通 Taiwan Transit
subtitle: 架構審查、Codebase Audit 與 Design System 報告
version: 1.0
date: 2026-11-19
scope: Flutter App（Android）／分支 qa/beta-release（6334698 + 未提交修改）
---

# 1. 專案介紹

台灣通（`com.rsmn574.app`，版本 1.1.1+23）是整合公車、捷運、台鐵、高鐵、航空、YouBike、停車、充電、路況與天氣的 Flutter Android App。資料主要來自 TDX（交通部運輸資料流通服務）、自建後端（`SERVICE_URL`）、App 直連的 MySQL，以及 Firebase。

本報告目的：

1. 根據**實際程式碼**說明目前架構與資料流（不以資料夾名稱推斷）。
2. 找出技術債、設計問題與效能瓶頸，並給出符合目前專案規模的改善方式。
3. 以首頁與公車頁為基準建立全 App Design System。

審查方式：靜態分析全部 224 個 Dart 檔（扣除 l10n 產生檔約 6.5 萬行）、以腳本計算模組間 import 關係與死碼、閱讀主要頁面與資料層、在實機（Xiaomi MI 9，Android 11）擷取 Light/Dark 畫面，並引用同日 QA 階段的實測數據（`docs/qa_beta_release_report.md`）。本階段**未修改任何既有架構程式碼**。

# 2. 技術棧

| 類別 | 版本 / 內容 |
|---|---|
| Flutter / Dart | 3.38.5（stable）／ 3.10.4；SDK 限制 `>=3.4.3 <4.0.0` |
| Android | AGP 8.9.3、Gradle 8.11.1、Kotlin 2.2.20、Java 17、compileSdk / targetSdk 36、minSdk = Flutter 預設（實機顯示 24）、R8 minify + shrinkResources |
| 狀態管理 | `provider` 6.x（`ChangeNotifier`）；`flutter_riverpod` 已宣告但**未使用** |
| 網路 | `http`（11 檔）；`dio` 已宣告但**未使用** |
| 資料庫 | `sqflite`（本機 5 張表：bus_route、meta、notifications、FavoritesRoute、FavoritesStop）；`mysql1` + `mysql_client` 兩套 MySQL 用戶端直連遠端 DB |
| 本機儲存 | `shared_preferences`、`flutter_secure_storage`、`FileApiCache`（JSON 檔） |
| Firebase | core、auth、firestore、storage、messaging、analytics、crashlytics、performance；`firebase_app_check` 已宣告但**未使用** |
| 地圖 / 定位 | `google_maps_flutter`、`geolocator`、`geocoding` |
| UI 套件 | `flutter_svg`、`quickalert`（8 檔）、`animated_custom_dropdown`、`animated_list_plus`、`loading_animation_widget` |
| 測試 | `flutter_test`、`integration_test`；82 項 unit/widget + 2 項整合測試 |
| CI | `.github/workflows/flutter_ci.yml`（QA 階段新增） |

未使用的依賴（以 `import` 搜尋確認，`lib/` 內 0 個檔案引用）：`flutter_riverpod`、`dio`、`event_bus`、`grouped_list`、`flutter_swiper_view`、`string_similarity`、`file_picker`、`flutter_cache_manager`、`firebase_app_check`。

# 3. 目前目錄結構

```text
lib/
├── main.dart              AppInitializer、ProviderSetup、路由表、TaiwanPass（首頁殼）
├── pages.dart             「我的」頁（舊架構）
├── pages/                 mileage、other/speedometer、near_stop（死碼）、search（死碼）、city
├── features/              20 個功能模組
│   ├── bus/               data・model・pages・services・state・widgets（42 檔，最大模組）
│   ├── railway/           data・model・pages・provider・services(tra/thsr)・state・widgets
│   ├── metro/             data(models)・domain・l10n・pages・state・widgets
│   ├── nearby_stations/   data・models・pages(provider)・services・state・utils
│   ├── home/ youbike/ airport/ parking/ ev_charging/ traffic/ taxi/ weather/
│   ├── transit_alerts/ notification/ settings/ startup/ auth/ sync/ mileage/
│   └── common/state/      RequestCache、LoadState（僅 NotificationProvider 使用）
├── const/                 AppThemes、AppColors、Tokens、SurfaceDecoration、CityProvider 等
├── core/                  cache、city、error、startup、debug、utils
├── database/              TdxApiClient、TokenManager、get_data（MySQL）、sqflite、bootstrap
├── firebase/              analytics、performance、fcm、crashlytics_reporter、place_api
├── widget/                AppCustomBar、AppLoading、app_state_views、tab、map
├── models/ task/ secure_storage/ config/ l10n/
test/  integration_test/  android/  docs/  .github/
```

量化指標（`docs/reports/tools` 腳本與 `grep` 統計，不含 l10n）：

| 指標 | 數值 |
|---|---|
| Dart 檔案 / 行數 | 224 檔／約 65,000 行 |
| 1,000 行以上的頁面檔 | 18 個（最大 `train_page.dart` 3,529 行、`bus_time_page.dart` 2,421 行） |
| 從未被 import 的檔案（死碼） | 14 檔、3,444 行（最大 `lib/pages/near_stop.dart` 2,602 行） |
| `setState(` / `FutureBuilder` / `ValueListenableBuilder` | 154 / 27 / 57 |
| `context.read` / `context.watch` / `Provider.of` / `Selector` | 90 / 21 / 37 / 1 |
| `Map<String, dynamic>` 出現次數 | 498 |
| 寫死 `fontSize:` / 使用 `AppTypography` | 567 / 27 |
| 寫死 `BorderRadius.circular(n)` / 使用 `AppRadius` | 536 / 61 |
| 寫死 `EdgeInsets` / 使用 `AppSpacing` | 652 / 111 |
| `Color(0x…)` / `Colors.*` / `colorScheme.*` / `appColors` | 177 / 642 / 570 / 204 |
| `print(` / `debugPrint(` / `catch (_)` | 70 / 124 / 52 |
| `jsonDecode` / `compute(` | 95 / 6 |
| `flutter analyze` | 0 error、74 warning、763 info |

# 4. 目前架構分析

## 4.1 實際資料流

![整體架構](diagrams/01_system_overview.svg)

實際存在三條資料路徑：

1. **標準路徑**（新模組與多數 Provider）：`Page → Provider → Repository → Service / get_*.dart → TDX / 後端 / MySQL`
2. **跳過 Provider**：5 個頁面直接 import `database/get_data.dart`（`bus_page`、`bus_stop_info_page`、`bus_time_page`、`intercity_bus_page`、`commute_page`），另有 `lib/pages.dart`、`mileage_page.dart`、`widget/geolocator.dart` 直接呼叫 API 或 DB。
3. **舊架構**：`lib/pages.dart`、`lib/pages/`、`task/` 未遷入 features，直接使用資料層。

## 4.2 回答審查問題

| 問題 | 結論 | 證據 |
|---|---|---|
| UI 是否直接呼叫 API？ | **是，部分** | 上述 8 個 UI 檔；`main.dart` 仍 import `get_data`（`connMysql` 死碼） |
| Provider 是否承擔過多業務邏輯？ | **相反：多數 Provider 太薄** | `ParkingProvider`、`WeatherProvider`、`RailwayProvider` 只把 Repository 包進 `RequestCache` 並回傳 `Future`；畫面狀態在 Widget 的 `setState` |
| 是否有過大的 Provider？ | 少數 | `BusProvider` 364 行、`MetroProvider` 364 行，屬 Facade（多個 Service 方法轉呼叫）而非狀態過多 |
| Repository 是否統一資料存取？ | **部分** | 有 Repository 的模組多數只是轉呼叫；`railway` 17 處、`bus` 16 處直接 import `database/` |
| Service 是否與 UI 耦合？ | 輕度 | `get_data.dart` 在錯誤時呼叫 `Fluttertoast.showToast`（資料層顯示 UI）；`bus_stop_time_formatter` 回傳本地化字串當狀態值 |
| Model 是否同時承擔解析、商業邏輯、UI 顯示？ | 多數資料**沒有 Model** | 498 處 `Map<String, dynamic>`；公車站序以 `stop["color"]`、`stop["nextBusTime"]` 等字串鍵傳遞 |
| 是否存在循環依賴？ | **是** | `features/auth ↔ features/sync`；`database/ → features/bus/model`（基礎層反向依賴功能層） |
| 是否有重複實作？ | **是** | 見 13.3 |
| 是否有不必要的抽象層？ | 少數 | `TrafficRepository`（7 行，只轉呼叫 `get_traffic.dart`）、`AirportRepository`（21 行轉呼叫）；屬可接受的薄層，不建議再增加 |
| 是否過度複雜？ | 否 | 問題是「層次不一致」而不是「層次太多」 |

## 4.3 優點

- 已採用 Feature-based 目錄，新功能（metro、transit_alerts、bus 班表、auth）分層清楚。
- 有可測試的抽象範例：`ApiCache`（File/Memory）、`AuthRepository`（Firebase/Unavailable）、`TransitAlertAdapter`、`ErrorReporter`。
- `TdxApiClient` 集中處理 Token、401 重試、逾時與取消；`TokenManager` 有併發刷新去重。
- `RequestCache` 提供請求去重與 TTL，避免頁面重建時重複打 API。
- Theme 已具備 `ColorScheme` + `ThemeExtension(AppColors)` + Token 類別，Light/Dark/System 可切換並持久化。

## 4.4 缺點

- 架構「新舊並存」：新模組遵循分層，舊頁面（大型 StatefulWidget）直接存取資料層。
- 缺少型別化 Model 與統一的畫面狀態（Loading/Empty/Error/Stale），每頁自行處理。
- App 直連 MySQL（安全性與可維護性最大風險，QA B01）。
- Token 類別存在但使用率低，UI 一致性靠各頁手寫數值維持。

# 5. 架構圖

所有圖表根據實際 import 關係與程式碼路徑繪製（Mermaid 原始檔：`docs/reports/diagrams/*.mmd`）。

## 5.1 Flutter 前端分層

![前端分層](diagrams/02_flutter_layers.svg)

## 5.2 Provider 與 Repository 資料流

![Provider 資料流](diagrams/03_provider_repository_flow.svg)

## 5.3 API 請求與 Token 驗證

![Token 流程](diagrams/04_api_token_flow.svg)

## 5.4 Firebase 錯誤回報

![錯誤回報](diagrams/05_firebase_error_flow.svg)

## 5.5 主要交通功能依賴

![功能依賴](diagrams/06_feature_dependencies.svg)

# 6. MVVM 分析

**結論：目前不是 MVVM，而是「View 持有狀態 + Provider 作為快取化的 Service Locator」。** 只有少數模組接近 MVVM。

| 角色 | MVVM 期望 | 台灣通實際 |
|---|---|---|
| View | 只負責渲染與轉發事件 | 大型 `StatefulWidget` 同時處理載入、錯誤、排序、計時器、地圖 Marker（例：`bus_time_page.dart` 2,421 行、30 秒自動更新 Timer、`_stopMarkers`） |
| ViewModel | 持有畫面狀態，提供操作 | 多數 Provider 不持有畫面狀態，只回傳 `Future`；`notifyListeners` 極少（`ParkingProvider`、`WeatherProvider` 各 0–1 次） |
| Model | 型別化資料與規則 | 大部分為 `Map<String, dynamic>` |

接近 MVVM 的模組（可作為範本）：

- `BusScheduleProvider`（`lib/features/bus/state/bus_schedule_provider.dart`）：持有 `status / result / error / directionIndex`，View 只 `watch`。
- `BikeProvider`、`TransitAlertProvider`、`AuthProvider`、`StartupProvider`：自己管理載入狀態並通知。

**建議**：不需全面改寫。新頁面與重構頁面採用「一頁一個 ViewModel（ChangeNotifier）+ `LoadState<T>`」；`features/common/state/load_state.dart` 已存在（目前僅 `NotificationProvider` 使用），可直接推廣。

# 7. Provider 分析

## 7.1 註冊方式

`main.dart` 的 `ProviderSetup.getProviders` 在根部註冊 16 個 Provider（`CityProvider`、`LocationProvider`、`MarkerProvider`、`PolylineProvider`、`AppProvider`、`BusProvider`、`AirportProvider`、`ParkingProvider`、`TrafficProvider`、`EvStationProvider`、`WeatherProvider`、`RailwayProvider`、`NotificationProvider`、`SettingsProvider`、`AuthProvider`、`CloudSyncProvider`）。除 `AuthProvider` 外皆為 lazy。頁面級 Provider：`MetroProvider`、`TaxiProvider`（路由）、`TransitAlertProvider`（首頁）、`BusScheduleProvider`（班表頁）。

## 7.2 問題

| 問題 | 位置 | 影響 |
|---|---|---|
| 地圖狀態放全域 | `MarkerProvider`、`PolylineProvider`（`const/regular_class.dart`） | 任何頁面改 Marker 都會通知所有監聽者；生命週期與 App 相同，需各頁自行清除 |
| 粗粒度監聽 | `main.dart` `NavigationBarApp.build` 監聽整個 `AppProvider`；`TaiwanPass.build`、`home.dart:214` 監聽整個 `CityProvider` | 城市或語言改變時，整個首頁殼與 Google Map 子樹重建 |
| `Selector` 幾乎未使用 | 全專案 1 處 | 無法精準通知 |
| Provider 分散在 `const/` | `regular_class.dart` 同時放 5 個 Provider、`CityItem`、`youbike` 類別 | 共用狀態無明確歸屬 |
| 重複的 Provider 檔 | `nearby_stations/pages/provider/nearby_stations_provider.dart`（死碼）與 `nearby_stations/state/nearby_stations_provider.dart` | 易改錯檔 |
| 跨頁面狀態以 Map 傳遞 | 公車站序 `stop["isRed"]`、`stop["color"]` | 無法靜態檢查 |

## 7.3 是否需要拆分大型 Provider

`BusProvider` 與 `MetroProvider` 是 Facade，拆分收益有限；**優先處理的是「把頁面狀態從 Widget 移到 Provider」**，而不是拆分既有 Provider。

# 8. Repository 分析

| 能力 | 現況 | 範例 |
|---|---|---|
| API 與資料處理分離 | 部分 | `TransitAlertRepository` 透過 Adapter 轉換；`ParkingRepository` 直接回傳 MySQL rows |
| 本地快取 | 6 種實作 | `RequestCache`（記憶體）、`ApiCache/FileApiCache`、`MetroCache`、`BikeProvider._stationCache`、`HsrSeatStatusService._CacheEntry`、`BusScheduleRepository` |
| 離線 / 保留最後有效資料 | 只有 2 處 | `MetroDataRepository`、`BusScheduleRepository`；其餘失敗即空白或 Toast |
| 統一錯誤處理 | 否 | `catch (_)` 52 處、`print` 70 處；只有班表、站牌 ETA、啟動流程接入 `AppErrorHandler` |
| 重複請求 | 已有去重 | `RequestCache`、`TokenManager.refreshToken`、`BusScheduleRepository._inFlight` |

## 8.1 Repository 標準設計（建議）

```dart
abstract interface class StationRepository {
  /// 回傳結果永遠帶有來源資訊，UI 可顯示「離線中，顯示 HH:mm 的資料」。
  Future<DataResult<List<Station>>> load(CityCode city, {bool forceRefresh = false});
}

final class DataResult<T> {
  final T data;
  final DateTime fetchedAt;
  final bool fromCache;
  final bool isStale;          // API 失敗時回傳最後有效資料
  final AppErrorCategory? error;
}
```

規則：

1. Repository 是唯一可以碰 `TdxApiClient`、`get_data`、`sqflite` 的層。
2. 回傳型別化 Model，不回傳 `Map<String, dynamic>`。
3. 快取策略統一由 `ApiCache` + `RequestCache` 組合：記憶體去重 → 檔案快取（TTL）→ 網路 → 失敗回傳 stale。
4. 空回應不得覆蓋有效快取（`BusScheduleRepository` 已實作，可作範本）。
5. 錯誤一律 `AppErrorHandler.recordNonFatal` + 分類後拋出，不在資料層顯示 Toast。

# 9. Feature-based Architecture 分析

| 模組 | 邊界 | 問題 |
|---|---|---|
| bus | 清楚但過大（42 檔） | `get_bus_time.dart` 496 行混合 7 種 API；頁面直接用 `get_data` |
| nearby_stations | **依賴 bus 14 次** | 直接使用 bus 的 model、services、pages（`BusTime`） |
| railway | 中 | 依賴 `database/` 17 次；`pages/` 檔案最大（3,529 行） |
| metro | **最佳範本** | 只依賴共用層；有 domain（`metro_route_planner`）、data、cache、l10n |
| home | 合理的組合者 | 依賴 bus、youbike、weather、transit_alerts |
| auth / sync | 循環依賴 | `auth` 為了雲端同步 import `sync`，`sync` 又依賴 `auth` |
| 舊架構 | 不在 features | `lib/pages.dart`、`lib/pages/`、`task/` |

可獨立測試性：metro、transit_alerts、bus 班表、auth 可注入假資料測試；其餘依賴全域函式（`executeQueryWithRetry`、`fetchBusTime`）與 `TokenManager` 單例，難以獨立測試。

共用元件：集中在 `lib/widget/` 與 `lib/const/`，但多數頁面未使用（`AppCustomBar` 8 檔使用，仍有 43 處直接 `AppBar(`）。

# 10. 物件導向與 SOLID 分析

## 10.1 良好的實際案例

| 原則 | 案例 |
|---|---|
| 抽象 + 多型（Strategy） | `TransitAlertAdapter` → `TdxTransitAlertAdapter`、`BusTransitAlertAdapter`、`UnconnectedTransitAlertAdapter`（`transit_alerts/data/transit_alert_adapters.dart`） |
| Null Object | `UnavailableAuthRepository`：Firebase 初始化失敗時仍可運作 |
| 介面隔離 + 可替換 | `ApiCache`（`FileApiCache` / `MemoryApiCache`）、`ErrorReporter`（Crashlytics / Noop） |
| 依賴注入（建構子可選參數） | `TdxApiClient(loadToken:, clientFactory:)`、`RailwayProvider(repository:)` |
| 組合優於繼承 | 專案幾乎沒有深層繼承；Provider 以組合 `RequestCache` 重用快取 |

## 10.2 問題案例

| 原則 | 問題 | 位置 |
|---|---|---|
| 封裝 | 全域可變狀態：`int? sum`、`List jsonData`、`var result`、`String busCurrentCity` | `database/get_data.dart:14-21` |
| 型別 | `BusTime` 的 `final routeName; final city;` 未宣告型別（dynamic） | `bus_time_page.dart:88-97` |
| SRP | `bus_time_page.dart` 同時負責資料載入、計時器、地圖、收藏、Dialog、歷史頁 `BusDetailPage` | 2,421 行 |
| OCP | 到站狀態以字串 `'0' / '2' / 'min' / l10n.text_317` 判斷，新增狀態需改兩個頁面的巢狀三元運算 | `bus_time_page.dart:1629`、`bus_stop_info_page.dart:493` |
| DIP | 基礎層 `database/` 依賴 `features/bus/model`（4 檔）；Repository 預設 `const XxxRepository()` 直接 new 具體類別 | `bootstrap_service.dart`、`get_data.dart`、`sql/app_database.dart`、`sql/favorite_feature.dart` |
| 一致的抽象 | 各交通工具沒有共同的「站點 / 到站 / 班次」概念，城市清單在 4 處各自定義（`main.dart`、`bus_page.dart`、`parking_page.dart`、`ev_station_page.dart`） | — |

## 10.3 建議（不增加不必要的 Class）

- **不建議**建立 `TransportMode` 繼承樹。各交通工具差異大，繼承會強迫不相關的欄位。
- **建議**以「值物件 + Strategy」取代字串：`ArrivalStatus`（enum）、`ArrivalEstimate`（值物件）、`TaiwanCity`（已於 QA 建立，統一 22 縣市）。
- **建議**以既有 Adapter 模式統一 TDX 錯誤處理：所有 DataSource 都經由 `TdxApiClient`，錯誤分類交給 `AppErrorHandler.classify`。
- DI：維持建構子注入即可，不需引入 `get_it`；在 `ProviderSetup` 集中建立 Repository 實例。

# 11. API 與資料管理分析

| 資料來源 | 使用方式 | 評估 |
|---|---|---|
| TDX | `TdxApiClient`（29 處 URL），Token 由 Token 服務提供 | 集中、可測試；但仍有 `get_*.dart` 自行組 URL（`get_station_info.dart` 用字串拼接） |
| Token 服務 | `TokenManager` 單例，SecureStorage 保存，假設 1 小時過期，55 分鐘背景刷新 | 有併發去重；API Key 以 dart-define 編入 APK |
| 自建後端 | bootstrap（ETag/304）、metro v2、TRA 時刻、YouBike 預測 | bootstrap 有條件式請求，設計良好 |
| MySQL | `get_data.dart`：`mysql1` 的自製 `ConnectionPool` + `mysql_client` 的 `MySqlConnectionManager` | **兩套用戶端並存**；帳密編入 APK（P0） |
| sqflite | 公車路線 2,936 筆、收藏、通知、meta | `replaceCity('all')` 全量覆蓋；空清單保護已加入 |
| SharedPreferences | 主題、語言、城市、導覽完成 | 鍵名分散在各類別 |
| Firebase | Auth、Firestore（雲端同步）、FCM、Crashlytics、Analytics、Performance | 錯誤回報已統一；Analytics 事件集中於 `AnalyticsEvents` |

# 12. 效能瓶頸

實測數據（MI 9、profile build、冷啟動 7 次中位數，QA 階段）：首幀 1,244 → 214 ms、首頁顯示 2,404 → 704 ms、可互動 3,585 → 1,866 ms；啟動後 PSS 約 699 MB（修改前後持平）。

| # | 項目 | 位置 | 現況 | 建議 |
|---|---|---|---|---|
| 1 | 記憶體偏高 | 首頁 Google Map + `PageView`（`Home` 使用 `AutomaticKeepAliveClientMixin`） | PSS ~700 MB | DevTools Memory 分析；非可見分頁延遲建立；檢查 Marker bitmap 快取 |
| 2 | 大範圍重建 | `main.dart` `TaiwanPass.build`、`home.dart:214` 監聽整個 `CityProvider` | 城市變更重建整個首頁與地圖 | `Selector` / `context.select` 只監聽需要的欄位 |
| 3 | 每次 build `print` | `main.dart` `NavigationBarApp.build`（`print("目前語言…")`） | release 也輸出 | 移除 |
| 4 | UI isolate 解析大 JSON | `bootstrap_service.dart:54`（2,936 筆路線）、`get_bus_time.dart` | `jsonDecode` 95 處、`compute` 6 處 | > 32 KB 一律 `compute`（班表已實作） |
| 5 | 巢狀捲動 | `bus_time_page.dart:1170` `DraggableScrollableSheet` → `SingleChildScrollView` → `SizedBox(height: 螢幕高)` → `TabBarView` | 固定高度、雙層捲動 | 改 `NestedScrollView` 或 Sliver |
| 6 | 列表 | `SingleChildScrollView` 45 處、`ListView(` 13 處 | 部分長列表非懶載入 | 長列表改 `ListView.builder` |
| 7 | 快取無上限 | `RequestCache._entries` | 只過期不淘汰 | 加最大筆數（LRU） |
| 8 | 背景計時器 | `Timer.periodic` 7 處（公車 30 秒更新等） | 頁面不可見時仍可能執行 | 搭配 `AppLifecycleState` 暫停 |
| 9 | 圖片 | `Image.network` 3 處、`flutter_cache_manager` 未使用 | 無磁碟快取 | 使用 `cached_network_image` 或移除依賴 |
| 10 | MySQL 往返 | 每次查詢經網路直連 DB | 延遲高、無快取層 | 由後端 API 提供（同 P0） |

# 13. 潛在 Bug 與技術債

## 13.1 已在 QA 修復（摘要）

GPS 縣市轉換、YouBike AuthorityID、附近站牌寫死臺中、城市不保存、啟動等待網路、`sum` 累加、站牌 ETA 錯誤被吞、測試功能出現在正式版、FCM Token 寫入 logcat 等（詳見 `docs/qa_bug_list.md`）。

## 13.2 仍存在

| 項目 | 位置 | 風險 |
|---|---|---|
| MySQL 帳密與 API Key 在 APK 中 | `config/app_config.dart`、`secure_storage.dart` | P0 安全 |
| 55 處 `use_build_context_synchronously` | `route_planning_page`、`commute_page` 等 | 非同步後操作已卸載頁面 |
| 字串型別狀態 | `bus_stop_time_formatter.dart:8`（`colorKey` 以本地化文字比對） | 目前同語系內一致，但任何文案變更都會破壞判斷 |
| 資料層顯示 UI | `get_data.dart` 呼叫 `Fluttertoast` | 背景呼叫時跳出 Toast |
| 3,444 行死碼 | 14 檔（附錄 A） | 誤改、增加分析成本 |
| 9 個未使用套件 | pubspec | APK 體積、升級負擔 |
| 「開發者設定」項目無功能 | `settings_page.dart`（`onTap: // TODO`） | 使用者困惑 |

## 13.3 重複實作

| 重複 | 位置 |
|---|---|
| `CachedEntry` 類別同名兩份 | `core/cache/cached_entry.dart`、`features/metro/data/metro_cache.dart` |
| 到站顏色對應 | `bus_time_page.dart`、`bus_stop_info_page.dart` |
| 城市清單 | `main.dart`、`bus_page.dart`、`parking_page.dart`、`ev_station_page.dart` |
| MySQL 用戶端 | `mysql1` + `mysql_client` |
| 頁面目錄 | `lib/pages/` 與 `features/*/pages` |
| NearbyStationsProvider | `pages/provider/` 與 `state/` |

# 14. 首頁 UI 分析

![首頁 Light](assets/home_light.png){width=45%} ![首頁 Dark](assets/home_dark.png){width=45%}

> 截圖於實機擷取。MIUI 的系統顯示設定使截圖整體亮度約降低 18%（實際 Light 背景 `#F8FAFD` 在截圖中約為 `#CFD1D3`），色值以程式碼為準。

| 區域 | 觀察 | 評價 |
|---|---|---|
| AppBar | 主色「台灣通」+ 右側城市選擇器（淡底圓角 16、陰影）+ 通知按鈕 | 辨識度高；圓角 16 與按鈕規範 12 不一致 |
| 地圖背景 | 全螢幕 Google Map，BottomSheet 覆蓋下半部 | 深色模式地圖仍為淺色 |
| 交通入口 | 4×2 圓形淡藍底 + 主色線條圖示 + 粗體標籤，可左右翻頁 | 全 App 最一致的元件，作為設計基準 |
| BottomSheet | 頂部圓角 24、把手、卡片內容（天氣、警示、YouBike） | 圓角應統一 20 |
| 底部導覽列 | 4 項、模糊背景、選取時藍色漸層圖示 | 漸層色寫死 `Colors.blueAccent`，深色模式偏亮 |

# 15. 公車頁面 UI 分析

![公車頁 Light](assets/bus_light.png){width=45%} ![公車頁 Dark](assets/bus_dark.png){width=45%}

![路線 Light](assets/route_light.png){width=45%} ![班表 Dark](assets/bus_schedule_dark.png){width=45%}

| 項目 | 觀察 | 建議 |
|---|---|---|
| AppBar | `AppCustomBar`，左右圓角方形按鈕容器、主色置中標題 | 作為次頁面標準 |
| 城市 / 搜尋 | 城市下拉 + 類型下拉 + 搜尋框，資訊層級清楚 | 搜尋框抽成共用元件 |
| 收藏切換 | 3 張外框卡片，第 3 張在 360dp 寬被裁切（截圖右緣） | 改為等分或可橫向捲動 Chip |
| 路線列表 | 路線名主色 16sp、起訖站 13sp 次文字 | 改為「往 ○○」單行，方向更直覺 |
| 方向切換 | 兩張卡片，選取為主色淡底 | 保留 |
| 到站膠囊 | 「即將到站」紅底白字、「N 分鐘」淡藍、「班次結束」灰 | 顏色集中為 `ArrivalStatus` Token |
| 高亮站名 | 固定 `Colors.blue[800]` + 陰影 | 深色模式對比僅 3.42:1，改 `primaryText` |
| 自動更新膠囊 | 底部模糊浮動，≤10 秒變橘 | 色彩改用 Token |
| 班表頁 | 頁首「非即時」提示、日期過期警示、外框時間格 | 已符合「即時與班表不混淆」原則 |
| 歷史 / 下一班子頁 | QA 前寫死白底，已改用主題色 | — |

# 16. Design System 設計規範

完整規範見 `docs/design_system.md`，以下為摘要。

## 16.1 色彩

| Token | Light | Dark | 對比（文字於背景） |
|---|---|---|---|
| primary | `#1A73E8` | `#64B5F6` | 4.31 / 8.88 |
| primaryText（新增） | `#1765CC` | `#90CAF9` | 5.33 / 11.24 |
| background | `#F8FAFD` | `#0B0B0D` | — |
| surfaceContainer | `#EEF3FB` | `#1E1E20` | — |
| card | `#FFFFFF` | `#1C1C1E` | — |
| textPrimary | `#1C1C1E` | `#F2F2F7` | 16.27 / 17.62 |
| textSecondary | `#5F6368` | `#AEAEB2` | 6.05 / 7.69（於卡片） |
| success | `#2E7D32` | `#81C784` | 5.13 / 8.46 |
| warning | `#ED6C02`（僅圖示）／文字 `#A84A00` | `#FFB74D` | 3.11（5.30）/ 9.83 |
| error | `#D32F2F` | `#EF9A9A` | 4.98 / 7.91 |

Light 主色 `#1A73E8` 用於 18sp 以下文字時未達 4.5:1，因此新增 `primaryText`。

## 16.2 字體、間距、圓角

- 字體：Display 32 / Headline 24 / Title 20・16・14 / Body 16・14 / Label 14・12 / Caption 12；到站時間 17sp w700 等寬數字。
- 間距：4・8・12・16・20・24・32。
- 圓角：Card / Dialog / BottomSheet 20；Button / Input 12；Chip full；小標籤 8。

## 16.3 共用元件決策

保留並推廣：`AppCustomBar`、`AppLoadingView`、`AppEmptyView`、`AppErrorView`、Material Button + Theme。新增：`AppCard`、`AppIconContainer`、`AppSectionHeader`、`ArrivalChip`、`showAppDialog`。不新增：`AppButton`、`AppTextField`、`AppListTile`（Theme 已足夠）。

# 17. 深色模式分析

| 項目 | 現況 | 結論 |
|---|---|---|
| 主題切換 | Light / Dark / System，SharedPreferences 保存、即時生效、有測試 | 完成 |
| 背景與階層 | `#0B0B0D` < `#1C1C1E` < `#1E1E20` < `#2C2C2E`，有測試 | 完成 |
| 寫死顏色 | `Colors.*` 642 處（含語意色如 `Colors.transparent`），`Colors.white/black` 約 220 處，`Color(0x…)` 177 處 | 主要風險 |
| 公車到站色 | RGBA 寫死，深色模式高亮站對比不足 | 需修正 |
| 地圖 | 未套用暗色 map style | 需修正 |
| 第三方元件 | `quickalert` 8 檔不受 Theme 控制 | 逐步替換 |
| Dialog / BottomSheet | Theme 已設定 `surfaceContainer` | 完成 |
| Loading / Error / Empty | 共用元件支援雙模式；舊頁面仍自行實作 | 部分 |
| 導覽列選取漸層 | `Colors.blueAccent` → `lightBlueAccent` 寫死 | 需修正 |

寫死顏色最多的檔案：`speedometer.dart`（42）、`commute_page.dart`（30）、`intercity_bus_page.dart`（25）、`bus_time_page.dart`（18）、`hsr_station_dialog.dart`（15）。

# 18. 架構優化建議

每項建議以相同欄位呈現：現況、問題、影響、建議方案、涉及檔案、預估修改範圍、修改風險、驗證方式。

## 18.1 P0 — 穩定性、安全性、核心功能

### A1. 移除 App 直連 MySQL

| 欄位 | 內容 |
|---|---|
| 現況 | `get_data.dart` 以 dart-define 帳密直連 MySQL（`mysql1` + `mysql_client`）；release APK 中可找到 DB host |
| 問題 | 任何人可從 APK 取得 DB 帳密；DB 必須對公網開放 |
| 影響 | 資料外洩、竄改、服務中斷；無法做存取控制與快取 |
| 建議方案 | 後端提供唯讀 REST API（路線、站牌、停車、YouBike、TRA/THSR 站點），App Repository 逐一切換；過渡期 DB 帳號改唯讀、限制來源 IP、輪替密碼 |
| 涉及檔案 | `database/get_data.dart`、`database/mysql_connection_manager.dart`、`config/app_config.dart`，以及 12 個使用 `executeQueryWithRetry / mysqlSelect` 的檔案 |
| 預估修改範圍 | 大（後端 + App 資料層），UI 不變 |
| 修改風險 | 中：資料格式需與現有 SQL 結果對齊 |
| 驗證方式 | `strings libapp.so` 無 DB host；各功能整合測試；後端 API 監控 |

### A2. 移除寫死的 API Key

| 欄位 | 內容 |
|---|---|
| 現況 | `secure_storage.dart:30` 寫死一組 key，啟動時寫入 SecureStorage；`getApiKey()` 從未被呼叫 |
| 問題 | 機密在 git 歷史與 APK 中 |
| 影響 | 金鑰外洩後無法追蹤濫用 |
| 建議方案 | 刪除寫死值與 `initializeApiKey()` 呼叫；在服務端撤銷該 key |
| 涉及檔案 | `lib/secure_storage/secure_storage.dart`、`lib/main.dart` |
| 預估修改範圍 | 小（2 檔） |
| 修改風險 | 低 |
| 驗證方式 | grep 無寫死字串；啟動流程測試通過 |

## 18.2 P1 — 重要架構與效能

### B1. 公車路線頁狀態移入 ViewModel

| 欄位 | 內容 |
|---|---|
| 現況 | `bus_time_page.dart` 2,421 行，載入、計時器、地圖 Marker、收藏、Dialog、歷史頁都在 Widget State |
| 問題 | 無法單元測試；context 跨 async；修改風險高 |
| 影響 | 公車是核心功能，每次修改都可能引入回歸 |
| 建議方案 | 建立 `BusRouteViewModel`（ChangeNotifier + `LoadState`），頁面只渲染；`BusDetailPage`、Dialog 拆到獨立檔 |
| 涉及檔案 | `features/bus/pages/bus_time_page.dart`、`bus_stop_info_page.dart`、`features/bus/state/` |
| 預估修改範圍 | 中（2 頁、約 3,600 行搬移） |
| 修改風險 | 中 |
| 驗證方式 | 新增 ViewModel 單元測試、Widget 測試、既有整合測試 |

### B2. 型別化到站狀態

| 欄位 | 內容 |
|---|---|
| 現況 | 到站狀態以 `stop["color"]` 字串（`0`、`2`、`min`、`l10n.text_317`）表示，兩個頁面各自用巢狀三元運算對應顏色 |
| 問題 | 狀態值與本地化文案耦合；顏色寫死 RGBA；深色模式高亮站對比 3.42:1 |
| 影響 | 文案或語系調整即可能破壞判斷；新增狀態需改多處 |
| 建議方案 | `ArrivalStatus` enum + `ArrivalEstimate` 值物件，由 `BusStopTimeFormatter` 產生；共用 `ArrivalChip` 元件與 Token 色 |
| 涉及檔案 | `bus_stop_time_formatter.dart`、`bus_time_page.dart`、`bus_stop_info_page.dart`、`nearby_stations_page.dart` |
| 預估修改範圍 | 中（4 檔） |
| 修改風險 | 低 |
| 驗證方式 | formatter 全狀態 × 中英文單元測試；Light/Dark 截圖 |

### B3. 修正依賴方向與循環依賴

| 欄位 | 內容 |
|---|---|
| 現況 | `database/` 4 個檔案 import `features/bus/model`；`features/auth` 與 `features/sync` 互相 import |
| 問題 | 基礎層依賴功能層；模組無法獨立建置與測試 |
| 影響 | 重構任一方都會牽動另一方 |
| 建議方案 | `BusRoute` 的 sqflite 存取移到 `features/bus/data`；`auth` 以 Stream/回呼通知 `sync`，不直接 import |
| 涉及檔案 | `database/bootstrap_service.dart`、`get_data.dart`、`sql/app_database.dart`、`sql/favorite_feature.dart`、`features/auth`、`features/sync` |
| 預估修改範圍 | 小（約 6 檔） |
| 修改風險 | 低 |
| 驗證方式 | `docs/reports/tools` 依賴分析不再出現反向邊與循環 |

### B4. 精準重建

| 欄位 | 內容 |
|---|---|
| 現況 | `NavigationBarApp` 監聽整個 `AppProvider` 並在 build 內 `print`；`TaiwanPass.build` 與 `home.dart:214` 監聽整個 `CityProvider`；全專案只有 1 個 `Selector` |
| 問題 | 城市/語言變更時，整個首頁殼與 Google Map 子樹重建 |
| 影響 | 首頁掉幀、耗電；release log 噪音 |
| 建議方案 | 改用 `context.select` 只監聽需要的欄位；移除 build 內 `print` |
| 涉及檔案 | `lib/main.dart`、`features/home/pages/home.dart` |
| 預估修改範圍 | 小（2 檔） |
| 修改風險 | 低 |
| 驗證方式 | DevTools rebuild 計數；切換城市時 `GoogleMap` 不重建 |

### B5. 統一錯誤處理與離線資料

| 欄位 | 內容 |
|---|---|
| 現況 | 只有 `MetroDataRepository`、`BusScheduleRepository` 會在失敗時回傳最後有效資料；`catch (_)` 52 處、`print` 70 處；`get_data.dart` 在資料層呼叫 `Fluttertoast` |
| 問題 | 離線時多數頁面空白；錯誤沒有上報；資料層顯示 UI |
| 影響 | 使用者無法分辨「沒資料」與「網路失敗」；Crashlytics 看不到實際失敗率 |
| 建議方案 | 所有 Repository 回傳 `DataResult<T>`（含 `isStale`、`fetchedAt`、錯誤分類）；`catch (_)` 改 `AppErrorHandler.recordNonFatal`；移除資料層 Toast |
| 涉及檔案 | `features/*/data/*_repository.dart`、`database/get_data.dart`、`features/common/state/` |
| 預估修改範圍 | 中（逐模組，先 bus、nearby、youbike） |
| 修改風險 | 低 |
| 驗證方式 | 離線整合測試顯示 stale 提示；Crashlytics 非致命錯誤分類統計 |

### B6. 大 JSON 離開 UI isolate

| 欄位 | 內容 |
|---|---|
| 現況 | `jsonDecode` 95 處、`compute` 6 處；bootstrap 在 UI isolate 解析 2,936 筆路線 |
| 問題 | 大型回應解析超過 16 ms frame budget |
| 影響 | 啟動後與搜尋時掉幀 |
| 建議方案 | > 32 KB 的回應統一用 `compute`（班表已實作，可抽成共用 helper） |
| 涉及檔案 | `database/bootstrap_service.dart`、`features/bus/data/get_bus_time.dart`、`features/metro/data/metro_api_v2.dart` |
| 預估修改範圍 | 小（3 檔） |
| 修改風險 | 低 |
| 驗證方式 | DevTools Timeline 無 > 16 ms 的解析 frame |

## 18.3 P2 — 維護性、擴充性、UI 一致性

### C1. 刪除死碼與未使用套件

| 欄位 | 內容 |
|---|---|
| 現況 | 14 個檔案（3,444 行）未被引用；9 個套件未使用 |
| 問題 | 分析與搜尋時誤導；增加升級與建置負擔 |
| 影響 | 誤改死碼、APK 體積與相依衝突風險 |
| 建議方案 | 刪除附錄 A 檔案與未使用套件 |
| 涉及檔案 | 附錄 A、`pubspec.yaml` |
| 預估修改範圍 | 小 |
| 修改風險 | 低 |
| 驗證方式 | `flutter analyze`、`flutter test`、release build |

### C2. Design System Token 補齊與對齊

| 欄位 | 內容 |
|---|---|
| 現況 | `textTheme` 的 body 18/16、title 22 與 `AppTypography` 16/14/20 矛盾；`SurfaceDecoration.card` 預設圓角 12 |
| 問題 | 同一層級文字在不同頁面大小不同 |
| 影響 | UI 不一致、深色模式對比不足 |
| 建議方案 | 依 `docs/design_system.md` 補 `primaryText`、`warningText`、`ArrivalStatus` 色、motion；`textTheme` 由 `AppTypography` 產生 |
| 涉及檔案 | `lib/const/regular_const.dart`、`app_colors.dart`、`app_design_tokens.dart`、`surface_decoration.dart` |
| 預估修改範圍 | 小（4 檔） |
| 修改風險 | 中：全域字級變動 |
| 驗證方式 | 主題單元測試、Light/Dark 截圖比對 |

### C3. 補齊共用元件

| 欄位 | 內容 |
|---|---|
| 現況 | 無 `AppCard`、`AppIconContainer`、`AppSectionHeader`；Dialog 使用不受 Theme 控制的 `quickalert` |
| 問題 | 各頁自行實作相同樣式 |
| 影響 | 重複程式碼、視覺不一致 |
| 建議方案 | 新增 `AppCard`、`AppIconContainer`、`AppSectionHeader`、`ArrivalChip`、`showAppDialog` |
| 涉及檔案 | `lib/widget/`（新檔） |
| 預估修改範圍 | 小 |
| 修改風險 | 低 |
| 驗證方式 | Widget 測試（Light/Dark、2x 字級、360dp） |

### C4. 城市清單統一

| 欄位 | 內容 |
|---|---|
| 現況 | 城市清單在 `main.dart`、`bus_page.dart`、`parking_page.dart`、`ev_station_page.dart` 各自定義 |
| 問題 | 新增城市或改名需改 4 處 |
| 影響 | 頁面間城市不一致 |
| 建議方案 | 全部改用 `TaiwanCity`（QA 已建立） |
| 涉及檔案 | 上述 4 檔 |
| 預估修改範圍 | 小 |
| 修改風險 | 低 |
| 驗證方式 | 城市單元測試、切換城市整合測試 |

### C5. 舊架構遷入 features

| 欄位 | 內容 |
|---|---|
| 現況 | `lib/pages.dart`、`lib/pages/`、`task/` 不在 features |
| 問題 | 模組邊界不清；直接使用資料層 |
| 影響 | 新人難以理解架構 |
| 建議方案 | 純搬移至 `features/profile`、`features/mileage`、`features/tools`，同時改用 Repository |
| 涉及檔案 | `lib/pages.dart`、`lib/pages/*`、`lib/task/*` |
| 預估修改範圍 | 中 |
| 修改風險 | 低 |
| 驗證方式 | 回歸測試、import 分析 |

### C6. 修正 context 跨 async

| 欄位 | 內容 |
|---|---|
| 現況 | `use_build_context_synchronously` 55 處 |
| 問題 | 頁面關閉後仍使用 context |
| 影響 | 偶發 `Looking up a deactivated widget` 例外 |
| 建議方案 | 加 `if (!context.mounted) return;` 或改由 ViewModel 處理導航 |
| 涉及檔案 | `route_planning_page`、`commute_page`、`nearby_stations_page`、`settings_page` 等 |
| 預估修改範圍 | 中 |
| 修改風險 | 低 |
| 驗證方式 | `flutter analyze` 該規則歸零 |

### C7. 統一快取實作

| 欄位 | 內容 |
|---|---|
| 現況 | 6 種快取實作；`CachedEntry` 同名兩份；`RequestCache` 無筆數上限 |
| 問題 | 行為不一致（TTL、失敗處理、持久化） |
| 影響 | 記憶體成長、維護成本 |
| 建議方案 | 合併 `CachedEntry`；`RequestCache` 加 LRU；檔案快取統一用 `ApiCache` |
| 涉及檔案 | `core/cache/*`、`features/metro/data/metro_cache.dart`、`features/common/state/request_cache.dart` |
| 預估修改範圍 | 小 |
| 修改風險 | 低 |
| 驗證方式 | 快取單元測試 |

### C8. 深色地圖與寫死顏色

| 欄位 | 內容 |
|---|---|
| 現況 | 地圖深色模式未套用暗色 style；`Colors.white/black` 約 220 處 |
| 問題 | 深色模式出現大片亮色地圖與白底元件 |
| 影響 | 深色模式體驗不一致、對比不足 |
| 建議方案 | 套用暗色 map style、Marker 白色描邊；依第 17 章清單清理寫死顏色 |
| 涉及檔案 | `features/home/widgets/home_map.dart`、`widget/map.dart`、第 17 章列出的檔案 |
| 預估修改範圍 | 中 |
| 修改風險 | 低 |
| 驗證方式 | Light/Dark 截圖、對比測試 |

### C9. 移除 quickalert

| 欄位 | 內容 |
|---|---|
| 現況 | 8 個檔案使用 `quickalert` |
| 問題 | Dialog 不受 Theme 控制 |
| 影響 | 深色模式與字級不一致 |
| 建議方案 | 改用 `showAppDialog` |
| 涉及檔案 | 8 個使用檔案 |
| 預估修改範圍 | 中 |
| 修改風險 | 低 |
| 驗證方式 | 截圖與 Widget 測試 |

## 18.4 P3 — 進階優化

### D1. 宣告式路由

| 欄位 | 內容 |
|---|---|
| 現況 | 15 個命名路由 + 45 處 `MaterialPageRoute` + 2 處 `PageRouteBuilder` |
| 問題 | 無 deep link、轉場不一致 |
| 影響 | 推播無法直接開啟指定頁 |
| 建議方案 | 導入 `go_router`，先從推播目標頁開始 |
| 涉及檔案 | `lib/main.dart`、各頁導航 |
| 預估修改範圍 | 中 |
| 修改風險 | 中 |
| 驗證方式 | 導航整合測試 |

### D2. 產生式 Model

| 欄位 | 內容 |
|---|---|
| 現況 | 498 處 `Map<String, dynamic>` |
| 問題 | 手寫解析易錯 |
| 影響 | 執行期型別錯誤 |
| 建議方案 | 以 `json_serializable` 產生 Model（先從 B2、B5 涉及的資料開始） |
| 涉及檔案 | 各 `model/` 目錄 |
| 預估修改範圍 | 中 |
| 修改風險 | 低 |
| 驗證方式 | Model 單元測試 |

### D3. CI 樣式守門

| 欄位 | 內容 |
|---|---|
| 現況 | 寫死顏色/字級數量沒有檢查 |
| 問題 | 新程式持續增加技術債 |
| 影響 | Design System 失效 |
| 建議方案 | CI 加入 grep 計數，數量不可增加 |
| 涉及檔案 | `.github/workflows/flutter_ci.yml` |
| 預估修改範圍 | 小 |
| 修改風險 | 低 |
| 驗證方式 | CI 執行結果 |

### D4. Golden test

| 欄位 | 內容 |
|---|---|
| 現況 | 只有部分頁面有 Widget 測試 |
| 問題 | 視覺回歸只能人工發現 |
| 影響 | 改 Token 時難以評估影響 |
| 建議方案 | 首頁、公車頁 Light/Dark golden |
| 涉及檔案 | `test/` |
| 預估修改範圍 | 小 |
| 修改風險 | 低 |
| 驗證方式 | CI golden 比對 |

### D5. Remote Config 功能開關

| 欄位 | 內容 |
|---|---|
| 現況 | 新功能（如班表）只能隨版本開關 |
| 問題 | 無法灰度發布 |
| 影響 | 問題功能無法即時關閉 |
| 建議方案 | 以 Remote Config 控制班表等功能 |
| 涉及檔案 | `firebase/`、功能入口 |
| 預估修改範圍 | 小 |
| 修改風險 | 低 |
| 驗證方式 | Console 切換驗證 |

# 19. 優化優先級

| 優先級 | 項目 | 理由 |
|---|---|---|
| P0 | A1、A2 | 安全性，影響所有使用者 |
| P1 | B1、B2、B3、B4、B5、B6 | 核心功能（公車）可維護性與效能 |
| P2 | C1–C9 | 一致性與技術債 |
| P3 | D1–D5 | 進階 |

最值得優化的 10 個方向：

1. 移除 App 直連 MySQL（A1）
2. 公車頁狀態移入 ViewModel（B1）
3. 型別化到站狀態 + `ArrivalChip`（B2）
4. 統一 `DataResult` 與離線資料（B5）
5. 精準重建，降低首頁重建範圍（B4）
6. 修正依賴方向與循環依賴（B3）
7. 刪除死碼與未使用套件（C1）
8. Design System Token 對齊與共用元件（C2、C3）
9. 深色地圖與寫死顏色清理（C8、17 章清單）
10. 大 JSON 離開 UI isolate（B6）

# 20. 未來開發路線圖

詳見 `docs/reports/architecture_optimization_roadmap.md`。

| 階段 | 時間 | 重點 |
|---|---|---|
| 短期 | 1–2 週 | A2、B4、B6、C1、C2、DB 帳號降權 |
| 中期 | 1 個月 | B1、B2、B3、B5、C3、C4、C8 |
| 長期 | 2–3 個月 | A1（後端 API）、C5、C6、C9、D1–D5 |

建議下一階段執行順序：A2 → C1 → B4 → C2/C3 → B2 → B1 → B5 → A1（與後端並行）。

# 附錄 A：死碼清單

| 行數 | 檔案 |
|---|---|
| 2,602 | `lib/pages/near_stop.dart` |
| 200 | `lib/pages/search.dart` |
| 136 | `lib/features/nearby_stations/pages/provider/nearby_stations_provider.dart` |
| 123 | `lib/features/bus/widgets/s2s_travel_time_panel.dart` |
| 122 | `lib/features/youbike/pages/bike_page.dart` |
| 67 | `lib/database/shared_perferences.dart` |
| 55 | `lib/features/bus/widgets/bus_alert.dart` |
| 54 | `lib/core/utils/mrt_color.dart` |
| 43 | `lib/features/railway/data/get_train.dart` |
| 20 | `lib/widget/select_view.dart` |
| 19 | `lib/features/railway/data/get_hsr.dart` |
| 1 | `lib/features/home/widgets/weather_card.dart`、`lib/features/railway/data/get_hsr_info.dart`、`lib/firebase/route_api.dart` |

判定方式：`docs/reports/tools/` 的 import 圖分析（以 `utf-8-sig` 讀檔，處理 8 個以 BOM 開頭的檔案），檔案未被任何 `import / export / part` 引用且不是 `main.dart`。初版分析未處理 BOM，曾把 `airport_repository.dart`、`settings_repository.dart`、`get_traffic.dart`、`load_state.dart` 誤列為死碼，已更正。

# 附錄 B：參考資料

- Flutter 官方架構指南（App architecture guide, docs.flutter.dev/app-architecture）
- Provider 套件文件（pub.dev/packages/provider）
- Material Design 3 色彩與字體規範（m3.material.io）
- WCAG 2.1 對比度 1.4.3 / 1.4.11
- TDX 公共運輸-公車 OAS 3.0.4（`docs/tdx/bus_daily_stop_timetable_oas_excerpt.json`）
- 本專案 QA 文件：`docs/qa_bug_list.md`、`docs/qa_beta_release_report.md`、`docs/design_system.md`

# 附錄 C：分析限制

1. 自建後端與 MySQL Schema 不在本 repo，相關結論僅依 App 端呼叫方式推斷。
2. 效能數據來自單一裝置（MI 9、Android 11）與 profile build；記憶體只量測啟動後 PSS，未做長時間使用量測；未進行網路節流實測。
3. 截圖受 MIUI 系統顯示設定影響整體偏暗約 18%，色值以程式碼為準。
4. 統計數字以 `grep` / import 分析取得，`Colors.*` 包含 `Colors.transparent` 等合理用法，僅作趨勢參考。
5. iOS 平台未審查。
6. 本報告未修改任何架構程式碼；Design System 為規範與變更計畫，尚未實作。
7. 審查期間實機上的 App 於 2026-11-19 23:24 被重新安裝為 debug build（`firstInstallTime` 重設），因此導覽頁重新出現；這是重新安裝造成，不是 App 的偏好設定錯誤。第 14、15 章截圖即來自該 build。

# 頁面盤點（PAGE_INVENTORY）

- 日期：2026-12-10；分支 `feature/i18n-design-system`（含 197 個未提交檔案的工作區）
- 方法：靜態掃描 `lib/features/**/*_page.dart`、`lib/main.dart` 的 `AppRoutes` 與 `MaterialPageRoute` 推頁，加上主機爬蟲實際到達的 44 個頁面／彈出視窗（`test/reports/results/host.json`）
- 數量：頁面檔 37 個；`showDialog`／`showAppDialog`／日期選擇器 62 處、BottomSheet（含 `DraggableScrollableSheet`）25 處、Tab／PageView 45 處、Popup／Dropdown 53 處、Drawer 0

## 1. 底部導覽（`TaiwanPass`）

| Tab | 頁面 | 主要資料 |
|---|---|---|
| 0 首頁 | `home.dart`（地圖、交通格狀入口、YouBike 底部面板、天氣、交通快訊） | `BikeProvider`（`/api/bike/stations`、TDX Bike）、天氣、`/api/tdx/...` |
| 1 通勤 | `commute_page.dart`（`Commute`） | `RailwayProvider`、到站提醒 |
| 2 附近 | `nearby_stations_page.dart`（最快／公車站／捷運站／火車站／高鐵站；第二頁站牌詳情） | 後端 `/api/bus/*`、TDX 代理、捷運目錄與看板 |
| 3 我的 | `info_pages.dart` → 足跡、里程、設定 | Firebase Auth／Firestore、SQLite |

## 2. 具名路由（`AppRoutes`）

| 路由 | 頁面 | Release 是否註冊 |
|---|---|---|
| `bus` | `Bus`（收藏路線／收藏站牌／接駁車／路線規劃） | ✅ |
| `IntercityBus` | `IntercityBus`（台灣好行、公路客運） | ✅ |
| `metro` | `Metro`（地圖、規劃、路線、附近） | ✅ |
| `train` | `Train`（臺鐵） | ✅ |
| `HSR` | `HSR`（高鐵） | ✅ |
| `plane` | `Plane`（機場航班） | ✅ |
| `notification` | `NotificationPage` | ✅ |
| `bike` | YouBike | ✅ |
| `EVStation` | `EVStation` | ✅ |
| `parking` | `Parking` | ✅ |
| `traffic` | `Traffic` | ✅ |
| `speedometer` | `Speedometer` | ✅ |
| `taxi` | `TaxiPage` | ✅ |
| `/auth/login`、`/auth/profile` | `LoginPage`、`ProfilePage` | ✅ |
| `test`、`/debug/design-system` | `MetroMapScreen`、`DesignSystemGallery` | ❌ 只在 Debug（`kDebugMode`） |
| `/debug/diagnostics` | `DiagnosticsPage` | 依 `AppDiagnostics.enabled` |

## 3. 推頁關係（`MaterialPageRoute`）

| 來源 | 目的地 |
|---|---|
| `bus_page` | `BusStopInfo`、`BusTime` |
| `bus_stop_info_page` ↔ `bus_time_page` | 互推 |
| `commute_page` | `BusTime`、`HSRSchedulePage`、`TrainSchedulePage` |
| `nearby_stations_page` | `BusTime`、臺鐵車站頁 |
| `nearby_hsr_section`、`hsr_page` | `HsrStationPage`、`HSRSchedulePage` |
| `train_page` | `TrainSchedulePage`、路線頁 |
| `info_pages` | `FootprintPage`、`MileagePage`、`SettingsPage` |
| `mileage_page` | `MileageHistoryPage`、`RailQrScannerPage`（相機） |
| `settings_page` | `LegalPage`（隱私權政策、條款） |
| `ev_station_page`、`parking_page` | 各自的 `StationDetailPage` |
| `traffic_page` | `FreeWayInfoPage` |
| 公車站牌頁、首頁 YouBike | `YouBikeStationPage` |
| 客運頁 | `TaiwanTripRoutePage` |
| 啟動 | `SplashPage` → `OnboardingPage`（首次）→ `TaiwanPass` |

## 4. 各頁彈出元件與資料依賴

| 頁面 | Dialog | Sheet | Tab | 選單 | 依賴 |
|---|---|---|---|---|---|
| airport_page | 0 | 0 | 6 | 8 | airport_provider（`/api/airports`） |
| auth：login／register／forgot／profile | 0／0／0／2 | 0 | 0 | 0 | auth_provider、cloud_sync_provider |
| bus_page | 1 | 1 | 5 | 6 | bus_provider、bus_search_service |
| bus_time_page | 4 | 1 | 5 | 1 | bus_route_view_model、到站／下車提醒 |
| bus_stop_info_page | 2 | 0 | 4 | 1 | bus_provider |
| bus_schedule_page | 0 | 0 | 0 | 2 | DailyStopTimeTable（臺中／桃園／高雄） |
| route_planning_page | 5 | 0 | 3 | 2 | bus_provider、`/api/maas/routing` |
| intercity_bus_page、taiwan_trip_route_page | 0 | 0 | 2／2 | 0 | TDX Tourism、InterCity |
| metro_page | 0 | 0 | 5 | 0 | `/api/metro/v2/catalog`、TDX Rail/Metro |
| nearby_stations_page | 1 | 3 | 5 | 1 | 後端公車、捷運看板、附近最快 |
| commute_page | 2 | 1 | 4 | 0 | railway_provider |
| train_page／train_schedule_page | 5／2 | 0／1 | 6／0 | 0 | railway_provider、`/api/rail/tra/*` |
| hsr_page／hsr_schedule_page／hsr_station_page | 3／2／0 | 0 | 2／0／0 | 0 | railway_provider、`/api/rail/hsr/*` |
| ev_station_page | 0 | 1 | 0 | 3 | TDX EV |
| parking_page | 0 | 1 | 0 | 3 | TDX Parking |
| footprint_page | 1 | 2 | 2 | 0 | footprint_provider |
| mileage_page／mileage_history_page | 3／2 | 0 | 0 | 0 | mileage_history_provider（SQLite＋Firestore） |
| settings_page | 4 | 0 | 0 | 0 | settings_provider |
| speedometer_page | 5 | 0 | 0 | 7 | GPS |
| traffic_page | 0 | 1 | 0 | 0 | traffic_provider |
| taxi_page | 0 | 0 | 0 | 0 | taxi_provider |
| youbike_station_page | 0 | 0 | 0 | 0 | get_bike、nearby_bike_service |
| notification_page、legal_page、onboarding、splash | 0 | 0 | 0～1 | 0 | — |

## 5. 爬蟲到達情形

主機爬蟲 40 個起點全部到達（含離線首頁、離線公車、公車 500），共探索 44 個頁面／彈出視窗、670 個動作。未直接到達、只靠單元／Widget 測試覆蓋的：登入後才有的雲端同步狀態、相機掃描頁（需實機相機）。

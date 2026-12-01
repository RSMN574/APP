# 第二期：App 改用後端唯讀端點（取代 MySQL 直連）— 驗證紀錄

日期：2026-12-01

## 1. 正式後端部署狀態（唯讀 GET，`SERVICE_URL`）

| 端點 | 結果 |
|---|---|
| `/api/bus?city=`（既有） | 200 |
| `/api/bus/names`、`/api/bus/lookup`、`/api/bus/stations/search`、`/api/rail/*`、`/api/bike/stations`、`/api/parking/offstreet`、`/api/ev/stations` | **404：第一期端點尚未部署** |

→ App 端改動在後端部署前，公車路線名稱、站牌搜尋、臺鐵／高鐵車站、YouBike 站點、停車、充電站會顯示錯誤畫面（可重試），**必須先部署後端再發版**。

## 2. 本機後端（server 專案，port 3999，連既有資料庫，只做唯讀 GET）＋ App 實際解析程式

以暫時的 `flutter test` 檔呼叫 App 的 Service／Repository（`BackendClient` 指向 `http://localhost:3999`），驗證後刪除。伺服器日誌 0 筆錯誤。

| App 函式 | 結果 | 筆數／樣本 |
|---|---|---|
| `getBusRoute(Taichung)` | ✅ | 391 條 `BusRoute` |
| `getBusRoute(InterCity)` | ✅ | 496 條 |
| `BusRouteService.fetchRouteById` | ✅ | 300 路 |
| `getBusStopOfRoute` | ✅ | 2 個方向，`sum`（歷史 `$top`）＝50，`Direction`＝`'0'`（字串，與 mysql_client 相同） |
| `fetchRouteNames` | ✅ | 391 |
| `fetchRouteDetail`（存在／不存在） | ✅ | 資料列／`null` |
| `fetchRouteWithStops(300)` | ✅ | route＋2 方向，`Stops` 為 JSON 字串 |
| `fetchRoutesByNames`（含 1 個不存在） | ✅ | 2 |
| `fetchRouteByName(city=all)` | ✅ | 1 |
| `fetchTaiwanTripRouteDetail(502)` | ✅ | `TAO11892` |
| `searchStopNames`（臺中「市政府」／InterCity「台中」） | ✅ | 6／1 |
| `searchTaiwanTripStopNames(烏來)` | ✅ | 1 |
| `GetBusStopInfo(臺中市政府)` | ✅ | 2 |
| `NearbyStationService.fetchRoutesByNames` | ✅ | 2 |
| `TraStationService.fetchStations` | ✅ | 244 |
| `fetchTrainStationFacility(1000)` | ✅ | 2 列（[0] 設施、[1] 車站，與原本串接順序相同） |
| `getNearTrainStation`（臺中市政府） | ✅ | 5 站，最近為五權 |
| `ThsrStationService.fetchStations` | ✅ | 12（`StationName` 為 text 欄位，字串解析正常） |
| `BikeRepository.fetchStations(Taichung)` | ✅ | 1,842（容量、座標解析正常） |
| `ParkingRepository.offStreetCarParks(Taichung)` | ✅ | 223 |
| `offStreetCarParks(PenghuCounty)` | ✅ | 後端 404 → `[]`（該縣市沒有資料表＝沒有資料） |
| `EvStationRepository.stations`／`chargingPoints` | ✅ | 91／0（第一站沒有充電槍資料） |
| `/api/rail/stations/find`（hsr、台中） | ✅ | 1040 |
| `/api/rail/tra/mileage` | ✅ | 404 → `null`（App 沿用直線距離） |

共 28 項，全部符合預期。

## 3. 主機測試

- `flutter test`：621 項全部通過（新增 `test/core/network/backend_client_test.dart`、`test/audit/backend_mysql_migration_test.dart`）。
- `flutter analyze`：0 error。
- 實機整合情境、實機正式資料探針：**待外部驗證**（需後端部署＋MI 9 解鎖）。

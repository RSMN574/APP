# 資料載入完整性稽核

更新：2026-11-24 ｜ 裝置：Xiaomi MI 9（`f4d57688`，位於臺中）｜ 正式後端、TDX、MySQL

## 1. 方法

1. **正式資料探針**（`integration_test/live_data_probe_test.dart`，需要 `--dart-define=LIVE_PROBE=true`，不在預設測試內）：
   - 在實機直接呼叫 App 實際使用的 Repository 與服務（與 `ProviderSetup` 相同的建構方式）；
   - 每個來源呼叫一次，記錄筆數、毫秒、第一筆樣本或錯誤分類；
   - 輸出先經過 `AppErrorHandler.sanitize`，**不含 Token 或連線資訊**。
2. **逐層追蹤**：API／DB → Service → Model → Repository → Provider／ViewModel → Widget。沒有資料或錯誤時，在對應層找出原因。
3. **錯誤情境**（主機）：以 fixtures 模擬離線與 500，確認「失敗」不會變成「空資料」（`test/audit/data_error_propagation_test.dart`，6 項）。

## 2. 正式資料來源狀態（第 2 次探針，全部通過）

| 功能 | 來源 | 資料流 | 結果 | 毫秒 |
|---|---|---|---|---|
| 公車路線（臺中） | MySQL `Bus.bus_route` → 本地 SQLite | `BusRepository.fetchRoutes` | ✅ 391 條 | 2,402 |
| 路線站序（300） | MySQL | `fetchRouteWithStops` | ✅ 路線＋站序 | 234 |
| 預估到站（300） | TDX `/v2/Bus/EstimatedTimeOfArrival/City/Taichung/300` | `fetchBusTime` | ✅ 50 筆（含車牌、站名） | 1,964 |
| 車輛即時位置（300） | TDX `/v2/Bus/RealTimeByFrequency/...` | `fetchBusRealtimePosition` | ✅ 22 輛 | 231 |
| 發車時刻表（300） | TDX DailyStopTimeTable | `BusScheduleRepository.load` | ✅ | 692 |
| 站牌資訊（臺中市政府） | MySQL＋TDX | `BusRepository.loadStopInfo` | ✅ | 564 |
| 附近公車站牌 | MySQL | `NearbyStationsRepository` | ✅ 13 站 | 177 |
| 附近臺鐵車站 | MySQL | 同上 | ✅ 5 站 | 137 |
| GPS 行政區 | TDX GeoLocating | `TdxDistrictLookupService` | ✅ Taichung | 641 |
| 捷運目錄 | 後端 v2 | `MetroDataRepository.loadCatalog` | ✅ 278 個車站群組 | 1,301 |
| 捷運看板 臺北車站 BL12 | TDX LiveBoard／StationTimeTable／Frequency／FirstLast | `TdxMetroStationBoardRepository` | ✅ 第 1 次：**即時** 1 筆；第 2 次：沒有即時，退回**預定** 12 筆＋班距＋首末班 | 1,196 |
| 捷運看板 臺中 G10 | TDX（OAS 不支援 TMRT 的 LiveBoard／StationTimeTable） | 同上 | ✅ 沒有即時（依 OAS），有班距＋首末班 | 367 |
| 捷運看板 高雄 R11 | TDX | 同上 | ✅ **即時** 2 筆＋預定 6 筆 | 469 |
| YouBike 站點（臺中／臺北） | MySQL `Bike.bike_station` | `BikeRepository.fetchStations` | ✅ 1,842／1,823 站 | 1,163／1,089 |
| YouBike 即時車位 | TDX `/v2/Bike/Availability/City/Taichung` | `fetchAvailability` | ✅ | 136 |
| 臺鐵車站時刻（臺北 1000） | TDX | `RailwayRepository.trainStation` | ✅ 315 班 | 469 |
| 臺鐵起訖（臺北 → 臺中） | 後端 | `traOdTimetable` | ✅ 直達＋轉乘 | 1,048 |
| 臺鐵車次（152） | TDX v2 DailyTimetable | `traTrain` | ✅ | 173 |
| 高鐵起訖（南港 → 臺中） | TDX | `hsrRoute` | ✅ 71 班 | 464 |
| 機場資訊／桃園抵達 | 後端／TDX | `AirportRepository` | ✅ 14 座機場／70 班 | 779／181 |
| 停車（臺中） | TDX | `ParkingRepository` | ✅ 1,169 場 | 552 |
| 充電站 | 後端 | `EvStationRepository` | ✅ 91 站 | 126 |
| 國道即時事件 | TDX `/v1/Traffic/RoadEvent/LiveEvent/Freeway` | `TrafficRepository` | ✅ 30 筆 | 130 |
| 營運通阻 | TDX | `TransitAlertRepository` | ✅（1～7 筆，依時間） | 234 |
| 天氣（臺中市） | 中央氣象署 | `WeatherRepository` | ✅ | 284 |

第 1 次探針有 2 項異常，都是**探針參數錯誤**，App 本身正確：
- YouBike 車位：探針傳了 `stationUID`，App 實際傳的是 `stationID`；
- 臺中捷運：探針用了 fixture 的站碼 `110`，正式站碼是 `G10`。

修正探針後全部通過。

## 3. 沒有載入或顯示錯誤的資料（已找到故障層並修正）

| 頁面／資料 | 故障層 | 現象 | 修正 |
|---|---|---|---|
| **行車資訊**：前方事件、最近交流道、CMS、時速 | **Widget**（示範程式寫死或隨機產生） | 顯示捏造的施工與事故；每 5 秒紅色警示 | 改接 TDX 國道即時事件；移除沒有資料來源的卡片（bug_audit B1） |
| 國道事件、附近臺鐵、公車站序、路線查詢、臺鐵車站設施 | **Service**（`catch` 回傳空值） | 離線時顯示「沒有資料」 | 改為拋出 → UI 顯示錯誤與重試（B2） |
| 臺鐵車次查詢 | **Service**（任何錯誤回傳 `null`） | 網路錯誤顯示「查無此車次」 | 空結果才回 `null`（B3） |
| 臺鐵車站時刻表、車次即時位置 | **Service**（`catch` 回傳 `[]`） | 失敗時顯示「沒有班次」或「沒有即時資料」；車次時刻頁的 `'error'` 狀態永遠不會出現 | 改為拋出；車站時刻頁有錯誤畫面，車次時刻頁顯示「即時資料無法取得」 |
| 航空頁（主機測試） | **測試 fixture**（形狀與正式資料不同） | 主機上永遠載入失敗，成功狀態從未被測試 | 修正 fixture（B16） |
| NearStation 捷運（上一輪） | Repository／Adapter | 沒有資料 | 已在上一輪修正，本次實機與探針再次確認 |

## 4. JSON 解析

| 項目 | 結果 |
|---|---|
| 公車、捷運、YouBike、臺鐵、高鐵、機場、停車、充電站、國道事件的正式回應 | 探針全部成功解析成 Model（沒有型別錯誤） |
| `AirportData.transportRoute` | 正式資料是陣列；fixture 寫成物件（已修正 fixture） |
| `TraTrainService` | 原本 `jsonDecode(body)[0]` 遇到空陣列丟 `RangeError`，又被吞成 `null`；現在先判斷是否為空陣列 |
| 捷運 `EstimateTime` | OAS 允許 null；null 時不顯示分鐘數（上一輪已有測試） |

## 5. 城市對應

| 項目 | 結果 |
|---|---|
| TDX City 參數 | 公車、YouBike、停車都使用 `TaiwanCity.tdxCityName`（例如 `Taichung`）；MySQL 使用 `cityCode`（`TXG`），由 `convertCityCode` 轉換。探針的 YouBike 臺中與臺北站點、停車、公車都回傳正確城市的資料 |
| GPS → 城市 | TDX GeoLocating 回傳 `Taichung`，與 `TaiwanCity` 對應正確 |
| 不支援的城市 | 停車、充電站、公車只列出 `supporting(type)` 的縣市；公車時刻表對不支援的縣市顯示「不支援」（`BusScheduleUnsupportedCityException` → `unsupported`，不顯示重試） |
| 切換城市是否重新取得資料 | 整合情境「city: GPS in another city switches ...」「city: manual choice holds ...」通過（主機與實機） |

## 6. 資料狀態

規格要求的狀態：Initial、Loading、Success、Empty、Error、Refreshing（保留舊資料）、Offline（快取＋提示）、Stale（標示可能過期）。

| 頁面 | Loading | Empty | Error＋重試 | Refreshing 保留舊資料 | Offline／Stale 標示 |
|---|---|---|---|---|---|
| 捷運看板、NearStation 捷運 | ✅ | ✅ 暫無即時資訊 | ✅ | ✅ `LoadState.error(previous)` | ✅ 更新時間；目錄有 ETag 與檔案快取 |
| 公車時刻表 | ✅ | ✅ | ✅ | ✅ | ✅ 資料時間與快取 |
| 營運通阻 | ✅ | ✅ | ✅ | ✅ 部分來源失敗時保留可用資料 | ✅ |
| 公車路線到站 | ✅ | ✅ | ✅（ViewModel 錯誤狀態） | ⚠️ 未逐一驗證 | ⚠️ |
| 行車資訊（本次） | ✅ | ✅ 沒有事件資料 | ✅ `AppErrorView` | ❌ 重新整理時清空 | ❌ |
| 附近公車與臺鐵、臺鐵車站時刻、高鐵、機場、停車、充電站、YouBike、天氣 | ✅ | ✅ | ✅ | ❌ 多數用 `FutureBuilder`，重新整理失敗時整塊換成錯誤 | ❌ |

**API 失敗不會再被誤判為空資料**（第 3 節的所有路徑都已修正，並由主機測試與爬蟲確認）。但「重新整理保留舊資料」「離線提示」「資料時間標示」仍只有少數頁面具備。統一做法（共用的 `LoadState`＋`RequestCache` 保留上次成功資料）屬於架構調整，依本次「不做大型重構」的原則列入路線圖（P2）。

## 7. 快取與更新

| 層 | 機制 | 失敗處理 |
|---|---|---|
| `RequestCache`（捷運看板、停車、路況、臺鐵等 Provider） | TTL＋同時請求合併 | 失敗不快取（已確認 `onError → remove`） |
| `TtlFutureCache`（附近站點） | TTL＋同 key 合併 | 同上 |
| `ApiCache`（檔案；捷運目錄） | ETag／過期判斷 | 讀取失敗視為沒有快取 |
| SQLite（公車路線、收藏、行程） | bootstrap 寫入 | 離線時讀本地 |
| 機場清單 | Provider 內 `_loaded`；`ChangeNotifierProvider` 延遲建立 | 啟動時 0 次、第一次進入航空頁 1 次（`test/audit/startup_requests_test.dart` 實測） |

## 8. 待外部驗證

- 臺北捷運「即時」標籤在實機畫面上的呈現：探針第 1 次確認 TDX 有即時資料，但畫面只在臺中實機驗證過。
- 天氣服務：測試環境顯示「天氣服務尚未設定 API 金鑰（WEATHER_API_KEY）」，正式金鑰由 `dart_defines.json` 提供，探針確認可取得資料。
- 推播與 Firestore 雲端同步：需要登入帳號與 Firebase Console，未驗證。

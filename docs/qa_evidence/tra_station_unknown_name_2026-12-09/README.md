# 臺鐵車站頁顯示「未知車站」— 根因與修正（2026-12-09）

## 症狀

臺鐵車站頁（`StationPage`）「主頁」分頁的車站資訊卡標題顯示「未知車站」（`text_160`），
車站平面圖、電梯資訊也從不出現。

## 「未知車站」的使用處（`text_160`）

| 位置 | 來源 | 結論 |
|---|---|---|
| `train_page.dart` 車站資訊卡標題 | `/api/rail/tra/stations/:id/facility` 的 `facility[0]['StationNameZh_tw']` | **根因**：欄位不存在 |
| `train_page.dart` 起訖站選擇（2 處） | `TraStationService.fetchStations` → `json.decode(StationName)` | 正常（legacyRow 把物件轉回 JSON 字串） |
| `hsr_page.dart`（2 處） | `ThsrStationService.fetchStations` | 正常 |
| `hsr_schedule_page.dart` | TDX 停靠站 `StationName` | 正常 |

## 根因（證據）

- 正式後端實測（`live_facility_shape_probe.txt`，20 站含 0900／1000／3300／4400 與隨機 16 站）：
  每站 `facility` 1 筆，欄位只有 `StationID, StationName, Toilets, Elevators, FacilityMapURLs,
  InformationSpots, DrinkingFountains`；`StationName` 是 `{Zh_tw, En, Ja, Kr}` 物件，
  `FacilityMapURLs`／`Elevators` 是陣列。**沒有任何一站有 `StationNameZh_tw`。**
- `live_facility_1000_sample.txt`：臺北站完整回應節錄。
- 頁面卻讀舊 MySQL 攤平欄位 `StationNameZh_tw`／`StationNameEn`、`FacilityMapURLs{i}MapURL`、
  `Elevators0Description`（MySQL 直連時代的資料表形狀；改由後端同步 TDX v3 後已是巢狀 JSON 欄位）
  → 站名永遠是空字串 → 落到 `text_160`；平面圖與電梯也全部消失。
- 測試沒抓到：`fixtures.dart` 的 `backend-tra-facility` 照舊攤平形狀寫。
- 另一個隱患：頁面以 `data[0]`＝設施、`data[1]`＝車站的位置讀取，設施為空時 `data[1]` 會 RangeError。

## 修正

- 新增 `lib/features/railway/data/model/tra_station_facility.dart`（`TraStationFacility`、`TraFacilityMap`）：
  直接解析 `{facility, station}`，站名以車站主檔為準、主檔缺少才用設施的站名；JSON 欄位可為物件或 JSON 字串。
  `station` 為空 → `null`（查無此站）；形狀不符 → `BackendException(ErrorCode.parse)`。
- `fetchTrainStationFacility` → `TraStationService` → `RailwayRepository` → `RailwayProvider`
  一路改回傳 `TraStationFacility?`。
- `train_page.dart` 車站資訊頁：`null` → 空狀態（暫無車站資訊）、錯誤 → 既有錯誤畫面（載入失敗），
  只有資料成功載入但兩種語言都沒有站名時才顯示「未知車站」；平面圖改列出全部 `FacilityMapURLs`，
  電梯列出全部 `Elevators` 描述。移除不再使用的 `_localizedRailField`。
- `test/interaction/support/fixtures.dart` 的 `backend-tra-facility` 改成正式後端形狀，依網址的站碼回應，
  未知站碼回空清單。

## 測試

| 測試 | 修正前 | 修正後 |
|---|---|---|
| `test/features/railway/tra_station_info_page_test.dart`（4 項 Widget） | ❌ 2 項失敗（找到「未知車站」、英文頁沒有 Taipei） | ✅ 4/4 |
| `test/features/railway/tra_station_facility_test.dart`（5 項單元：巢狀、legacyRow 字串、無設施、查無此站、格式錯誤拋出） | — | ✅ 5/5 |
| `test/audit/backend_mysql_migration_test.dart`（改新形狀斷言＋查無此站為 null） | — | ✅ |
| 全部主機測試 `flutter test`（`flutter_test_full.log`） | — | ✅ 1199 項全部通過 |
| `flutter analyze`（railway、get_data、相關測試） | — | 0 error；變更處無新增 warning（train_page 的 2 個 warning 為既有） |

## 待外部驗證

- 實機 MI 9：從臺鐵頁點車站 → 主頁分頁顯示站名、平面圖、電梯資訊（主機測試已用正式形狀 fixture 驗證）。
- 後端 `jobs/lib/tdxSync.js` 註解仍寫 `Station_StationFacility` 為攤平欄位，與實際資料表不符（server repo，非本批範圍）。

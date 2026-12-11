# 第三十五批證據：分鐘進位、跨交通轉乘、票價隨城市、台灣好行、OSM 標示、隱私權政策、啟動畫面（2026-12-09）

## 正式資料探測（經後端 TDX 代理，未直連 TDX）

| 端點 | 結果 |
|---|---|
| `Bus/RouteFare/City/{City}`（`$select=RouteID,FarePricingType,IsFreeBus,SectionFares`） | 逐縣市探測：`Keelung`、`Tainan`、`LienchiangCounty` 回 400（TDX 未提供）→ `BusFareService.unsupportedCities` 不送請求，畫面顯示「TDX 目前沒有提供 X 的票價資料」 |
| `Tourism/Bus/Route/TaiwanTrip` | 92 條路線（去重 RouteUID），`TaiwanTripName` 為路線名稱、HTML 實體需解開（如 `&amp;`） |
| `Tourism/Bus/{StopOfRoute,Shape,EstimatedTimeOfArrival}/TaiwanTrip`＋`$filter=RouteUID eq 'X'` | 皆 200；ETA 同站同方向有多筆，取最小 `EstimateTime` |
| 進階 `Bike/Station/NearBy`、`Bike/Availability/NearBy`（`$spatialFilter=nearby(lat,lng,300)`） | 200；兩者以 `StationUID` 合併 |

## 主機測試

- `test/features/bus/batch34_transit_features_test.dart`（15 項）：分鐘進位（59／60／75／125、中英、高鐵「N 分」）、`EstimateTime` 4500 秒顯示「1 小時 15 分」且 `etaMinutes`=75、站位解析、票價眾數與免費路線、不受理縣市不發請求、`$select` 經代理、500 拋出、YouBike 合併排序、台灣好行解析與 ETA 取最小。
- `test/features/bus/batch34_widgets_test.dart`（7 項）：票價說明「全部」只提示、切換縣市重新載入、失敗可重試且不顯示「沒有資料」、公路客運靜態說明；附近 YouBike 空／資料／錯誤、站牌頁轉乘列無資料時隱藏。
- `test/core/map/app_map_view_test.dart`（新增 2 項）：OSM 標示顯示／`showAttribution:false`／載入失敗時不顯示；全螢幕地圖標示避開手勢列、頁面中間的地圖卡片不額外內縮。
- `test/goldens/goldens/legal_*.png`：隱私權政策定稿後更新（含另一個 session 的「我的足跡」段落）。

## 隱私權政策輸出

`python scripts/privacy_policy_export.py` 由 ARB 產生 `docs/legal/privacy_policy_{zh,en}.{md,html}`（12 段，最後更新 2026-12-09）。HTML 需放到公開網址後填入 Play Console（待外部驗證）。

## QA

`qa_check.ps1 -Online` 報告：見同資料夾 `qa_check_report.md`。

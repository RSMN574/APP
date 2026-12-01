# TDX 市區公車每日站別時刻表（DailyStopTimeTable）OAS 分析

- 分析日期：2026-11-19
- 規格來源：TDX 官方 OAS 3.0.4「公共運輸-公車 v2」
  - Swagger UI：<https://tdx.transportdata.tw/api-service/swagger/basic/>
  - OAS 原始檔（Swagger UI 說明區「API OAS文本」連結）：
    <https://tdx.transportdata.tw/webapi/File/Swagger/V3/2998e851-81d0-40f5-b26d-77e2f5ac4118>
  - 本次使用的檔案即上述 URL 下載的 `swagger-V3-2998e851-…json`（516 KB），未經修改。
  - 與本功能相關的原文節錄：[`docs/tdx/bus_daily_stop_timetable_oas_excerpt.json`](tdx/bus_daily_stop_timetable_oas_excerpt.json)
- 實測：2026-11-19 以專案 Token 服務取得的 TDX Token 呼叫正式 API（原始回應存於 `test/fixtures/tdx/`）

## 1. 官方 OAS Path

Server：`https://tdx.transportdata.tw/api/basic`

| Method | Path | operationId | 說明 |
|---|---|---|---|
| GET | `/v2/Bus/DailyStopTimeTable/City/{City}` | — | 指定縣市全部路線 |
| GET | `/v2/Bus/DailyStopTimeTable/City/{City}/{RouteName}` | `CityBusApi_DailyStopTimeTable_2437_1` | 指定縣市、路線名稱 |

同一份 OAS 另有 `/v2/Bus/Schedule/City/{City}[/{RouteName}]` 與 `/v2/Bus/Schedule/InterCity[/{RouteName}]`（路線班表，含平/假日服務日）。本次依需求只整合 DailyStopTimeTable。

## 2. Request Parameters

| 名稱 | 位置 | 必填 | 型別 | 說明 / 實測 |
|---|---|---|---|---|
| `City` | path | ✅ | string enum | **只允許 `Taichung`、`Taoyuan`、`Kaohsiung`**。實測 `Taipei` 回 HTTP 400：`City: 'Taipei' is not accepted but Taichung, Taoyuan, Kaohsiung` |
| `RouteName` | path | ✅ | string | 繁中路線名稱。**實測為「包含」比對**：`Taoyuan/1` 回傳 `16`、`T102`；`Kaohsiung/紅3` 回傳 `紅35`、`紅31`、`紅3林園幹線`… 共 19 筆 |
| `$select` | query | | string | OData，實測可用 |
| `$filter` | query | | string | OData，實測 `RouteID eq '3010'`、`RouteName/Zh_tw eq '1'` 均可精確過濾 |
| `$orderby` | query | | string | OData |
| `$top` | query | | integer（Swagger 預設 30） | 實測未帶時回傳全部；`$top=2` 生效 |
| `$skip` | query | | string | OData |
| `health` | query | | `true`/`false` | 回傳 HTTP **299** 與 `DisplayHealth`（實測 Inbound `Status:0 不明錯誤`、Outbound `Status:1`） |
| `$format` | query | ✅ | `JSON`/`XML` | 必填 |

另：回應帶 `Last-Modified`，OAS 註明可用 `If-Modified-Since` 取得 304。

## 3. Response Schema

`200 application/json`：`BusDailyStopTimeTable[]`

### BusDailyStopTimeTable

| 欄位 | 型別 | 必填 | Nullable | 說明 |
|---|---|---|---|---|
| BusDate | string(date-time) | ✅ | | 適用日期（營運日），例 `2026-11-18T00:00:00+08:00` |
| RouteUID | string | ✅ | | `{業管機關簡碼}{RouteID}` |
| RouteID | string | ✅ | | 路線代碼（與 Route API 相同） |
| RouteName | NameType | ✅ | | `Zh_tw`(必填) / `En` |
| OperatorID | string | ✅ | | 業者代碼 |
| OperatorCode | string | | ✅ | 業者簡碼（實測桃園 T102 缺此欄位） |
| SubRouteUID / SubRouteID | string | ✅ | | 附屬路線 |
| SubRouteName | NameType | | ✅ | |
| DestinationStopID | string | ✅ | | 迄點站代碼 |
| DestinationStopName | NameType | | ✅ | 迄點站名稱 → **用來區分方向** |
| Stops | BusDailyStopTimeTableStop[] | ✅ | | |
| UpdateTime | string(date-time) | ✅ | | 資料更新時間 |

**注意：schema 沒有 `Direction` 欄位**；同一路線兩個方向以兩筆記錄呈現，差異在 `DestinationStopID/Name`。

### BusDailyStopTimeTableStop

| 欄位 | 型別 | 必填 | Nullable |
|---|---|---|---|
| StopUID | string | ✅ | |
| StopID | string | ✅ | |
| StopName | NameType | | ✅ |
| TimeTables | BusDailyStopTimeTableTimeTable[] | | ✅ |

### BusDailyStopTimeTableTimeTable

| 欄位 | 型別 | 必填 | Nullable | 說明 |
|---|---|---|---|---|
| Sequence | int32 | ✅ | | 發車順序（由 1 開始） |
| TripID | string | | ✅ | 班次代碼（實測未出現） |
| IsLowFloor | boolean | | ✅ | 低地板（實測未出現） |
| ArrivalTime | string | ✅ | | `HH:mm` |
| DepartureTime | string | ✅ | | `HH:mm` |
| TimeType | int32 | ✅ | | `0` 估算時間、`1` 表訂時間 |

## 4. 實際 JSON 範例（臺中 300，節錄）

```json
[{
  "RouteUID": "TXG300", "RouteID": "300",
  "RouteName": {"Zh_tw": "300", "En": "300"},
  "SubRouteUID": "TXG300", "SubRouteID": "300",
  "SubRouteName": {"Zh_tw": "300", "En": "300"},
  "DestinationStopID": "…", "DestinationStopName": {"Zh_tw": "臺中車站(A月台)", "En": "Taichung Station(Platform A)"},
  "BusDate": "2026-11-18T00:00:00+08:00",
  "Stops": [{
    "StopUID": "…", "StopID": "…", "StopName": {"Zh_tw": "…", "En": "…"},
    "TimeTables": [
      {"Sequence": 1, "ArrivalTime": "05:46", "DepartureTime": "05:46", "TimeType": 0},
      {"Sequence": 2, "ArrivalTime": "06:01", "DepartureTime": "06:01", "TimeType": 0}
    ]
  }],
  "UpdateTime": "2026-11-18T20:03:26+08:00"
}]
```

完整回應：`test/fixtures/tdx/daily_stop_timetable_taichung_300.json`。

## 5. 實際回應 vs OAS 比對

| 項目 | OAS | 實測 | 結論 |
|---|---|---|---|
| 欄位集合 | 如上 | 一致；`OperatorCode` 有時缺漏、`TripID`/`IsLowFloor` 未出現 | 解析時一律視為可選 |
| 時間格式 | `HH:mm` | `05:00`~`22:37` | 解析器另支援 `24:xx`~`47:xx` 跨日寫法，格式錯誤則略過並計數 |
| TimeType | 0/1 | 三城市實測全為 `0`（估算） | UI 明示「估算時間」 |
| BusDate | 適用日期 | 臺中：**前一天**（11-18）；桃園：當天；高雄：**2026-08-22**（3 個月前） | UI 顯示適用日期，非今天時顯示警示且不顯示「下一班」 |
| RouteID 一致性 | — | 臺中、桃園與 Route API 一致；**高雄不一致**（Route API `紅3`=15201，時刻表為 211/2111…） | 以 RouteID 過濾時高雄多數路線會得到空結果 → 顯示「此路線目前沒有提供每日班表」，不會顯示錯誤路線 |
| 空結果 | — | 不存在路線回 `[]`（HTTP 200） | 視為「無班表」，不覆蓋快取 |
| 不支援城市 | enum | HTTP 400 | App 端先擋下，不發請求 |

## 6. 班表與站牌、路線的關聯

- 路線：`RouteID`/`RouteUID` 對應 Route API；`SubRouteID` 對應附屬路線。
- 方向：以 `DestinationStopName` 呈現「往 ○○」。
- 站牌：`Stops[].StopID/StopUID` 對應 Stop/StopOfRoute API。實測臺中 300 只提供 2 個站牌（起訖站），桃園 1 路提供 44 站。

## 7. Model 欄位對照表

| OAS 欄位 | Dart Model（`lib/features/bus/model/bus_daily_timetable.dart`） |
|---|---|
| RouteUID / RouteID | `BusDailyTimetable.routeUid` / `routeId` |
| RouteName | `routeName: BusTimetableName(zhTw, en)` |
| SubRouteUID / SubRouteID / SubRouteName | `subRouteUid` / `subRouteId` / `subRouteName?` |
| OperatorID | `operatorId` |
| DestinationStopID / Name | `destinationStopId` / `destinationStopName?` |
| BusDate / UpdateTime | `busDate?` / `updateTime?`（`DateTime.tryParse`） |
| Stops[] | `stops: List<BusTimetableStop>` |
| StopUID / StopID / StopName | `stopUid` / `stopId` / `name?` |
| TimeTables[] | `entries: List<BusTimetableEntry>`（依離站時間排序） |
| Sequence / ArrivalTime / DepartureTime | `sequence` / `arrival` / `departure`（`BusClockTime`，分鐘數，支援跨日） |
| TimeType | `BusTimeType.estimated / scheduled / unknown` |
| TripID / IsLowFloor | `tripId?` / `isLowFloor?` |

## 8. 架構（沿用既有 TdxApiClient / TokenManager）

```
BusSchedulePage ──> BusScheduleProvider ──> BusScheduleRepository ──> BusScheduleRemoteDataSource ──> TdxApiClient ──> TokenManager
                          │                       │ (Memory + FileApiCache)
                          └─ AppErrorHandler / AppAnalytics / AppPerformance
```

- 不新增 API Client 或 Token 機制。
- 城市來自 `BusTime.city`（目前選擇的城市），路線來自使用者點選的路線，**沒有寫死台中或 300**。
- 支援城市集中於 `BusScheduleRemoteDataSource.supportedCities`，TDX 擴充時只需修改這一處。

## 9. API 使用限制

- 計費：1,500 次 / 1 點；150 MB / 1 點（OAS 說明）。
- 訪客模式每 IP 每日 20 次；會員依方案限制頻率。
- 單路線回應大小：臺中 300 約 17 KB；**桃園 1 路約 790 KB；高雄 紅3（模糊比對 19 筆）約 1.1 MB**。
- 城市層級查詢可能達數 MB，**App 端不可呼叫城市層級端點**。

## 10. 快取建議（已實作）

| 項目 | 設定 |
|---|---|
| 快取鍵 | `bus_daily_timetable/v1/{TDX City}/id:{RouteID}`（無 RouteID 時 `name:{RouteName}`） |
| 層級 | 記憶體 + `FileApiCache`（App support 目錄） |
| TTL | 6 小時（資料每日更新一次；跨日後最多 6 小時內更新） |
| 請求去重 | 同一 key 共用 in-flight Future |
| 失敗 | 回傳最後一次有效資料並標記 `isStale`，UI 顯示「目前無法連線，顯示上次取得的班表」 |
| 空回應 | 不覆蓋既有有效快取（標記 `staleReason: empty_response`） |
| 快取損壞 | 視為 miss 並刪除 |

建議後續：快取寫入時保存 `Last-Modified`，到期後以 `If-Modified-Since` 重新驗證，304 時只更新時間戳，可省下 790 KB 級的下載。

## 11. 查詢效率建議

1. **一律加 `$filter=RouteID eq '{id}'`**：同時解決模糊比對與回應過大。實測 `Kaohsiung/紅3`：未過濾 1.1 MB/19 筆；`RouteID eq '211'` 為 97 KB/2 筆；以 Route API 目前的 `RouteID eq '15201'` 則回 `[]`（高雄時刻表仍使用舊 ID，見第 5 節）。
2. 可加 `$select=RouteID,SubRouteID,DestinationStopName,BusDate,UpdateTime,Stops` 去掉不使用欄位（小幅節省）。
3. JSON 超過 32 KB 時以 `compute()` 在背景 isolate 解析。桌機 JIT 實測：17 KB 1.7 ms、790 KB 20.8 ms、1.1 MB 27.2 ms（中位數）；手機預估 3–5 倍，超過 16 ms frame budget，必須離開 UI thread。
4. 只在使用者開啟「班表」時才請求，不在路線頁預載。

## 12. 錯誤處理建議（已實作）

| 情境 | 處理 |
|---|---|
| 不支援城市 | 不發請求，顯示「TDX 目前只提供臺中市、桃園市、高雄市…」 |
| `[]` | 「此路線目前沒有提供每日班表」 |
| 網路/逾時/5xx | 有快取 → stale 模式；無快取 → 錯誤頁 + 重試；回報 Crashlytics 非致命錯誤（已分類、去重、去敏）與 Analytics `api_error` |
| 401 | `TdxApiClient` 自動刷新 Token 重試一次 |
| JSON 非陣列 | `FormatException` → 錯誤頁 |
| 單筆欄位缺失 / 時間格式錯誤 | 略過該筆並計數（`skippedRecords` / `skippedEntries`），不讓整頁失敗 |
| BusDate 非今天 | 顯示「班表適用日期為 X，不是今天，僅供參考」，不計算「下一班」 |

## 13. 未來擴充建議

1. **其他城市**：TDX 開放新城市時，更新 `supportedCities`；其他城市可改用 `/v2/Bus/Schedule/City/{City}/{RouteName}`（含 `ServiceDay` 平/假日）作為備援。
2. **公路客運**：OAS 只有 `Schedule/InterCity`，DailyStopTimeTable 無 InterCity。
3. **後端代理**：由 Node.js 後端每日抓取三城市資料、存 DB，App 從後端取得，可集中處理 RouteID 對照（解決高雄 ID 不一致）並降低 TDX 點數用量。
4. **條件式請求**：保存 `Last-Modified`，使用 `If-Modified-Since`。
5. **到站提醒整合**：以班表時間作為「無即時資料時」的備援提示，UI 必須標示為預定班表。

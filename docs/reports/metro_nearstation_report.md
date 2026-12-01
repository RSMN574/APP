# NearStation 捷運與捷運即時資訊報告

更新：2026-11-24 ｜ 分支：`feature/i18n-design-system`（未 commit）

## 1. 原始問題

NearStation（附近站點）的「捷運站」分頁沒有資料：
- 點進車站後畫面空白；
- 卡片只有站名，沒有站碼、路線、距離和到站資訊。

## 2. 根本原因（逐項有證據）

| # | 原因 | 證據 |
|---|---|---|
| 1 | 點車站後的詳情頁 `MRTStationList` 是空的 `Container`，顯示程式整段被註解掉 | 原始碼（已刪除，git 可還原） |
| 2 | NearStation 沒有接到捷運資料層：自己用 MySQL 撈整張 `Metro.metro_station`，以經緯度**平方差**排序，與捷運頁是兩套互不相干的資料來源，也沒有任何到站資訊 | 原 `get_mrt_info.dart`、`nearby_stations_repository.dart` |
| 3 | `mysqlSelect` 失敗時跳 Toast 並回傳 `[]`，這個「空結果」又被當成成功快取 60 秒，畫面不會出現重試 | 原 `nearby_stations_provider.dart` |
| 4 | 後端目錄的營運單位代碼 `NTMCC`、`MG` 被直接當成 TDX RailSystem，但 TDX 用的是 `NTMC`、`TRTCMG`。新北捷運 26 站、貓纜 4 站因此永遠查不到到站資料（捷運頁與 NearStation 都受影響） | 以正式 TDX 比對，這 30 站的站碼一致 |
| 5 | 班距計算以凌晨 4 點作為營運日分界，使「00:00–23:59」全天時段永遠不成立；後續又發現午夜到凌晨 4 點仍有末班車行駛的時段同樣不會顯示 | 回歸測試（`metro_board_test.dart`） |

資料本身沒有問題：
- 正式 MySQL 有 292 筆捷運站，全部有座標。
- 在 MI 9 上用正式後端查詢，1.4 秒取得 5 站；後端目錄有 278 個車站群組。

## 3. TDX OAS 分析（`/v2/Rail/Metro/*`）

依 swagger 的 RailSystem 列舉，App 實際使用的端點與支援的系統：

| 端點 | 用途 | 支援系統（OAS） | 本 App 使用 |
|---|---|---|---|
| `LiveBoard/{RailSystem}` | 即時到站（`EstimateTime`） | TRTC、KRTC、TYMC、KLRT、NTMC、NTALRT、NTDLRT（**沒有 TMRT**） | ✅ |
| `StationTimeTable/{RailSystem}` | 站別時刻表 | TRTC、KRTC、TYMC、KLRT、NTDLRT、NTALRT、NTMC（**沒有 TMRT**） | ✅ |
| `FirstLastTimetable/{RailSystem}` | 首末班車 | TRTC、KRTC、TYMC、KLRT、TMRT、NTMC、TRTCMG | ✅（NearStation 卡片不載入） |
| `StationExit/{RailSystem}` | 出入口 | TRTC、KRTC、TYMC、TRTCMG、TMRT、NTMC | ✅（NearStation 卡片不載入） |
| `Frequency/{RailSystem}` | 預定班距 | TRTC、TYMC、TMRT、NTMC、KRTC | ✅ |
| `Alert` | 營運通阻 | — | 由其他功能使用 |

支援清單集中寫在 `MetroTdxService`，不支援的組合不會送出請求。例如臺中捷運不會呼叫 LiveBoard，避免收到 400。

## 4. 架構（兩個頁面共用）

```
後端 v2 目錄 (MetroApiV2) ─▶ MetroDataRepository ──┬─▶ MetroProvider（捷運頁）
   （App 層級、記憶體快取 10 分鐘、請求合併）        └─▶ NearbyMetroViewModel（NearStation）
                                                            └─ MetroNearbyViewModel（大圓距離、20 公里上限）
TDX (MetroTdxService) ─▶ MetroStationBoardRepository ─▶ MetroStationBoardViewModel（每個車站卡片一個）
   （App 層級；即時 TTL 20 秒、靜態資料 6 小時／最多 200 筆）   └─ MetroNextArrival.pick（決定下一班車）
MetroSystemAdapter：後端目錄代碼 → TDX RailSystem（NTMCC→NTMC、MG→TRTCMG）
```

| 層 | 類別 | 檔案 |
|---|---|---|
| Model | `MetroCatalog`、`MetroStationGroup`、`MetroStationBoard`、`MetroLiveArrival`、`MetroUpcomingDeparture`、`MetroHeadway`、`MetroBoardTarget`、`MetroNextArrival` | `features/metro/data/model/` |
| Service | `MetroApiV2`（後端）、`MetroTdxService`（TDX＋支援清單）、`MetroSystemAdapter`、`MetroScheduleCalculator` | `features/metro/data/services/` |
| Repository | `MetroDataRepository`（目錄）、`MetroStationBoardRepository`（到站看板） | `features/metro/data/repositories/` |
| ViewModel | `MetroProvider`、`MetroNearbyViewModel`、`MetroStationBoardViewModel`（30 秒更新即時資料）、`NearbyMetroViewModel` | `features/*/data/state/` |
| DI | `ProviderSetup` 註冊 App 層級的 `MetroDataRepository` 與 `MetroStationBoardRepository` | `lib/main.dart` |
| View | `NearbyMetroList`、`NearbyMetroStationCard`、`NearbyMetroStationDetail`、`MetroStationBoardSection` | `nearby_stations/data/widgets/`、`metro/data/widgets/` |

### 資料來源優先序與顯示規則（`MetroNextArrival.pick`）

1. **即時**：LiveBoard，狀態正常且 `EstimateTime` 不為 null、≥ 0。每條路線與終點各取最近一班，標示「即時」。直接使用官方分鐘數，**不自行推算**。
2. **預定**：沒有任何即時資料時，才用站別時刻表的下一班，標示「預定」並顯示發車時間。
3. **都沒有**：顯示「暫無即時資訊」；有官方班距時，再加上「預估等候 x–y 分鐘（依預定班距）」。上下限相同時只顯示一個數字（實機發現「20–20」後修正）。
4. 卡片顯示更新時間。失敗時保留上次成功的資料，所有來源都失敗才進入錯誤狀態。

NearStation 卡片以 `arrivalsOnly: true` 載入：只取即時、時刻表與班距，不載首末班和出入口，以減少請求。點進卡片後才載入完整看板。

## 5. 即時資料限制

| 系統 | 限制 |
|---|---|
| 臺中捷運（TMRT） | OAS 沒有 LiveBoard 和 StationTimeTable，**無法提供即時或站別預定時刻**，只能顯示「暫無即時資訊」與官方班距、首末班 |
| 貓纜（TRTCMG） | 沒有 LiveBoard、StationTimeTable、Frequency；只有首末班和出入口 |
| 所有系統 | 即時資料取決於 TDX 更新頻率（本 App 快取 20 秒、畫面每 30 秒更新）；TDX 回傳的 `EstimateTime` 為 null 或狀態異常時不顯示 |

## 6. 驗證

| 項目 | 結果 |
|---|---|
| 單元與 Widget 測試 | `test/features/nearby_stations/nearby_metro_test.dart` 18 項：Adapter、`pick`、目錄共用（同時兩次加後續一次只發 1 個請求）、ViewModel、卡片（淺色與深色、即時、無資料、臺中班距、只有時刻表、英文錯誤、小螢幕加 1.6 倍字、班距上下限相同）；`metro_board_test.dart` 班距回歸測試 |
| 整合情境 | `nearby: metro tab shows nearest stations ...`：附近頁 → 捷運站分頁 → 最近站卡片（站碼、距離、暫無即時資訊、依預定班距）→ 完整看板（首班），並確認沒有呼叫 TMRT 的 LiveBoard 或 StationTimeTable |
| 實機（MI 9，正式後端與 TDX，臺中） | 捷運分頁：水安宮 G10、烏日文心北屯線、440 公尺、暫無即時資訊＋預估等候；市政府 980 公尺。點卡片後顯示完整看板（往北屯總站 首班 06:08、末班 00:30）。截圖：`docs/qa_evidence/nearby_metro_2026-11-23/` |
| 未實機驗證 | 有 LiveBoard 的城市（臺北、高雄、桃園、新北）在實機上的「即時」標籤；「20–20」修正後的畫面；午夜後班距修正後的畫面 |

# Final API Connectivity Audit

日期：2026-12-11

## 1. 資料入口

| 入口 | 用途 | 失敗行為 |
|---|---|---|
| `TdxApiClient`（`database/tdx_api_client.dart`） | 呼叫端傳 TDX 網址，改寫成後端代理 `{SERVICE_URL}/api/tdx/{basic|advanced|historical}/...`；不帶 Authorization，Token 只在後端 | 非 200 拋 `TdxHttpException(statusCode)`；全域並行上限；429 冷卻後重試一次 |
| `BackendClient`（`core/network/backend_client.dart`） | 後端資料庫類端點 `/api/bus/*`、`/api/rail/*`、`/api/bike/stations`、`/api/parking/offstreet`、`/api/ev/*` 等 | 失敗拋 `BackendException(ErrorCode, statusCode)`；`getJsonOrNull` 把 404 當查無資料 |
| `RequestCache`／`TtlFutureCache` | 合併同時請求 | 不快取失敗結果 |

`release_audit.py`：App 內沒有 TDX Token、Token 服務金鑰、MySQL 連線（0 FAIL）。

## 2. 網路錯誤矩陣（主機，`test/audit/network_error_matrix_test.dart`）

兩個入口 × 8 種錯誤，全部必須拋出（不可回傳空資料）、對應固定 `ErrorCode`，畫面文字（`ErrorMapper.message`）不含網址、主機或回應內容；本次再加上產生的 Analytics 事件。

| 錯誤 | ErrorCode | 畫面 | Analytics 事件 | 後端 | TDX |
|---|---|---|---|---|---|
| HTTP 401 | auth | 驗證失敗文字 | `api_error` status 401 | ✅ | ✅ |
| HTTP 403 | auth | 同上 | `api_error` status 403 | ✅ | ✅ |
| HTTP 404 | notFound | 查無資料文字 | `api_error` status 404 | ✅ | ✅ |
| HTTP 429 | rateLimited | 請稍後再試 | `api_error` status 429 | ✅ | ✅（重試一次後仍拋出） |
| HTTP 500 | server | 伺服器錯誤 | `api_error` status 500 | ✅ | ✅ |
| DNS 失敗 | network | 連線錯誤 | `network_error` | ✅ | ✅ |
| 逾時 | timeout | 逾時 | `network_error` | ✅ | ✅ |
| JSON 格式錯誤 | parse | 資料格式錯誤 | `data_load_failed` | ✅ | ✅ |

32 項全部通過。新增的 Analytics 斷言抓到 1 個問題：後端 200＋壞 JSON 被記成 `api_error status_code=200`，已修正（ANA-01）。

### 空資料與離線

| 測試 | 內容 |
|---|---|
| `test/audit/data_error_propagation_test.dart` | 離線、500 必須拋出；「查無資料」（例如當天無此車次）回 null，與失敗可區分 |
| 情境 `network: offline shows an error with retry (not "no data"), then recovers` | 主機與實機共用情境：離線顯示可重試的錯誤，恢復後重新載入 |
| `test/features/youbike/cycling_routes_test.dart` 等 | TDX 對不支援縣市回 400 → 顯示「沒有資料」而非錯誤 |
| `final_audit_fixes_test.dart` AUD-07、路線規劃 | 離線／500 時顯示 `AppErrorView` 並可重試 |

## 3. 正式環境探測

### 3.1 全縣市（`scripts/city_service_probe.py`）

248 項：238 PASS、10 FAIL（皆預期 400），中位數 509 ms、P95 939 ms。詳見 `FINAL_CITY_SERVICE_AUDIT.md`。

### 3.2 實機資料探針（`integration_test/live_data_probe_test.dart`，MI 9）

以 App 的 Repository／Service 直接呼叫正式資料（Debug 建置，`LIVE_PROBE=true`）。**35／35 ok**，log 不含網址或憑證（`docs/qa_evidence/final_release_audit_2026-12-11/live_data_probe.log`）。

| 類別 | 項目（筆數，耗時） |
|---|---|
| 公車 | 臺中路線 395（1.6 s）、300 路站序、即時到站 50、車輛位置 17、時刻表、站牌資訊（臺中市政府，3.3 s） |
| 附近 | 附近公車 13、附近車站 5、行政區（TXG） |
| 捷運 | 目錄 278 站群；看板 TRTC 台北車站（即時 1＋時刻 12）、KRTC R11（即時 2＋時刻 6）、TMRT G10（無即時 → 以班距／首末班顯示，`MetroArrivalSource.none`） |
| YouBike | 臺中 1857、臺北 1826、即時車位 |
| 臺鐵 | 臺北站時刻 334、臺北→臺中 OD（直達＋轉乘）、車次 152 |
| 高鐵 | 南港→台中 93 班 |
| 航空 | 14 機場、桃園抵達 70 |
| 停車／充電 | 臺中停車 1175（TDX）／1217（後端）、充電站 462 |
| 路況／通阻／天氣 | 國道事件 30、通阻 47、臺中天氣 |
| 後端端點 | 公車名稱 395、路線＋站序、站牌搜尋、臺鐵車站 245、高鐵車站 12 |

注意：TMRT（臺中捷運）G10 沒有即時資料，App 以班距與首末班顯示，屬資料來源限制。

## 4. 未驗證

- 正式環境真的回 401／403／429 的情況無法安全觸發，只以主機模擬驗證。
- 後端 TTL（靜態資料只快取 30 秒）需在後端 1.2.1 原始碼調整，App 端已自行快取（第 43 批列管）。

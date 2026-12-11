# API 與網路連線報告（API_CONNECTIVITY_REPORT）

- 日期：2026-12-10
- 證據：`docs/qa_evidence/play_release_audit_2026-12-10/`（`city_probe.*`、`qa_check_online_report.md`）、`test/audit/network_error_matrix_test.dart`

## 1. 端點盤點

App 只連兩類網址（不直連 MySQL、不帶 TDX Token）：

| 類別 | 端點 | 用途 |
|---|---|---|
| 自家後端 `SERVICE_URL`（HTTPS） | `/bootstrap`、`/api/version` | 啟動同步、版本 |
| | `/api/bus/*`（names、lookup、with-stops、by-names、stations/search、stations/info、taiwantrip/*） | 公車路線與站牌 |
| | `/api/rail/tra/*`、`/api/rail/hsr/*`、`/api/rail/stations/find` | 臺鐵、高鐵車站 |
| | `/api/bike/stations`、`/api/metro/v2/catalog`、`/api/airports`、`/api/train`、`/api/predict`、`/api/maas/routing` | YouBike、捷運目錄、機場、列車、預測、路線規劃 |
| | `/api/tdx/{basic,advanced,historical}/...` | TDX 代理（後端持有 Token、快取、合併請求） |
| | `/bus-planner/sdk/v1/*` | 台灣通地圖 SDK（WebView） |
| 第三方 | 中央氣象署開放資料（天氣、警特報、地震）、Firebase | — |

## 2. 連線檢查（正式環境，唯讀）

| 項目 | 結果 | 證據 |
|---|---|---|
| Base URL 為 HTTPS、DNS／TLS 正常 | ✅ | `release_audit` online：`/api/version` 200（v1.2.1） |
| 地圖 SDK | ✅ embed.html 12 KB、maps.js 60 KB | 同上 |
| 22 縣市 × 公車／YouBike／停車／充電＋全國服務 | 248 請求：237 成功；11 個非 200 全部判定為預期或偶發（見下） | `city_probe.json` |
| 平均延遲 | 多數 300～700 ms | 同上 |
| Authorization | App 不帶任何 Token；TDX 授權在後端 | `tdx_api_client_test` |

非 200 的 11 個請求：

| 請求 | 狀態 | 判定 |
|---|---|---|
| 票價 基隆／臺南／連江 | 400 | TDX 不提供，App 已排除不發請求 |
| YouBike 即時 基隆／南投／宜蘭／澎湖／金門／連江 | 400 | 該縣市無 YouBike；App 只在有站點時才查即時（UI 問題見 AUD-05） |
| 花蓮即時到站 | 逾時（30 s） | 偶發；重試 3 次皆成功 |
| 台灣好行後端路線（未帶 name） | 400 | 探測腳本未帶必要參數；帶參數後 200 |

## 3. 網路異常矩陣（規範 §5.2）

新增 `test/audit/network_error_matrix_test.dart`：兩個入口 × 8 種情境，16 項全部通過。

| 情境 | BackendClient | TdxApiClient | 畫面文字 |
|---|---|---|---|
| HTTP 401 | 拋出 → `auth` | 拋出 → `auth` | 「授權」訊息，不含網址／回應內容 |
| HTTP 403 | 拋出 → `auth` | 拋出 → `auth` | 同上 |
| HTTP 404 | 拋出 → `notFound`（`getJsonOrNull` 視為查無資料） | 拋出 → `notFound` | 「資源不存在」 |
| HTTP 429 | 拋出 → `rateLimited` | 重試一次後拋出 → `rateLimited` | 「請求過於頻繁」 |
| HTTP 500 | 拋出 → `server` | 拋出 → `server` | 「伺服器異常」 |
| DNS 失敗 | 拋出 → `network` | 拋出 → `network` | 「網路連線」 |
| 逾時 | 拋出 → `timeout` | 拋出 → `timeout` | 「逾時」 |
| JSON 格式錯誤 | 拋出 → `parse` | 拋出 → `parse` | 不會當機 |

既有測試另涵蓋：離線／500 的整頁情境（爬蟲 `offline_home`、`deep_offline_bus`、`server_error_bus`）、資料層「失敗必須拋出不可回空清單」（`data_error_propagation_test`）、429 冷卻與 Retry-After（`tdx_request_gate_test`）、ETag 304。

## 4. 資料同步（§5.3）

| 項目 | 結果 |
|---|---|
| 請求合併、失敗不快取 | ✅ `RequestCache`、`TtlFutureCache` 測試 |
| 舊請求不覆蓋新請求 | ✅ 公車搜尋 `_searchSeq`、里程歷史換條件、YouBike 城市切換 |
| 背景暫停、回前景更新 | ✅ `PeriodicRefresher`／`LifecycleCoordinator` 測試；實機 ⏳ |
| 錯誤時保留上次資料 | ✅ `LoadState.error(previous)` |
| 即時／快取／過期可辨識 | 🟡 捷運有過期橫幅、附近最快區分即時與表定；其他頁未統一 |

## 5. 發現

| ID | 等級 | 內容 |
|---|---|---|
| AUD-07 | P2 | 公車頁「站牌搜尋」離線或 500 時，`Timer` 回呼裡的例外沒有攔截：爬蟲記錄 16 次未處理的非同步例外（離線 8、500 8），使用者看不到任何錯誤提示（`bus_page.dart:281`） |
| AUD-10 | P3 | `print()` 36 處會在 Release 輸出到 logcat，其中 `bootstrap_service.dart:55` 印出完整請求網址，`bike_provider.dart:90` 印出城市 |

## 6. 待外部驗證

- 實機行動網路、飛航模式切換、網路恢復後自動重新取得（實機情境測試涵蓋部分，見 `ANDROID_COMPATIBILITY_REPORT.md`）
- 後端 401／403 實際是否會出現（目前後端唯讀端點不驗證身分）

# TDX 改由後端代理＋臺鐵／高鐵車站存 SQLite（2026-12-07）

對應路線圖第二十七批。不含任何憑證；Token 以暫存複本供本機後端使用，驗證後已刪除。

## 本機後端實測（server 工作目錄版本，PORT=3999，連正式 TDX）

| 檢查 | 指令重點 | 結果 |
|---|---|---|
| 請求合併 | 同時 10 個相同的 `/api/tdx/basic/v2/Bus/EstimatedTimeOfArrival/City/Taichung/300?%24format=JSON&%24top=3` | 10 個皆 200：1 個 `X-Cache: MISS`、9 個 `COALESCED`；`_stats` 上游請求只多 1 次（另 1 次為 Token 過期 401 後換新重試） |
| TTL 快取 | 20 秒內再打一次 | 200 `HIT`，`Cache-Control: private, max-age=19`，`content-type: application/json; charset=utf-8` |
| ETag | 帶上一次的 `If-None-Match` | 304 |
| Token 過期 | 暫存 Token 已過期 | 後端自動向 TDX 換新（log：`TDX token refreshed`），請求成功 |
| 中文路徑 | `.../Bus/Route/City/Taichung/%E7%B4%851` | 200 |
| 白名單 | `/api/tdx/auth/realms/x` | 400，不碰上游 |
| THSR 車站（代理） | `/api/tdx/basic/v2/Rail/THSR/Station` | 200，12 站 |
| `_stats`（最後） | — | `{"hit":3,"miss":5,"coalesced":9,"upstream":6,"upstreamError":0,...}`，只有計數 |

## App（Dart）→ 本機後端

暫時性測試檔（執行後刪除），用真正的 `TdxApiClient`／`BackendClient`：

| 檢查 | 結果 |
|---|---|
| `TdxApiClient.get('/api/basic/v2/Rail/TRA/Station', {$filter: "StationID eq '1000'"})` | 回傳臺北站（OData 引號與空白經代理原樣轉送） |
| `TdxApiClient.get(.../EstimatedTimeOfArrival/City/Taichung/紅1)` | 200（當下 0 筆，路徑中文編碼正確） |
| `getIfChanged('api/rail/tra/stations')` → 帶 ETag 再查 | 244 站 → 304 |
| `getIfChanged('api/rail/hsr/stations')` → 帶 ETag 再查 | 12 站 → 304 |

## 本機實測發現並修正

1. Token 檔不存在時代理回 500（應為 502）：`currentToken()` 改為讀不到就向 TDX 換新，仍失敗回 502（新增測試）。
2. 429 冷卻計時器 `unref()` 導致事件迴圈沒有其他工作時排隊的請求永遠不送出（node:test 偶發 cancelled）：移除 `unref`。
3. 查詢參數名稱含不完整 `%` 編碼時 `decodeURIComponent` 例外 → 500：改回 400（新增測試）。

## 自動測試

- App：`flutter test` 全部 **817 項通過**；`flutter analyze` 0 error（warning 皆為既有）。
- server：`node --test test/tdx_proxy.test.js` 18 項通過（連跑 3 次）；`npm test` 65 項中 63 項通過，2 項為既有失敗（`/server-time`、bike CORS），與本次無關。

## 待外部驗證

- 正式伺服器尚未部署 `/api/tdx`（見部署清單 F 節）；新版 App 在部署前所有 TDX 功能都會失敗。
- 實機（MI 9）未測。

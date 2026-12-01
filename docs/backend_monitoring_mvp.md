# 後台監控最小可行方案（MVP 提案）

> 狀態：**提案，尚未實作**。本 repo 只有 Flutter App；Node.js 後端（`SERVICE_URL`、Token 服務）不在此 repo，無法檢查其程式碼。依需求「不要為了這次測試大幅重寫後端」，以下為可在既有後端上以最小改動加入的方案。

## 1. 目前可觀測的部分（App 端，本次已完成）

| 項目 | 來源 |
|---|---|
| App 閃退 / 非致命錯誤（含分類、城市、功能模組、版本、breadcrumb） | Firebase Crashlytics（`AppErrorHandler`） |
| API 失敗率（依 API 代碼、錯誤分類） | Analytics `api_error`、Crashlytics `error_category` key |
| API 回應時間（班表、啟動） | Performance 自訂 Trace `bus_schedule_api`、`app_startup` |
| 班表快取命中率 | `BusScheduleRepository.cacheHits/cacheMisses/networkRequests`（Debug 診斷頁） |

## 2. 後端 MVP（建議在既有 Express 服務加入）

### 2.1 中介層：每個 API 的時間與結果
```js
// middleware/metrics.js — 純記憶體環形緩衝，不新增外部依賴
const WINDOW = 500;
const recent = [];           // { route, status, ms, at }
module.exports.metrics = (req, res, next) => {
  const start = process.hrtime.bigint();
  res.on('finish', () => {
    recent.push({ route: req.route?.path || req.path, status: res.statusCode,
                  ms: Number(process.hrtime.bigint() - start) / 1e6, at: Date.now() });
    if (recent.length > WINDOW) recent.shift();
  });
  next();
};
module.exports.recent = recent;
```

### 2.2 TDX 呼叫包裝：失敗、Token 更新、快取命中
- 包住既有呼叫 TDX 的函式，記錄 `{api, status, ms, cacheHit}`；401 時記錄 `token_refresh`。
- Token 服務記錄：最後成功時間、最後失敗時間與原因（**不記錄 Token 本身**）。

### 2.3 排程與資料更新紀錄
- 每個排程（例：每日班表、路線 bootstrap）完成時寫一筆 `job_runs(job, started_at, finished_at, ok, rows, error_class)`。
- bootstrap 已有 ETag，可同時記錄 ETag 與筆數。

### 2.4 管理 API（唯讀）
| Endpoint | 內容 |
|---|---|
| `GET /admin/health` | DB ping、TDX Token 是否有效、各排程最後成功時間 |
| `GET /admin/metrics` | 近 500 次請求的 p50/p95、錯誤率（依 route）、TDX 失敗數、快取命中率 |
| `GET /admin/errors?limit=50` | 最近錯誤（類別、route、時間、**去敏後**訊息，不含堆疊） |
| `GET /admin/jobs` | 最近排程執行結果、資料更新時間 |

### 2.5 安全要求
- `/admin/*` 需獨立的管理金鑰（環境變數，非 App 使用的 `TOKEN_SERVICE_API_KEY`），或 Firebase Auth 自訂 claim `admin=true` 驗證 ID Token。
- 預設只允許內網/指定 IP；回應**不得**包含堆疊、Token、DB 連線字串。
- App 端不加入任何管理入口；一般 App 使用者無法取得管理權限。
- 監控資料全在記憶體或既有 DB，**不額外呼叫 TDX**，不增加 API 負擔。

### 2.6 管理介面
- 第一階段直接用瀏覽器存取 JSON 或簡單 HTML 表格（單一 `admin.html`，fetch 上述 API）。
- 第二階段可接 Grafana / Cloud Monitoring。

## 3. 需要人工確認
1. 後端 repo 位置與部署方式（PM2 / Docker / Cloud Run）。
2. 管理金鑰保存位置。
3. 是否接受在 DB 新增 `job_runs` 表。
4. **安全前置（QA B01）**：App 目前直連 MySQL，建議同時規劃唯讀 REST API 取代直連。

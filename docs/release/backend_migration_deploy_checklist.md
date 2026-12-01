# 部署清單：App 改用後端（取代 MySQL 直連）

建立：2026-12-01 ｜ 對應：路線圖第十五批（後端第一期）、第十八批（App 第二期）

**順序不可顛倒：A 後端 → B 驗證 → C 發版 App → D 收回資料庫權限。**
新版 App 完全依賴後端端點；舊版 APK 仍直連 MySQL，所以資料庫帳密要等舊版退場後才能收回（見 D）。

狀態欄：☐ 未做｜☑ 完成｜— 不適用。

---

## A. 部署後端（server：`C:\Users\趙瑋凱\Documents\server` → 伺服器 `/home/rsmn/server/`）

規格與檔案清單來源：server `docs/phase1_mysql_endpoints.md` 第 5、6 節。

| # | 項目 | 狀態 |
|---|---|---|
| A1 | **備份**伺服器現行程式：`cd /home/rsmn && tar czf server_backup_$(date +%Y%m%d_%H%M).tgz --exclude=node_modules server` | ☐ |
| A2 | 複製**新增**檔案：`routes/rail.js`、`routes/mobility.js`、`services/busDataService.js`、`services/railDataService.js`、`services/mobilityDataService.js`、`utils/cities.js`、`utils/params.js`、`utils/ttlCache.js` | ☐ |
| A3 | 複製**修改**檔案：`app.js`、`db.js`、`middleware/errorHandler.js`、`routes/airport.js`、`routes/bus.js`、`routes/index.js`、`services/routeService.js`、`package.json` | ☐ |
| A4 | （可選）測試檔：`test/phase1.test.js`、`test/app_mount.test.js`、`test/support/` | ☐ |
| A5 | 確認伺服器上的 `bus-planner/` 仍在（`app.js` 會載入 `./bus-planner/server/express-mount.mjs`；本機沒有這個資料夾） | ☐ |
| A6 | `npm install`（`package.json` 有 `express-rate-limit`、`mysql2`、`compression`；已安裝則無變化） | ☐ |
| A7 | （可選）`.env` 加 `RATE_LIMIT_PER_MINUTE`（預設 300／分鐘／IP） | ☐ |
| A8 | **確認反向代理層數**：`app.js` 有 `app.set('trust proxy', 1)`，假設前面剛好一層 Nginx。`ecosystem.config.cjs` 設 `PORT: 80`——若 Node 直接對外聽 80、前面沒有 Nginx，使用者可偽造 `X-Forwarded-For` 繞過限流，應改成 `trust proxy` = `false` | ☐ |
| A9 | `npm run check && npm test`（預期：30 項中 28 項通過；`/server-time`、`/bike/races` 兩項為既有失敗，與本次無關） | ☐ |
| A10 | `pm2 restart index`（或 `pm2 reload ecosystem.config.cjs`），`pm2 logs index --lines 50` 無錯誤 | ☐ |

**行為變化（既有端點）**：限流由「每 15 分 100 次」放寬為每分鐘上限；資料庫連線類錯誤由 500 改回 503；`/api/airports/:code` 修正為可用；`/api/bus/stops` 改查 `Bus.stopOfRoute`。

**回滾**：解開 A1 的備份覆蓋回去 → `pm2 restart index`。舊版 App 不受後端回滾影響（它直連 MySQL）；新版 App 在回滾後會顯示錯誤畫面。

---

## B. 部署後驗證（把 `HOST` 換成 `SERVICE_URL`）

| # | 指令 | 預期 | 狀態 |
|---|---|---|---|
| B1 | `curl -s "HOST/api/bus/names?city=Taichung" \| head -c 200` | 200，約 391 筆 | ☐ |
| B2 | `curl -s "HOST/api/bus/with-stops?name=300&city=Taichung" \| head -c 200` | 200，`{route, stops}` | ☐ |
| B3 | `curl -s "HOST/api/bus/stations/search?city=Taichung&q=%E5%B8%82%E6%94%BF%E5%BA%9C" \| head -c 200` | 200，約 6–10 筆 | ☐ |
| B4 | `curl -s "HOST/api/rail/tra/stations" \| head -c 200` | 200，244 站 | ☐ |
| B5 | `curl -s "HOST/api/rail/hsr/stations" \| head -c 200` | 200，12 站 | ☐ |
| B6 | `curl -s "HOST/api/bike/stations?city=Taichung" \| head -c 200` | 200，約 1,842 站 | ☐ |
| B7 | `curl -s "HOST/api/parking/offstreet?city=Taichung" \| head -c 200` | 200，約 223 筆 | ☐ |
| B8 | `curl -s "HOST/api/ev/stations" \| head -c 200` | 200，約 91 站 | ☐ |
| B9 | `curl -s -o /dev/null -w "%{http_code}\n" "HOST/api/bus/names?city=Nowhere"` | 400 | ☐ |
| B10 | `curl -s -o /dev/null -w "%{http_code}\n" "HOST/api/rail/tra/mileage?from=1000&to=3300"` | 404（設計如此，App 改用直線距離） | ☐ |
| B11 | `curl -sI "HOST/api/rail/tra/stations" \| grep -i etag` | 有 ETag | ☐ |
| B12 | 既有端點仍正常：`/bootstrap?city=all`、`/api/bus?city=Taichung`、`/api/metro/v2/catalog`、`/api/airports` | 200 | ☐ |
| B13 | **實機正式資料探針**（手機先解鎖；後端端點的探針名稱以 `backend.` 開頭）：`flutter test integration_test/live_data_probe_test.dart -d f4d57688 --dart-define-from-file=dart_defines.json --dart-define=LIVE_PROBE=true` | `backend.*` 全部 `ok` | ☐ |
| B14 | 實機整合情境：`flutter test integration_test/app_scenarios_test.dart -d f4d57688` | 全過 | ☐ |
| B15 | 實機手動：公車路線規劃選單、站牌搜尋、站牌到站、臺鐵車站頁（設施）、高鐵選站、YouBike 地圖、停車、充電站、里程新增（臺鐵／高鐵） | 有資料、無錯誤畫面 | ☐ |

---

## C. 發版 App

| # | 項目 | 狀態 |
|---|---|---|
| C1 | 程式審查後 commit／PR（分支 `feature/i18n-design-system`，目前**未 commit**） | ☐ |
| C2 | **CI 格式檢查**：CI 對變更的 Dart 檔做 `dart format --set-exit-if-changed`。本次改到的檔案中有 13 個在 HEAD 時就未格式化（例如 `lib/main.dart`、`mileage_page.dart`、`bus_stop_info_page.dart`、`test/interaction/support/fixtures.dart`），PR 會在這一步失敗。擇一：這些檔案整檔 format（差異較大），或調整 CI 規則 | ☐ |
| C3 | `pubspec.yaml` 版本號遞增（目前 `1.2.1+25`） | ☐ |
| C4 | `dart_defines.json` 與 GitHub secret `DART_DEFINES_JSON`：移除 `DATABASE_HOST`／`DATABASE_USER`／`DATABASE_PASSWORD`／`DATABASE_NAME`（程式已不讀取；保留也不會編進 App，但沒有理由留在 CI secret）；確認 `SERVICE_URL` 指向 A 部署的伺服器 | ☐ |
| C5 | `flutter build apk --release --dart-define-from-file=dart_defines.json` | ☐ |
| C6 | **確認 APK 不含資料庫主機**（見下方指令，預期輸出 0） | ☐ |
| C7 | 上傳 GitHub Release（App 內的版本檢查會提示使用者更新） | ☐ |

C6 指令（PowerShell；從舊的備份設定讀主機名稱，不會印出內容）：

```powershell
$dbHost = (Get-Content dart_defines.backup.json -Raw | ConvertFrom-Json).DATABASE_HOST; Expand-Archive build\app\outputs\flutter-apk\app-release.apk -DestinationPath $env:TEMP\apkcheck -Force; (Select-String -Path "$env:TEMP\apkcheck\lib\*\libapp.so" -Pattern $dbHost -SimpleMatch -Quiet) -eq $true
```

（執行 C4 前先把原檔另存為 `dart_defines.backup.json`，驗證完刪除，不可 commit。預期輸出 `False`。）

**熱更新**：Shorebird 尚未設定（第十七批待辦），這次請發完整 APK。

---

## D. 收回資料庫權限（舊版退場後）

App 沒有強制更新機制，舊版 APK 會持續用內建帳密直連 MySQL。直接改密碼會讓還沒更新的使用者全部壞掉。

| # | 項目 | 狀態 |
|---|---|---|
| D1 | 確認後端 `.env` 的 `DB_USER` 是否與 APK 內的帳號相同。**若相同**：先為後端建立獨立帳號，改 `.env` → `pm2 restart index` → 重跑 B1–B8，再進行 D3 | ☐ |
| D2 | 後端帳號降權：唯讀端點只需要 `Bus`、`Train`、`HSR`、`Bike`、`CarPark`、`EV_Charging` 的 `SELECT`。注意 `jobs/syncBikeAvailability.js`、`getApi.js` 等排程會寫入資料庫，若共用帳號需另給寫入權限或拆成兩個帳號 | ☐ |
| D3 | 觀察舊版連線：MySQL 上 `SELECT user, host, COUNT(*) FROM information_schema.PROCESSLIST GROUP BY user, host;`（或開啟連線紀錄）追蹤 APK 帳號的連線數，降到可接受後再處理 | ☐ |
| D4 | 停用或改密碼 APK 內的帳號；資料庫連接埠 3306 若對外開放，改為只允許後端主機連入（防火牆／`bind-address`／帳號 `host` 限制） | ☐ |
| D5 | （後續）後端驗證 Firebase App Check Token，限制只有 App 能呼叫（第一期文件 §8.6） | ☐ |

---

## E. 完成後更新紀錄

- 路線圖第十八批「部署」列改為 ✅，附 B 的結果。
- server `docs/phase1_mysql_endpoints.md` 第 7 節「部署」改為完成日期。
- 證據放 `docs/qa_evidence/backend_migration_2026-12-01/`（探針輸出、curl 結果）。

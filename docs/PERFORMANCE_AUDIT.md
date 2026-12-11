# 效能與穩定性稽核（PERFORMANCE_AUDIT）

- 日期：2026-12-10
- 裝置：Xiaomi MI 9（Android 11），**Release APK**（R8，`--dart-define-from-file=dart_defines.json`，連正式後端）
- 證據：`docs/qa_evidence/play_release_audit_2026-12-10/release_startup_memory.txt`、`device_live_probe.log`、`city_probe.json`；前次基準 `docs/reports/performance_report.md`

## 1. 啟動

| 指標 | 結果 | 備註 |
|---|---|---|
| 首次安裝後第一次啟動（Android TotalTime） | 738 ms | 含首次建立資料庫 |
| 冷啟動 TotalTime（6 次） | 605、440、437、439、417、434 ms；中位數 **438 ms** | `am force-stop` 後 `am start -W`。TotalTime 只到 Activity 首幀，不含首頁可互動時間 |
| 首頁可互動（`home_interactive`） | ⏳ 本次未量 | 前次 profile 量測約 2.6 秒（含刻意的 1.15 秒啟動動畫），當時還是 Google Maps |

## 2. 記憶體（冷啟動後停在首頁約 10 秒）

| 項目 | KB |
|---|---|
| TOTAL PSS | 523,611（約 **524 MB**） |
| Graphics | 286,992 |
| Code | 81,528 |
| Native Heap | 43,528 |
| Java Heap | 7,852 |

前次（2026-11，profile build、Google Maps）TOTAL PSS 約 691 MB。建置類型與地圖元件都不同（現為 WebView 地圖 SDK），**不能直接當成改善幅度**；長時間使用的記憶體成長未量測。

## 3. API 回應時間（實機正式資料探針，單次）

公車路線 1.5 s、站序 0.7 s、預估到站 0.8 s、車輛位置 0.9 s、站牌資訊 2.4 s、捷運目錄 0.8 s、捷運看板 0.8～1.5 s、YouBike 站點 1.1～1.2 s、臺鐵車站時刻 1.6 s、停車（臺中）2.3～2.6 s、天氣 0.2 s。後端直接探測（電腦端）多數 0.3～0.7 s。

## 4. 請求數與快取

| 項目 | 結果 |
|---|---|
| 啟動請求數 | 主機鎖定 4 個（`startup_requests_test`）✅ |
| 請求合併／失敗不快取 | ✅ 既有測試 |
| TDX 並行上限與 429 冷卻 | ✅ 第 24 批 |
| 背景暫停輪詢 | ✅ 實機情境 5 個頁面背景 → 前景通過 |

## 5. 長時間穩定性（§8.2）

| 項目 | 結果 |
|---|---|
| 主機壓測：22 縣市 × 2 輪切換＋分頁輪替＋開關網路＋背景／前景 | ❌ 抓到 1 個未攔截的 `SocketException` → AUD-13（P2） |
| 未釋放的 AnimationController／Timer／Subscription（靜態啟發式） | ✅ 沒有建立數多於釋放數的檔案 |
| 實機長時間（數小時）、頻繁切換深淺色、ANR | ⏳ 未執行 |
| Crashlytics／Play Vitals 的 Crash／ANR 率 | ⏳ 待外部驗證 |

## 6. 結論

啟動與記憶體在可接受範圍；沒有量到卡頓，但**沒有做逐頁 jank 量測**（需 DevTools／Perfetto）。長時間實機壓測與 Vitals 數據待外部驗證。

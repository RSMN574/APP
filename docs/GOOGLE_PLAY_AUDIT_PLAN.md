# Google Play 上架前稽核：Phase 1 盤點與測試計畫

- 日期：2026-12-10
- 規範：使用者提供的 `GOOGLE_PLAY_RELEASE_AUDIT.md`（第 15 章 Phase 1：只讀分析，不改程式碼）
- 分支：`feature/i18n-design-system`（HEAD `cfe414a`）
- 判定：**NOT_VERIFIED**（Phase 2 尚未執行，以下全部是盤點與計畫，沒有任何項目因本文件而標為通過）

## 1. 既有稽核紀錄（已閱讀）

| 來源 | 內容 | 時效 |
|---|---|---|
| `CLAUDE.md` | 架構、規則、測試基礎設施 | 現行 |
| `docs/reports/architecture_optimization_roadmap.md` | 第 1～38 批，最後 2026-12-09 | 現行 |
| `docs/qa_bug_list.md`、`docs/qa_beta_release_report.md` | B01～B24（2026-11-19 Beta） | 舊；B01 MySQL 直連已在第 18 批解決 |
| `docs/reports/interaction_test_report.md`、`test/reports/interactive_test_report.md` | 899 元件、自動操作 40.6%、失敗 0 | **過期**（2026-11-24；現在 1113 元件） |
| `build/qa_reports/20261209-021224/report.md` | Release Gate：1 FAIL（format）、主機測試 1190 全過、覆蓋率 60.7% | 已過時（第 37、38 批後全套為 1246 項） |
| `docs/qa_evidence/release_gate_2026-12-08/` | 線上探測 22 縣市公車、AAB 建置 | AAB 去除符號失敗（SDK 路徑含空白，環境問題） |

## 2. 專案盤點

| 項目 | 數量／內容 |
|---|---|
| 工具鏈 | Flutter 3.38.5 / Dart 3.10.4、AGP 8.9.3、Kotlin 2.2.20、targetSdk 36 |
| 狀態管理 | Provider＋ChangeNotifier（`ProviderSetup`），Extended MVVM |
| 頁面檔（`*_page.dart`） | 37 個（另有 Dialog、BottomSheet、Tab，需在 `PAGE_INVENTORY.md` 展開） |
| 互動元件（AST 掃描） | 1113 筆（`test/interaction/generated/inventory_index.g.dart`） |
| 測試 | 主機測試檔 91 個（最近一次全套 1246 項）；整合測試 4 個（`app_flow`、`app_scenarios`、`interactive_crawler`、`live_data_probe`） |
| 資料來源 | 後端 `SERVICE_URL`：`/bootstrap`、`/api/bus/*`、`/api/rail/*`、`/api/bike/stations`、`/api/parking/offstreet`、`/api/ev/*`、`/api/metro/v2/*`、`/api/airports`、`/api/train`、`/api/predict`、`/api/tdx/{basic,advanced,historical}/*`（TDX 代理）、`/api/maas/routing`；地圖 SDK `{SERVICE_URL}/bus-planner/sdk/v1/embed.html` |
| 裝置 | 實機僅 MI 9（Android 11，`f4d57688`，指紋鎖）；**沒有建立任何模擬器** |

### 2.1 縣市矩陣（以 `TaiwanCity` 為準，共 22 縣市，不是規範範例的 8 個）

| 服務 | 支援縣市 |
|---|---|
| 公車 | 22 縣市全部 |
| 捷運 | 臺北、新北、桃園、臺中、高雄（5） |
| 停車 | 新北以外 21 縣市 |
| 充電站 | 連江以外 21 縣市 |
| YouBike | **`TaiwanCity` 未列**，由 `BikeProvider` 依目前城市直接查詢；實際有資料的縣市需以線上探測逐一確認 |
| 公路客運／台灣好行 | 不分縣市（台灣好行 92 條路線依縣市分組） |
| 臺鐵、高鐵、航空 | 不分縣市 |

## 3. 對照規範的缺口

| # | 規範章節 | 現況 | 缺口 |
|---|---|---|---|
| G1 | 全部 | 197 個未提交檔案（104 修改、3 刪除、90 新增），來自多個 session | 稽核對象不是固定版本；Phase 2 結果只代表當下工作區。建議先由使用者決定提交範圍 |
| G2 | §3 互動元件 | 爬蟲報告停在 899 元件、40.6% | 需以 1113 元件重跑；未覆蓋項（條件式渲染、需登入、需相機）要逐項列原因 |
| G3 | §4 全縣市 | 公車 22 縣市有線上探測（12-08）；其餘服務沒有逐縣市紀錄 | YouBike、捷運、停車、充電需逐縣市探測，並產生 `CITY_SERVICE_AUDIT.md` |
| G4 | §5.2 網路異常 | 主機測試有離線、500（`NetworkLog.offline`／`serverError`）；錯誤分類有 Timeout、FormatException | 401／403／404／429／DNS 失敗／JSON 格式錯誤需逐一確認有測試 |
| G5 | §6.4、§6.5 深淺色、無障礙 | 響應式掃描（多尺寸、字級、語系）＋golden | 多批「實機目視」仍是待外部驗證（第 29、35～38 批） |
| G6 | §7、§8 生命週期、長時間穩定 | `LifecycleCoordinator`、`PeriodicRefresher` 有測試 | 沒有長時間（頻繁切城市、開關網路、背景）壓測紀錄 |
| G7 | §9 裝置相容 | 只有 MI 9 | 規範要求「不同尺寸模擬器」：建置機記憶體約 3 GB，模擬器可能無法執行，需使用者決定 |
| G8 | §12 Release | APK 90.8 MB 可建置；AAB 去除除錯符號失敗 | Android SDK 路徑含空白，需移到無空白路徑後重建 AAB |
| G9 | §12 上架外部項目 | 已列待外部驗證 | Play Console：資料安全、`SCHEDULE_EXACT_ALARM`、`FOREGROUND_SERVICE_LOCATION`、`AD_ID` 聲明；隱私權政策公開網址；舊 Maps API 金鑰已在歷史 commit 曝光需停用 |
| G10 | §10 安全 | release_audit PASS（無寫死金鑰、無 MySQL） | `bike_provider.dart:90` 有 `print(city)`（release 也會輸出，P3） |

## 4. Phase 2 執行計畫

依序執行，每步產生證據到 `docs/qa_evidence/play_release_audit_2026-12-10/`：

1. **主機全套**：`flutter analyze`、`flutter test`（全部）、`design_system_gate.py`、`release_audit.py`。
2. **互動元件**：重跑 `tool/interactive_scanner` 與主機爬蟲，更新覆蓋率，逐一列出未覆蓋原因 → `UI_COMPONENT_INVENTORY.md`。
3. **頁面盤點**：37 個頁面＋Dialog／BottomSheet／Tab、導航關係、各頁 API → `PAGE_INVENTORY.md`。
4. **全縣市線上探測**（唯讀 GET，正式後端）：22 縣市 × 公車／YouBike／捷運／停車／充電，加公路客運、台灣好行 → `CITY_SERVICE_AUDIT.md`、`API_CONNECTIVITY_REPORT.md`。
5. **網路異常**：補齊 401／403／404／429／Timeout／DNS／壞 JSON 的主機測試（若缺）。
6. **實機 MI 9**（需使用者解鎖）：整合情境、正式資料探針、深淺色與字級目視、背景恢復、飛航模式切換。
7. **Release 建置**：`qa_check.ps1 -Online -Build`；AAB 若仍因 SDK 路徑失敗則標 BLOCKED（環境）。
8. **報告**：規範第 14 章 10 份文件＋最終判定；同時在路線圖追加「第三十九批」作為索引。

## 5. 需要使用者決定

- **報告位置**：規範要求 `docs/` 下 10 份新文件；`CLAUDE.md` 規定「不要另開新的總報告」。建議兩者並行：照規範建立 10 份文件，路線圖追加一批指向它們。
- **提交範圍（G1）**：是否先把目前工作區提交成一個固定版本再稽核。
- **模擬器（G7）**：建置機資源不足，是否只用 MI 9＋主機多尺寸掃描，模擬器項目標「待外部驗證」。
- **Phase 3 修復**：發現的問題要邊找邊修，還是先出完整清單再決定。

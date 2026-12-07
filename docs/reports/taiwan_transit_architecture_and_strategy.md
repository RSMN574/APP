# 台灣通（Taiwan Transit）完整架構說明與發展策略

更新：2026-12-01（第十八批「App 改用後端、移除 MySQL 直連」完成後）
範圍：Flutter App（`C:\untitled`，分支 `feature/i18n-design-system`）＋ Node/Express 後端（`Documents\server`）
性質：總覽與策略文件。逐批的優化紀錄仍寫在 `architecture_optimization_roadmap.md`；細項技術目標見 `future_optimization_roadmap.md`。

> 數字來源：本文件撰寫當下以 `find`／`wc`／`grep` 量測的程式碼；競品資訊來自 Google Play 頁面與公開評測（2026-12-01 查詢），標註「待外部驗證」者未實測。

---

## 1. 一句話定位

**一個 App 查完台灣所有「移動」相關資訊**：公車、捷運、臺鐵、高鐵、航空、YouBike、停車、路況、充電站、計程車、天氣，並以「附近站點」為入口，加上 YouBike 供需預測、高鐵座位狀態、里程紀錄等延伸功能。

## 2. 現況快照

| 指標 | 數值 |
|---|---|
| Dart 檔案（`lib/`） | 270 個，約 6.8 萬行（不含 l10n 產生檔） |
| Feature 模組 | 22 個 |
| 最大模組 | 臺鐵 `railway` 12,325 行、公車 `bus` 12,284 行、捷運 `metro` 5,524 行 |
| 測試 | 68 個測試檔、約 353 個 `test`／`testWidgets`；4 支實機整合測試 |
| 平台 | Android（targetSdk 36）；iOS 未上架 |
| 熱更新 | Shorebird code push（第十七批） |
| 後端 | Express 4 + mysql2 + node-cron，12 組路由、12 個 service、2 個同步排程 |
| 資料庫連線 | **App 端已無**（2026-12-01 移除 `mysql_client`／`mysql1`） |
| Git | 174 個 commit；目前工作分支尚有大量未提交變更（design_system、backend_client 等） |

---

## 3. 系統全景

```mermaid
flowchart LR
  subgraph App[Flutter App]
    UI[Pages / Widgets] --> VM[state: ChangeNotifier ViewModel]
    VM --> Repo[Repository]
    Repo --> Svc[Service]
    Svc --> TDXC[TdxApiClient]
    Svc --> BC[BackendClient]
    Svc --> SQL[(sqflite 本機)]
    Svc --> FB[Firebase SDK]
  end
  TDXC -->|Bearer token| TDX[(交通部 TDX API)]
  BC -->|HTTPS + API Key| BE[Node/Express 後端]
  TDXC -.換 token.-> BE
  BE --> MY[(MySQL)]
  BE --> TDX
  BE -->|cron 同步| MY
  Svc --> CWA[(中央氣象署 OpenData)]
  FB --> FIRE[(Auth / Firestore / Storage / Crashlytics / Perf / Remote Config / App Check / FCM)]
  App --> SB[(Shorebird 熱更新)]
```

三條資料路徑：

1. **即時資料 → TDX 直連**：公車到站、捷運列車、臺鐵／高鐵時刻與動態、停車、路況。Token 由後端 `POST /tokens` 換取，App 不持有 TDX 金鑰。
2. **靜態／彙整資料 → 自家後端**：`/bootstrap`、捷運 v2 目錄、機場、臺鐵路網找路、YouBike 預測，以及取代 MySQL 直連的唯讀端點（`/api/bus/*`、`/api/rail/*`、`/api/bike/stations`、`/api/parking/offstreet`、`/api/ev/*`）。
3. **使用者資料 → Firebase**：登入、雲端同步（行程、收藏）、推播、錯誤與效能監控、遠端設定。

---

## 4. 前端架構

### 4.1 分層：feature-first Extended MVVM

```
lib/
├─ main.dart                 # ProviderSetup.getProviders：所有 DI 集中於此
├─ core/                     # 跨 feature 基礎設施（43 檔）
│  ├─ city/                  # TaiwanCity 單一城市來源、自動偵測
│  ├─ config/                # AppConfig（dart-define；缺必要值即 StateError）
│  ├─ error/                 # AppException、ErrorCode、ErrorMapper、AppErrorHandler
│  ├─ network/               # BackendClient、RequestCache（合併請求、不快取失敗）
│  ├─ cache/                 # ApiCache、CachedEntry
│  ├─ state/                 # LoadState<T>／ViewState
│  ├─ lifecycle/             # LifecycleCoordinator、LifecycleAware
│  ├─ location/              # LocationService、距離、行政區查詢
│  ├─ transit/               # ArrivalStatus 到站狀態型別
│  ├─ update/                # Shorebird code push 控制與重啟提示
│  ├─ localization/          # context.l10n、交通格式化
│  └─ widgets/               # AppCustomBar、AppErrorView、地圖等
├─ design_system/            # foundations（色彩、Token、品牌色）＋ components ＋ gallery
├─ const/                    # 舊 Token 入口（過渡，對應 design_system/foundations）
├─ database/                 # TdxApiClient、get_data、sqflite
├─ firebase/                 # Firebase 初始化與服務包裝
├─ l10n/                     # ARB（zh 範本、en）與產生檔
└─ features/<feature>/data/
   ├─ model/  services/  repositories/  state/  pages/  widgets/
```

| 層 | 職責 | 規則 |
|---|---|---|
| Service | 呼叫 TDX／後端／sqflite／Firebase | 失敗一律丟 `AppException`，不回傳空集合 |
| Repository | 對外唯一資料入口、快取、組合多來源 | 頁面不得直接 import `database/` |
| state | `ChangeNotifier` ViewModel，持有 `LoadState` | 定時刷新接 `LifecycleCoordinator`／`PeriodicRefresher` |
| pages／widgets | 純畫面 | 錯誤用 `AppErrorView`，頂部列用 `AppCustomBar` |

### 4.2 模組規模

| Feature | 檔數 | 行數 | 說明 |
|---|---:|---:|---|
| railway | 22 | 12,325 | 臺鐵、高鐵時刻與動態、通勤、高鐵座位狀態、路網找路 |
| bus | 33 | 12,284 | 市區／公路客運、站牌、到站、時刻、路線規劃 |
| metro | 27 | 5,524 | 多系統捷運：路線圖、附近、站板、規劃、班距推算 |
| nearby_stations | 10 | 3,552 | 首頁核心：附近公車／捷運／火車（`NearbyStationCard`） |
| airport | 5 | 2,858 | 航班動態 |
| auth | 18 | 2,183 | Firebase 登入、註冊、個人資料 |
| tools | 1 | 1,930 | 速度計 |
| parking | 4 | 1,767 | 路外停車 |
| transit_alerts | 6 | 1,725 | 跨運具營運通報中心（adapter 模式） |
| youbike | 7 | 1,630 | 站點、即時車位、供需預測 |
| home | 4 | 1,445 | 首頁地圖、交通格狀入口、底部面板 |
| mileage | 5 | 1,393 | 鐵路／飛行里程紀錄 |
| ev_charging | 3 | 1,368 | 充電站 |
| settings／startup／notification／weather／traffic／taxi／profile／sync／diagnostics | — | 約 6,500 | 設定、啟動動畫與引導、到站提醒、天氣、路況、叫車連結、雲端同步、診斷 |

### 4.3 啟動流程

```mermaid
sequenceDiagram
  participant M as main()
  participant F as Firebase
  participant P as ProviderSetup
  participant S as Splash/StartupGate
  participant H as Home
  M->>F: 初始化（Crashlytics 錯誤攔截）
  M->>P: 建立 Provider（ChangeNotifierProvider 延遲建立）
  P->>S: Splash → 首次啟動顯示 Onboarding
  S->>H: 首頁可互動（StartupMetrics.homeInteractive）
  H-->>F: 之後才啟動 App Check
  H-->>H: 依需要才 load() 各 feature（啟動請求數由 startup_requests_test 鎖定）
```

### 4.4 錯誤、狀態、生命週期（三條紀律）

1. **能分辨「查無資料」與「載入失敗」**：Service 失敗必拋、`BackendClient.getJsonOrNull` 只把 404 視為查無；由 `test/audit/data_error_propagation_test.dart` 守住。
2. **失敗時保留舊資料**：`LoadState.error(previous)`；`RequestCache`／`TtlFutureCache` 合併並發請求、不快取失敗。
3. **背景不耗電**：GPS 與定時刷新跟著 App 生命週期暫停，回前景超過 `staleAfter` 才立即刷新。

---

## 5. 後端架構

| 類別 | 內容 |
|---|---|
| 框架 | Express 4、compression、cors、express-rate-limit、mysql2、node-cron |
| 中介層 | `apiKeyAuth`、`cors`、`errorHandler`、`requestLogger` |
| 路由 | airport、auth、bootstrap、bus、metro（v1／v2）、mobility、rail、station、train、ubike |
| Service | bootstrap、busData、metroCatalog／Normalizer、mobilityData、predict、railData、route、station、train、token |
| 排程 | `syncBikeAvailability`（YouBike 車位歷史）、`syncTaichungBus` |
| 演算法 | `trainRouteFinder.js` + `adjacency_merged.json`（臺鐵路網找路）；`predictService`（同星期 × 同時段 ±window 歷史樣本＋短期線性趨勢、離群值過濾、時間加權） |
| 過渡層 | `BackendClient.legacyRow` 把 mysql2 物件轉回舊的全字串列，讓既有 `json.decode(row['X'])` 不用改 |

---

## 6. 品質保證體系

| 層級 | 內容 |
|---|---|
| 靜態分析 | `flutter analyze`（CI 只讓 error 失敗；既有 warning 約 24、`use_build_context_synchronously` 約 54） |
| 單元／Widget | 68 個測試檔，含 audit（錯誤傳遞、啟動請求數）、design_system、goldens、l10n |
| 互動元件 | `tool/interactive_scanner` 以 AST 盤點 → 爬蟲自動點擊 → 合併報告 |
| 響應式 | `responsive_sweep_test` 以多尺寸 × 字級 × 語系掃描主要頁面 |
| 整合 | 主機與實機共用 `scenarios.dart`；`live_data_probe_test` 探測正式資料 |
| CI | GitHub Actions：變更檔 format、analyze、test、debug／release APK |
| 線上監控 | Crashlytics、Performance、Analytics（Console 端數據**待外部驗證**） |

---

## 7. 現況健檢

### 7.1 優點

- **涵蓋面是同類 App 最廣的之一**：航空、停車、路況、充電站、計程車、里程紀錄，一般公車 App 沒有。
- **有自己的後端與資料**：YouBike 供需預測、臺鐵路網找路、捷運目錄正規化，不是單純轉接 TDX。
- **安全面已補上最大缺口**：APK 不再含資料庫連線資訊；TDX 金鑰留在後端。
- **工程紀律完整**：統一錯誤處理、LoadState、Lifecycle、城市單一來源、設計系統套件化、雙語、熱更新、自動化互動測試。

### 7.2 技術債（依影響排序）

| # | 問題 | 證據 | 影響 |
|---|---|---|---|
| D1 | 巨型頁面 | `train_page.dart` 3,444 行；`airport_page` 2,341；`nearby_stations_page` 2,161；`bus_time_page` 2,064；另有 11 個頁面超過 1,000 行 | 難測試、難改、重建範圍大 |
| D2 | 狀態管理不一致 | 12 個檔案仍用 `FutureBuilder`，只有 6 個檔案使用 `LoadState` | 刷新失敗時整塊變錯誤畫面、沒有舊資料 |
| D3 | 舊 UI 套件殘留 | `quickalert`／`fluttertoast` 仍在 7 個檔案 | 外觀不一致、深色模式與無障礙不可控 |
| D4 | 非同步 context 使用 | 約 54 處 `use_build_context_synchronously` | 潛在崩潰（頁面已關閉後操作） |
| D5 | 過渡層未拆 | `legacyRow`、`lib/const/` 與 `lib/design_system/foundations/` 並存 | 兩套入口，新人容易用錯 |
| D6 | 未提交變更過多 | 工作分支上有數十個新增／修改檔未 commit | 回溯困難、出事難以定位 |
| D7 | 單點依賴 | 所有 Token 與資料庫類資料都經單一後端；TDX 也會出狀況（TDX 官網 2026-12-01 公告臺中市公車資料異常） | 後端或 TDX 中斷時整個 App 受影響 |
| D8 | 只測過一台實機 | 實機測試僅 MI 9 | 其他品牌／Android 版本相容性未知 |
| D9 | 只有 Android | iOS 未建置上架 | 失去約一半台灣手機使用者 |

---

## 8. 同性質 App 比較

資料：Google Play 頁面與公開評測（2026-12-01 查詢）。「—」表示未見該功能，不代表確定沒有。

| 面向 | **台灣通** | Bus+ | 台灣等公車（Yahoo） | 台北捷運Go（官方） | Google 地圖 |
|---|---|---|---|---|---|
| 全台公車動態 | ✔ | ✔（含金門、連江、公路客運） | ✔ | 部分（轉乘資訊） | ✔ |
| 捷運 | 多系統，含班距推算 | 7 系統，含票價 | ✔ | 台北為主，最完整 | ✔ |
| 臺鐵／高鐵 | 時刻、動態、通勤、高鐵座位狀態 | 時刻＋**站內訂票**、搶票提醒、高鐵訂票 | 時刻表 | — | 時刻 |
| YouBike | 即時＋**供需預測** | 即時 | 即時 | 周邊站點 | 部分 |
| 航空／停車／路況／充電站 | ✔（獨有組合） | — | 機場客運 | 停車資訊 | 路況、停車（部分） |
| 門到門路線規劃 | 部分（公車、捷運、臺鐵各自規劃） | 串 Google 規劃 | 串 Google Directions | 捷運內規劃 | **最強** |
| 桌面小工具 | **無** | ✔（招牌功能） | — | — | ✔ |
| 上車／下車提醒 | 到站提醒 | **上車＋GPS 下車提醒** | 到站提醒 | — | — |
| 公車擁擠度 | — | 台北市 ✔ | — | — | 部分 |
| 收藏群組 | 收藏、雲端同步 | 6 種情境群組 | 群組＋雲端同步 | — | 儲存地點 |
| 無障礙資訊 | 字級、深色模式 | 低底盤標示 | 字型大小 | **無障礙出口** | 部分 |
| 營運通報 | **跨運具通報中心** | — | — | 官方公告 | 部分 |
| 平台 | Android | iOS＋Android | iOS＋Android | iOS＋Android | 全平台 |
| 商業模式 | 尚未定 | 廣告＋VIP 月費約 NT$31 | 廣告 | 免費 | 免費 |
| 規模 | 尚未上架／內測 | 100 萬+ 下載、4.7 星、3.8 萬評論 | 100 萬+、4.7 星、2.2 萬評論 | 官方 | — |

其他值得參考：Moovit（使用者回報＋官方資料）、TDX 示範應用列出的 Citymapper、TransTaiwan（軌道轉乘規劃）、巴視達（全台公車 GPS 視覺化）、台鐵時刻表 GPTs（口語查詢）。

### 8.1 結論

- **台灣通的護城河**：「涵蓋最廣」＋「自有預測與彙整資料」＋「跨運具通報」。Bus+／等公車都是「公車起家、往外擴」，台灣通是「一開始就是全運具」。
- **最大差距**：**桌面小工具、上下車提醒、訂票、iOS**。這四項是使用者每天會用到的功能，也是 Bus+ 評價高的主因。
- **不要正面硬拚**：Google 地圖的門到門導航、官方 App 的訂票。前者用「串接＋補即時資訊」，後者用「深連結」。

---

## 9. 開發目標方向（產品）

### 方向 A：從「查詢工具」變成「每日通勤助理」（最優先）

| 目標 | 內容 | 為什麼 |
|---|---|---|
| A1 桌面小工具 | 收藏站牌到站時間、YouBike 車位、下一班臺鐵；Android `AppWidget`（可用 `home_widget` 或 Glance 原生） | 競品第一名的招牌功能；每天開啟次數的關鍵 |
| A2 通勤情境 | 上班／回家自動切換收藏群組（依時段＋位置） | 減少每次查詢的點擊 |
| A3 上下車提醒 | 上車提醒（到站前 N 分）＋ GPS 下車提醒（前景服務、遵守 Android 15 前景服務類型） | Bus+ 3.6.9 新增並主打 |
| A4 異常主動推播 | 收藏路線出現停駛、誤點、通報時推 FCM | 把通報中心從「被動看」變「主動告知」 |

### 方向 B：把「全運具」變成真正的「跨運具」

| 目標 | 內容 |
|---|---|
| B1 統一「下一班」模型 | `NextDeparture`（即時／預定／推算、方向、更新時間），附近頁四種運具共用一張卡 |
| B2 附近智慧推薦 | 依步行時間＋下一班時間跨運具排序（「現在最快能搭上的是……」） |
| B3 跨運具轉乘規劃 | 先做「軌道＋捷運」（已有臺鐵路網與捷運規劃），再加公車；長期用 RAPTOR／CSA 於後端 |
| B4 最後一哩 | 目的地附近 YouBike 預測車位、停車場空位、充電站狀態一起顯示 |

### 方向 C：資料加值（自己的護城河）

| 目標 | 內容 |
|---|---|
| C1 預測擴大 | YouBike 預測從台北／台中擴到其他城市；加公車到站準確度修正（歷史誤差學習） |
| C2 停車空位預測 | 沿用 `predictService` 的歷史樣本法 |
| C3 擁擠度 | 先接有開放資料的城市（台北公車），再評估捷運 |

### 方向 D：觸及更多使用者

| 目標 | 內容 |
|---|---|
| D1 iOS 版 | Flutter 已具備；需處理 Firebase iOS 設定、權限文案、App Store 審查 |
| D2 無障礙 | 低底盤公車標示、無障礙出口、TalkBack 全流程測試 |
| D3 觀光客 | 英文已完成；加日文、韓文（TDX 已有 Ko 欄位）、機場→市區情境入口 |
| D4 訂票深連結 | 臺鐵 e 訂通、高鐵 T Express 深連結帶入起訖站與日期，不自己做訂票 |

---

## 10. 優化方向（技術）

### 短期（1～2 週）

| 項目 | 驗收標準 |
|---|---|
| 把工作分支上的變更分批 commit、開 PR 合回 master | 工作區乾淨；每批一個可回溯的 commit |
| Firebase Console 端驗證 Crashlytics／Performance 有數據 | 截圖存證據（**待外部驗證**） |
| 後端可用性監控：健康檢查端點＋外部 uptime 監測＋TDX 異常告警 | 後端或 TDX 中斷 5 分鐘內收到通知 |
| 移除 `quickalert`、`fluttertoast`（7 檔） | 套件從 `pubspec.yaml` 移除，改用 design_system 的 `AppBanner`／`showAppDialog` |

### 中期（1～2 個月）

| 項目 | 驗收標準 |
|---|---|
| 巨型頁面拆分（臺鐵 → 附近 → 機場 → 公車時刻） | 每頁 < 800 行；資料邏輯在 ViewModel 並有單元測試 |
| `FutureBuilder` → `LoadState`（12 檔） | 「刷新失敗仍顯示舊資料」測試通過 |
| `use_build_context_synchronously` 歸零 | analyze 該規則 0 筆 |
| 拆除 `legacyRow` 過渡層與 `lib/const/` 舊入口 | 新舊 Token 入口只剩 `design_system` |
| 離線優先：收藏站牌、時刻表本機快取，顯示資料時間 | 飛航模式下收藏與時刻表可看、標示「最後更新」 |
| 多裝置測試：Firebase Test Lab 裝置矩陣 | 至少 3 品牌 × Android 12–15 通過整合情境（**待外部驗證**） |

### 長期（3～6 個月）

| 項目 | 驗收標準 |
|---|---|
| 後端高可用：容器化、多實例、TDX 回應快取層、讀取副本 | 單一實例故障不影響服務 |
| 後端演算法：RAPTOR／CSA 跨運具規劃 | 測試集上與 Google 結果比較，誤差可量化 |
| Remote Config 功能開關＋分階段推出 | 新功能可遠端關閉 |
| 效能：啟動時間、地圖頁記憶體、列表重建 | 冷啟動與首頁可互動時間有基準並納入 CI 回歸 |

### 不建議做

- 換成 Riverpod／Bloc、加 `get_it`、全專案一次 `dart format`、自己做訂票金流。理由同 `architecture_optimization_roadmap.md`「不建議做的事」。

---

## 11. 建議路線圖

```mermaid
gantt
  dateFormat YYYY-MM-DD
  title 台灣通 2026-12 ～ 2027-05
  section 穩定
  分支整理與合併            :a1, 2026-12-02, 7d
  後端與 TDX 監控           :a2, 2026-12-02, 10d
  移除舊 UI 套件            :a3, after a1, 7d
  section 通勤助理
  桌面小工具                :b1, 2026-12-16, 21d
  上下車提醒                :b2, after b1, 21d
  收藏異常推播              :b3, after b2, 14d
  section 架構
  巨型頁面拆分＋LoadState    :c1, 2026-12-16, 60d
  離線優先                  :c2, after c1, 30d
  section 擴張
  iOS 版                    :d1, 2027-02-01, 45d
  統一下一班＋附近推薦       :d2, 2027-02-15, 45d
  跨運具規劃（後端）         :d3, 2027-03-15, 60d
```

## 12. 成功指標

| 類別 | 指標 | 初始目標 |
|---|---|---|
| 穩定 | Crashlytics 無崩潰使用者比例 | ≥ 99.5% |
| 效能 | 首頁可互動時間（MI 9） | 建立基準後每季改善 10% |
| 黏著 | 7 日留存、每日開啟次數 | 小工具上線後比較前後 |
| 資料 | 後端可用率、TDX 失敗率 | 99.5%、可觀測 |
| 品質 | analyze warning、巨型頁面數 | < 10、0 個 > 1,500 行 |

## 13. 主要風險

| 風險 | 對策 |
|---|---|
| TDX 配額、異常或欄位異動（例：2026-11 韓語欄位 Kr→Ko） | 後端快取＋異常告警；欄位解析集中在 Service 並有 fixtures 測試 |
| 後端單點故障 | 健康檢查、自動重啟（PM2 已有 `ecosystem.config.cjs`）、長期多實例 |
| 背景定位與前景服務政策（Android 15、Play 政策） | 下車提醒上線前跑 `play-policy-insights` 審查 |
| 功能面太廣、維護人力有限 | 依使用數據砍低使用功能（Analytics 先埋點） |
| 開發機資源不足（C 槽、記憶體） | 一次一個 Gradle build；大型產物放 D 槽 |

## 14. 相關文件

- 逐批紀錄：`architecture_optimization_roadmap.md`
- 技術目標細項（①–⑮）：`future_optimization_roadmap.md`
- 歷史審查：`taiwan_transit_architecture_review.md`、`taiwan_transit_full_architecture_report.md`、`taiwan_transit_full_review.md`
- 稽核：`bug_audit_report.md`、`data_loading_audit.md`、`ui_ux_audit.md`、`performance_audit.md`
- 後端端點規格：`Documents\server\docs\phase1_mysql_endpoints.md`

---

## 15. 未來功能清單（依難度由高到低，2026-12-03）

第 9 節是「接下來該做的」，這一節是「做出來就沒人追得上的」。難度以 ★ 表示（★★★★★ 最難），每項都列出卡關點，避免只是願望清單。

| # | 功能 | 難度 | 使用者看到什麼 | 真正的卡關點 |
|---|---|---|---|---|
| F1 | **全運具即時轉乘規劃（RAPTOR＋即時修正）** | ★★★★★ | 「現在出發最快到」：公車＋捷運＋臺鐵＋高鐵＋YouBike 一起排，誤點時自動改道 | 全台 GTFS 化（TDX 各運具格式不一）、轉乘步行圖（站點間步道距離）、即時延誤注入、後端每次查詢 < 300 ms；需記憶體常駐的時刻表索引，現有單機後端不夠 |
| F2 | **公車到站預估自我修正（歷史誤差學習）** | ★★★★★ | 「官方說 5 分，實際約 8 分（信心 80%）」 | 需長期蒐集 A2 動態（每路線每站每時段），資料量每月數十 GB；模型要分時段、天候、事件；冷啟動城市沒樣本；要能解釋，不然使用者不信 |
| F3 | **自動通勤偵測（不用設定就知道你要去哪）** | ★★★★★ | 早上 8 點開 App 首頁直接是「往公司：300 路 3 分後到」 | 背景定位的隱私與 Play 政策、裝置端學習（不上傳軌跡）、電量；Android 15 前景服務類型限制；判斷錯誤時的體驗成本很高 |
| F4 | **車廂擁擠度預測（捷運／臺鐵／公車）** | ★★★★☆ | 「下一班較擠，再下一班有座位」 | 只有少數城市有開放資料（北捷部分車站、公車 IC 刷卡量有延遲）；需群眾回報＋歷史刷卡量融合；回報要防灌水 |
| F5 | **離線全台時刻表＋離線找路** | ★★★★☆ | 山區、地下、飛航模式仍可查臺鐵／高鐵／公車時刻並規劃 | 全台資料壓縮到 < 30 MB（差分更新、字典壓縮）、裝置端 CSA 演算法、版本一致性（時刻表改版當天） |
| F6 | **停車場空位預測＋「到了還有位嗎」** | ★★★★☆ | 出發前就知道「預計 18:20 抵達時剩 3～8 格」 | TDX 即時車位只有 13 縣市；需持續取樣建模（後端排程、儲存）；車站停車場尖峰模式差異大；預測區間要誠實 |
| F7 | **電動車充電行程規劃** | ★★★★☆ | 輸入目的地與剩餘電量，自動安排沿路充電站（優先有空槍、接頭相容） | 需車款電耗模型、坡度、空調耗電；空槍狀態 30 秒就變；高速公路服務區資料與縣市資料分開；接頭型別對照 |
| F8 | **AR 站內導引（出口／月台／轉乘）** | ★★★★☆ | 舉起手機看到「往 3 號出口 →」 | 站內地圖無開放資料需自行建置；室內定位（無 GPS）需視覺定位或 BLE；ARCore 裝置相容性 |
| F9 | **跨運具異常連鎖分析** | ★★★☆☆ | 「臺鐵新竹段延誤 → 你的轉乘公車可能接不上，建議改搭 X」 | 通報中心事件需結構化（目前多為文字）、事件與路線的空間對應、推播頻率控制避免騷擾 |
| F10 | **無障礙全程模式** | ★★★☆☆ | 只排低底盤公車、有電梯的捷運出口、無障礙車廂位置 | 低底盤資料在 TDX 車輛層級、電梯故障即時資料大多沒開放、需與身障團體一起驗證 |
| F11 | **觀光客模式（日韓語＋機場→飯店一鍵）** | ★★★☆☆ | 下飛機選飯店就排好路線與票種建議 | 日文翻譯品質、票種（TPASS、悠遊卡、一日票）規則複雜且各縣市不同、站名音譯不一致 |
| F12 | **TPASS 划算計算機** | ★★☆☆☆ | 依實際搭乘紀錄算「這個月買 TPASS 省多少」 | 搭乘紀錄需使用者授權或自行記錄（App 已有里程紀錄可延伸）；各生活圈方案與適用運具常改 |

**建議順序**：F12（2 週，立即有感）→ F9（接通報中心）→ F6（沿用 `predictService` 的取樣法，且本批已讓停車涵蓋 21 縣市）→ F7（本批已有全縣市即時空槍）→ F1／F2（需後端擴編，配合第 10 節長期項目）。

**本批已鋪路的部分**：停車、充電改用 TDX 後涵蓋 21 縣市；充電站「整個縣市一次取得空槍數」是 F7 的資料基礎；附近站點的統一下一班模型（`NextDeparture`）是 F1 結果呈現的基礎。

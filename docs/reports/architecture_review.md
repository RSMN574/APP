# 架構與 OOP 審查

更新：2026-11-24 ｜ 分支：`feature/i18n-design-system`（未 commit）｜ 基準：`lib/` 244 個 Dart 檔、66,422 行（不含 `lib/l10n/`）

## 1. 現況架構

```mermaid
flowchart TB
  subgraph UI["View（features/*/data/pages, widgets）"]
    P1[頁面 Widget] --> W1[共用元件 core/widgets<br/>AppCustomBar · AppErrorView · AppLoading]
  end
  subgraph VM["ViewModel（features/*/data/state）"]
    V1[ChangeNotifier ViewModel / Provider<br/>LoadState · LifecycleAware]
  end
  subgraph DATA["Data"]
    R1[Repository<br/>快取 · 去重 · 合併來源]
    S1[Service<br/>TDX · 後端 v2 · MySQL · Firebase]
  end
  subgraph CORE["core"]
    C1[city · location · lifecycle · error · cache · startup]
  end
  P1 -- context.watch / ListenableBuilder --> V1
  V1 -- 建構子注入 --> R1
  R1 --> S1
  V1 --> C1
  R1 --> C1
  DI[ProviderSetup（main.dart）<br/>22 個 App 層級 Provider] -. 注入 .-> V1
  DI -. 注入 .-> R1
```

| 面向 | 現況 | 證據 |
|---|---|---|
| 模式 | Extended MVVM（View → ViewModel → Repository → Service），以 Provider 做依賴注入 | `ProviderSetup.getProviders`（22 個 App 層級 Provider） |
| ViewModel | 28 個 `ChangeNotifier`；新程式統一使用 `LoadState`（initial、loading、data、empty、error 含 previous） | `core/state/load_state.dart` |
| Repository | 公車、捷運、台鐵、附近站點、YouBike、停車、充電站、機場等都有 Repository，負責快取（`RequestCache`：TTL＋同時請求合併）、多來源合併、失敗保留舊資料 | `features/*/data/repositories/` |
| Service | 單純包裝外部 API（TDX、後端 v2、MySQL、Firebase），不含 UI | `features/*/data/services/` |
| 生命週期 | `LifecycleCoordinator` 加上 `LifecycleAware`，取代原本 4 套頁面 observer；`PeriodicRefresher` 統一定時更新 | 前幾批 |
| Feature 結構 | 22 個 feature 都在 `features/<name>/data/{model,pages,repositories,services,state,widgets}` 下，依需要取用子資料夾 | 見第 3 節 |

## 2. 本次（2026-11-23～24）改善

| 原則或模式 | 改善 | 位置 |
|---|---|---|
| 單一資料來源（Repository） | NearStation 與捷運頁共用 App 層級的 `MetroDataRepository` 與 `MetroStationBoardRepository`，移除 NearStation 自建的 MySQL 捷運路徑 | `metro_nearstation_report.md` |
| Adapter | `MetroSystemAdapter`：後端代碼 → TDX RailSystem | `metro/data/services/` |
| Strategy／資料來源優先序 | `MetroNextArrival.pick`：即時 → 時刻表 → 班距 → 無資料 | `metro_board_models.dart` |
| 組合優於繼承 | `NearbyMetroViewModel` 組合 `MetroNearbyViewModel`，不另寫距離排序 | `nearby_stations/data/state/` |
| 單一資料來源（設定） | `TaiwanCity` 成為唯一城市目錄（固定順序、規格欄位、`supporting(type)`），刪除 3 份重複對照表 | `core/city/taiwan_city.dart` |
| 介面隔離與依賴反轉 | `CodedException`：功能例外自行宣告錯誤代碼，`core` 不依賴 feature | `core/error/app_exception.dart` |
| 單一職責 | `ErrorMapper` 是唯一的錯誤文字來源；`AppErrorView` 是唯一的錯誤畫面 | `core/error/`、`core/widgets/` |
| 開放封閉 | `AppCustomBar` 以參數擴充（自訂標題、背景色、Sliver 版），各頁不再自建 AppBar；防回歸測試禁止使用原生 `AppBar(` | `core/widgets/app_custom_bar.dart` |
| 橫切關注點集中 | `HorizontalSafeArea` 掛在 `MaterialApp.builder` | `core/widgets/horizontal_safe_area.dart` |
| 可測試性 | Repository、ViewModel 以建構子注入（`clock`、`api`、`cache`）；Firebase 服務在未初始化時是 no-op；Remote Config、App Check 的選擇邏輯抽成可測的純函式 | 各測試 |

沒有為了設計模式而新增抽象層：例如 `ErrorCode` 直接 `typedef` 既有的 `AppErrorCategory`，沒有另建一套列舉。

## 3. 尚存問題（依嚴重度）

| 問題 | 證據 | 影響 |
|---|---|---|
| **大型頁面 Widget** | `train_page.dart` 3,444 行、`airport_page.dart` 2,341、`nearby_stations_page.dart` 2,215、`bus_time_page.dart` 2,063、`train_schedule_page.dart` 1,931、`speedometer_page.dart` 1,925、`hsr_page.dart` 1,841、`bus_page.dart` 1,656、`parking_page.dart` 1,653 | 頁面裡混有資料處理與狀態，難以測試，重建範圍大 |
| **頂層可變全域狀態** | `train_schedule_page.dart` 的 `trainData`（已在開頁時清空，未改成實例欄位）、`allLines`；`get_data.dart` 的 `jsonData`、`busCurrentCity`；`nearby_stations_page.dart` 的 `_stopNameEn`；`fcm.dart` 的 `FCMtoken` | 跨頁面互相污染、測試互相干擾 |
| **不合理的 Singleton** | 10 個：`MySqlConnectionManager`、`TokenManager`、`FavoriteService`、`ScheduleService`、`AppDatabase`、`BusRouteDb`、`MetaDb`、`BootstrapService`、`BikePredictionService`、`AppLifecycleDiagnostics`。資料庫類合理；`FavoriteService`、`ScheduleService`、`BikePredictionService` 可改為由 `ProviderSetup` 注入 | 測試需要替換時只能靠全域狀態 |
| **App 直連 MySQL** | `database/get_data.dart`（`mysqlSelect`）仍被公車、站牌等使用；連線資訊來自 `--dart-define` | 安全性（APK 內含連線資訊）與可測試性；已列 P0（見路線圖） |
| **結構不一致** | `lib/` 頂層仍有 `const/`、`database/`、`models/`、`firebase/`、`secure_storage/`，不在 `core/` 或 `features/` 下；`MarkerProvider`（UI 狀態）放在 `const/regular_class.dart` | 新人難以判斷該放哪裡 |
| 資料層含 UI | `get_data.dart` 在資料層直接跳 Toast（本次已去除原始錯誤內容，但仍在資料層） | 違反分層 |
| `use_build_context_synchronously` | QA B10 剩餘項目 | 非同步後使用已卸載的 context |
| analyze | 0 error、69 warning、約 700 info | 多為既有程式（未使用欄位、多餘的 null 檢查） |

## 4. 建議（詳見 `future_optimization_roadmap.md`）

1. 把大型頁面的資料處理移到 ViewModel，每頁一個 PR。順序：台鐵 → 附近站點 → 公車時刻。
2. 全域變數改成頁面或 ViewModel 的實例狀態（先做 `trainData`）。
3. `FavoriteService`、`ScheduleService`、`BikePredictionService` 改由 Provider 注入。
4. 依「重大檔案搬移前先列計畫」的規則：`const/`、`database/`、`models/` 遷入 `core/` 或各 feature，先列出搬移清單，經同意後再分批執行。本次**未搬移任何檔案**。

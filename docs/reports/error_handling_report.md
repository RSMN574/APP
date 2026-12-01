# 統一錯誤處理報告

更新：2026-11-24 ｜ 分支：`feature/i18n-design-system`（未 commit）

## 1. 架構

```
資料層例外 ──▶ CodedException（各功能自行宣告 ErrorCode）
             └▶ 其他例外 ──▶ AppErrorHandler.classify（型別＋HTTP 狀態）
                                   │
                         ErrorMapper.map → AppError(code, retryable)
                                   │
          ErrorMapper.message(l10n) → 中／英文訊息 ──▶ AppErrorView（UI）
                                   │
          AppErrorHandler.recordError → sanitize → Crashlytics（同一套分類）
```

| 元件 | 檔案 | 職責 |
|---|---|---|
| `ErrorCode` | `lib/core/error/app_exception.dart` | `typedef` 為既有的 `AppErrorCategory`（10 類），與 Crashlytics 和 Analytics 共用，不另建第二套列舉 |
| `CodedException` | 同上 | 介面：功能例外自行宣告代碼。`core` 不需要 import 功能模組，維持依賴方向 feature → core |
| `AppException` | 同上 | 通用例外：保留 `cause` 只供紀錄，**不顯示在 UI** |
| `AppError` | 同上 | UI 用的值物件：只有代碼和 `retryable`（不支援、找不到、取消時不顯示重試） |
| `ErrorMapper` | `lib/core/error/error_mapper.dart` | 任何錯誤 → `AppError` → 在地化訊息；UI 唯一的錯誤文字來源 |
| `AppErrorHandler` | `lib/core/error/app_error_handler.dart`（既有） | 全域攔截、去重、sanitize（Token、JWT、URL 查詢字串、Email、密碼）、Crashlytics 回報。本次讓 `classify` 也接受 `CodedException` |
| `AppErrorView` | `lib/core/widgets/app_error_view.dart` | 統一錯誤畫面：網路錯誤用離線圖示，可重試時才顯示重試，可捲動，`liveRegion` 會讓螢幕閱讀器朗讀；另有 `compact` 版 |

已實作 `CodedException` 的既有例外：

| 例外 | 代碼 |
|---|---|
| `MetroApiException` | timeout、network、server、parse（依 kind） |
| `MetroBoardUnavailable` | server |
| `TdxRequestCancelledException` | cancelled |
| `BusScheduleUnsupportedCityException` | unsupported |

`AuthFailure` 維持自己的細分訊息（例如密碼錯誤、Email 已註冊），不併入通用代碼。

新增 10 個通用訊息（`errorNetwork` … `errorUnknown`），中英文各 1663 個 key。

## 2. 修正：畫面顯示原始錯誤（7 處）

| 位置 | 原本 | 現在 |
|---|---|---|
| `database/get_data.dart` MySQL 連線失敗 | 資料層直接跳 Toast：「連接失敗: $e」（可能含主機名稱），日誌也印出原文 | Toast 改用 `ErrorMapper` 訊息（依系統語系）；日誌先 sanitize |
| `bus_page.dart` | `Text('Error: ${snapshot.error}')` | `AppErrorView` |
| `intercity_bus_page.dart` 公告 | 同上 | `AppErrorView` |
| `nearby_stations_page.dart`（2 處） | `nearStopLoadError('${snapshot.error}')`、`'Error: ...'` | `AppErrorView`（清單內用 compact） |
| `train_page.dart` | `Text('${snapshot.error}')` | `ErrorMapper.message` |
| `traffic_page.dart` | Debug 版顯示原文 | `AppErrorView`（Debug 也不顯示，細節看日誌） |
| `airport_page.dart`／`airport_provider.dart` | Provider 存 `e.toString()`（UI 已在上一批移除顯示） | Provider 存原始 `Object`，頁面用 `AppErrorView`（情境文字＋重試） |

## 3. 修正：執行期錯誤（響應式掃描發現）

| 頁面 | 錯誤 | 原因 | 修正 |
|---|---|---|---|
| 充電站 | `setState() or markNeedsBuild() called during build` | `didChangeDependencies` 同步清除 App 層級的地圖標記，在 build 期間通知監聽者 | 改在 `initState` 取得 Provider，第一幀後才清除 |
| 充電站 | `Looking up a deactivated widget's ancestor is unsafe` | `dispose` 透過 `context` 查找 Provider | 使用 `initState` 取得的參考，延到這一幀結束才清除；`MarkerProvider` 釋放後忽略呼叫 |
| 台鐵車次時刻 | `type 'Null' is not a subtype of type 'List<dynamic>'` | 查詢失敗時服務回傳 `{}`，頁面仍強制轉型；`_getTrainModel` 也會對 null 取值 | 資料不完整時顯示載入或 `AppErrorView`（可重試），不進入詳細版面 |
| 台鐵車次時刻 | 開新車次時先顯示上一班的資料 | `trainData` 是**檔案層級全域變數** | 頁面開啟時先清空。⏳ 改為實例欄位需改動 40 多處，列入路線圖 |

## 4. 防回歸

| 測試 | 內容 |
|---|---|
| `test/core/error/error_handling_test.dart`（8 項） | 分類（一般例外與功能例外）、`retryable`；每個代碼中英文訊息都存在且不同，且不含原始內容；`AppErrorView` 中英文、重試顯示規則、320 寬加 2 倍字級不溢出 |
| 同檔防回歸規則 | 掃描 `lib/`：`Text('...$e')`、`${snapshot.error}` 這類寫法不可出現（排除診斷頁）。已用暫存違規檔確認會失敗 |
| `test/responsive/responsive_sweep_test.dart` | 改為**執行期錯誤也算失敗**（180 案例全過） |

## 5. 驗證

- 測試 542 個全過；`flutter analyze` 0 error、69 warning（與前一批相同）。
- ⏳ 未在實機確認錯誤畫面（例如飛航模式下各頁）。

## 6. 尚未處理

| 項目 | 說明 |
|---|---|
| 各頁自建的錯誤 UI | 捷運（`metroError*`）、公車時刻（`busScheduleError`）、YouBike 等已不顯示原始內容，但仍用各自的元件，尚未全部改成 `AppErrorView` |
| `use_build_context_synchronously` | QA B10 剩下的非同步後使用 context，未逐一處理 |
| `print` | 部分資料層仍用 `print` 輸出原始錯誤到 logcat（非 UI），未全面改成 sanitize 後的 `debugPrint` |
| 台鐵 `trainData` 全域變數 | 改為頁面實例狀態 |

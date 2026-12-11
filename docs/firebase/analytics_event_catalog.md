# Analytics 事件目錄（Event Catalog）

更新：2026-12-11（Final Release Audit）。程式來源：`lib/core/analytics/`
（`analytics_service.dart`、`analytics_events.dart`、`analytics_parameters.dart`）。
舊的 `lib/firebase/analytics_service.dart`（`AppAnalytics`）已移除；整合說明見
`docs/FIREBASE_ANALYTICS_INTEGRATION.md`。

## 規則

- 事件名稱只能用 `AnalyticsEvents` 常數；未登記的名稱在 debug 觸發 assert，release 直接丟棄。
- 參數經 `AnalyticsParams.sanitize`：
  - 只保留 `int`，以及符合 `^[A-Za-z0-9_.\-]{1,100}$` 的字串（固定代碼）。
  - 中文或任何自由文字（搜尋字、站名）、Email、網址、座標、`double`、`bool` 一律丟棄。
  - `blockedKeys`（`search_term`、`keyword`、`station_name`、`lat`、`lng`、`email`、`phone`、`token`、`authorization` 等）一律丟棄。
- 城市只送 `TaiwanCity.cityCode`（例如 `TXG`），由 `AnalyticsParams.cityCodeOf` 從現有城市設定轉換；無法辨識時送 `unknown`。
- 結果數改送區間 `result_bucket`（`0`、`1-5`、`6-20`、`20+`）。
- 去重：相同事件＋相同參數 1 秒內只送一次；同一畫面連續 `screen_view` 只送一次。
- 錯誤事件（`app_error`、`api_error`、`network_error`、`data_load_failed`）：同一來源 1 分鐘一次，全部合計每分鐘最多 10 筆。
- `location_request`：同一結果 5 分鐘一次。
- 不把每次 API 請求當事件；只記錄失敗（經 `AppErrorHandler` 去重後）。
- 關閉「設定 → 傳送使用統計」後不送任何自訂事件，並呼叫 Firebase `setAnalyticsCollectionEnabled(false)`。
- Debug 建置預設不收集；以 `--dart-define=ANALYTICS_DEBUG=true` 開啟（DebugView 驗證用）。
- 以上規則由 `test/core/analytics/analytics_service_test.dart` 驗證。

## 事件

| 事件 | 參數 | 觸發點 |
|---|---|---|
| `app_open`（內建） | — | `main.dart` 首幀後 |
| `screen_view`（內建） | `screen_name`（路由代碼，`/`→`home`） | `AnalyticsRouteObserver`（具名 PageRoute 的 push／replace／pop）；首頁底部分頁 `home`、`commute`、`nearby`、`profile` |
| `app_update` | `previous_version`、`app_version` | 啟動時版本與上次不同（首次安裝不送） |
| `app_error` | `error_type`（`fatal`、`non_fatal`） | `AppErrorHandler.handleFlutterError` |
| `api_error` | `api_name`（feature 代碼）、`status_code`、`error_type` | `AppErrorHandler` 記錄的錯誤含 HTTP 狀態碼 |
| `network_error` | `error_type`（`network`、`timeout`）、`feature_name` | `AppErrorHandler` 分類為網路／逾時 |
| `data_load_failed` | `feature_name`、`error_type` | 其餘載入失敗（解析錯誤、未知），例如 `BusProvider` 路線載入失敗 |
| `feature_used` | `feature_name`：`bus_page`、`bus_time_page`、`bus_time`、`bus_stop_info_page`、`metro`、`nearby_metro`、`nearby_fastest`、`parking`、`hsr`、`railway` | 各功能頁 `initState`／附近頁切換分頁 |
| `bus_search` | `city_code`、`result_bucket` | 公車頁搜尋 |
| `bus_route_view` | `city_code` | 公車到站頁 |
| `bus_stop_view` | `city_code` | 站牌資訊頁 |
| `youbike_search` | `city_code`、`result_bucket` | YouBike 搜尋框（停止輸入 2 秒後） |
| `youbike_station_view` | `city_code` | 首頁選取 YouBike 站點 |
| `mrt_search` | `city_code` | 捷運路線規劃 |
| `route_search` | `mode` | 大眾運輸路線規劃 |
| `timetable_view` | `transport_type`（`bus`、`tra`、`hsr`）、`city_code`、`supported`（0/1） | 公車時刻表、臺鐵時刻表、高鐵車站時刻表 |
| `map_interaction` | `interaction_type`（`locate`、`cluster_tap`） | 定位按鈕、Marker 聚合點擊 |
| `location_request` | `result`（`LocationStatus` 名稱） | `LocationService.current()` |
| `permission_result` | `permission_type`（`location`、`notification`）、`result`（`granted`、`denied`、`denied_forever`、`provisional`、`not_determined`） | 定位權限請求後、FCM 通知權限請求後 |
| `city_selected` | `city_code`、`source`（`home_selector`、`bus_page`、`gps`） | 首頁城市選單、公車頁、GPS 自動偵測 |
| `search` | `search_type`（`bus_route`、`bus_stop`、`youbike_station`）、`city_code` | 搜尋完成 |
| `search_result` | 同上＋`result_bucket` | 搜尋有結果 |
| `search_empty` | 同上＋`result_bucket=0` | 搜尋無結果 |
| `favorite_action` | `feature_name`、`action`（`add`、`remove`） | 公車頁收藏 |
| `navigation_start` | `mode`（`google_maps`） | 首頁導航 |
| `theme_changed` | `mode`（`light`、`dark`、`system`） | 設定頁 |

## 待外部驗證

- Firebase Console DebugView 是否收到以上事件、參數是否正確（需 Console 權限）。
- Console 的自訂維度（`city_code`、`feature_name` 等）需在 GA4 建立後才能在報表使用。

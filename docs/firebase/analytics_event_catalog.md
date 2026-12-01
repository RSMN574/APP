# Analytics 事件目錄（Event Catalog）

更新：2026-11-24。程式來源：`lib/firebase/analytics_service.dart`（`AppAnalytics`、`AnalyticsEvents`）。

## 規則

- 事件名稱只能使用 `AnalyticsEvents` 內的常數。debug build 送出未登記的名稱時會觸發 assert。
- 所有參數送出前都會經過 `AppAnalytics.sanitizeParameters`：
  - 名稱屬於 `blockedParameterKeys` 的參數，一律移除：
    - 座標：`lat`、`lng`、`lon`、`latitude`、`longitude`、`location`、`coordinates`
    - 個人資料：`email`、`phone`、`name`、`user_name`、`display_name`、`address`
    - 帳號與憑證：`uid`、`user_id`、`token`、`fcm_token`、`id_token`
    - 網址與查詢：`url`、`query`
  - 看起來像座標（小數 4 位以上）、Email 或網址的字串值，一律移除。
  - 所有 `double` 值一律移除，避免誤送精確位置。
  - 字串截斷到 100 字元（Firebase 上限）。
- 城市只記錄 TDX City 代碼（例如 `Taichung`），不記錄行政區或座標。
- 查詢結果數改記錄為區間（`0`、`1-5`、`6-20`、`20+`），避免高基數。
- Firebase 未初始化（測試環境或初始化失敗）時，所有事件都是 no-op，不會丟例外。
- 以上規則由 `test/firebase/firebase_integration_test.dart` 驗證。

## 事件

| 事件 | 參數 | 觸發點 | 用途 |
|---|---|---|---|
| `app_open`（Firebase 內建） | — | `main.dart` 首幀後 | 活躍數 |
| `transport_feature_opened` | `feature`：`bus_page`、`bus_time_page`、`bus_time`、`bus_stop_info_page`、`metro`、`nearby_metro`、`parking`、`hsr`、`railway` | 各功能頁 `initState`；附近頁切到捷運分頁（非重新整理） | 功能使用率 |
| `transport_query_result` | `feature`（`bus_routes`）、`success`（0/1）、`error_type`（只在失敗時送） | `BusProvider` | 查詢成功率 |
| `bus_reminder_action` | `action`：`created`、`removed`、`enabled`、`disabled` | 已定義；**目前沒有任何呼叫處** | 到站提醒使用 |
| `route_planning_used` | `transport_type` | 已定義；**目前沒有任何呼叫處** | 路線規劃使用 |
| `favorite_action` | `feature`（`bus_route`、`bus_stop`）、`action`（`add`、`remove`） | 公車頁取消收藏（2026-11-24 起；先前誤記成 `transport_feature_opened`） | 收藏行為 |
| `city_changed` | `city`（TDX 代碼）、`source`（`home_selector`、`bus_page`、`gps`） | 首頁選單、公車頁、GPS 自動偵測 | 城市分布、自動偵測採用率 |
| `bus_route_search` | `city`、`result_bucket` | 公車路線搜尋 | 搜尋成效 |
| `bus_stop_view` | `city` | 站牌資訊頁 | — |
| `bus_schedule_view` | `city`、`supported`（0/1） | 公車時刻表頁 | 不支援縣市的需求量 |
| `transit_route_search` | `mode`（未指定時為 `all`；否則為所選交通方式代碼以 `_` 串接） | 大眾運輸路線規劃 | — |
| `navigation_start` | `mode`（`google_maps`） | 首頁導航 | — |
| `theme_changed` | `mode`（`light`、`dark`、`system`） | 設定頁 | — |
| `api_error` | `api`（固定代碼，例如 `bus_daily_timetable`）、`category`（錯誤分類） | 公車時刻表 Provider | API 穩定度 |
| `app_feature_error` | `feature`、`category` | 已定義；**目前沒有任何呼叫處** | — |

## 尚未涵蓋（建議）

- 捷運到站：只記錄 `source`（`live`、`timetable`、`none`）與系統代碼，不記錄站名。可用來衡量即時資料覆蓋率。
- `bus_reminder_action`、`route_planning_used`、`app_feature_error` 已定義但沒有呼叫處，需要決定是要接上還是移除。
- 是否已在 Firebase Console 把 `city`、`feature` 註冊成自訂維度：**未驗證**，需要專案擁有者到 Console 確認。

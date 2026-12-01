# 測試報告

更新：2026-11-24 ｜ 執行環境：Windows 主機，Flutter 3.38.5／Dart 3.10.4 ｜ 分支：`feature/i18n-design-system`（未 commit）

## 1. 總結

| 指標 | 結果 | 來源 |
|---|---|---|
| 測試總數 | **542** | `flutter test --reporter json`（`.tmp_work/test_json.txt`） |
| 成功 | **542** | 同上 |
| 失敗 | **0** | 同上 |
| 略過 | **0** | 同上 |
| 行覆蓋率（全部 `lib/`） | **38.4%**（12,312 / 32,037 行，245 個檔案） | `flutter test --coverage` → `coverage/lcov.info` |
| 行覆蓋率（不含自動產生的 `lib/l10n/`） | **41.1%**（11,637 / 28,329 行） | 同上 |
| `flutter analyze` | 0 error、69 warning、約 700 info | — |

所有測試都使用 Mock 或假資料：HTTP 由 `fixture_http_client` 回應固定資料，Socket 被阻擋（`network_isolation`），平台外掛由 `platform_fakes` 取代，SQLite 用記憶體資料庫，Firebase 不初始化。**主機測試不會呼叫正式 API**。

## 2. 依類型

| 類型 | 數量 | 檔案（數量） |
|---|---|---|
| **Unit** | 188 | `core/city_test`（28：城市目錄、排序、Mapping、選擇策略）、`features/metro/metro_board_test`（22：Model、Repository、班距、時刻計算）、`l10n/localization_test`（22）、`features/bus/bus_schedule_repository_test`（12）、`core/app_error_handler_test`（11）、`firebase/firebase_integration_test`（10：Analytics 隱私、App Check、Remote Config、FCM）、`features/bus/bus_route_view_model_test`（9）、`features/transit_alerts/transit_alert_test`（9）、`core/error/error_handling_test`（8：錯誤對照、訊息、AppErrorView、防回歸）、`core/lifecycle/lifecycle_coordinator_test`（8）、`features/bus/bus_daily_timetable_test`（8）、`features/bus/bus_stop_time_formatter_test`（8）、`core/city/city_auto_detector_test`（7）、`features/startup/.../onboarding_repository_test`（6）、`const/design_tokens_test`（4）、`core/cache_test`（4：TTL 與去重）、`core/location/geo_distance_test`（4）、`core/state/load_state_test`（4）、`features/metro/metro_data_repository_test`（3）、`database/tdx_api_client_test`（1） |
| **Widget** | 123 | `features/nearby_stations/nearby_metro_test`（18：Adapter、`pick`、目錄共用、ViewModel、捷運卡片含淺色與深色、英文、小螢幕加大字）、`theme/theme_modes_test`（16）、`core/widgets/app_loading_test`（13）、`goldens/golden_test`（12：多個畫面 × 中英文 × 淺色與深色）、`features/bus/bus_schedule_page_test`（11）、`core/widgets/app_custom_bar_test`（9：返回鍵、配色、2 倍字、Sliver、防回歸）、`features/metro/metro_widgets_test`（7）、`const/app_theme_test`（6）、`widget/app_components_test`（6）、`core/widgets/map_locate_button_test`（5）、`ui/screens_l10n_theme_test`（4）、`ui/bus_favorites_tab_strip_test`（3）、其餘 7 個檔案共 13 項 |
| **系統／整合（主機，完整 App）** | 231 | `responsive/responsive_sweep_test`（180：36 頁 × 5 種裝置設定，溢出、安全區與執行期錯誤）、`interaction/app_crawl_test`（40 個起點的互動爬蟲）、`integration_scenarios_test`（11 個情境） |

部分檔案同時包含單元與 Widget 測試，以主要性質歸類。

## 3. 與規格要求的對照

| 規格項目 | 狀態 | 測試 |
|---|---|---|
| Metro Model／Repository／ViewModel | ✅ | `metro_board_test`、`metro_data_repository_test`、`nearby_metro_test` |
| NearStation 資料整合 | ✅ | `nearby_metro_test`、整合情境 `nearby: metro tab ...` |
| TaiwanCity 排序、City Mapping | ✅ | `city_test`、`city_menus_test` |
| Error Mapping | ✅ | `error_handling_test` |
| Firebase Service | ✅（用戶端邏輯） | `firebase_integration_test`；**Console 端未驗證** |
| Cache | ✅ | `cache_test`、`nearby_metro_test`（目錄共用只發 1 次請求） |
| API Adapter | ✅ | `nearby_metro_test`（`MetroSystemAdapter`） |
| NearStation 捷運卡片、到站資訊 | ✅ | `nearby_metro_test`、`metro_widgets_test` |
| AppCustomBar | ✅ | `app_custom_bar_test` |
| SafeArea／不同螢幕尺寸／文字長度 | ✅ | `responsive_sweep_test`、`app_custom_bar_test`（長英文標題） |
| Error Widget／Loading／Empty State | ✅ | `error_handling_test`、`app_loading_test`、`nearby_metro_test`（無資料） |
| Light／Dark Theme | ✅ | `theme_modes_test`、`golden_test`、`nearby_metro_test` |
| 整合：NearStation 捷運、捷運即時資料、城市切換、GPS、App 背景返回、啟動畫面、全頁面導航 | ✅ | 整合情境 11 個、互動爬蟲 40 個起點 |
| 整合：Firebase 初始化 | ⚠️ | 主機測試刻意不初始化 Firebase；只以實機 logcat 確認（`FirebaseInitProvider: initialization successful`、App Check debug provider） |
| 整合：網路中斷與恢復 | ⚠️ | 有離線與伺服器錯誤的起點（`offline_home`、`server_error_bus`、`deep_offline_bus`），確認不崩潰；**「恢復連線後自動更新」沒有測試** |

## 4. 實機測試（MI 9，`f4d57688`）

| 日期 | 項目 | 結果 |
|---|---|---|
| 2026-11-23 | `integration_test/app_scenarios_test.dart` | 10/10 通過（當時還沒有 NearStation 捷運情境） |
| 2026-11-23 | 互動爬蟲 | 39/40 個起點、460 個動作 |
| 2026-11-23 | NearStation 捷運（正式後端與 TDX，手動） | 卡片與完整看板正常，有截圖 |
| 2026-11-24 | Firebase（debug APK，logcat） | Firebase 初始化成功、App Check debug provider 已啟用，沒有 FATAL |
| 2026-11-24 | 冷啟動效能（profile APK） | 見 `performance_report.md` |
| **未在實機執行** | 新增的 NearStation 整合情境；本次 AppCustomBar、SafeArea、錯誤處理修改後的畫面 | ⏳ |

## 5. 覆蓋率（依模組，行覆蓋）

| 高 | 低（需要補測試） |
|---|---|
| `core/widgets` 93.5%、`core/state` 93.8%、`core/city` 90.1%、`core/lifecycle` 88.8%、`features/startup` 88.4%、`features/profile` 86.5%、`features/tools` 81.4%、`core/error` 78.7%、`features/metro` 71.7%、`features/transit_alerts` 71.5% | `features/diagnostics` 2.7%（內部頁）、`features/youbike` 7.0%、`features/sync` 7.7%、`features/weather` 15.3%、`features/railway` 17.4%（5,361 行，是最大缺口）、`features/airport` 19.0%、`features/notification` 21.6%、`features/mileage` 25.4%、`features/parking` 26.7% |

本次之前沒有 lcov 基準可比較，所以**不宣稱覆蓋率提升了多少**。

## 6. 未測試項目

- **鍵盤**：輸入框被鍵盤遮住、鍵盤彈出時溢出，響應式掃描**沒有模擬鍵盤**（`viewInsets.bottom`）。
- **Firebase Console 端**：Analytics DebugView、Crashlytics、Performance 是否收到資料。
- **網路恢復**後自動重新整理。
- **系統字級 > 2.0 倍**、摺疊機、多視窗。
- **實機推播**（FCM 背景與前景）。
- **有 LiveBoard 的城市**（臺北、高雄等）在實機上的「即時」顯示。
- 台鐵、YouBike、機場的 Repository 與 ViewModel 單元測試（覆蓋率低）。

## 7. 重現

```powershell
flutter test
flutter test --coverage
flutter test test/responsive/responsive_sweep_test.dart --dart-define=RESPONSIVE_ONLY=route_bus --dart-define=RESPONSIVE_VIEWPORTS=notch
flutter test integration_test/app_scenarios_test.dart -d f4d57688
```

# 里程歷史查詢＋移除「城市」（第三十七批，2026-12-09）

使用者需求：「增加歷史查詢功能完善里程頁面 並刪除城市」。

## 判定

- 「里程頁面」：我的 → 里程（`MileagePage`，鐵道與航空里程）。
- 「城市」：同一列功能按鈕的「城市」（`TaiwanCitiesPage`）。打卡只存在記憶體、離開頁面就消失；引用的 `assets/cities/*.jpg` 在 repo 中不存在（縮圖必定載入失敗）；功能已由「我的足跡」（自動打卡＋成就，第三十四批）取代。

## 架構

```
MileagePage / MileageHistoryPage
        │ context.watch
MileageHistoryProvider（ChangeNotifier，ProviderSetup 延遲建立，ProxyProvider 轉交 uid）
        │
MileageHistoryRepository（本機優先；舊資料搬移；雲端合併）
   ├─ MileageHistoryStore（sqflite，獨立 mileage_history.db，表 mileage_trip，索引 travelled_at）
   └─ MileageCloud → FirestoreMileageCloud（沿用 users/{uid}/rail_records、flight_records）
```

- 失敗一律拋出：本機失敗原樣拋出；雲端失敗拋 `MileageCloudSyncException`（本機已寫入／已刪除）。畫面以 `AppErrorView` 顯示載入失敗，以提示列區分「雲端同步失敗，仍保留本地紀錄」與「刪除失敗」。
- 舊資料：SharedPreferences `rail_mileage_records` 在第一次查詢時搬入資料庫，寫入成功才刪 key；毀損的單筆略過。
- 雲端合併：登入（或下拉重新整理）時下載雲端紀錄，只插入本機沒有的 id（本機優先）。

## 測試

| 檔案 | 內容 |
|---|---|
| `test/features/mileage/mileage_history_store_test.dart` | 真 SQLite（FFI 記憶體 DB）：欄位往返、[from, to) 與類型篩選、新到舊、insertMissing 本機優先、分批刪除、開啟失敗下次重試 |
| `test/features/mileage/mileage_history_filter_test.dart` | 近 30 天／今年／全部／自訂（含結束日整天、起訖對調）、統計、月份分組、舊 JSON 與雲端模型轉換 |
| `test/features/mileage/mileage_history_repository_test.dart` | 舊資料搬移（一次、失敗保留 key 可重試）、本機失敗拋出、雲端失敗保留本機、條件清除含雲端、雲端合併；Provider 載入／錯誤保留舊資料／查詢／刪除／清除／登入合併 |
| `test/features/mileage/mileage_history_page_test.dart` | 預設近 30 天與月份分組、範圍與類型篩選、`AppErrorView` 與重試、詳細資料 → 確認刪除、取消刪除、清除查詢結果、無資料時清除停用、登入後雲端失敗提示、英文介面 |
| `test/features/mileage/mileage_page_test.dart` | Firebase 未初始化可開啟（既有回歸）、統計含航空、最近 5 筆依分頁、舊資料搬移後顯示、歷史按鈕、未登入可存航班、資料庫失敗顯示錯誤 |

結果見同資料夾 `test_results.md`。

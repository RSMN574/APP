# 台灣通硬編碼盤點與修正報告

- 日期：2026-11-20
- 分支：`feature/i18n-design-system`（自 `master` 0e7f0b3 建立；未 commit）
- 工具：`scripts/hardcoded_audit.py`（掃描）、`scripts/hardcoded_audit_report.py`（前後比對）、`scripts/tokenize_sizes.py`（等值 Token 化）
- 明細：[`hardcoded_audit_findings.csv`](hardcoded_audit_findings.csv)（4,100+ 筆；欄位：狀態、檔案、行數、類型、片段、需要修改、說明）

## 1. 方法

1. 掃描 `lib/**/*.dart`（排除 `lib/l10n` 產生碼、`firebase_options.dart` 與 Token 定義檔本身），略過註解與 import。
2. 分類：
   - `text.ui`：含中文、位於 `Text` / `SnackBar` / `tooltip` / `label` / `title` 等 UI 參數的字串
   - `text.other`：其他含中文字串（需人工判斷：UI、資料鍵、log）
   - `text.log`：`print` / `debugPrint` / `throw` / logger 內的字串（不翻譯）
   - `text.dataKey`：以中文作為 Map 鍵（資料比對）
   - `color.material`：`Colors.xxx`（不含 `transparent`）；`color.literal`：`Color(0x…)`、`Color.fromARGB/RGBO`
   - `size.*`：`fontSize`、`BorderRadius.circular`、`EdgeInsets`、`SizedBox`、`elevation`、icon `size`
   - `motion.duration`、`config.url`、`format.date`
3. 修改後重新掃描，以（檔案、類型、片段）比對：消失者為「已修復」，仍存在者依規則判定「保留（不需修改）」或「待處理」。
4. 另以 `grep` 統計頁面內 `isEnglish ? '…' : '…'` 這類**不含中文、掃描器抓不到**的雙語寫死字串。

> **不是所有命中都是 Bug**：城市 ID、TDX 欄位、車種對照、API 原始值、log、官方路線色、HUD 固定色都屬合理的固定值，報告中標為「保留」。

## 2. 總覽

| 類型 | 修改前 | 已修復 | 保留（不需修改） | 待處理 |
|---|---:|---:|---:|---:|
| text.ui（UI 文字） | 106 | 82 | 24 | 0 |
| text.other（其他中文） | 564 | 290 | 258 | 18 |
| text.dataKey | 13 | 13 | 0 | 0 |
| text.log | 60 | 0 | 60 | 0 |
| color.material | 367 | 200 | 136 | 31 |
| color.literal | 126 | 54 | 53 | 19 |
| size.fontSize | 536 | 62 | 2 | 472 |
| size.radius | 535 | 91 | 0 | 445 |
| size.sizedBox | 672 | 101 | 5 | 568 |
| size.padding | 619 | 53 | 2 | 574 |
| size.iconSize | 330 | 3 | 1 | 326 |
| size.elevation | 51 | 1 | 0 | 50 |
| motion.duration | 113 | 4 | 0 | 109 |
| config.url | 35 | 0 | 35 | 0 |
| format.date | 23 | 5 | 25 | 0 |

其他指標：

| 指標 | 修改前 | 修改後 |
|---|---:|---:|
| 頁面內雙語三元式寫死文字（`isEnglish ? '…' : '…'`） | 27 | 2（無 Context 的城市名稱 helper；其餘 13 處為挑選 TDX `En`/`Zh_tw` 欄位，正確用法） |
| 語言判斷散落點（`languageCode == 'en'` / `isEnglish`） | 161 | 135（剩餘多為 TDX 欄位選擇） |
| ARB key 數 | 1,210 | 1,600（新增 390 個語意命名 key） |
| 平行字串系統（`MetroStrings` 內寫死中英文） | 92 | 0（改由 ARB 提供） |
| 語言狀態來源 | 3（`localeNotifier`、`AppProvider`、設定頁副本） | 1（`AppProvider`） |

## 3. 各檔案前後對照（文字＝中文字串、顏色＝寫死顏色）

| 檔案 | 文字 前→後 | 顏色 前→後 | 剩餘說明 |
|---|---|---|---|
| `features/metro/l10n/metro_strings.dart` | 93→0 | 0→0 | |
| `features/mileage/pages/mileage_page.dart` | 66→23 | 15→2 | 剩：高鐵站里程表、QR 欄位鍵（資料）；台鐵／航空識別色 |
| `features/airport/pages/airport_page.dart` | 62→53 | 8→0 | 剩：機場資料原始值 → 翻譯 key 的對照表、航班狀態比對（資料鍵） |
| `features/parking/pages/parking_page.dart` | 36→13 | 40→2 | 剩：資料哨兵值（`未命名停車場` 等）、`Colors.black` 陰影 2 處 |
| `features/onboarding_page.dart`（startup） | 31→0 | 8→0 | |
| `features/settings/pages/legal_page.dart` | 21→0 | 0→0 | |
| `features/railway/pages/train_page.dart` | 19→0 | 0→0 | |
| `features/home/pages/home.dart` | 18→0 | 0→0 | |
| `features/bus/pages/bus_time_page.dart` | 16→0 | 29→0 | |
| `features/bus/pages/intercity_bus_page.dart` | 2→0 | 49→0 | |
| `features/railway/pages/train_schedule_page.dart` | 13→2 | 2→2 | 剩：舊版類別相容（`上班通勤`／`旅行`）、未使用的本地常數 |
| `features/youbike/widgets/bike_prediction_card.dart` | 12→0 | 2→0 | |
| `features/settings/pages/settings_page.dart` | 11→0 | 0→0 | |
| `features/settings/widget/app_update_section.dart` | 11→0 | 0→0 | |
| `features/traffic/pages/traffic_page.dart` | 10→1 | 1→1 | 剩：範例事件資料 |
| `features/bus/pages/bus_stop_info_page.dart` | 9→0 | 1→0 | |
| `features/weather/widgets/weather_card.dart` | 18→10 | 0→0 | 剩：「台／臺」城市名稱正規化（資料比對） |
| `features/notification/services/arrival_reminder_task.dart` | 7→1 | 0→0 | 剩：例外訊息 |
| `features/bus/pages/bus_page.dart` | 7→4 | 0→0 | 剩：`CityItem` 識別值（`全部`、`公路客運`），顯示已改翻譯 |
| `features/railway/widgets/hsr_station_dialog.dart` | 1→0 | 25→7 | 剩：未使用的舊常數宣告 |
| `features/railway/pages/commute_page.dart` | 2→2 | 28→17 | 剩：台鐵／高鐵票卡上的白字（識別色上前景）、車種資料值 |
| `features/youbike/widgets/bike_default_content.dart` | 2→0 | 23→2 | 剩：YouBike 圖示綠色漸層 |
| `features/nearby_stations/pages/nearby_stations_page.dart` | 0→0 | 13→1 | |
| `features/transit_alerts/widgets/transit_alert_center.dart` | 0→0 | 7→1 | |
| `features/railway/widgets/train_station_dialog.dart` | 0→0 | 8→0 | |
| `features/railway/pages/hsr_page.dart` | 4→0 | 9→4 | 剩：高鐵品牌色常數宣告 |
| `features/startup/pages/splash_page.dart` | 2→2 | 12→6 | 剩：品牌字標「台灣通」、啟動畫面專屬漸層 |
| `features/tools/pages/speedometer_page.dart` | 7→0 | 97→97 | 顏色保留：HUD 固定深色主題 |
| `features/diagnostics/*` | 28→28 | 50→50 | 保留：Debug／內部 QA 工具 |
| `const/regular_class.dart`、`core/city/taiwan_city.dart`、`core/utils/convert.dart` | 90→90 | 0→0 | 保留：城市 ID、別名、車種對照 |
| `features/transit_alerts/data/transit_alert_adapters.dart`、`features/bus/data/get_bus_time.dart` | 34→34 | 0→0 | 保留：資料來源名稱、例外訊息 |
| `const/regular_const.dart` | 0→0 | 20→20 | 保留：`AppThemes` 定義；舊全域色已 `@Deprecated` |
| `database/get_data.dart` | 8→8 | 8→8 | 待處理：資料層 Toast（無 Context） |

## 4. 已移除／修正項目（重點）

### 4.1 文字
- 設定、導覽、啟動、法務（隱私權政策／服務條款）、版本更新、首頁 YouBike 面板、公車（路線、站牌、客運、路線規劃、車牌）、台鐵、高鐵、通勤、航空、停車、YouBike 預測、里程、天氣、路況、通知、速度表、個人資訊、捷運：全部 UI 文字移入 ARB（新增 390 key）。
- 背景到站提醒通知（無 Context）改用 `loadBackgroundL10n()`。
- `late final` 快取翻譯文字的 State 欄位（首頁交通入口、航空分頁／服務、客運分類）改為 getter，切換語言立即更新。

### 4.2 語言相關 Bug（盤點時發現並修正）
| 問題 | 影響 | 修正 |
|---|---|---|
| 航空交通方式對照表把不同中文對到錯誤英文（松山「捷運文湖線」→ “Airport MRT”、「松山機場站，直達市區」→ “Direct to Taipei Main Station, ~35 min”、「高雄捷運紅線」→ “Airport MRT”…共 22 筆） | 英文使用者得到錯誤交通資訊 | 每筆新增正確翻譯 key |
| 「加入行程」類別：對話框回傳翻譯文字，頁面用中文 switch 判斷 | 英文介面所有行程被存成 `other` | 對話框改回傳 ID（`commute`/`trip`），保留舊中文相容 |
| 通勤票卡用翻譯文字判斷是否為區間車 | 英文介面區間車仍顯示座位徽章 | 改與資料值比較 |
| 公車城市選單：顯示中文識別值；「全部」與翻譯字比較 | 英文介面看到中文縣市、選單狀態錯誤 | `TaiwanCity.displayName()`，識別值與顯示分離 |
| 繁中使用 `Locale('zh')` | Flutter 內建元件顯示簡體字（「确定」） | 改 `zh_Hant_TW` |
| 不支援的系統語言回退繁中 | 日、韓等旅客看到中文 | 回退 English |
| zh ARB 6 筆簡體字（`text_127/129/793/794/917/918`） | 繁中介面出現簡體 | 改繁體 |
| en ARB 約 55 筆逐字翻譯（“Mine.”、“Fast interval speed.”、“Select a site.”、“Collection failed.”…） | 英文不自然、術語不一致 | 依術語表重譯 |
| 航班「預估時間：」漏顯示時間值 | 資訊缺漏 | 補上 `{time}` |

### 4.3 顏色
- 公車路線頁、客運頁、停車、高鐵、台鐵站點對話框、通勤、里程、YouBike、附近站牌、通知、公告、個人頁：`Colors.white/black/grey/blue/red/green/orange` 與 iOS 系統色 `#34C759/#FF9500/#FF3B30/#AF52DE` 改為 `ColorScheme`／`AppColors` 語意色。
- 本地淺色色票（`hsr_page`、`hsr_station_dialog`、`mileage_page` 的 `textPrimary #2D3748`、`surfaceColor` 等）改主題 Token。
- 業者識別色集中到 `TransitBrandColors`（高鐵 `#DC5321`，原通勤頁另用 `#F15A24` 已統一）。
- 色塊上的白字改 `onPrimary` / `AppColors.onColor()`（深色主題 `#64B5F6` 上白字原本只有約 2:1）。
- 地圖新增深色樣式；Polyline 改主色。

### 4.4 尺寸
- 首頁、公車模組（`home.dart`、`home_bottom_sheet.dart`、`transport_grid.dart`、`bus_page.dart`、`bus_time_page.dart`、`bus_stop_info_page.dart`、`intercity_bus_page.dart`、`bus_list.dart`）等值替換為 `AppSpacing`／`AppRadius`／`AppTypography`（視覺零變化）。
- 新增 `AppElevation`、`AppDurations` 別名。

### 4.5 日期／時間
- 航班、交通公告、公車歷史 GPS 時間：`toLocal()` → `TaiwanTime`（不受裝置時區影響）。
- 台鐵、高鐵、法務頁日期：`yyyy年MM月dd日` → `TransitFormat.date()`（依語系）。
- 距離、時長：`TransitFormat.distance()` / `duration()`。

## 5. 保留項目與原因

| 類別 | 範例 | 原因 |
|---|---|---|
| 系統識別碼 | `臺中市`、`Taichung`、`TXG`；`CityItem(name: '全部', id: 'all')` | 與 CityProvider、SharedPreferences、資料庫相容；顯示時已轉翻譯 |
| API 固定規格 | `DateFormat('yyyy-MM-dd')`（TDX 查詢參數）、`Zh_tw`/`En` 欄位 | 不可翻譯 |
| 資料對照 | 台鐵車種 `convertTrainType`、高鐵站里程表、機場資料原始值、停車場哨兵值 | 業務資料；UI 層再轉翻譯 |
| log / 例外 | `debugPrint('…失敗')`、`UpdateCheckException('…')` | 不顯示給使用者 |
| 環境設定 | API URL（35 處）、Token 服務、DB | 已透過 `AppConfig`（`--dart-define`）注入金鑰；公開端點 URL 屬 API 規格 |
| 固定識別色 | 品牌漸層、高鐵橘、台鐵藍、捷運路線色、台鐵路線色 | 代表「業者／品牌」，深淺主題相同 |
| HUD | 速度表 97 處顏色 | 刻意固定深色 |
| 內部工具 | `diagnostics/*` | 只在 Debug／QA build 出現 |

## 6. 待處理項目與建議

| 項目 | 數量 | 原因 | 建議 |
|---|---:|---|---|
| 尺寸寫死（非首頁／公車模組） | 約 2,000 | 大量且需逐頁視覺比對；不在刻度上的值（13/15/18/22）需設計決定 | 依模組逐頁執行 `scripts/tokenize_sizes.py` + 截圖；熱點：`train_page`（341）、`airport_page`（206）、`hsr_page`（150）、`train_schedule_page`（135）、`commute_page`（114）、`parking_page`（113） |
| `motion.duration` | 109 | 需確認每個動畫是否尊重「減少動態效果」 | 改 `AppMotion.of()` |
| 資料層 Toast 顏色與文字（`get_data.dart`） | 8 | 在資料層呼叫 Fluttertoast，無 Context | 改回傳結果，由 UI 顯示 SnackBar（與前次報告 B5 一致） |
| 舊 `text_N` key 命名 | 約 970 | 改名牽動大量呼叫點，無功能收益 | 修改畫面時逐步換成語意 key |
| `train_page` 車站／縣市清單以翻譯文字當 Map 鍵 | 2 | 屬選擇狀態，改動需同時調整選取邏輯 | 改用縣市 ID 當鍵 |
| `route_planning_page` 範例站點（`101路`、`101大樓`） | 4 | 示範資料 | 接上真實資料或移除 |
| 天氣描述、部分公告內容只有中文 | — | 資料來源只提供中文 | 若需英文需資料源支援，不建議機翻 |
| 演算法使用裝置時間（`DateTime.now()`） | — | 屬交通演算法，本批次不改 | 非台灣時區裝置需求出現時改 `TaiwanTime.now()` 並補測試 |

## 6.1 掃描器的限制（實機檢查發現）

- 掃描器只抓「含中文」的字串；純英文寫死的 UI 文字（例：首頁交通入口 `'Ubike'`）抓不到，需搭配英文介面實機檢查。
- ARB 內的錯誤翻譯（例：`text_220` “Taiwan Link”、`text_350` “Recently,”）不是硬編碼，掃描器也不會報；已由實機截圖找出並修正。

## 7. 重現方式

```powershell
python scripts/hardcoded_audit.py --top 30
python scripts/hardcoded_audit.py --json after.json
python scripts/hardcoded_audit_report.py before.json after.json docs/quality/hardcoded_audit_findings.csv
```

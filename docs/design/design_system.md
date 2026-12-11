# 台灣通 Design System v2.0

- 日期：2026-11-20（第三批：國際化、深色模式、Design Token 統一）
- 取代：[`docs/design_system.md`](../design_system.md) v1.0 的「規範」部分；v1.0 保留作為設計理念與首頁／公車頁基準說明。
- 原則：**沿用首頁與公車頁的視覺語言**（品牌藍、`#EEF3FB` 圖示容器、圓角 20 卡片、置中主色 AppBar），不重新設計。
- 主題細節見 [`theme_guideline.md`](theme_guideline.md)；文字見 [`../i18n/localization_guide.md`](../i18n/localization_guide.md)。

## 1. Token 一覽（`lib/design_system/foundations/`，舊路徑 `lib/const/` 為相容層）

| 類別 | 類別名稱 | 檔案 | 內容 |
|---|---|---|---|
| 顏色（隨主題） | `AppColors`（ThemeExtension）＋ `ColorScheme` | `app_colors.dart`、`regular_const.dart` | 卡片、文字、邊框、語意色（success / warning / danger / info）、`onColor()` |
| 顏色（固定識別色） | `TransitBrandColors` | `transit_brand_colors.dart` | 品牌漸層、高鐵橘、台鐵藍、YouBike 黃、插圖強調色、分類色、`readableOn()` |
| 到站狀態色 | `ArrivalStatusColors`（ThemeExtension） | `arrival_status_colors.dart` | 即將進站／N 分鐘／未發車／末班／停駛 |
| 地圖 | `AppMapView`（台灣通地圖 SDK） | `core/widgets/map/app_map_view.dart` | 隨主題送出 `light`／`dark` 配色；聚合點用 `primary`；不再使用 Google Maps 樣式 JSON |
| 間距 | `AppSpacing` | `app_design_tokens.dart` | xs 4・sm 8・md 12・lg 16・xl20 20・xl 24・xxl 32；pageMargin 16、cardPadding 16、sectionGap 24 |
| 圓角 | `AppRadius` | 同上 | sm 8・md 12・lg 16・xl 20・full；`roundedSm/Md/Lg/Xl/Full` |
| 字級 | `AppTypography` | 同上 | display 32・headline 24・title 20/16/14・body 16/14/12・label 14/12；行高；`arrivalTimeStyle`（等寬數字） |
| 尺寸 | `AppSizes` | 同上 | 圖示 24/20/18、按鈕／輸入框 48、圖示容器 48/56、AppBar、導覽列 64、列表 56/72、最小觸控 48 |
| 陰影 | `AppElevation`（新增） | 同上 | none 0・card 1・raised 3・overlay 6；`AppElevation.of()` 深色一律 0 |
| 動畫 | `AppMotion`（別名 `AppDurations`，新增別名） | 同上 | fast 150・normal 250・slow 400 ms；`standard` 曲線；`AppMotion.of()` 尊重「減少動態效果」 |

### 1.1 使用規則

```dart
// ✅
padding: const EdgeInsets.all(AppSpacing.lg),
borderRadius: AppRadius.roundedXl,
style: TextStyle(fontSize: AppTypography.bodySmall, color: context.appColors.textSecondary),
duration: AppMotion.of(context, AppMotion.normal),

// ❌
padding: const EdgeInsets.all(16),
borderRadius: BorderRadius.circular(20),
style: TextStyle(fontSize: 12, color: Colors.grey[600]),
duration: const Duration(milliseconds: 250),
```

- 顏色只能來自 `Theme.of(context).colorScheme`、`context.appColors`、`TransitBrandColors`（固定識別色）。
- `Colors.white` 只允許出現在「固定識別色色塊上」，並以 `TransitBrandColors.onBrand` 表達；放在主題色塊上請用 `colorScheme.onPrimary` 或 `AppColors.onColor(bg)`。
- 舊全域色 `primary`、`busBlue`、`bgColor`…（`regular_const.dart`）已標 `@Deprecated`，不得新增使用。
- 字級不在刻度上（13、15、18、22、28）的既有值暫時保留，修改該畫面時請對齊最近一級並截圖比對。
- `scripts/tokenize_sizes.py` 可把「剛好等於刻度」的寫死值自動換成 Token（視覺零變化）；本批次已套用於首頁與公車模組。

## 2. 共用元件（`lib/design_system/components/`；新元件見 §7）

需求清單中的元件與實際對應；**不另建功能重複的包裝**。

| 需求名稱 | 實作 | 說明 | 使用狀況 |
|---|---|---|---|
| AppCustomBar | `AppCustomBar`、`appBarActionButton()` | 置中主色標題 + 圓角方形動作按鈕（公車頁基準） | 7 個頁面 |
| AppCard | `AppCard` | 卡片底色、圓角 20、輕陰影、可點擊 | 已建立，待逐頁替換 |
| AppButton | **不包裝**：`FilledButton` / `ElevatedButton` / `OutlinedButton` / `TextButton` + `ThemeData` | 主題已統一高度 48、圓角 12、深色無陰影 | 全 App |
| AppIconContainer | `AppIconContainer`（`AppIconTone`） | 首頁交通入口圓形 56、列表圖示圓角方形 48 | 已建立 |
| AppTextField | `AppSearchField` + `InputDecorationTheme` | 一般輸入框直接用 `TextField`，樣式由主題提供 | 已建立 |
| AppChip | `ArrivalChip`（到站狀態）+ `ChipThemeData` | 一般 Chip 用 Material `Chip`/`FilterChip` | ArrivalChip 3 處 |
| AppTabBar | `TabBarThemeData`、`TabWidget` | 公車頁收藏分類改為等寬分段（見 §4） | — |
| AppBottomNavigationBar | `NavigationBarThemeData`（`main.dart` `NavigationBarApp`） | 高度 64、指示器 primaryContainer | 首頁殼 |
| AppDialog | `showAppDialog()` + `DialogThemeData` | surfaceContainer、圓角 20；`icon`、`destructive`、`showCancel`（純說明只留一顆鈕） | 已建立 |
| AppBottomSheet | `showAppBottomSheet()` + `BottomSheetThemeData` | 拖曳把手、圓角 20 | 已建立 |
| AppLoading | `AppLoadingView`（含訊息）／`AppLoading`（純動畫，舊） | 兩者都尊重減少動態效果 | 2 / 5 處 |
| AppEmptyState | `AppEmptyView` | 圖示 + 標題 + 說明 + 動作 | 3 處 |
| AppErrorState | `AppErrorView` | 雲朵圖示 + 重試；正式版不顯示原始例外 | 3 處 |
| AppSectionHeader | `AppSectionHeader` | 含 `Semantics(header: true)` | 設定頁（本批次改用） |

## 3. 狀態畫面規範

| 狀態 | 元件 | 文字 key |
|---|---|---|
| Loading | `AppLoadingView(message: …)` | `commonLoading`、`busScheduleLoading`… |
| Empty | `AppEmptyView` | `commonEmptyWithSubject(subject)` → 「暫無收藏路線」/ “Nothing in Saved routes yet” |
| Error | `AppErrorView(onRetry:)` | `commonLoadFailed`、`commonRetry`；Debug 才附例外細節（`commonErrorWithDetail`） |

## 4. 首頁與公車頁 UI 優化（本批次）

| 畫面 | 問題 | 調整 |
|---|---|---|
| 首頁 YouBike 站點面板 | 周邊站點卡把「總車柱」顯示成「可借 N 台」，並寫死「24 位」可還 | 改為只顯示總車柱（周邊站沒有即時資料），不再顯示假資料 |
| 首頁 YouBike 站點面板 | 「詳情 >」看起來是連結但沒有動作 | 移除 |
| 首頁 YouBike 站點面板 | 步行時間／距離列英文過長會溢出 | `Flexible` + ellipsis |
| 首頁 YouBike 站點面板 | 站名、地址只顯示中文 | 英文介面使用 TDX 英文欄位，沒有時回退中文 |
| 首頁地圖 | 深色模式地圖仍是白底 | 台灣通地圖 SDK `darkMode`（`AppMapView` 依主題切換），Marker/Polyline 更醒目 |
| 首頁 BottomSheet | 把手 `grey.shade300`、底色 `cardColor`（深色為近黑） | `outlineVariant`、`appColors.cardBackground` |
| 首頁導覽列 | 選中圖示漸層固定 `blueAccent` | 跟隨主題主色 |
| 公車頁收藏分類 | 3 張 100px 卡片 + 邊距 = 368px，360dp 第 3 張被裁切（前次報告遺留） | 改為等寬 `Expanded`、標籤最多 2 行、`InkWell` 回饋、`Semantics(selected)`、動畫尊重減少動態 |
| 公車頁城市選單 | 英文介面仍顯示中文縣市；「全部」比對翻譯字導致英文選單狀態錯誤 | `TaiwanCity.displayName()`；識別值與顯示文字分離 |
| 公車路線頁 | 地圖上「已暫停」「倒數」浮動提示在深色主題對比約 2:1 | `inverseSurface` / `AppColors.onColor()` |
| 公車路線頁 | 「最近站牌」標籤固定青色 #0DA8FF（白底 2.6:1） | `infoContainer` + `primaryText` |
| 公車路線頁 | 路線 Polyline 固定 `Colors.blue` | `colorScheme.primary`（淺/深色地圖都清楚） |
| 首頁 + 公車模組 | 寫死間距／圓角／字級 | 等值替換為 Token：字級 −59、圓角 −85、SizedBox −97、EdgeInsets −46 處 |

## 5. 其他交通模組一致化

| 模組 | 調整 |
|---|---|
| 捷運 | `MetroStrings` 92 個字串移入 ARB；英文複數 |
| 台鐵 | 車站頁標題、車次／轉乘／時長文字；日期改語系格式；「加入行程」類別改用 ID（英文原本全部存成 other） |
| 高鐵 | 本地淺色常數（`textPrimary #2D3748` 等）改主題 Token；品牌橘集中到 `TransitBrandColors.thsr`；對話框遮罩改 `scrim` |
| 通勤（commute） | 台鐵／高鐵識別色集中；主題色塊上的白字改 `onColor`；區間車判斷改用資料值 |
| 航空 | 修正多筆語意錯誤的英文對應；航班時間以台灣時間顯示；補回漏顯示的「預估時間」值 |
| 停車 | 類型／費率／容量文字移入 ARB；容量色改 success/warning/danger |
| YouBike 預測 | 文字、信心等級、星期依語系；錯誤狀態不再存中文字串 |
| 里程 | 全頁文字移入 ARB；白底 AppBar／輸入框改主題色 |
| 交通公告 | 主題色塊前景色、台灣時間 |
| 天氣／路況／通知／速度表 | 文字移入 ARB；路況頁不再顯示原始例外 |
| 背景到站提醒 | 通知標題／內容依使用者語言 |

## 6. 響應式與可近用檢查

- 測試矩陣：320dp（導覽、法務頁）與 360dp（首頁交通入口、公告中心、站點選擇、版本更新）× 繁中／英文 × 淺色／深色 × 字級 1.3，不得出現 RenderFlex overflow（`test/l10n`、`test/ui`）。
- 修正：導覽頁英文字標擠出「略過」按鈕（溢出 91px）→ 字標 `Expanded` + ellipsis。
- 對比：主要／次要文字、Dialog 文字、語意色塊前景、識別色文字皆 ≥ 4.5:1（`test/theme/theme_modes_test.dart`）。


## 7. 設計系統套件化與新元件（v2.1，2026-11-26）

### 7.1 結構

```
lib/design_system/
├── design_system.dart          # 唯一入口：功能頁只 import 這一個
├── foundations/                # Token（顏色、間距、圓角、字級、尺寸、陰影、動畫）＋語意色調
│   ├── app_colors.dart  app_design_tokens.dart  app_tone.dart
│   ├── arrival_status_colors.dart  transit_brand_colors.dart  surface_decoration.dart
├── components/                 # 元件只讀語意 Token，不寫死顏色
│   ├── app_components.dart  app_custom_bar.dart  arrival_chip.dart      # 既有（搬移）
│   └── app_badge.dart  app_banner.dart  app_data_display.dart           # 新增
│       app_feedback.dart  app_list_tile.dart  app_segmented_control.dart
└── gallery/design_system_gallery.dart   # Debug 限定展示頁 `/debug/design-system`
```

- 主題 `AppThemes` 仍在 `lib/const/regular_const.dart`（含已棄用全域色），由入口檔 `show AppThemes` 匯出。
- `AppLoading*`、`AppEmptyState`、`AppErrorView` 依賴 l10n／`LoadState`／`ErrorMapper`，留在 `lib/core/widgets/`，同樣由入口檔匯出。
- 舊路徑 `lib/const/app_colors.dart` 等 8 個檔案改為 `export` 相容層，既有 100+ 處 import 不需修改；新程式請一律改用入口檔。

```dart
import 'package:com.rsmn574.app/design_system/design_system.dart';
```

### 7.2 語意色調 `AppTone`

`neutral / info / success / warning / danger` 五種色調，所有狀態型元件共用。`tone.resolve(context)` 回傳：

| 欄位 | 用途 | 規則 |
|---|---|---|
| `container` | 淡色底 | — |
| `foreground` | 底上的文字／圖示 | 淺／深色主題皆 ≥ 4.5:1（測試保證） |
| `accent` | 進度條、圓點、粗邊框 | 不放小字 |

每個色調另有預設圖示 `tone.icon`，元件一律「圖示＋文字＋顏色」三重訊號，不單靠顏色。

新增 Token：`AppColors.dangerText`（淺色 `#B3261E`；原 `danger #D32F2F` 在 `dangerContainer` 上只有 4.35:1，未達 AA）、`AppSpacing.xxs`、`AppSizes.iconXs / iconContainerSmall / segmentMinHeight / timelineDot* / capacityBarHeight / routeBadgeMinWidth`、`AppShadows.card / floating`、`AppMotion.snackBar`。

### 7.3 新元件

| 元件 | 用途 | 設計語言來源 | 可近用 |
|---|---|---|---|
| `AppBanner` | 頁內提示（服務異常、離線、資料延遲、表單錯誤） | 認證錯誤橫幅 → 通用化 | warning／danger 為 live region；可關閉、可帶動作 |
| `AppBadge` | 狀態膠囊（座位、營運、即時／預估） | `SeatStatusBadge` 外觀 | 圖示＋文字；`semanticsLabel` |
| `AppRouteBadge` | 路線號碼／捷運線徽章 | 識別色實心塊 | 前景自動黑／白（`AppColors.onColor`） |
| `AppListTile` | 設定、站點清單、搜尋結果 | `AppIconContainer` + 56/72 列高 | 選中：底色＋勾＋粗體＋`selected` |
| `AppKeyValueRow` | 詳細頁「標籤／數值」 | — | 窄螢幕自動換行；`MergeSemantics` |
| `AppSegmentedControl<T>` | 等寬分段（圖示卡）／`compact` 膠囊 | 公車收藏分類切換列 | 等寬不裁切；`selected` 語意 |
| `AppChoiceChipBar<T>` | 單選篩選列 | `ChipThemeData` | 勾選圖示 |
| `AppInfoCard` | 有標題列的資訊卡（天氣、YouBike、路況） | 圓角 20 卡片＋圓形圖示底 | 標題 `header` 語意 |
| `AppMetricTile` | 大號數字（可借／可還、剩餘車位） | 等寬數字 | 整塊朗讀「標籤 數值 單位」 |
| `AppCapacityBar` | 容量／擁擠度條 | — | 自動色調（≤10% danger、≤30% warning）＋圖示＋數值文字；減少動態時直接到位 |
| `AppTimelineTile` | 停靠站／行程時間軸 | 公車路線頁 | 目前站：大節點＋外圈＋粗體＋`selected`；已過站空心淡色 |
| `showAppSnackBar` | 操作回饋 | 色調底＋圖示 | 先隱藏前一則避免排隊 |

### 7.4 驗證

- `test/design_system/design_system_test.dart`：色調對比（淺／深）、圖示唯一、容量條門檻與減少動態、分段切換語意、Banner live region、路線徽章對比、Snackbar、展示頁 320／360dp × 淺／深 × 字級 1.3 捲動到底無例外、元件目錄不得出現 `Color(0x…)`／`Colors.*`（守門）。
- 已完成（第三十二批）：`SeatStatusBadge` 改由 `AppBadge` 繪製、`AuthErrorBanner` 改由 `AppBanner(danger)` 繪製（兩者只保留狀態／錯誤碼 → 色調與文案的對應）；`BusFavoritesTabStrip` 已刪除，公車頁直接用 `AppSegmentedControl`。

## 8. 提案部件 v3（第三十批，2026-12-08）

Design System v2.1 artifact 列為「提案、Flutter 尚未實作」的 27 個元件，全部放在 `lib/design_system/components/`，由入口檔 `design_system.dart` 匯出；只讀語意 Token，沒有 `Colors.*`／`Color(0x…)`（`design_system_gate.py` 新檔債務 0）。§2 表中「AppButton 不包裝」「AppTabBar 用 Theme」改為：主題仍是唯一來源，元件只把各頁重複的組合（載入中、滿版、圖示同列、48dp 分頁）收斂起來。

| 檔案 | 元件 | 重點 |
|---|---|---|
| `app_buttons.dart` | `AppButton`（filled／tonal／outlined／text／danger）、`AppIconButton` | 高 48、圓角 12、左右 20（同 ThemeData）；`loading` 停用並顯示進度圈（減少動態時改沙漏圖示）；`expand` 滿版；圖示按鈕 `tooltip` 必填、`isSelected` 切換語意 |
| `app_form_controls.dart` | `AppTextField`、`AppSwitchTile`、`AppCheckboxTile`、`AppRadioGroup<T>`、`AppQuantityStepper` | 清除鈕、密碼顯示切換（l10n）、錯誤＝紅框＋圖示＋文字；設定列整列可點、`MergeSemantics`；單選用 Material `RadioGroup`；步進器到上下限停用並可由螢幕閱讀器直接調整 |
| `app_navigation.dart` | `AppNavigationBar`、`AppTabBar`、`AppTransportGrid`、`AppPageIndicator` | 導覽列高 64、標籤常駐、徽章 99+；分頁 48dp、圖示同列；交通入口圓形 56、< 400dp 4 欄；頁碼朗讀「第 N 頁，共 M 頁」 |
| `app_transit_cards.dart` | `AppStopCard`、`AppRouteCard`、`AppTripSummary`、`AppDepartureRow`、`AppTicketCard`、`AppYouBikeStationCard` | 業者色見下；到站膠囊在窄螢幕自動換行；誤點／準點／停駛用 `AppBadge`；票頭用 `legibleSurface`；YouBike 數量 0／≤3／其他 → danger／warning／success |
| `app_transit_controls.dart` | `AppStationMarker`、`AppFavoriteButton`、`AppMapToast` | 標記選中放大＋主色外圈；收藏空心／實心＋縮放（尊重減少動態）；地圖提示反相底色、live region |
| `app_utility_components.dart` | `AppTooltip`、`AppDivider`、`AppAvatar`、`AppProgressSteps`、`AppExpansionTile`、`AppDateTimeBar`、`AppGroupedList` | 虛線／帶字分隔線；頭像圖片→縮寫→圖示；步驟完成＝勾、目前＝粗框＋粗體；展開動畫走 `AppMotion.of`，`titleBadge`／`details` 放標題旁狀態膠囊與摘要列；日期列前後一天、出發／抵達、現在；分組列表縮排分隔線 |

**業者色**：`AppTransitOperator`（`foundations/transit_operator.dart`）提供預設色與圖示——公車 `TransitBrandColors.bus` #1A73E8、捷運 `metro` #0070BD、臺鐵 `tra`、高鐵 `thsr`、YouBike `youBike`。有官方路線色時一律以 `lineColor` 傳入（`operator.resolve(lineColor)`）。識別色當文字用 `readableOn`；識別色當「放文字的色塊」用新的 `TransitBrandColors.legibleSurface`（高鐵橘 #DC5321 上黑白字都只有約 4.3:1，票頭改用加深色塊＋白字）。

**驗證**：`test/design_system/proposal_components_test.dart`——27 元件 × 320／360dp × 中／英 × 淺／深 × 字級 1.3 版面矩陣（216 項）＋ 33 項行為／語意／對比測試；展示頁測試擴為中／英 × 淺／深 × 320／360dp。第三十一批已替換：設定頁（`AppGroupedList`／`AppListTile`／`AppSwitchTile`／`AppRadioGroup`／`showAppDialog`）、車站收藏鈕（`AppFavoriteButton`）、導覽頁與首頁交通入口頁碼（`AppPageIndicator`）、捷運車站面板展開列（`AppExpansionTile`）、通勤頁頂部分頁（`AppTabBar`）。第三十二批：充電站詳情接頭卡（`AppExpansionTile` 新增 `titleBadge`、`details`）、高鐵座位徽章、會員錯誤橫幅、公車收藏分類列、主導覽列（`AppNavigationBar`：Material 圖示＋常駐標籤，取代 SVG＋漸層＋彈跳＋毛玻璃）。第三十三批：`showAppDialog` 新增 `icon`／`showCancel`，5 個對話框改用；34 處實色底提示列改 `showAppSnackBar(tone)`；捷運規劃途經站展開列改 `AppExpansionTile(dense)`。

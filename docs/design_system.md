# 台灣通 Design System

> **2026-11-20 更新**：Token、共用元件與主題規範的最新版本見 [`docs/design/design_system.md`](design/design_system.md)（v2.0）與 [`docs/design/theme_guideline.md`](design/theme_guideline.md)；本文件保留設計理念與首頁／公車頁基準說明。

> 版本 1.0（2026-11-19）。以**現有首頁與公車頁**為視覺基準整理，而不是重新設計。
> 程式來源：`lib/const/regular_const.dart`（`AppThemes`）、`lib/const/app_colors.dart`（`AppColors`）、`lib/const/app_design_tokens.dart`（`AppSpacing / AppRadius / AppSizes / AppTypography`）、`lib/const/surface_decoration.dart`、`lib/widget/`。
> 標示「**現況**」者為程式已存在的值；標示「**新增**」者為本文件提出、尚未寫入程式的建議值（需經確認後實作，見第 11 節變更計畫）。

---

## 1. 設計理念

| 原則 | 在台灣通的具體意義 |
|---|---|
| 交通資訊優先 | 到站時間、路線名稱、方向永遠是畫面上最大、最先被看到的資訊；裝飾不可與它們搶注意力 |
| 清楚、簡潔 | 每張卡片只回答一個問題（「下一班何時到？」「這條路線往哪？」） |
| 資訊密度合理 | 列表一行最多 2 層文字（主資訊 + 次資訊）；細節放到下一層頁面或 BottomSheet |
| 操作直覺、手機優先 | 觸控目標 ≥ 48dp；主要操作在拇指可及的下半部；360dp 寬可完整顯示 |
| 一致 | 所有交通模組使用同一組 Token、同一套卡片/狀態/空資料元件 |
| Light / Dark 等價 | 深色模式不是「把背景改黑」，而是同一份語意色在兩種模式各有對應值 |
| 可近用 | 文字對比 ≥ 4.5:1（大字 ≥ 3:1）；支援 200% 字級；不只用顏色傳達狀態 |

視覺辨識度來源（保留）：
1. 品牌藍 `#1A73E8` / 深色 `#64B5F6`，標題與重點文字使用主色。
2. 淺藍灰底 `#EEF3FB` 的圓角圖示容器（首頁交通入口、公車頁 AppBar 按鈕）。
3. 大圓角卡片（20）+ 無邊框 + 極輕陰影。
4. 頂部 AppBar 置中主色標題，左右為圓角方形的 Icon 按鈕容器。

---

## 2. 顏色

### 2.1 品牌與基礎色

| Token | Light | Dark | 用途 | 狀態 |
|---|---|---|---|---|
| `primary` | `#1A73E8` | `#64B5F6` | 主要按鈕、選取狀態、圖示、大標題 | 現況 |
| `onPrimary` | `#FFFFFF` | `#00213D` | 主色底上的文字 | 現況 |
| `primaryText` | `#1765CC` | `#90CAF9` | **小字**的主色文字（連結、路線名稱 < 18sp） | 新增 |
| `primaryContainer` | seed 推導 | seed 推導 | 選取中的 Tab / 導覽列指示器 | 現況 |
| `secondary` | `#5B6B85` | `#9FB0CC` | 次要圖示、篩選 Chip、輔助資訊 | 新增（目前由 seed 自動推導） |
| `tertiary` | `#00796B` | `#4DB6AC` | 品牌輔助色（Logo 藍綠漸層），YouBike/綠能類資訊點綴 | 新增 |
| `background`（`scaffoldBackgroundColor`） | `#F8FAFD` | `#0B0B0D` | 頁面底色 | 現況（Dark 已於 QA 改為 OLED 近黑） |
| `surfaceContainer` | `#EEF3FB` | `#1E1E20` | Dialog、BottomSheet、PopupMenu、Dropdown | 現況 |
| `surfaceContainerHighest` | `#EEF3FB` | `#2C2C2E` | 輸入框底色、Icon 容器、最高層 | 現況 |
| `cardBackground` | `#FFFFFF` | `#1C1C1E` | 卡片 | 現況 |
| `mutedBackground` | `#EEF3FB` | `#2C2C2E` | 次要區塊、未選取 Chip | 現況 |

深色階層（由暗到亮，數值越高越「靠近使用者」）：

```
background #0B0B0D  <  card #1C1C1E  <  surfaceContainer #1E1E20 (Dialog / BottomSheet)  <  surfaceContainerHighest #2C2C2E
```

已有測試 `test/const/dark_theme_hierarchy_test.dart` 驗證此順序與對比。

### 2.2 文字與線條

| Token | Light | Dark | 對比（Light 於卡片 / Dark 於卡片） |
|---|---|---|---|
| `textPrimary` | `#1C1C1E` | `#F2F2F7` | 16.3 / 17.6 |
| `textSecondary` | `#5F6368` | `#AEAEB2` | 6.05 / 7.69 |
| `textHint` | `#80868B` → **建議 `#6B7075`** | `#8E8E93` | 3.68 → 5.00 / 5.22 |
| `border` | `#DADCE0` | `#3A3A3C` | — |
| `divider` | `#E8EAED` | `#38383A` | — |
| `disabled` | `onSurface` 38% | `onSurface` 38% | 僅用於停用狀態 |

### 2.3 語意色

| Token | Light | Light Container | Dark | Dark Container | 規則 |
|---|---|---|---|---|---|
| `success` | `#2E7D32` | `#E8F5E9` | `#81C784` | `#1B3A24` | 正常營運、可借車 |
| `warning` | `#ED6C02` | `#FFF4E5` | `#FFB74D` | `#3D2E14` | **Light 只用於圖示/色塊**（對白底 3.11:1）；文字用 `warningText #A84A00`（新增，5.30:1） |
| `error`（`danger`） | `#D32F2F` | `#FDECEA` | `#EF9A9A` | `#3F1D1D` | 停駛、錯誤 |
| `info` | `#1A73E8` | `#E8F0FE` | `#64B5F6` | `#14283F` | 提示、資料說明 |

### 2.4 交通狀態色（新增，取代目前散落的 RGBA）

目前 `bus_time_page.dart:1629-1680` 與 `bus_stop_info_page.dart:493-575` 各自用 `Color.fromRGBO(235,15,41,…)` 等寫死值，且以字串 `stop["color"]`（`'0' / '2' / 'min' / l10n.text_317`）判斷狀態。建議集中為 `ArrivalStatus` 列舉 + `AppColors` 擴充：

| 狀態 `ArrivalStatus` | 意義 | Light 底 / 字 | Dark 底 / 字 | 形狀 |
|---|---|---|---|---|
| `arriving` | 即將進站（≤ 1 分） | `#D32F2F` / `#FFFFFF`（4.98） | `#EF9A9A` / `#3F1D1D` | 實心膠囊 |
| `minutes` | N 分鐘 | `infoContainer` / `primaryText` | `#14283F` / `#90CAF9` | 淡色膠囊 |
| `approaching` | 2–3 分鐘 | `dangerContainer` / `#C62828` | `#3F1D1D` / `#EF9A9A` | 淡色膠囊 |
| `notDeparted` | 尚未發車 / 預定時間 | `mutedBackground` / `textSecondary` | `#2C2C2E` / `#AEAEB2` | 外框膠囊 + 時鐘圖示 |
| `ended` | 末班已過 / 班次結束 | `mutedBackground` / `textHint` | `#2C2C2E` / `#8E8E93` | 淡色膠囊 |
| `abnormal` | 交管不停靠、異常 | `warningContainer` / `warningText` | `#3D2E14` / `#FFB74D` | 膠囊 + ⚠ 圖示 |
| `scheduled` | **固定班表時間（非即時）** | 透明 / `textPrimary` + 外框 `border` | 透明 / `textPrimary` + 外框 `#3A3A3C` | 外框膠囊 + 時鐘圖示 |

規則：**即時資料一律實心/淡色填滿；固定班表一律只有外框 + 時鐘圖示**，兩者絕不共用樣式（見第 7 節）。

### 2.5 地圖與路線色

- 路線線條：`primary`（Light `#1A73E8`、Dark `#64B5F6`），寬 5dp；反向路線用 `tertiary`。
- 捷運路線色、台鐵/高鐵識別色屬「固定語意色」，不隨主題變化（`lib/core/utils/mrt_color.dart` 目前未被使用，建議由 `features/metro` 統一提供）。
- Marker：圖示用主題色，底圈固定白色 + 1dp `border`，確保在深色地圖上仍可辨識。
- Google Map 深色模式需另外套用 map style JSON（目前未實作，見報告第 17 章）。

---

## 3. 字體

不指定自訂字型，使用系統字型以完整支援繁體中文（Android：Noto Sans CJK TC）。

| 層級 | Token | 字級 sp | 字重 | 行高 | 用途 |
|---|---|---|---|---|---|
| Display | `displaySmall` | 32 | 800 | 1.25 | Splash 品牌字 |
| Headline | `headlineSmall` | 24 | 700 | 1.25 | 頁面大標（少用） |
| Title L | `titleLarge` | 20 | 700 | 1.25 | AppBar 標題、路線名稱大標 |
| Title M | `titleMedium` | 16 | 600 | 1.3 | 卡片標題、站名 |
| Title S | `titleSmall` | 14 | 600 | 1.3 | 區塊標題 |
| Body L | `bodyLarge` | 16 | 400 | 1.5 | 一般內文、列表主文字 |
| Body M | `bodyMedium` | 14 | 400 | 1.5 | 次要說明 |
| Label L | `labelLarge` | 14 | 600 | 1.2 | 按鈕、Tab |
| Label M | `labelMedium` | 12 | 600 | 1.2 | 導覽列、Chip |
| Caption | `bodySmall` | 12 | 400 | 1.35 | 更新時間、資料來源 |
| **到站時間** | `arrivalTime`（新增） | 17 | 700 | 1.0 | 等寬數字（`FontFeature.tabularFigures()`） |

現況問題：`AppThemes` 的 `textTheme` 設定 `bodyLarge 18 / bodyMedium 16 / titleLarge 22`，與 `AppTypography`（16 / 14 / 20）**互相矛盾**；全專案另有 567 處寫死 `fontSize`。統一以上表為準，`textTheme` 改由 `AppTypography` 產生。

文字顏色：主文字 `textPrimary`、次文字 `textSecondary`、強調/可點擊 `primaryText`。不使用純黑 `#000` 與純白 `#FFF` 作為文字色。

---

## 4. 間距（現況 `AppSpacing`，補齊 20）

| Token | 值 | 用途 |
|---|---|---|
| `xs` | 4 | 圖示與文字間距、Chip 內距 |
| `sm` | 8 | 同一元件內元素間距 |
| `md` | 12 | 列表項目內距、卡片內元素群組 |
| `lg` | 16 | 頁面左右邊距、卡片內距 |
| `xl20`（新增） | 20 | 首頁卡片群組間距 |
| `xl` | 24 | 區塊間距 |
| `xxl` | 32 | 頁面頂/底留白 |

規則：只用表內數值；`EdgeInsets` 不寫 10、14、18 等非刻度值（目前 652 處寫死 `EdgeInsets`）。

---

## 5. 圓角（現況 `AppRadius`）

| 元件 | 半徑 | Token |
|---|---|---|
| Card、Dialog、BottomSheet 頂部 | 20 | `AppRadius.xl` |
| 首頁 BottomSheet 頂部 | 24 → **統一 20** | `AppRadius.xl` |
| Button、Input、Dropdown、PopupMenu | 12 | `AppRadius.md` |
| Icon 容器（AppBar 按鈕、交通入口） | 12（方形）/ full（圓形入口） | `AppRadius.md` / `full` |
| Chip、狀態膠囊 | full | `AppRadius.full` |
| 小標籤（「最近」） | 8 | `AppRadius.sm` |

現況問題：`SurfaceDecoration.card()` 預設 12，與卡片規範 20 不一致；全專案 536 處寫死 `BorderRadius.circular(n)`。

---

## 6. 其他尺寸 Token

| Token | 值 | 說明 |
|---|---|---|
| `iconSm / iconMd / iconLg` | 18 / 20 / 24 | 現況 `AppSizes` |
| `iconContainer` | 48（交通入口 56） | 新增 |
| `buttonHeight` | 48 | 現況 |
| `inputHeight` | 48 | 現況 |
| `appBarHeight` | 56（`kToolbarHeight`） | 現況 |
| `navigationBarHeight` | 64 | 現況（`navigationBarTheme`） |
| `listItemHeight` | 56（單行）/ 72（雙行） | 新增；公車站序列表目前 `_stopItemHeight` |
| `minTouchTarget` | 48 | 現況（Theme 已設定） |
| `cardElevation` | 0（以陰影 `shadow` 取代） | 現況 |
| `borderWidth` | 1（選取 1.5） | 現況 |
| `pagePadding` | 16 | `AppSpacing.pageMargin` |
| `motionFast / motionNormal / motionSlow` | 150 / 250 / 400 ms | 新增；目前散落 200、300、500、800 ms |
| `curveStandard` | `Curves.easeOutCubic` | 新增 |

所有動畫需檢查 `MediaQuery.disableAnimations`，關閉動畫時 duration 為 0（首頁導覽列已實作）。

---

## 7. 共用元件規範

先盤點現有元件，**優先擴充既有元件，不新增功能重複的元件**。

| 元件 | 現況 | 決策 |
|---|---|---|
| `AppCustomBar` | `lib/widget/app_custom_bar.dart`，8 個檔案使用；43 處仍直接用 `AppBar(` | 保留為唯一 AppBar；標題字級改用 `titleLarge`（目前寫死 19） |
| `AppCard` | 無；以 `SurfaceDecoration.card/cardShadow` + `Card` 混用 | **新增**薄封裝：`AppCard(child, onTap, padding = 16, radius = 20)` |
| `AppButton` | 無；Theme 已統一 Elevated/Filled/Outlined | **不新增**，直接使用 Material Button + Theme |
| `AppIconContainer` | 首頁入口、公車 AppBar 各自實作 | **新增**：`size`、`shape`（rounded/circle）、`tone`（primary/muted） |
| `AppTextField` | 無；Theme 已設定 InputDecoration | **不新增**，用 `TextField` + Theme；搜尋列抽成 `AppSearchField` |
| `AppChip` | 無；公車頁收藏切換自行實作 | 用 `ChoiceChip` + `chipTheme`；`ArrivalChip` 另立（狀態膠囊） |
| `AppTabBar` | `lib/widget/tab.dart`（`TabWidget` 綁定 PageController） | 保留 `TabBarTheme`；`TabWidget` 僅用於有 PageView 的頁面 |
| `AppBottomNavigationBar` | `main.dart` 內 `_buildNavigationBar`（BackdropFilter + ShaderMask） | 抽出至 `lib/widget/`，選取圖示改用 `primary`（目前寫死 `Colors.blueAccent` 漸層，深色模式不協調） |
| `AppDialog` | 8 個檔案使用 `quickalert` 套件，樣式不受 Theme 控制 | **新增** `showAppDialog()`（Material `AlertDialog` + Theme），逐步取代 quickalert |
| `AppBottomSheet` | Theme 已設定 | `showAppBottomSheet()` 包一層統一 `useSafeArea` 與拖曳把手 |
| `AppLoading` | `AppLoading` + `AppLoadingView` | 保留 |
| `AppEmptyState` | `AppEmptyView`（QA 期間新增） | 保留，改名不必要 |
| `AppErrorState` | `AppErrorView` | 保留；所有新頁面必須使用 |
| `AppSectionHeader` | 各頁自行實作 `_buildSectionTitle` | **新增** |
| `AppListTile` | `ListTileTheme` | **不新增**，用 `ListTile` |

狀態元件規則：每個需要網路的畫面必須處理 **載入中 / 空資料 / 錯誤（含重試）/ 離線顯示舊資料** 四種狀態，並使用 `AppLoadingView / AppEmptyView / AppErrorView`。

---

## 8. 首頁設計規範（基準一）

實機截圖：`docs/reports/assets/home_light.png`、`home_dark.png`。

| 區域 | 現況 | 規範 |
|---|---|---|
| AppBar | 左側主色「台灣通」20sp/w700；右側城市 Dropdown（`surfaceContainerHighest` 底、圓角 16、陰影）與通知按鈕 | 城市選擇器即全 App 城市狀態入口（`CityProvider`），圓角統一 12，陰影改用 `shadow` token |
| 地圖 | 全螢幕 Google Map 為背景 | 深色模式需套用暗色 map style；Marker 依 2.5 節 |
| BottomSheet | `DraggableScrollableSheet`，頂部圓角 24、把手 | 圓角統一 20；snap 位置 0.15 / 0.45 / 0.9 |
| 交通入口 | 4×2 Grid，圓形 `surfaceContainerHighest` 底 + 主色圖示 + 13sp 標籤，可左右翻頁 | 作為全 App「功能入口」樣式；圖示 24、容器 56、標籤 `labelMedium` |
| 天氣 / 警示 | `WeatherAlertCard`、`TransitAlertCenter` 卡片 | 使用 `AppCard`；警示等級使用語意色（不可只用紅色字） |
| YouBike 內容 | `BikeDefaultContent` | 數字使用等寬數字；可借/可還用 `success / warning` |
| 底部導覽 | 4 項、模糊背景、選取圖示藍色漸層 | 保留模糊；選取色改用 `primary` |

首頁的視覺語言（圓形淡底圖示 + 主色、白卡片、大圓角）是其他頁面的參考。

## 9. 公車頁面設計規範（基準二）

實機截圖：`docs/reports/assets/bus_light.png`、`bus_dark.png`、`route_light.png`、`route_dark.png`、`bus_schedule_dark.png`。

| 區域 | 現況 | 規範 |
|---|---|---|
| AppBar | `AppCustomBar`：左右為 12 圓角方形按鈕容器，主色置中標題 | 全 App 次頁面 AppBar 標準樣式 |
| 城市 + 搜尋 | 城市 Dropdown；類型 Dropdown（路線/站牌）+ 搜尋框 | 搜尋框抽成 `AppSearchField`；鍵盤送出即搜尋 |
| 收藏切換 | 3 個外框卡片（收藏路線/站牌/接駁車），第 3 個在 360dp 寬被裁切 | 改為可橫向捲動的 `ChoiceChip` 列，或 3 等分 |
| 路線列表 | 圓角 12 圖示 + 路線名（主色 16sp/w600）+ 起訖站（13sp 次文字）+ 圓形箭頭 | 路線名使用 `titleMedium` + `primaryText`；起訖改為「往 ○○」單行，方向更易辨識 |
| 路線詳細 | 方向切換為兩張卡片（選取：主色淡底 + 主色框）；站序列表左側到站膠囊、右側站名 | 方向卡片保留；膠囊改用 `ArrivalStatus`（2.4 節） |
| 到站時間 | 「即將到站」紅底白字、「N 分鐘」淡藍、班次結束灰；高亮站固定 `Colors.blue[800]` | 高亮站改用 `primaryText`（深色 `#1565C0` 對近黑底只有 3.42:1）；車牌標籤保留紫色但需加入 Token |
| 自動更新提示 | 底部模糊浮動膠囊（倒數 30 秒，≤10 秒變橘） | 保留；顏色改用 `primary / warning` token |
| 班表（新） | 頁首提示卡「非即時」、方向 Chip、站牌下拉、首末班摘要、時間格（外框） | **即時與班表必須視覺區隔**：班表時間只用外框 + 時鐘圖示，下一班才使用實心主色 |
| 狀態 | 空資料使用愛心圖示 + 兩行文字 | 統一 `AppEmptyView` |

可讀性原則：
1. 到站時間是一行中最醒目的元素（17sp/w700、等寬數字）。
2. 路線名稱與方向必須同時出現（例：「300 往臺中車站」）。
3. 異常（不停靠、末班已過、資料過期）使用 `abnormal` 樣式 + 文字說明，不能只靠顏色。
4. 資料更新時間永遠可見（Caption）。

## 10. Light / Dark / System 規範

- 主題模式：`AppProvider.themeMode`（`system / light / dark`），保存於 SharedPreferences `themeMode`，切換即時生效（已實作並有測試）。
- **禁止**在 Widget 內寫死 `Colors.white`、`Colors.black`、`Color(0x…)`、`Colors.grey[n]`；改用 `Theme.of(context).colorScheme` 或 `context.appColors`。例外：品牌/路線固定語意色集中在 Token 檔。
- Dialog / BottomSheet / PopupMenu 底色：`surfaceContainer`；不可使用卡片色以免與底下卡片混在一起。
- Loading / Error / Empty：使用共用狀態元件，自動適配兩種模式。
- 地圖：深色模式套用暗色 map style；Marker 加白色描邊。
- 圖表與交通狀態：使用 2.3 / 2.4 節語意色，兩種模式都需驗證對比。
- 第三方 UI（`quickalert`、`animated_custom_dropdown`）不受 Theme 控制，需逐步替換或包一層。
- 驗證：每個新頁面需有 Light/Dark × 1.0/2.0 字級的 Widget 測試（範例：`test/features/bus/bus_schedule_page_test.dart`）。

## 11. 其他 Feature 使用規則

1. 新頁面一律：`AppCustomBar` + `AppLoadingView/AppEmptyView/AppErrorView` + Token。
2. 交通入口與列表左側圖示使用 `AppIconContainer`。
3. 即時資料使用 `ArrivalChip`；固定時刻（台鐵/高鐵時刻表、公車班表）使用外框樣式。
4. 卡片使用 `AppCard`，圓角 20。
5. 每個 PR 不得增加 `Colors.white/black` 與寫死 `fontSize` 的數量（可在 CI 加入 grep 檢查）。

## 12. 變更計畫（需確認後才實作）

**2026-11-20 更新：步驟 1、2 已實作**（見 `docs/reports/architecture_optimization_roadmap.md` 第二批進度）；步驟 3 只完成公車到站膠囊（`ArrivalChip`）。原計畫：

| 步驟 | 內容 | 影響範圍 | 風險 |
|---|---|---|---|
| 1 | Token 補齊：`primaryText`、`warningText`、`tertiary`、`secondary`、`textHint` 調整、`ArrivalStatus` 色、`motion*`；`textTheme` 改由 `AppTypography` 產生 | `lib/const/*` 3 檔 | 低；全域字級會變動（body 18→16），需截圖比對 |
| 2 | 新增 `AppCard`、`AppIconContainer`、`AppSectionHeader`、`ArrivalChip`、`showAppDialog` | `lib/widget/` 新檔 | 低 |
| 3 | 依頁面逐步替換（首頁 → 公車 → 台鐵/高鐵 → 其他），每頁一個 PR + Light/Dark 截圖 | 各 Feature | 中；需人工視覺驗收 |

# 台灣通 Theme Guideline（Light / Dark / System）

- 日期：2026-11-20
- 程式：`lib/const/regular_const.dart`（`AppThemes`）、`app_colors.dart`、`arrival_status_colors.dart`、`transit_brand_colors.dart`
- 狀態來源：`AppProvider.themeMode`（SharedPreferences `themeMode`：`light` / `dark` / `system`，新安裝預設 `system`）

## 1. 三種模式

| 模式 | 行為 |
|---|---|
| Light | `AppThemes.lightTheme` |
| Dark | `AppThemes.darkTheme`（OLED 近黑背景、Surface 逐層提亮） |
| System | 跟隨裝置明暗，裝置切換時即時更新 |

切換在設定頁 → 主題模式，立即生效、重啟後保留（`test/theme/theme_modes_test.dart`）。

## 2. 色彩表（實際值，由 `ColorScheme.fromSeed(#1A73E8)` + 覆寫）

| 角色 | Light | Dark | 用途 |
|---|---|---|---|
| Primary | `#1A73E8` | `#64B5F6` | 主要按鈕、選取、主色圖示 |
| On Primary | `#FFFFFF` | `#00213D` | 主色底上的文字（深色主題白字對比不足，改深藍） |
| Primary Container | `#D8E2FF` | `#2A4678` | 導覽列指示器、選取 Tab |
| On Primary Container | `#001A41` | `#D8E2FF` | |
| Primary Text（AppColors） | `#1765CC` | `#90CAF9` | **小字**主色（< 18sp，4.5:1） |
| Secondary | `#5B6B85` | `#9FB0CC` | 次要圖示、輔助資訊 |
| Tertiary | `#00796B` | `#4DB6AC` | 品牌輔助、分類點綴 |
| Error / Danger | `#BA1A1A` / danger `#D32F2F` | `#FFB4AB` / danger `#EF9A9A` | 錯誤、刪除、停駛 |
| Warning | `#ED6C02`（文字 `#A84A00`） | `#FFB74D` | 延誤、即將到期；**文字用 `warningText`** |
| Success | `#2E7D32` | `#81C784` | 準點、充足、成功 |
| Info | `#1A73E8` | `#64B5F6` | 資訊提示 |
| Outline | `#74777F` | `#8E9099` | 輸入框外框 |
| Outline Variant / Divider | `#C4C6D0` / `#E8EAED` | `#44474F` / `#38383A` | 分隔線、卡片描邊 |
| Disabled | onSurface 38% / 12% | 同左 | 按鈕停用（ThemeData 統一） |
| Background（surface） | `#F8FAFD` | `#0B0B0D` | Scaffold |
| Card | `#FFFFFF` | `#1C1C1E` | 卡片、BottomSheet 面板 |
| Surface Container | `#EEF3FB` | `#1E1E20` | Dialog、BottomSheet、Menu |
| Surface Container Highest | `#EEF3FB` | `#2C2C2E` | 輸入框、圖示容器 |
| Text Primary / Secondary / Hint | `#1C1C1E` / `#5F6368` / `#6B7075` | `#F2F2F7` / `#AEAEB2` / `#8E8E93` | |
| Inverse Surface | `#2F3036` | `#E2E2E9` | SnackBar、地圖上的浮動提示 |

深色層級（亮度遞增）：`background #0B0B0D < card #1C1C1E < surfaceContainer #1E1E20 < surfaceContainerHighest #2C2C2E`。深色主題不用陰影表達層級（`AppElevation.of()` 回傳 0）。

> 已知細節：淺色 `surfaceContainerLow #F3F3FA`、`High #E8E7EE` 為 seed 推導（略偏紫灰），目前只有 Material 元件內部使用；若之後頁面直接使用，建議覆寫為藍灰系。

## 3. 前景色規則

| 背景 | 前景 |
|---|---|
| `colorScheme.primary` | `colorScheme.onPrimary` |
| warning / success / danger / info 色塊 | `AppColors.onColor(bg)`（自動挑黑/白中對比較高者，測試保證 ≥ 4.5:1） |
| 固定識別色（高鐵橘、台鐵藍、品牌漸層） | `TransitBrandColors.onBrand`（白） |
| 識別色當文字放在背景上 | `TransitBrandColors.readableOn(brand, bg)`（自動調到 ≥ 4.5:1） |
| 地圖上的浮動提示 | `inverseSurface` / `onInverseSurface` |

## 4. 固定識別色（不隨主題）

| 名稱 | 值 | 用途 |
|---|---|---|
| `brandBlue` → `brandTeal` | `#1677FF` → `#00B8A9` | Logo 漸層（啟動畫面、導覽頁） |
| `brandSpark` | `#FFC857` | 啟動畫面裝飾點 |
| `thsr` | `#DC5321` | 台灣高鐵 |
| `tra` | `#003D74` | 台鐵票卡 |
| `youBike` | `#FFB300` | YouBike |
| 導覽插圖強調色 | `#1677FF`、`#00A88F`、`#F28C28`、`#7C5CFC` | 每頁一色，僅裝飾 |
| `categorical` | 8 色 | 地圖分類、沒有官方色的捷運路線後備色 |

捷運路線官方色由後端 `MetroLine.colorArgb` 提供；台鐵路線色（`tra_station_service.dart`）屬資料對照，保留。

## 5. 地圖

- 地圖一律經 `AppMapView`（台灣通地圖 SDK），依主題送出 `light`／`dark` 配色：首頁地圖、共用 `core/widgets/map.dart`（公車路線、附近站牌、停車、充電、台鐵班表）皆已套用。
- 兩種主題都隱藏商家 POI、地段與小路標籤、大眾運輸圖層，讓 Marker 清楚。
- 深色底 `#1D2330`、道路 `#2C3446`、文字 `#9AA4B5`（約 6:1）。
- Polyline 使用 `colorScheme.primary`（淺 `#1A73E8`／深 `#64B5F6`），兩種底圖都清楚；Marker 使用系統 Hue 或品牌圖示。
- 尚未處理：`metro_geo_map.dart` 自繪捷運圖的白色站點描邊（`#FFFFFF`）在深色主題偏亮，建議改用 `surface`。

## 6. 例外（刻意不跟主題）

| 畫面 | 原因 |
|---|---|
| 速度表 HUD（`speedometer_page.dart`） | 行車抬頭顯示，固定深色 + 使用者可選霓虹主題，避免夜間刺眼 |
| 啟動畫面（`splash_page.dart`） | 品牌第一印象，使用專屬淺/深兩組漸層 |
| 台鐵／高鐵票卡 | 業者識別色 |
| 捷運地圖測試頁（`diagnostics/metro_map_test_page.dart`） | 只在 Debug 註冊的內部工具 |
| Toast（`database/get_data.dart`） | Fluttertoast 在資料層呼叫，沒有 BuildContext；建議改由 UI 層顯示 SnackBar |

## 7. 檢查清單（新畫面上線前）

- [ ] 沒有 `Colors.white/black/grey` 或 `Color(0x…)`（例外需註明原因）
- [ ] 深色主題截圖：卡片、Dialog、BottomSheet、TabBar、NavigationBar、輸入框都有層級
- [ ] 小字主色用 `primaryText`；警告文字用 `warningText`
- [ ] 色塊上的文字用 `onPrimary` / `AppColors.onColor()`
- [ ] 有地圖就用 `AppMapView`（不要直接用 `TaiwantongMap`）
- [ ] 動畫用 `AppMotion.of(context, …)`
- [ ] `flutter test test/theme test/ui` 通過

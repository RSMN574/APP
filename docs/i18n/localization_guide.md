# 台灣通 Localization Guide（繁體中文 / English）

- 版本：2026-11-20（第三批：國際化與 Design System）
- 適用：`lib/`、`test/`、`scripts/`
- 相關文件：[`docs/design/design_system.md`](../design/design_system.md)、[`docs/design/theme_guideline.md`](../design/theme_guideline.md)、[`docs/quality/hardcoded_audit.md`](../quality/hardcoded_audit.md)

## 1. 架構總覽

| 元件 | 位置 | 責任 |
|---|---|---|
| ARB 語言資源 | `lib/l10n/app_zh.arb`（範本，繁中）、`lib/l10n/app_en.arb` | 所有 UI 文字的唯一來源 |
| 產生碼 | `lib/l10n/app_localizations*.dart` | `flutter gen-l10n` 產生，**不要手改** |
| 語言偏好 | `lib/core/localization/app_language.dart` | `AppLanguage { system, zhTW, en }`、`AppLocaleResolver` |
| 語言狀態 | `AppProvider`（`lib/const/regular_class.dart`） | App 唯一的語言／主題狀態，保存於 SharedPreferences |
| 存取捷徑 | `lib/core/localization/l10n.dart` | `context.l10n`、`context.isEnglishUi`、`pickLocalized()`、`pickTdxName()` |
| 格式化 | `lib/core/localization/transit_formatters.dart` | `TaiwanTime`、`TransitFormat`（日期、時刻、距離、時長） |
| 無 Context 場景 | `lib/core/localization/background_l10n.dart` | 背景鬧鐘／推播取得目前語言字串 |
| 捷運字串 | `lib/features/metro/l10n/metro_strings.dart` | 舊 API 的薄包裝，文字已全部在 ARB（`metro*`） |

```
SharedPreferences(language) ─▶ AppProvider.languagePreference ─▶ MaterialApp.locale
                                                                   │ (null = 跟隨系統)
裝置語系 ─────────────────────────────────────────────▶ AppLocaleResolver.resolve
                                                                   ▼
                                       zh_Hant_TW / en ─▶ AppLocalizations + GlobalMaterialLocalizations
```

### 1.1 語言選項與解析規則

| 使用者選擇 | 保存值 | 實際語系 |
|---|---|---|
| 跟隨系統（新安裝預設） | `system` | 任何中文（zh / zh_TW / zh_HK / zh_CN）→ 繁中；英文 → English；**其他語言 → English** |
| 繁體中文 | `zh`（與舊版相容） | `zh_Hant_TW` |
| English | `en` | `en` |

- 繁中使用 `zh_Hant_TW` 而不是 `zh`：`zh` 會讓 Flutter 內建元件（日期選擇器、確定／取消）顯示**簡體字**（例：「确定」）。
- 舊版保存的 `zh` / `en` 會原樣沿用；保存值損壞時回退「跟隨系統」。
- 切換後 `notifyListeners()` 立即重建 `MaterialApp`，所有頁面同步更新，不需重啟或重新安裝。
- **禁止**在頁面保存語言副本（舊 `localeNotifier`、設定頁 `_selectedLanguageCode`、`SettingsProvider.language` 已移除或不再使用）。

## 2. 新增 UI 文字的流程

1. 選 key（見第 3 節命名規則），寫進批次 JSON：

```json
{
  "busReminderSet": {"zh": "已設定到站提醒：{stop}", "en": "Arrival reminder set: {stop}"},
  "unitMinutes": {
    "zh": "{minutes} 分鐘",
    "en": "{minutes, plural, =1{1 min} other{{minutes} min}}",
    "placeholders": {"minutes": {"type": "int"}}
  },
  "commonRetry": ["重試", "Retry"]
}
```

2. 合併並產生程式碼：

```powershell
python scripts/l10n_merge.py my_batch.json
flutter gen-l10n
```

`l10n_merge.py` 會：同時寫入中英文、自動產生 placeholder metadata（未宣告型別視為 `String`）、檢查中英 placeholder 一致、拒絕「同 key 不同內容」，且只在檔尾附加（不重排既有 key，diff 最小）。

3. 在 Widget 使用：

```dart
Text(context.l10n.busReminderSet(stopName));
```

4. 執行 `flutter test test/l10n`：缺翻譯、空字串、placeholder 不一致、英文殘留中文都會失敗。

### 2.1 不要這樣做

| ❌ 錯誤 | ✅ 正確 |
|---|---|
| `Text('公車路線')` | `Text(context.l10n.xxx)` |
| `isEnglish ? 'Retry' : '重試'` | `context.l10n.commonRetry`（`isEnglishUi` 只用來挑資料欄位） |
| `'$n 分鐘'` 字串拼接 | `l10n.unitMinutes(n)`（含英文複數） |
| `late final labels = [l10n.a, l10n.b];`（State 欄位） | `List<String> get labels => [...]`：late final 會快取第一次的語言 |
| 把翻譯文字存進狀態再比對（例：對話框回傳「上班通勤」） | 狀態存**穩定 ID**（`commute`），顯示時再翻譯 |
| 拿資料值與翻譯文字比較（`trainType != l10n.text_66`） | 與資料值比較（`trainType != '區間快'`） |
| 在 Model / Repository 產生 UI 文字 | Model 回傳代碼／enum，UI 層用 l10n 轉文字（例：`ParkingTypeHelper.getCarParkType(code, l10n)`） |

## 3. Key 命名規則

- 新 key 一律 **lowerCamelCase、功能前綴 + 語意**：`common*`、`unit*`、`settings*`、`onboarding*`、`legal*`、`update*`、`bus*`、`rail*`、`airport*`、`parking*`、`youbike*`、`bikePrediction*`、`weather*`、`traffic*`、`mileage*`、`metro*`、`profile*`、`speedometer*`、`transitAlert*`、`transport*`。
- 共用文字放 `common*` / `unit*`，不要每頁各建一份「重試」「關閉」。
- 既有 `text_1`～`text_9xx`（約 970 個）為舊命名：**保留不改名**（改名會牽動上百個呼叫點，且無功能收益）。修改到相關畫面時，可新增語意 key 取代，並在 PR 中移除不再使用的 `text_N`。

## 4. 統一術語表（Glossary）

| 中文 | English | 備註 |
|---|---|---|
| 台灣通 | Taiwan Pass | 品牌；啟動畫面字標固定顯示「台灣通 + Taiwan Pass」 |
| 公車 / 市區公車 | Bus / City bus | |
| 公路客運 | Intercity bus | |
| 捷運 | Metro | 系統名稱沿用官方英文（Taipei Metro、Kaohsiung Metro） |
| 台鐵 | TRA | 第一次出現可寫 Taiwan Railway |
| 高鐵 | HSR | 正式名稱 Taiwan High Speed Rail（THSR） |
| 航空 / 航班 | Flights / Flight | |
| YouBike | YouBike | 不翻譯 |
| 站牌 | Stop | 公車用 stop |
| 車站 | Station | 鐵路、捷運、YouBike 用 station（不要用 site） |
| 路線 | Route | 捷運「路線」用 line |
| 往 {終點} | To {destination} | |
| 到站提醒 | Arrival reminder | |
| 預估到站 | ETA / Arrival time | |
| 班表 | Timetable | |
| 車次 | Train no. / Train {no} | |
| 收藏 | Saved / Favorites | 收藏路線 = Saved routes、收藏站牌 = Saved stops |
| 轉乘 | Transfer / Change at {station} | |
| 準點 / 延誤 | On time / {n} min late | |
| 交通公告 | Transit alerts | |
| 可借 / 可還 | Bikes available / Open docks | YouBike |
| 跟隨系統 | System default | 主題與語言 |
| 淺色 / 深色 | Light / Dark | |
| 區間車 / 區間快 | Local / Local Express | 台鐵車種 |

英文風格：句子用 sentence case、按鈕與標籤不加句點、錯誤訊息用 “Couldn't …” 自然口吻、避免逐字翻譯（例：「功能開發中」→ “Coming soon”，不是 “Function under development.”）。

## 5. 動態資料（TDX、資料庫）

| 類型 | 規則 | 範例 |
|---|---|---|
| 雙語欄位（`Zh_tw` / `En`） | 英文介面優先 `En`，空值回退中文原文 | `pickLocalized(context, zh: s.name.zhTw, en: s.name.en)`、`pickTdxName(context, stop['StopName'])` |
| 只有中文的資料（天氣描述、部分公告、站名） | 原文顯示，不自行機翻 | CWA 天氣「多雲時晴」 |
| 資料鍵／代碼 | **不可翻譯**，顯示時對應 | 城市 ID `臺中市`、`Taichung`；停車場 CarParkType 代碼 1–6；機場資料原始值 |
| 中文哨兵值 | 模型內保持中文，UI 層轉換 | 停車場 `未命名停車場` → `parkingUnnamed` |
| 城市名稱 | `TaiwanCity.displayName(languageCode)` | 公車頁城市選單 |

## 6. 日期、時間、單位

| 項目 | 規則 |
|---|---|
| 時區 | 交通時間一律以 **台灣時間 UTC+8** 顯示：`TaiwanTime.parseApi(iso)`、`TaiwanTime.from(dt)`。**不要 `toLocal()`**——旅客手機若仍是母國時區會顯示錯誤班次時間。 |
| API 原始時間 | 保留 ISO 字串／`DateTime`（UTC 或 +08:00），不改格式 |
| 班表時間 / 即時預估 | 顯示用 `TransitFormat.time()`（24 小時制 `08:05`，中英文相同） |
| 日期 | `TransitFormat.date()`：中 `2026/11/20（週五）`、英 `Fri, Nov 20, 2026` |
| 距離 | `TransitFormat.distance(context, meters)`：`< 1 km` → `500 m`，其餘 `1.2 km`（公制，中英文相同） |
| 時長 | `TransitFormat.duration()`：`1 小時 5 分` / `1 hr 5 min` |
| 速度 | km/h（速度表可切換 mph） |
| 數字 | `NumberFormat` 依 `context.intlLocale`（`zh_TW` / `en`） |
| 貨幣 | 新台幣，顯示 `NT$`（目前僅票價說明文字使用） |

> 演算法內的時間比較（例：公車 `NextBusTime - now`）仍使用裝置時間；若要支援非台灣時區裝置，需一併改用 `TaiwanTime.now()`，屬於交通演算法調整，未在本批次修改。

## 7. 沒有 BuildContext 的地方

背景鬧鐘（到站提醒）、FCM：

```dart
final l10n = await loadBackgroundL10n();
await notifications.show(id, l10n.busReminderTitle, l10n.busReminderBody(route, stop), details);
```

## 8. 測試

| 測試 | 檔案 |
|---|---|
| ARB 完整性（缺翻譯、空值、placeholder、英文不含中文） | `test/l10n/localization_test.dart` |
| System Language、回退、繁體內建元件、立即切換、重啟保留 | 同上 |
| 參數化／複數、TDX 雙語回退、台灣時區、距離／時長 | 同上 |
| 英文長字串不溢出（320dp、字級 1.3） | 同上；`test/ui/screens_l10n_theme_test.dart`（360dp × 中英 × 深淺） |
| 視覺基準 | `test/goldens/`（更新：`flutter test --update-goldens test/goldens`） |
| 測試用 App 殼 | `test/helpers/test_app.dart`（與正式 App 相同的 delegates、resolver、主題） |

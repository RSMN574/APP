# Android 相容性報告（ANDROID_COMPATIBILITY_REPORT）

- 日期：2026-12-10
- 設定：`applicationId com.rsmn574.app`、minSdk 24（Flutter 預設）、targetSdk 36、compileSdk 36、版本 1.2.1（25）

## 1. 測試裝置

| 裝置 | 類型 | 執行內容 |
|---|---|---|
| Xiaomi MI 9（Android 11，1080×2340，手勢導覽） | 實機 | 整合情境 14／14（debug）、正式資料探針 35／35、**Release APK 安裝與操作**、冷啟動與記憶體量測；前次（第 25 批）橫向目視 |
| 主機虛擬尺寸 | 響應式掃描 | 320×568、360×640＋大字、393×852 瀏海、852×393 橫向、800×1280 平板、851×393 橫向＋狀態列；繁中／英文；0 問題 |
| Android 模擬器 | — | **未執行**：建置機沒有建立任何 AVD，可用記憶體約 3 GB |

規範要求「不同 API Level、不同 DPI、實體裝置及不同尺寸模擬器」：**只有一台 Android 11 實機**，Android 13＋（通知權限）、Android 14／15（edge-to-edge 強制、前景服務類型）沒有實機證據 → 待外部驗證。

## 2. Release 環境（MI 9）

| 項目 | 結果 | 證據 |
|---|---|---|
| Release APK 安裝 | ✅ 91.8 MB，安裝成功 | `build_apk.log` |
| 首次啟動 → 引導頁 → 略過 → 定位權限對話框 | ✅（權限由使用者在手機上按「僅在使用中允許」） | `release_first_launch.png`、`release_after_skip.png` |
| 正式地圖 SDK 載入、OSM 標示、深色地圖 | ✅ | `release_home.png` |
| GPS 判斷縣市 | ✅ 頂部顯示「臺中市」 | 同上 |
| **首頁地圖中心** | ❌ **AUD-14（P1）**：城市已判斷為臺中市，地圖仍停在預設的臺北市信義區；冷啟動重開也一樣。Phase 3 已修，主機回歸測試通過，2026-12-11 Release 實機（首次安裝）確認地圖在臺中 ✅（`phase3_home_map_taichung.png`） | `release_home_cold.png` |
| 「接駁車」分頁在 Release 可見 | ✅ AUD-02 Phase 3 已移除，Release 實機確認（`phase3_bus_no_shuttle.png`） |
| 計程車頁 | ❌ AUD-15：Release 顯示 `--dart-define=UBER_CLIENT_ID` 開發者說明（`phase3_grid_6.png`） | `release_home_later.png` |
| 引導頁文案 | 🟡 引導頁寫「台鐵」，App 其他地方寫「臺鐵」（P3 文案一致性） | `release_first_launch.png` |

## 3. 系統情境

| 項目（§9） | 結果 |
|---|---|
| 瀏海、挖孔、手勢列、狀態列 | ✅ 響應式掃描（含 safe area）；實機手勢列 ✅ |
| 系統字體縮放 | ✅ 主機大字級掃描 |
| 橫向 | ✅ 第 25 批實機修正並驗證 |
| 鍵盤彈出 | ❌ AUD-06（YouBike 搜尋溢位，主機爬蟲） |
| 定位權限拒絕／定位服務關閉 | 🟡 主機情境有拒絕路徑；實機本次選擇「允許」，拒絕流程 ⏳ |
| 通知權限拒絕（Android 13＋） | ⏳ MI 9 為 Android 11，無此對話框 |
| 低記憶體 | ⏳ 未測 |
| 網路中斷 → 恢復 | ✅ 實機情境 `network: offline … recovers` |
| 背景 → 前景 | ✅ 實機情境 5 項 |

## 4. 結論

單一實機上的 Release 主要流程可運作，但發現 AUD-14（首頁地圖不移到使用者所在地）。多版本 Android 與模擬器覆蓋不足，相容性整體標 **NOT_VERIFIED**。

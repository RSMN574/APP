# UI 響應式與 SafeArea 報告

更新：2026-11-24 ｜ 分支：`feature/i18n-design-system`（未 commit）

## 1. 方法

以 `test/responsive/responsive_sweep_test.dart` 自動掃描。頁面清單沿用互動爬蟲的 36 個起點（`kCrawlStarts`，不含診斷頁和離線／錯誤情境）。每個頁面都在下列 5 種裝置設定下開啟：

| 設定 | 邏輯尺寸 | 系統安全區（上／下／左／右） | 系統字級 |
|---|---|---|---|
| small | 320 × 568 | 20 / 0 / 0 / 0 | 1.0 |
| large_text | 360 × 640 | 24 / 48（三鍵導覽列） | **2.0** |
| notch | 393 × 852 | 59 / 34（瀏海、手勢列） | 1.3 |
| landscape | 852 × 393 | 0 / 21 / 59 / 59（左右挖孔） | 1.0 |
| tablet | 800 × 1280 | 24 / 24 | 1.0 |

偵測項目：
1. **版面溢出**：攔截 `RenderFlex overflowed` 等 FlutterError，並記錄造成錯誤的原始碼位置。
2. **安全區遮擋**：可點元件（按鈕、InkWell、FAB、開關）的中心落在狀態列、手勢列、導覽列或挖孔範圍內。
   以下情況**不算**遮擋：
   - 中心已在畫面外；
   - 元件在同方向還能往後捲、可以捲離遮擋區的清單中（`PageView` 換頁不算捲離）。

結果輸出到 `test/reports/responsive/responsive.json`。測試約 30 秒，已納入預設的 `flutter test`。

**為什麼左右安全區是真實問題**：`targetSdk = 36`，App 沒有鎖定直向，Android 15 起會強制 edge-to-edge，所以橫向時內容確實會延伸到挖孔下方。

## 2. 結果

| 指標 | 修正前 | 修正後 |
|---|---|---|
| 掃描案例（36 頁 × 5 設定） | 180 | 180 |
| 失敗案例 | 35 | **0** |
| 版面溢出（不同位置） | 35 次（14 處） | **0** |
| 安全區遮擋（初版判斷，含誤報） | 38 | — |
| 安全區遮擋（精修判斷後） | 9（4 頁，皆為橫向右側挖孔） | **0** |

## 3. 修正清單

| 位置 | 問題 | 修正 |
|---|---|---|
| `bus_page.dart` 城市列、`metro_header.dart` 系統列 | 標籤＋`Spacer`＋固定寬度選單，在 320 寬或 2 倍字級下溢出 15–49px | 標籤改為 `Expanded` 單行省略；選單改成最大寬度限制 |
| `core/widgets/tab.dart`（附近頁、個人頁分頁）、`intercity_bus_page.dart` | 固定 76 高的分頁卡，大字級時溢出 2–3px | 內容放進 `FittedBox(scaleDown)`，空間不足時等比縮小 |
| `taiwan_cities_page.dart` | 固定比例卡片在大字級下溢出；平板與橫向固定 2 欄，卡片過大 | 文字區等比縮小；改用 `SliverGridDelegateWithMaxCrossAxisExtent(220)`，依寬度自動決定欄數 |
| `commute_page.dart`、`notification_page.dart`、`parking_page.dart`、`ev_station_page.dart`（2 處）、`bus_page.dart` 收藏空狀態 | 置中的空狀態在橫向、小螢幕或底部面板內高度不足，溢出 29–190px | 改為 `SingleChildScrollView` |
| `airport_page.dart` 錯誤狀態 | 大字級溢出 48px；**畫面上顯示原始錯誤 `provider.error`** | 改為可捲動，只顯示在地化訊息，不再顯示原始錯誤 |
| `ev_station_page.dart` 底部面板 | 橫向時 30% 高度裝不下拖曳條與搜尋框 | 最小高度改為 `150 / 螢幕高度`（限 0.3–0.6） |
| `speedometer_page.dart` | 標題、超速警示、數字顯示是固定字級的 Row／Column，溢出 62–580px | 三處放進 `FittedBox(scaleDown)` |
| 全 App（`MaterialApp.builder`） | 橫向時，首頁地圖按鈕、附近頁定位、城際公車動作、捷運地圖縮放被右側挖孔遮住 | 新增 `HorizontalSafeArea`：只保留左右安全區，以 `surface` 填色。直向時不影響，上下的 edge-to-edge 外觀不變 |

## 4. 尚未處理

| 項目 | 說明 |
|---|---|
| 充電站頁執行期錯誤 | 每種設定都會出現 `Looking up a deactivated widget's ancestor` 和 `setState() called during build`，和尺寸無關。已在 QA 清單 B10，留到錯誤處理階段 |
| 台鐵時刻頁 | `type 'Null' is not a subtype of type 'List<dynamic>'`（`train_schedule_page.dart` 的 `DraggableScrollableSheet` 內），和尺寸無關，留到錯誤處理階段 |
| 系統字級 > 2.0 | 未掃描（Android 14 起最大字級可以超過 2.0）；App 沒有全域限制字級 |
| 實機 | 本階段只在主機上模擬，**沒有在實機上逐頁確認**，包括 MI 9 直向和其他橫向挖孔機型 |
| 摺疊機、多視窗 | 未測 |
| 安全區判斷的限制 | 只檢查可點元件的中心點；文字或圖片被遮住不在偵測範圍 |

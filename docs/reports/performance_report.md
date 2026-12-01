# 效能報告

更新：2026-11-24 ｜ 分支：`feature/i18n-design-system`（未 commit）

## 1. 量測方法

| 項目 | 內容 |
|---|---|
| 裝置 | Xiaomi MI 9（`f4d57688`），螢幕解鎖、插 USB 常亮（量測後已還原） |
| 建置 | `flutter build apk --profile --target-platform android-arm64 --dart-define-from-file=dart_defines.json`（正式後端與 TDX） |
| 冷啟動 | 每次先 `am force-stop`；`am start -W` 取得 Android `TotalTime`；啟動 10 秒後讀 logcat 的 `[startup]` 標記與 `dumpsys meminfo` 的 TOTAL PSS。每個版本裝好後先暖機啟動 1 次（不計），再量 5 次 |
| 時間標記 | `StartupMetrics`，以 Dart `main()` 為 0：`first_frame`（Splash 首幀）、`home_visible`、`home_interactive`（首頁＋啟動城市偵測完成），以及各啟動工作的耗時 |
| 比較方式 | **同一輪內**依序量基準版與新版，取中位數；不同輪之間不直接比較（見第 3 節） |
| 原始資料 | `docs/reports/perf_raw/startup_*.txt` |
| 腳本 | `.tmp_work/measure_startup.sh`（暫存，未納入版本控制） |

## 2. 基準（第 1 輪，5 次）

| 指標 | 中位數 | 範圍 |
|---|---|---|
| Android TotalTime | 1,366 ms | 1,360–1,401 |
| first_frame | 151 ms | 143–163 |
| └ firebase_init（關鍵路徑） | 104 ms | 96–116 |
| └ app_check（關鍵路徑） | 32 ms | 32–32 |
| home_visible | 1,378 ms | 1,361–1,392 |
| home_interactive | 2,603 ms | 2,557–2,641 |
| 記憶體 TOTAL PSS | 691 MB | 688–695 |
| APK（profile、arm64，內容大小） | 壓縮後 66.9 MB／解壓縮後 91.2 MB | — |

分析：
- **首幀前**的工作幾乎全是 Firebase 初始化（約 104 ms）加上 App Check 啟用（固定 32 ms，約佔 21%）。
- **首幀 → 首頁可見**約 1.2 秒，主要是 Splash 的**刻意設計**（最短顯示 1,150 ms、入場動畫 900 ms），不屬於效能問題，未變更。
- **首頁可見 → 可互動**約 1.2 秒，是啟動時的 GPS 城市偵測。這段遵循城市選擇策略（快取定位需要確認），為了正確性未變更。
- **記憶體**：Graphics 約 377 MB（GL mtrack 254 MB、EGL 109 MB）最大，Native 56 MB、Java 27 MB。資源圖檔總共只有 140 KB（2 張 PNG、27 個 SVG），可以排除大圖解碼。推測來自 Google Maps 與 Flutter 繪製表面，但**未用 DevTools 驗證**，因此沒有據此修改程式。

## 3. 優化：App Check 移出關鍵路徑

### 版本 A：首幀後立即並行啟用（已放棄）

| 指標（中位數） | 第 1 輪 基準 → A | 第 2 輪 基準 → A |
|---|---|---|
| first_frame | 151 → 135（−10.6%） | 162 → 126（−22.2%） |
| home_visible | 1,378 → 1,349（−2.1%） | 1,372 → 1,348（−1.7%） |
| TotalTime | 1,366 → 1,536（+12.4%）※ | 1,571 → 1,543（−1.8%） |
| home_interactive | 2,603 → 2,946（**+13.2%**） | 2,654 → 2,754（**+3.8%**），A 有 4.2–4.7 秒的離群值 |
| app_check 本身 | 32 → 170 ms | 32 → 178 ms |

※ 第 1 輪先量基準版、後量 A，期間手機整體變慢：**第 2 輪的基準版 TotalTime 本身就從 1,366 升到 1,571 ms**。所以第 1 輪 TotalTime 的增加不能歸因於這次修改，這也是只在同一輪內比較的原因。

結論：A 讓首幀變快，但 App Check 改在首幀後與城市偵測同時執行，互相爭搶 CPU，本身從 32 ms 拉長到約 170 ms，**首頁可互動在兩輪中都變慢**。因此不採用 A。

### 版本 B：首頁可互動後才啟用（最多等 5 秒，採用）

`StartupMetrics.homeInteractive` 在 `home_interactive` 完成；App Check 等它（或 5 秒逾時）才啟用。Remote Config 和 FCM 再等 App Check 完成。Firestore 與 Storage 只在使用者操作後才存取。

| 指標（第 3 輪中位數，各 5 次） | 基準 | 版本 B | 差異 |
|---|---|---|---|
| first_frame | 161 ms [142–174] | 129 ms [121–139] | **−32 ms（−19.9%）** |
| home_visible | 1,381 [1,366–1,396] | 1,344 [1,335–1,353] | −37 ms（−2.7%） |
| Android TotalTime | 1,574 [1,530–1,581] | 1,545 [1,490–1,559] | −29 ms（−1.8%） |
| home_interactive | 2,666 [2,502–2,764] | 2,725 [2,591–3,181] | +59 ms（+2.2%），範圍大幅重疊，**n=5 無法判定差異** |
| app_check 本身 | 32（關鍵路徑上） | 15（不再爭搶 CPU） | — |
| TOTAL PSS | 682 MB | 687 MB | +0.8%（雜訊範圍內） |

結論：首幀穩定縮短約 32 ms（約 20%），首頁可見也縮短約 37 ms；首頁可互動沒有可證實的變化。代價是 Remote Config 和 FCM 權限請求延後約 2.6 秒開始，兩者都不影響首頁使用。

## 4. 其他已量測項目（主機測試）

| 項目 | 結果 | 證據 |
|---|---|---|
| 捷運車站目錄（NearStation 與捷運頁共用） | 同時兩次載入加上之後一次載入，只送出 **1** 次請求（記憶體快取 10 分鐘＋請求合併） | `test/features/nearby_stations/nearby_metro_test.dart`（catalog sharing） |
| 響應式掃描（180 個頁面與設定組合） | 約 30 秒完成，可放在每次 `flutter test` | `test/responsive/responsive_sweep_test.dart` |

## 5. 未驗證或未處理

| 項目 | 狀態 |
|---|---|
| 捲動與動畫的掉幀（jank） | **未量測**。Flutter 不經過 HWUI，需要 DevTools timeline 或 `integration_test` 的 `traceAction` |
| 記憶體 377 MB Graphics 的組成 | **未驗證**，需要 DevTools memory 和 Maps 開關的對照實驗 |
| release 版 APK 大小 | **未量測**（本次只建 profile）。`--analyze-size` 待建置機記憶體允許時再跑 |
| `home_interactive` 是否真的不受影響 | n=5 範圍重疊，需要更多次數（例如 n≥20）才能下結論 |
| 其他機型 | 只量了 MI 9 |
| APK 檔案大小差異 | 優化版 `.apk` 檔案比基準版大 15.8 MB，但兩者內容（各檔案大小）完全相同，差額等於 `libapp.so`，研判是 Gradle 增量打包留下的空間，不是 App 實際變大 |

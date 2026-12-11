# 上架前檢查（Release Gate）證據 — 2026-12-08（第二十九批）

| 檔案 | 內容 |
|---|---|
| `report_online.md` | `qa_check.ps1 -Online`：靜態、Design System 閘門、analyze、主機測試、SDK 測試、線上探測 |
| `report_online_build.md` | `qa_check.ps1 -Online -Build`：再加 release AAB／APK、R8 mapping、合併後權限 |
| `merged_permissions.txt` | release 建置合併後的 Manifest 權限（對照 Play 資料安全表單） |
| `bus_city_routes.md` | 公車 22 縣市：後端路線 vs TDX RouteID 比對 |

## 設計系統來源

使用者提供的 artifact「台灣通 Design System」（v2.1，由本 repo `lib/design_system/` 擷取）。
Token 數值與 `AppColors`／`AppSpacing`／`AppRadius`／`AppTypography` 逐項比對一致；
本批套用其「已知問題」（品牌底色頂部列返回鍵）與「檢查清單」（以 `scripts/design_system_gate.py` 自動化）。
「提案部件 v3」27 個元件 Flutter 尚未實作，列為後續工作。

## 待外部驗證

- 實機（MI 9）：台灣通地圖 WebView 畫面、手勢、深色模式、OSM 標示、多個地圖頁同時存活的記憶體。
- Play Console：`SCHEDULE_EXACT_ALARM`、`FOREGROUND_SERVICE_LOCATION` 申報；資料安全表單；隱私權政策。
- Google Cloud Console：停用已出現在 git 歷史中的舊 Maps API 金鑰。

# 城市打卡與成就系統（第三十四批）證據

## 行政區判定方案評估

| 方案 | 優點 | 缺點 | 結論 |
|---|---|---|---|
| TDX 進階 `GeoLocating/District`（經後端代理 `/api/tdx/advanced/...`，TTL 規則 `geo`） | 官方界線、城市偵測已在使用、後端快取與請求合併、App 體積不變 | 需要網路 | **採用**，App 端再加約 100 m 格子快取與同時請求合併 |
| 離線鄉鎮界線（368 個多邊形） | 離線可用 | 簡化後仍數 MB、需自行處理點在多邊形內與界線更新 | 不採用 |

「走遍某縣市」需要各縣市的鄉鎮總數：`lib/features/footprint/data/model/taiwan_towns.dart` 內建 368 個鄉鎮市區名稱（只用於計數與「尚未到訪」清單，不參與座標判斷）。

## GeoLocating 實際回應（2026-12-09 經後端代理實測，未記錄服務網址）

```json
[{"City":"Taipei","CityName":"臺北市","TownCode":"63000020","TownName":"信義區"}]
[{"City":"PenghuCounty","CityName":"澎湖縣","TownCode":"10016010","TownName":"馬公市"}]
[{"City":"KinmenCounty","CityName":"金門縣","TownCode":"09020010","TownName":"金城鎮"}]
[{"City":"LienchiangCounty","CityName":"連江縣","TownCode":"09007010","TownName":"南竿鄉"}]
```

抽查鄉鎮名稱與內建清單一致：霧臺鄉、三地門鄉、那瑪夏區、頭份市、臺西鄉、信義鄉（南投）。

發現：原 `TdxDistrictLookupService` 讀 `District` 欄位，正式回應沒有這個欄位（是 `TownName`），所以 `DistrictInfo.district` 一直是空字串；縣市判斷不受影響。本批改為優先讀 `TownName`／`TownCode`／`CityName`，舊欄位仍相容。

## 測試

- `unit_widget_tests.txt`：`test/features/footprint/`（成就規則、打卡去重、合併、清除、真實 SQLite 讀寫、限頻／權限／背景、頁面與解鎖提示）＋ `test/core/location/district_lookup_test.dart`（解析、格子快取、同時請求合併）。

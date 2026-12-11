# 台灣通上架前檢查 20261208-164331

- 參數：Online=True Build=True Device=
- 結果：**1 FAIL**、0 WARN、7 待外部驗證

| 項目 | 結果 | 秒 | 說明 |
|---|---|---|---|
| env.flutter | PASS | 0 | Flutter 3.38.5 • channel stable • https://github.com/flutter/flutter.git |
| env.disk | PASS | 0 | C: 可用 48.9 GB |
| l10n.arbParity | PASS | 0 | zh／en 各 1742 個 key |
| pub_get | PASS | 3 |  |
| pub_get.map_sdk | PASS | 2 |  |
| release_audit | PASS | 11 |  |
| audit: 權限 SCHEDULE_EXACT_ALARM | MANUAL | 0 | 精確鬧鐘：Play 只允許鬧鐘／計時器／行事曆為核心功能的 App，需在 Console 申報；不符資格就改用非精確排程 |
| audit: 權限 FOREGROUND_SERVICE_LOCATION | MANUAL | 0 | 定位前景服務：需在 Play Console 申報用途並附影片 |
| audit: 權限 CAMERA | MANUAL | 0 | 相機：隱私權政策需說明用途（掃描 QR Code） |
| design_system_gate | PASS | 1 |  |
| format | PASS | 1 | 47 個變更檔 |
| analyze | PASS | 26 | 0 error；warning 63（基準 63） |
| test.host | PASS | 121 | 01:54 +828: All tests passed! |
| test.coverage | PASS | 0 | 行覆蓋率 53.5%（18750/35047） |
| test.map_sdk | PASS | 5 |  |
| device | SKIP | 0 | 未指定 -Device（實機項目待外部驗證） |
| build.appbundle | FAIL | 383 | exit 1，見 build.appbundle.log |
| build.apk | PASS | 178 |  |
| store.data_safety | MANUAL | 0 | Play 資料安全表單：定位、相機、裝置 ID（Firebase）、當機記錄 |
| store.privacy_policy | MANUAL | 0 | 隱私權政策網址可開啟，內容涵蓋定位、相機、推播、Firebase |
| store.firebase | MANUAL | 0 | Firebase Console：App Check 強制、Crashlytics、Remote Config 正式值 |
| store.osm_attribution | MANUAL | 0 | 地圖右下角「© OpenStreetMap contributors」顯示且可開啟（ODbL 授權要求） |

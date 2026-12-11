# 臺灣通（Taiwan Transit）

![Version](https://img.shields.io/badge/version-1.3.0-1677FF)
![Flutter](https://img.shields.io/badge/Flutter-3.38-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.10-0175C2?logo=dart&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-339933?logo=nodedotjs&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android-green)

**臺灣通** 是一款整合臺灣公共運輸資訊的 Android App：公車、捷運、臺鐵、高鐵、航空、YouBike、停車、路況、充電站與天氣，用一個 App 查詢。

<p align="center">
  <img src="docs/images/readme/onboarding_1.webp" width="200" alt="導覽頁：首頁交通入口與鐵路發車" />
  <img src="docs/images/readme/onboarding_2.webp" width="200" alt="導覽頁：公車即時到站與 YouBike" />
  <img src="docs/images/readme/onboarding_3.webp" width="200" alt="導覽頁：路線規劃結果" />
  <img src="docs/images/readme/onboarding_4.webp" width="200" alt="導覽頁：收藏的路線" />
</p>

## 下載

到 [GitHub Releases](https://github.com/RSMN574/APP/releases/latest) 下載最新的 APK（一般手機選 `app-arm64-v8a-release.apk`）。
App 內「設定 → 檢查更新」會比對 GitHub 上的最新正式版。

- 最新版本：**1.3.0**（更新內容見 [CHANGELOG](CHANGELOG.md)）
- 系統需求：Android；介面支援繁體中文與英文、深色與淺色模式

## 功能

| 類別 | 內容 |
|---|---|
| 公車 | 22 縣市路線、站牌與即時到站；公路客運、台灣好行；上車／下車提醒 |
| 捷運 | 路網圖、車站資訊、路線規劃與轉乘 |
| 臺鐵／高鐵 | 車次、起訖站與車站時刻；票價；車站周邊轉乘建議 |
| 航空、船運 | 機場航班；渡輪航線、港口與航運公告 |
| YouBike | 站點即時車位、自行車道地圖 |
| 附近 | 跨公車、捷運、鐵路的「最快能搭上」 |
| 停車、充電 | 路外與路邊停車即時空位、充電站即時空槍 |
| 路況、天氣 | 高速公路與市區道路事件、通阻資訊、天氣 |
| 個人化 | 收藏路線與站牌、桌面小工具、城市打卡與成就、里程紀錄 |

<p align="center">
  <img src="docs/images/readme/metro_map.webp" width="240" alt="捷運路網圖" />
  <img src="docs/images/readme/thsr_fare.webp" width="240" alt="高鐵台北到台中的時刻與票價" />
</p>

實際可用的功能依各縣市的公開資料而定。

## 隱私

- 第一次開啟時的導覽頁，以及「設定 → 隱私權政策」，可以閱讀完整的隱私權政策與服務條款。
- 使用統計（Firebase Analytics）可以在設定中關閉；不傳送搜尋文字、座標或帳號資訊。
- 定位用於地圖上的目前位置、附近站點、路線規劃與到站／下車提醒。

## 版本說明

- **穩定版（Stable）**：經過測試與問題修正後發布，適合一般使用者。GitHub Release 的名稱就是版本號（例如 `1.3.0`）。
- **測試版（Beta）**：新功能測試用，標示為 Pre-release，功能可能變動或有尚未修正的問題。

## 問題回報

歡迎透過 [GitHub Issues](https://github.com/RSMN574/APP/issues) 回報問題或提出建議，請盡量提供：

- App 版本（設定頁可查看）
- 裝置型號與 Android 版本
- 操作步驟與錯誤訊息
- 截圖（請先遮蔽個人資訊，例如定位、帳號）

請勿在 Issues 公開 API 金鑰、存取權杖或其他敏感資訊。

## 開發

```bash
flutter pub get
flutter run --dart-define-from-file=dart_defines.json
flutter analyze
flutter test
```

- 工具鏈：Flutter 3.38.5／Dart 3.10.4，Android targetSdk 36。
- `dart_defines.json`（後端網址與金鑰）不在版本庫中；需要的話請聯繫專案作者。
- 交通資料來自 [TDX 運輸資料流通服務](https://tdx.transportdata.tw/)，經台灣通後端代理與快取；App 不直接連資料庫。
- 分支、Commit 與發布規範見 [GIT_CONVENTION.md](GIT_CONVENTION.md)。

## 參與開發與聯絡

歡迎有興趣的開發者參與，一起改善架構、開發新功能或整合更多交通資訊。若需要 API 或相關設定，請先透過 [GitHub Issues](https://github.com/RSMN574/APP/issues) 聯繫專案作者，說明用途與使用需求。

- **GitHub：** [RSMN574](https://github.com/RSMN574)

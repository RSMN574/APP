# 公車縣市擴充：後端路線 vs TDX（2026-12-08 實測）

後端 `GET /api/bus?city=` 與 TDX `Bus/Route/City/{City}`（經 `/api/tdx` 代理）逐縣市比對 RouteID。

| 縣市 | 後端路線數 | TDX 路線數 | 後端 RouteID ⊆ TDX |
|---|---|---|---|
| ChanghuaCounty | 17 | 17 | 一致 |
| Chiayi | 11 | 11 | 一致 |
| ChiayiCounty | 41 | 41 | 一致 |
| Hsinchu | 29 | 29 | 一致 |
| HsinchuCounty | 55 | 57 | 一致 |
| HualienCounty | 9 | 9 | 一致 |
| Keelung | 116 | 116 | 一致 |
| KinmenCounty | 126 | 126 | 一致 |
| LienchiangCounty | 68 | 68 | 一致 |
| MiaoliCounty | 1 | 1 | 一致 |
| NantouCounty | 15 | 15 | 一致 |
| PenghuCounty | 21 | 21 | 一致 |
| PingtungCounty | 124 | 124 | 一致 |
| TaitungCounty | 4 | 4 | 一致 |
| Taoyuan | 456 | 0 | - |
| YilanCounty | 75 | 75 | 一致 |
| YunlinCounty | 16 | 16 | 一致 |

- RouteID 全為字串且保留前導 0 → 移除 `bus_page.dart` 的 `padLeft(4)`。
- 新竹縣後端 55／TDX 57：後端同步落後 2 條（後端排程問題，App 不受影響）。
- `DailyStopTimeTable` 只有臺中、桃園、高雄支援；其他縣市由既有 `BusScheduleUnsupportedCityException` 顯示「此縣市不提供時刻表」。

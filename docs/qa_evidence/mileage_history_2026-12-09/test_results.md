# 測試結果（2026-12-09）

| 項目 | 結果 |
|---|---|
| `flutter test test/features/mileage/` | 40 項全部通過（store 5、filter／模型 8、repository＋provider 11、歷史頁 9、里程頁 7） |
| `flutter test test/features test/audit` | 349 項全部通過（含 `startup_requests_test`：延遲建立未增加啟動請求、`data_error_propagation_test`） |
| `flutter test`（全部主機測試） | 1236 通過／1 失敗。失敗項為 `test/design_system/adoption_batch31_test.dart`「FavoriteStationButton uses AppFavoriteButton with station copy」：測試結束後提示列計時器呼叫已卸載的 `ScaffoldMessenger`（`favorite_station_button.dart`、`adoption_batch31_test.dart` 為另一個 session 進行中的檔案），與本批無關 |
| `flutter analyze`（本批檔案：mileage、profile、main.dart、測試、crawl_suite） | 0 error／0 warning（38 項既有 info） |
| `flutter analyze`（全專案） | 1 error 在 `ev_station_page.dart`（另一個 session 進行中，`showAppSnackBar` 未 import），本批無新增 warning |
| `python scripts/design_system_gate.py` | PASS（未更新基準） |
| `dart format` | 本批新檔與 `mileage_page.dart`、mileage 測試已格式化；`main.dart`、`info_pages.dart`、`crawl_suite.dart` 同時有其他 session 的修改，未整檔 format（本批改動段落本身符合格式） |
| `tool/interactive_scanner` | 336 檔、1142 筆 |

完整紀錄：`D:\tt_mileage_1209\full.log`、`features_audit.log`（D 槽暫存，未放入 repo）。

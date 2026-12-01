# 熱更新（Shorebird code push）

不重新安裝 APK，直接把 **Dart 程式碼**的修補推送到已安裝的 App。

## 1. App 端行為（已實作）

| 項目 | 說明 |
|---|---|
| 套件 | `shorebird_code_push ^2.0.7` |
| 抽象層 | `lib/core/update/code_push_updater.dart`：release 版用 `ShorebirdCodePushUpdater`，debug／測試用 `UnavailableCodePushUpdater`（不碰 FFI、不印警告） |
| 控制器 | `lib/core/update/code_push_controller.dart`（`ProviderSetup` 註冊，`lazy: false`）：首頁可互動後檢查一次；回前景且在背景 ≥ 30 分鐘時再查；自動檢查至少間隔 1 小時；有修補就背景下載 |
| 提示 | `CodePushRestartPrompt`（`MaterialApp.builder`）：下載完成後顯示 SnackBar「重新啟動」；關閉後本次啟動不再出現 |
| 設定頁 | 「版本更新」區塊：顯示目前修補編號；按「檢查更新」時同時強制檢查熱更新；有待套用修補時顯示「重新啟動」按鈕 |
| 重新啟動 | `MainActivity.kt` 的 `com.rsmn574.app/app_restart` 通道：重新開啟主畫面後結束程序（修補只在新程序載入；`SystemNavigator.pop()` 不一定會結束程序） |
| 失敗 | 不拋出、不阻塞；以 `AppErrorHandler.recordNonFatal(feature: 'code_push')` 記錄，下次再試 |

一般 `flutter run`／`flutter build` 的 APK 沒有 Shorebird 引擎，`isSupported == false`，不發出任何請求。

## 2. 首次設定（需專案擁有者操作，**待外部驗證**）

```powershell
# 1. 安裝 CLI（官方安裝說明：https://docs.shorebird.dev/getting-started/）
# 2. 登入（瀏覽器 OAuth）
shorebird login
# 3. 在專案根目錄初始化：產生 shorebird.yaml（含 app_id，非機密，可 commit）
shorebird init
# 4. 確認 Shorebird 支援目前的 Flutter 版本（CI 固定 3.38.5）
shorebird flutter versions list
```

`shorebird init` 會修改 `pubspec.yaml` 的 `assets`（加入 `shorebird.yaml`），請確認沒有動到其他設定，並在執行前後比對 `app_zh.arb`／`app_en.arb` key 數（見 CLAUDE.md 的 l10n 規則）。

建議在 `shorebird.yaml` 設 `auto_update: false`，讓 App 內的 `CodePushController` 統一控制檢查時機（不設也可運作：引擎會在啟動時自行下載，控制器之後讀到 `restartRequired` 就提示）。

## 3. 發佈流程

```powershell
# 正式版（取代 flutter build appbundle；產物上傳 Play 或 GitHub Releases 照舊）
shorebird release android --flutter-version=3.38.5 -- --dart-define-from-file=dart_defines.json

# 修補：針對已發佈的版本號推送 Dart 變更
shorebird patch android --release-version=<versionName+buildNumber> -- --dart-define-from-file=dart_defines.json

# 先推到測試軌道（App 預設只看 stable）
shorebird patch android --track=staging ...
```

- **只有用 `shorebird release` 建置的安裝檔**才能收到修補；既有使用者需先安裝一次新版。
- `--dart-define-from-file` 必須與 release 時相同，否則常數不同會讓修補行為不一致。
- CI 若要自動發佈：在 GitHub Secrets 設 `SHOREBIRD_TOKEN`（`shorebird login:ci` 產生），不可寫進 repo。

## 4. 限制

- 只能修補 Dart 程式碼。以下變更必須發新版 APK：Kotlin／`AndroidManifest.xml`、原生外掛版本、`pubspec.yaml` 依賴、權限、`google-services.json`、資產檔（圖片、字型）。
- Google Play 政策允許以直譯方式更新 Dart 程式碼，但修補內容仍須符合原先審核的功能範圍，不可用來改變 App 主要用途。

## 5. 驗證狀態

| 項目 | 狀態 |
|---|---|
| 主機單元／元件測試 `test/core/update/code_push_controller_test.dart` | ✅ 13/13 |
| `shorebird init`／`release`／`patch` 實際流程 | ⏳ 待外部驗證（需 Shorebird 帳號） |
| 實機下載修補與重新啟動 | ⏳ 待外部驗證（需以 `shorebird release` 建置的 APK） |

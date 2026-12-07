# 台灣通互動元件盤點報告

> 由 `dart run tool/interactive_scanner/bin/scan.dart` 自動產生（2026-12-02T19:59:58.116855）。
> 測試狀態由 `dart run tool/interactive_scanner/bin/merge_results.dart` 依自動化測試結果回填。

## 摘要

| 項目 | 數量 |
|---|---|
| 掃描檔案（lib/，排除產生檔） | 295 |
| 互動元件項目總數 | 994 |
| 事件回呼（callback） | 403 |
| 內建互動（輸入／捲動／選單…） | 168 |
| 彈出視窗／提示（popup） | 133 |
| 共用元件實例（usage） | 245 |
| 待人工確認 | 43 |

### 依操作類型

| 操作 | 數量 |
|---|---|
| 點擊 | 350 |
| 共用元件實例 | 187 |
| 捲動 | 106 |
| 顯示提示 | 75 |
| 彈出視窗 | 58 |
| 頁面內嵌（實例） | 58 |
| 輸入 | 25 |
| 選擇 | 25 |
| 開啟選單 | 19 |
| 左右滑動切頁 | 16 |
| 下拉刷新 | 14 |
| 切換 | 9 |
| 拖曳面板 | 7 |
| 地圖載入 | 6 |
| 分頁切換 | 5 |
| 點擊地圖 Marker | 4 |
| 滑桿 | 4 |
| 地圖縮放／拖曳 | 3 |
| 鍵盤送出 | 3 |
| 確認 | 3 |
| 展開／收合 | 3 |
| 長按提示 | 2 |
| 取消 | 2 |
| 縮放／拖曳 | 2 |
| 滑動刪除 | 2 |
| 長按 | 2 |
| 相機掃描 | 1 |
| 拖曳 | 1 |
| 水平滑動 | 1 |
| 底部導航切換 | 1 |

## 明細（依 Feature 分組）

### airport（21）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `airport.airport_page.L222C17.AppCustomBar.usage` | airport | Plane | AppCustomBar |  | 共用元件實例 | `(實例)` | 在 Plane 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `airport.airport_page.L262C30.DropdownButton.inherent` | airport | Plane | DropdownButton | Icon(arrow_drop_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `airport.airport_page.L262C30.DropdownButton.onChanged` | airport | Plane | DropdownButton | Icon(arrow_drop_down_rounded) | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `airport.airport_page.L466C14.ListView.inherent` | airport | Plane | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `airport.airport_page.L480C14.GestureDetector.onTap` | airport | Plane | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `airport.airport_page.L546C12.PageView.inherent` | airport | Plane | PageView | (未命名 PageView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `airport.airport_page.L584C14.AppErrorView.usage` | airport | Plane | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 Plane 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `airport.airport_page.L598C12.SingleChildScrollView.inherent` | airport | Plane | SingleChildScrollView | {name}概況 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `airport.airport_page.L1097C14.InkWell.onTap` | airport | Plane | InkWell | Icon(phone_rounded) | 點擊 | `onTap` | 待人工確認：=> openExternalLink(context, Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'… ⚠️ | 未測試 |
| `airport.airport_page.L1178C12.FlightDashboard.usage` | airport | Plane | FlightDashboard | (未命名 FlightDashboard) | 共用元件實例 | `(實例)` | 在 Plane 中使用 FlightDashboard；其內部互動元件（見 lib/features/airport/data/pages/airport_page.dart）在此頁面情境可正常運作 | 未測試 |
| `airport.airport_page.L1182C12.SingleChildScrollView.inherent` | airport | Plane | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `airport.airport_page.L1242C26.TextField.inherent` | airport | Plane | TextField | 輸入航班號碼，例如：CI123 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `airport.airport_page.L1242C26.TextField.onSubmitted` | airport | Plane | TextField | 輸入航班號碼，例如：CI123 | 鍵盤送出 | `onSubmitted` | 載入／查詢資料 | 未測試 |
| `airport.airport_page.L1279C26.InkWell.onTap` | airport | Plane | InkWell | 查詢 | 點擊 | `onTap` | 載入／查詢資料 | 未測試 |
| `airport.airport_page.L1343C43.SnackBar.showSnackBar` | airport | Plane | SnackBar | 已自動格式化：{flightNumber} | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「已自動格式化：{flightNumber}」 | 未測試 |
| `airport.airport_page.L1371C20.FlightInfoCard.usage` | airport | Plane | FlightInfoCard | (未命名 FlightInfoCard) | 共用元件實例 | `(實例)` | 在 Plane 中使用 FlightInfoCard；其內部互動元件（見 lib/features/airport/data/pages/airport_page.dart）在此頁面情境可正常運作 | 未測試 |
| `airport.airport_page.L1593C18.ListView.inherent` | airport | FlightDashboard | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `airport.airport_page.L1636C11.IconButton.onPressed` | airport | FlightDashboard | IconButton | Icon(chevron_left) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `airport.airport_page.L1657C11.IconButton.onPressed` | airport | FlightDashboard | IconButton | Icon(chevron_right) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `airport.airport_page.L2196C14.InkWell.onTap` | airport | FlightInfoCard | InkWell | 出發 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `airport.airport_page.L2286C30.SingleChildScrollView.inherent` | airport | FlightInfoCard | SingleChildScrollView | 登機門 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |

### app（20）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `app.main.L320C36.BusStopInfo.usage` | app | ProviderSetup | BusStopInfo | {link.stopName} | 頁面內嵌（實例） | `(實例)` | 於 ProviderSetup 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L323C22.StationPage.usage` | app | ProviderSetup | StationPage | (未命名 StationPage) | 頁面內嵌（實例） | `(實例)` | 於 ProviderSetup 內嵌 StationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L332C39.HsrStationPage.usage` | app | ProviderSetup | HsrStationPage | (未命名 HsrStationPage) | 頁面內嵌（實例） | `(實例)` | 於 ProviderSetup 內嵌 HsrStationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L413C16.ProviderSetup.usage` | app | (top-level) | ProviderSetup | {appProvider} | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 ProviderSetup；其內部互動元件（見 lib/main.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L418C18.NavigationBarApp.usage` | app | (top-level) | NavigationBarApp | (未命名 NavigationBarApp) | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 NavigationBarApp；其內部互動元件（見 lib/main.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L496C12.GestureDetector.onTap` | app | NavigationBarApp | GestureDetector | 台灣通 | 點擊 | `onTap` | 收起鍵盤 | 未測試 |
| `app.main.L518C40.CodePushRestartPrompt.usage` | app | NavigationBarApp | CodePushRestartPrompt | (未命名 CodePushRestartPrompt) | 共用元件實例 | `(實例)` | 在 NavigationBarApp 中使用 CodePushRestartPrompt；其內部互動元件（見 lib/core/update/code_push_restart_prompt.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L574C23.StartupGate.usage` | app | NavigationBarApp | StartupGate | (未命名 StartupGate) | 共用元件實例 | `(實例)` | 在 NavigationBarApp 中使用 StartupGate；其內部互動元件（見 lib/features/startup/data/pages/startup_gate.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L574C41.TaiwanPass.usage` | app | NavigationBarApp | TaiwanPass | (未命名 TaiwanPass) | 頁面內嵌（實例） | `(實例)` | 於 NavigationBarApp 內嵌 TaiwanPass，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L662C16.Home.usage` | app | TaiwanPass | Home | (未命名 Home) | 頁面內嵌（實例） | `(實例)` | 於 TaiwanPass 內嵌 Home，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L664C16.Commute.usage` | app | TaiwanPass | Commute | (未命名 Commute) | 共用元件實例 | `(實例)` | 在 TaiwanPass 中使用 Commute；其內部互動元件（見 lib/features/railway/data/pages/commute_page.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L666C22.NearbyStationsPage.usage` | app | TaiwanPass | NearbyStationsPage | (未命名 NearbyStationsPage) | 頁面內嵌（實例） | `(實例)` | 於 TaiwanPass 內嵌 NearbyStationsPage，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L668C16.InfoPages.usage` | app | TaiwanPass | InfoPages | (未命名 InfoPages) | 共用元件實例 | `(實例)` | 在 TaiwanPass 中使用 InfoPages；其內部互動元件（見 lib/features/profile/data/pages/info_pages.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L682C15.AppCustomBar.usage` | app | TaiwanPass | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 TaiwanPass 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L725C30.DropdownButton.inherent` | app | TaiwanPass | DropdownButton | Icon(arrow_drop_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `app.main.L725C30.DropdownButton.onChanged` | app | TaiwanPass | DropdownButton | Icon(arrow_drop_down_rounded) | 選擇 | `onChanged` | 呼叫 cityProvider.setCity()；更新選取／切換狀態 | 未測試 |
| `app.main.L869C22.InkWell.onTap` | app | TaiwanPass | InkWell | {SvgAssets.notifications} | 點擊 | `onTap` | 導航至 NotificationPage | 未測試 |
| `app.main.L889C13.GestureDetector.onTap` | app | TaiwanPass | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 收起鍵盤 | 未測試 |
| `app.main.L891C16.PageView.onPageChanged` | app | TaiwanPass | PageView | (未命名 PageView) | 左右滑動切頁 | `onPageChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `app.main.L926C20.NavigationBar.onDestinationSelected` | app | TaiwanPass | NavigationBar | (未命名 NavigationBar) | 底部導航切換 | `onDestinationSelected` | 捲動／移動畫面或地圖 | 未測試 |

### auth（48）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `auth.forgot_password_page.L53C12.AuthFormLayout.usage` | auth | ForgotPasswordPage | AuthFormLayout | 重設密碼 | 頁面內嵌（實例） | `(實例)` | 於 ForgotPasswordPage 內嵌 AuthFormLayout，其互動元件在此情境下皆可操作 | 未測試 |
| `auth.forgot_password_page.L98C13.AuthEmailField.usage` | auth | ForgotPasswordPage | AuthEmailField | (未命名 AuthEmailField) | 共用元件實例 | `(實例)` | 在 ForgotPasswordPage 中使用 AuthEmailField；其內部互動元件（見 lib/features/auth/data/widgets/auth_email_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.forgot_password_page.L103C13.AuthSubmitButton.onPressed` | auth | ForgotPasswordPage | AuthSubmitButton | 寄送重設連結 | 點擊 | `onPressed` | 呼叫 AuthProvider.sendPasswordResetEmail()；更新選取／切換狀態 `destructive` | 未測試 |
| `auth.forgot_password_page.L111C15.TextButton.onPressed` | auth | ForgotPasswordPage | TextButton | 返回登入 | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `auth.login_page.L59C12.AuthFormLayout.usage` | auth | LoginPage | AuthFormLayout | 登入台灣通 | 頁面內嵌（實例） | `(實例)` | 於 LoginPage 內嵌 AuthFormLayout，其互動元件在此情境下皆可操作 | 未測試 |
| `auth.login_page.L75C15.AuthEmailField.usage` | auth | LoginPage | AuthEmailField | (未命名 AuthEmailField) | 共用元件實例 | `(實例)` | 在 LoginPage 中使用 AuthEmailField；其內部互動元件（見 lib/features/auth/data/widgets/auth_email_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.login_page.L82C15.AuthPasswordField.usage` | auth | LoginPage | AuthPasswordField | 密碼 | 共用元件實例 | `(實例)` | 在 LoginPage 中使用 AuthPasswordField；其內部互動元件（見 lib/features/auth/data/widgets/auth_password_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.login_page.L93C24.TextButton.onPressed` | auth | LoginPage | TextButton | 忘記密碼？ | 點擊 | `onPressed` | 導航至 ForgotPasswordPage | 未測試 |
| `auth.login_page.L98C45.ForgotPasswordPage.usage` | auth | LoginPage | ForgotPasswordPage | (未命名 ForgotPasswordPage) | 共用元件實例 | `(實例)` | 在 LoginPage 中使用 ForgotPasswordPage；其內部互動元件（見 lib/features/auth/data/pages/forgot_password_page.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.login_page.L124C15.AuthSubmitButton.onPressed` | auth | LoginPage | AuthSubmitButton | 登入 | 點擊 | `onPressed` | 關閉目前頁面／對話框；呼叫 AuthProvider.signIn() `closes` | 未測試 |
| `auth.login_page.L147C13.TextButton.onPressed` | auth | LoginPage | TextButton | 立即註冊 | 點擊 | `onPressed` | 導航至 RegisterPage | 未測試 |
| `auth.login_page.L152C41.RegisterPage.usage` | auth | LoginPage | RegisterPage | (未命名 RegisterPage) | 共用元件實例 | `(實例)` | 在 LoginPage 中使用 RegisterPage；其內部互動元件（見 lib/features/auth/data/pages/register_page.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.profile_page.L142C29.Dialog.showDialog` | auth | ProfilePage | Dialog | 確定要刪除帳號？ | 彈出視窗 | `showDialog` | 開啟 Dialog「確定要刪除帳號？」；開啟 Dialog；關閉並回傳結果 `destructive,closes` | 未測試 |
| `auth.profile_page.L153C15.TextField.inherent` | auth | ProfilePage | TextField | 請輸入密碼以確認 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `auth.profile_page.L164C11.TextButton.onPressed` | auth | ProfilePage | TextButton | 取消 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `auth.profile_page.L168C11.TextButton.onPressed` | auth | ProfilePage | TextButton | 永久刪除 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `auth.profile_page.L198C15.SnackBar.showSnackBar` | auth | ProfilePage | SnackBar | (messengershowSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `auth.profile_page.L234C17.AppCustomBar.usage` | auth | ProfilePage | AppCustomBar | 個人帳號 | 共用元件實例 | `(實例)` | 在 ProfilePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.profile_page.L240C17.FilledButton.onPressed` | auth | ProfilePage | FilledButton | 登入或建立帳戶 | 點擊 | `onPressed` | 導航至 LoginPage | 未測試 |
| `auth.profile_page.L272C15.AppCustomBar.usage` | auth | ProfilePage | AppCustomBar | 個人帳號 | 共用元件實例 | `(實例)` | 在 ProfilePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.profile_page.L275C13.ListView.inherent` | auth | ProfilePage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `auth.profile_page.L320C28.IconButton.onPressed` | auth | ProfilePage | IconButton | 更換頭像 | 點擊 | `onPressed` | 開啟 SnackBar `camera` | 未測試 |
| `auth.profile_page.L354C20.TextField.inherent` | auth | ProfilePage | TextField | 暱稱 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `auth.profile_page.L354C20.TextField.onSubmitted` | auth | ProfilePage | TextField | 暱稱 | 鍵盤送出 | `onSubmitted` | 開啟 SnackBar；呼叫 AuthProvider.updateProfile()；收起鍵盤 | 未測試 |
| `auth.profile_page.L368C29.IconButton.onPressed` | auth | ProfilePage | IconButton | 儲存 | 點擊 | `onPressed` | 開啟 SnackBar；呼叫 AuthProvider.updateProfile()；收起鍵盤 | 未測試 |
| `auth.profile_page.L445C28._PrimaryButton.onPressed` | auth | ProfilePage | _PrimaryButton | 重新寄送驗證信 | 點擊 | `onPressed` | 開啟 SnackBar | 未測試 |
| `auth.profile_page.L455C26.OutlinedButton.onPressed` | auth | ProfilePage | OutlinedButton | 重新檢查驗證狀態 | 點擊 | `onPressed` | 開啟 SnackBar；載入／查詢資料 | 未測試 |
| `auth.profile_page.L525C26.OutlinedButton.onPressed` | auth | ProfilePage | OutlinedButton | 立即同步行程 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `syncNow`（行為見各使用位置的「實例」項目） | 未測試 |
| `auth.profile_page.L557C11.TextButton.onPressed` | auth | ProfilePage | TextButton | 刪除帳號 | 點擊 | `onPressed` | 開啟 Dialog；開啟 SnackBar；關閉並回傳結果 `destructive,closes` | 未測試 |
| `auth.profile_page.L725C16.InkWell.onTap` | auth | _PrimaryButton | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |
| `auth.register_page.L63C35.SnackBar.showSnackBar` | auth | RegisterPage | SnackBar | 帳號建立成功，驗證信已寄出，請前往電子信箱完成驗證。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「帳號建立成功，驗證信已寄出，請前往電子信箱完成驗證。」 | 未測試 |
| `auth.register_page.L88C12.AuthFormLayout.usage` | auth | RegisterPage | AuthFormLayout | 建立帳戶 | 頁面內嵌（實例） | `(實例)` | 於 RegisterPage 內嵌 AuthFormLayout，其互動元件在此情境下皆可操作 | 未測試 |
| `auth.register_page.L101C15.AuthEmailField.usage` | auth | RegisterPage | AuthEmailField | (未命名 AuthEmailField) | 共用元件實例 | `(實例)` | 在 RegisterPage 中使用 AuthEmailField；其內部互動元件（見 lib/features/auth/data/widgets/auth_email_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.register_page.L106C15.AuthPasswordField.usage` | auth | RegisterPage | AuthPasswordField | 密碼 | 共用元件實例 | `(實例)` | 在 RegisterPage 中使用 AuthPasswordField；其內部互動元件（見 lib/features/auth/data/widgets/auth_password_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.register_page.L117C15.AuthPasswordField.usage` | auth | RegisterPage | AuthPasswordField | 確認密碼 | 共用元件實例 | `(實例)` | 在 RegisterPage 中使用 AuthPasswordField；其內部互動元件（見 lib/features/auth/data/widgets/auth_password_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.register_page.L126C15.AuthSubmitButton.onPressed` | auth | RegisterPage | AuthSubmitButton | 註冊 | 點擊 | `onPressed` | 開啟 SnackBar；關閉目前頁面／對話框 `closes` | 未測試 |
| `auth.register_page.L146C11.TextButton.onPressed` | auth | RegisterPage | TextButton | 登入 | 點擊 | `onPressed` | 導航至 LoginPage | 未測試 |
| `auth.register_page.L151C39.LoginPage.usage` | auth | RegisterPage | LoginPage | (未命名 LoginPage) | 頁面內嵌（實例） | `(實例)` | 於 RegisterPage 內嵌 LoginPage，其互動元件在此情境下皆可操作 | 未測試 |
| `auth.auth_account_section.L16C35.SnackBar.showSnackBar` | auth | AuthAccountSection | SnackBar | 登出失敗，請稍後再試。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「登出失敗，請稍後再試。」 `destructive` | 未測試 |
| `auth.auth_account_section.L83C15.OutlinedButton.onPressed` | auth | AuthAccountSection | OutlinedButton | 登入或建立帳戶 | 點擊 | `onPressed` | 導航至 LoginPage | 未測試 |
| `auth.auth_account_section.L91C15.OutlinedButton.onPressed` | auth | AuthAccountSection | OutlinedButton | 檢視個人資料 | 點擊 | `onPressed` | 導航至 ProfilePage | 未測試 |
| `auth.auth_account_section.L98C15.OutlinedButton.onPressed` | auth | AuthAccountSection | OutlinedButton | 登出 | 點擊 | `onPressed` | 開啟 SnackBar；呼叫 AuthProvider.signOut() `destructive` | 未測試 |
| `auth.auth_email_field.L18C12.TextFormField.inherent` | auth | AuthEmailField | TextFormField | Email | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `auth.auth_form_layout.L22C15.AppCustomBar.usage` | auth | AuthFormLayout | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 AuthFormLayout 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.auth_form_layout.L28C22.SingleChildScrollView.inherent` | auth | AuthFormLayout | SingleChildScrollView | Icon(directions_transit_rounded) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `auth.auth_password_field.L29C12.TextFormField.inherent` | auth | AuthPasswordField | TextFormField | 顯示密碼 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `auth.auth_password_field.L42C21.IconButton.onPressed` | auth | AuthPasswordField | IconButton | 顯示密碼 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `auth.auth_submit_button.L23C14.FilledButton.onPressed` | auth | AuthSubmitButton | FilledButton | 處理中… | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |

### bus（198）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `bus.bus_history_page.L100C15.AppCustomBar.usage` | bus | BusDetailPage | AppCustomBar | 公車歷史資料 | 共用元件實例 | `(實例)` | 在 BusDetailPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_history_page.L107C20.TextField.onChanged` | bus | BusDetailPage | TextField | 搜尋站點名稱 | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.bus_history_page.L142C23.ListView.inherent` | bus | BusDetailPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L326C5.BottomSheet.showModalBottomSheet` | bus | Bus | BottomSheet | 票價說明 | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet「票價說明」；開啟 BottomSheet；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `bus.bus_page.L333C16.SingleChildScrollView.inherent` | bus | Bus | SingleChildScrollView | 票價說明 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L347C15.ƒ_buildMenuOption.onTap` | bus | Bus | ƒ_buildMenuOption | 票價說明 | 點擊 | `onTap` | 導航至 Column；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `bus.bus_page.L354C15.ƒ_buildMenuOption.onTap` | bus | Bus | ƒ_buildMenuOption | 通阻消息 | 點擊 | `onTap` | 導航至新頁面（目的地需人工確認）；載入／查詢資料 | 未測試 |
| `bus.bus_page.L376C14.InkWell.onTap` | bus | Bus | InkWell | Icon(arrow_forward_ios) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.bus_page.L451C19.AppCustomBar.usage` | bus | Bus | AppCustomBar | 票價說明 | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L462C12.SingleChildScrollView.inherent` | bus | Bus | SingleChildScrollView | 票價細則 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L535C19.AppCustomBar.usage` | bus | Bus | AppCustomBar | 通阻消息 | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L549C28.AppErrorView.usage` | bus | Bus | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L574C20.ListView.inherent` | bus | Bus | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L714C22.DropdownButton.inherent` | bus | Bus | DropdownButton | Icon(keyboard_arrow_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.bus_page.L714C22.DropdownButton.onChanged` | bus | Bus | DropdownButton | Icon(keyboard_arrow_down_rounded) | 選擇 | `onChanged` | 呼叫 CityProvider.setCity()；更新頁面狀態（setState）；更新選取值（ValueNotifier）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `bus.bus_page.L831C15.AppCustomBar.usage` | bus | Bus | AppCustomBar | 公車資訊 | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L834C11.ƒappBarActionButton.onPressed` | bus | Bus | ƒappBarActionButton | 資訊 | 點擊 | `onPressed` | 開啟 BottomSheet；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `bus.bus_page.L842C13.GestureDetector.onTap` | bus | Bus | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 收起鍵盤 | 未測試 |
| `bus.bus_page.L902C28.DropdownButton.inherent` | bus | Bus | DropdownButton | Icon(keyboard_arrow_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.bus_page.L902C28.DropdownButton.onChanged` | bus | Bus | DropdownButton | Icon(keyboard_arrow_down_rounded) | 選擇 | `onChanged` | 更新選取值（ValueNotifier） | 未測試 |
| `bus.bus_page.L1059C24.TextField.onChanged` | bus | Bus | TextField | 搜尋公車路線或站牌... | 輸入 | `onChanged` | 呼叫 provider.searchRoutes()；呼叫 provider.searchStops()；更新選取值（ValueNotifier）；載入／查詢資料 | 未測試 |
| `bus.bus_page.L1088C34.GestureDetector.onTap` | bus | Bus | GestureDetector | Icon(close_rounded) | 點擊 | `onTap` | 更新選取值（ValueNotifier）；變更輸入框內容 `destructive` | 未測試 |
| `bus.bus_page.L1158C14.BusFavoritesTabStrip.onSelected` | bus | Bus | BusFavoritesTabStrip | (未命名 BusFavoritesTabStrip) | 選擇 | `onSelected` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `bus.bus_page.L1191C12.PageView.inherent` | bus | Bus | PageView | (未命名 PageView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `bus.bus_page.L1202C20.RoutePlanner.usage` | bus | Bus | RoutePlanner | (未命名 RoutePlanner) | 共用元件實例 | `(實例)` | 在 Bus 中使用 RoutePlanner；其內部互動元件（見 lib/features/bus/data/pages/route_planning_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L1235C16.ListView.inherent` | bus | Bus | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L1251C12.ƒ_buildInfoCard.onTap` | bus | Bus | ƒ_buildInfoCard | (未命名 ƒ_buildInfoCard) | 點擊 | `onTap` | 導航至 BusTime；開啟 SnackBar；呼叫 BusProvider.fetchRouteDetail()；載入／查詢資料 | 未測試 |
| `bus.bus_page.L1268C12.ƒ_buildInfoCard.onTap` | bus | Bus | ƒ_buildInfoCard | (未命名 ƒ_buildInfoCard) | 點擊 | `onTap` | 導航至 BusStopInfo | 未測試 |
| `bus.bus_page.L1295C14.ListTile.onTap` | bus | Bus | ListTile | {title} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.bus_page.L1331C15.IconButton.onPressed` | bus | Bus | IconButton | Icon(favorite) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onRemove`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.bus_page.L1347C14.SingleChildScrollView.inherent` | bus | Bus | SingleChildScrollView | 暫無{subject} | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L1439C26.BusStopList.usage` | bus | Bus | BusStopList | {list} | 共用元件實例 | `(實例)` | 在 Bus 中使用 BusStopList；其內部互動元件（見 lib/features/nearby_stations/data/pages/nearby_stations_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L1441C24.Buslist.usage` | bus | Bus | Buslist | (未命名 Buslist) | 共用元件實例 | `(實例)` | 在 Bus 中使用 Buslist；其內部互動元件（見 lib/features/bus/data/widgets/bus_list.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L1523C12.SnackBar.showSnackBar` | bus | Bus | SnackBar | 獲取公車路線資料失敗，請稍後再試 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「獲取公車路線資料失敗，請稍後再試」 | 未測試 |
| `bus.bus_page.L1544C25.BusTime.usage` | bus | Bus | BusTime | (未命名 BusTime) | 頁面內嵌（實例） | `(實例)` | 於 Bus 內嵌 BusTime，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_page.L1564C31.BusStopInfo.usage` | bus | Bus | BusStopInfo | (未命名 BusStopInfo) | 頁面內嵌（實例） | `(實例)` | 於 Bus 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_page.L1574C5.QuickAlert.onCancelBtnTap` | bus | Bus | QuickAlert | 確定取消收藏嗎 | 取消 | `onCancelBtnTap` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.bus_page.L1574C5.QuickAlert.onConfirmBtnTap` | bus | Bus | QuickAlert | 確定取消收藏嗎 | 確認 | `onConfirmBtnTap` | 關閉並回傳結果；載入／查詢資料；寫入偏好設定 `destructive,closes` | 未測試 |
| `bus.bus_page.L1612C12.ListView.inherent` | bus | Bus | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L1621C18.ListTile.onTap` | bus | Bus | ListTile | Icon(place) | 點擊 | `onTap` | 導航至 BusStopInfo | 未測試 |
| `bus.bus_page.L1644C41.BusStopInfo.usage` | bus | Bus | BusStopInfo | (未命名 BusStopInfo) | 頁面內嵌（實例） | `(實例)` | 於 Bus 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_schedule_page.L48C14._BusScheduleView.usage` | bus | BusSchedulePage | _BusScheduleView | (未命名 _BusScheduleView) | 頁面內嵌（實例） | `(實例)` | 於 BusSchedulePage 內嵌 _BusScheduleView，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_schedule_page.L79C15.AppCustomBar.usage` | bus | _BusScheduleView | AppCustomBar | {route} 班表 | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L83C13.IconButton.onPressed` | bus | _BusScheduleView | IconButton | 重新整理班表 | 點擊 | `onPressed` | 呼叫 provider.load()；載入／查詢資料 | 未測試 |
| `bus.bus_schedule_page.L107C16._ScheduleContent.usage` | bus | _BusScheduleView | _ScheduleContent | (未命名 _ScheduleContent) | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 _ScheduleContent；其內部互動元件（見 lib/features/bus/data/pages/bus_schedule_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L114C16.AppEmptyState.usage` | bus | _BusScheduleView | AppEmptyState | 此縣市尚未提供班表 | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L120C16.RefreshIndicator.onRefresh` | bus | _BusScheduleView | RefreshIndicator | 此路線目前沒有提供每日班表。 | 下拉刷新 | `onRefresh` | 呼叫 provider.load()；載入／查詢資料 | 未測試 |
| `bus.bus_schedule_page.L122C18.ListView.inherent` | bus | _BusScheduleView | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_schedule_page.L126C15.AppEmptyState.usage` | bus | _BusScheduleView | AppEmptyState | Icon(schedule_rounded) | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L134C16.AppLoadingError.usage` | bus | _BusScheduleView | AppLoadingError | (未命名 AppLoadingError) | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 AppLoadingError；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L139C16._ScheduleContent.usage` | bus | _BusScheduleView | _ScheduleContent | (未命名 _ScheduleContent) | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 _ScheduleContent；其內部互動元件（見 lib/features/bus/data/pages/bus_schedule_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L159C14.AppEmptyState.usage` | bus | _ScheduleContent | AppEmptyState | (未命名 AppEmptyState) | 共用元件實例 | `(實例)` | 在 _ScheduleContent 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L171C12.RefreshIndicator.onRefresh` | bus | _ScheduleContent | RefreshIndicator | 此為業者提供的每日預定班表，並非即時預估到站時間。 | 下拉刷新 | `onRefresh` | 呼叫 provider.load()；載入／查詢資料 | 未測試 |
| `bus.bus_schedule_page.L173C14.CustomScrollView.inherent` | bus | _ScheduleContent | CustomScrollView | (未命名 CustomScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_schedule_page.L208C23.ChoiceChip.onSelected` | bus | _ScheduleContent | ChoiceChip | (未命名 ChoiceChip) | 切換 | `onSelected` | 呼叫 provider.selectDirection()；更新選取／切換狀態 | 未測試 |
| `bus.bus_schedule_page.L226C17.DropdownButtonFormField.inherent` | bus | _ScheduleContent | DropdownButtonFormField | 站牌 | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.bus_schedule_page.L226C17.DropdownButtonFormField.onChanged` | bus | _ScheduleContent | DropdownButtonFormField | 站牌 | 選擇 | `onChanged` | 呼叫 provider.selectStop()；更新選取／切換狀態 | 未測試 |
| `bus.bus_stop_info_page.L235C5.Dialog.showDialog` | bus | BusStopInfo | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果；更新選取值（ValueNotifier） `closes` | 未測試 |
| `bus.bus_stop_info_page.L314C16.InkWell.onTap` | bus | BusStopInfo | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 關閉並回傳結果；更新選取值（ValueNotifier） `closes` | 未測試 |
| `bus.bus_stop_info_page.L505C12.RefreshIndicator.onRefresh` | bus | BusStopInfo | RefreshIndicator | 獲取公車路線資料失敗，請稍後再試 | 下拉刷新 | `onRefresh` | 呼叫 BusProvider.loadStopInfo()；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `bus.bus_stop_info_page.L525C26.ListTile.onTap` | bus | BusStopInfo | ListTile | 未知站名 | 點擊 | `onTap` | 導航至 BusTime；開啟 SnackBar；呼叫 BusProvider.fetchRouteById()；載入／查詢資料 | 未測試 |
| `bus.bus_stop_info_page.L541C55.SnackBar.showSnackBar` | bus | BusStopInfo | SnackBar | 獲取公車路線資料失敗，請稍後再試 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「獲取公車路線資料失敗，請稍後再試」 | 未測試 |
| `bus.bus_stop_info_page.L552C49.BusTime.usage` | bus | BusStopInfo | BusTime | (未命名 BusTime) | 頁面內嵌（實例） | `(實例)` | 於 BusStopInfo 內嵌 BusTime，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_stop_info_page.L722C5.Dialog.showDialog` | bus | BusStopInfo | Dialog | 站牌資訊 | 彈出視窗 | `showDialog` | 開啟 Dialog「站牌資訊」；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `bus.bus_stop_info_page.L783C11.TextButton.onPressed` | bus | BusStopInfo | TextButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.bus_stop_info_page.L822C19.AppLoadingError.usage` | bus | BusStopInfo | AppLoadingError | (未命名 AppLoadingError) | 共用元件實例 | `(實例)` | 在 BusStopInfo 中使用 AppLoadingError；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_stop_info_page.L834C19.AppEmptyState.usage` | bus | BusStopInfo | AppEmptyState | Icon(departure_board_rounded) | 共用元件實例 | `(實例)` | 在 BusStopInfo 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_stop_info_page.L845C19.AppCustomBar.usage` | bus | BusStopInfo | AppCustomBar | {widget.stop} | 共用元件實例 | `(實例)` | 在 BusStopInfo 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_stop_info_page.L850C15.ƒappBarActionButton.onPressed` | bus | BusStopInfo | ƒappBarActionButton | 重新整理 | 點擊 | `onPressed` | 呼叫 BusProvider.loadStopInfo()；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `bus.bus_stop_info_page.L866C24.PopupMenuButton.inherent` | bus | BusStopInfo | PopupMenuButton | 更多選項 | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.bus_stop_info_page.L866C24.PopupMenuButton.onSelected` | bus | BusStopInfo | PopupMenuButton | 更多選項 | 選擇 | `onSelected` | 開啟 Dialog；開啟 QuickAlert 對話框；關閉並回傳結果 `closes` | 未測試 |
| `bus.bus_stop_info_page.L949C26.TabBarView.inherent` | bus | BusStopInfo | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `bus.bus_stop_info_page.L1034C32.GestureDetector.onTap` | bus | BusStopInfo | GestureDetector | {seconds} 秒 | 點擊 | `onTap` | 呼叫 BusProvider.loadStopInfo()；更新選取值（ValueNotifier）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `bus.bus_stop_info_page.L1115C22.ƒ_buildTabButton.onTap` | bus | BusStopInfo | ƒ_buildTabButton | Icon(directions_bus) | 點擊 | `onTap` | 切換分頁；捲動／移動畫面或地圖 | 未測試 |
| `bus.bus_stop_info_page.L1149C21.SingleChildScrollView.inherent` | bus | BusStopInfo | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_stop_info_page.L1185C14.InkWell.onTap` | bus | BusStopInfo | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.bus_time_page.L280C39.SnackBar.showSnackBar` | bus | BusTime | SnackBar | 載入路線失敗 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「載入路線失敗」 | 未測試 |
| `bus.bus_time_page.L514C39.SnackBar.showSnackBar` | bus | BusTime | SnackBar | 載入路線失敗 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「載入路線失敗」 | 未測試 |
| `bus.bus_time_page.L688C5.Dialog.showDialog` | bus | BusTime | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果；更新選取／切換狀態；載入／查詢資料 `closes` | 未測試 |
| `bus.bus_time_page.L748C28.InkWell.onTap` | bus | BusTime | InkWell | 關閉 | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.bus_time_page.L820C5.Dialog.showDialog` | bus | BusTime | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果；更新選取／切換狀態；載入／查詢資料 `closes` | 未測試 |
| `bus.bus_time_page.L896C28.InkWell.onTap` | bus | BusTime | InkWell | 關閉 | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.bus_time_page.L937C25.BusSchedulePage.usage` | bus | BusTime | BusSchedulePage | (未命名 BusSchedulePage) | 共用元件實例 | `(實例)` | 在 BusTime 中使用 BusSchedulePage；其內部互動元件（見 lib/features/bus/data/pages/bus_schedule_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L950C66.BusDetailPage.usage` | bus | BusTime | BusDetailPage | (未命名 BusDetailPage) | 頁面內嵌（實例） | `(實例)` | 於 BusTime 內嵌 BusDetailPage，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_time_page.L995C23.AppCustomBar.usage` | bus | BusTime | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 BusTime 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L1009C15.DraggableScrollableSheet.inherent` | bus | BusTime | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `bus.bus_time_page.L1015C26.SingleChildScrollView.inherent` | bus | BusTime | SingleChildScrollView | 公車資訊 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_time_page.L1022C35.AppCustomBar.usage` | bus | BusTime | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 BusTime 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L1033C40.PopupMenuButton.inherent` | bus | BusTime | PopupMenuButton | Icon(more_vert_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.bus_time_page.L1033C40.PopupMenuButton.onSelected` | bus | BusTime | PopupMenuButton | Icon(more_vert_rounded) | 選擇 | `onSelected` | 導航至 BusDetailPage、BusSchedulePage；開啟 Dialog；開啟 QuickAlert 對話框；關閉並回傳結果；更新選取／切換狀態；載入／查詢資料 `closes` | 未測試 |
| `bus.bus_time_page.L1121C40.TabBarView.inherent` | bus | BusTime | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `bus.bus_time_page.L1221C48.GestureDetector.onTap` | bus | BusTime | GestureDetector | {seconds} 秒 | 點擊 | `onTap` | 開啟 SnackBar；呼叫 _vm.load()；呼叫 _vm.takeInitialTabIndex()；呼叫 _vm.stopsForTab()；更新選取值（ValueNotifier）；切換分頁；捲動／移動畫面或地圖；載入／查詢資料 | 未測試 |
| `bus.bus_time_page.L1336C13.FilledButton.onPressed` | bus | BusTime | FilledButton | 重試 | 點擊 | `onPressed` | 開啟 SnackBar；呼叫 _vm.load()；呼叫 _vm.takeInitialTabIndex()；呼叫 _vm.stopsForTab()；呼叫 provider.fetchRouteShape()；呼叫 PolylineProvider.setPolylines()；呼叫 BusProvider.fetchRealtimePositions()；更新選取值（ValueNotifier）；更新選取／切換狀態；切換分頁；變更輸入框內容；捲動／移動畫面或地圖；載入／查詢資料 `destructive` | 未測試 |
| `bus.bus_time_page.L1377C28.ƒ_buildTabButton.onTap` | bus | BusTime | ƒ_buildTabButton | {tab0Text} | 點擊 | `onTap` | 切換分頁；捲動／移動畫面或地圖 | 未測試 |
| `bus.bus_time_page.L1387C28.ƒ_buildTabButton.onTap` | bus | BusTime | ƒ_buildTabButton | {tab1Text} | 點擊 | `onTap` | 切換分頁；捲動／移動畫面或地圖 | 未測試 |
| `bus.bus_time_page.L1412C14.InkWell.onTap` | bus | BusTime | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.bus_time_page.L1491C12.RefreshIndicator.onRefresh` | bus | BusTime | RefreshIndicator | 最近 | 下拉刷新 | `onRefresh` | 開啟 SnackBar；呼叫 _vm.restartCountdownIfLive()；呼叫 _vm.load()；呼叫 _vm.takeInitialTabIndex()；呼叫 _vm.stopsForTab()；更新選取值（ValueNotifier）；切換分頁；捲動／移動畫面或地圖；載入／查詢資料 | 未測試 |
| `bus.bus_time_page.L1496C14.ListView.inherent` | bus | BusTime | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_time_page.L1520C20.ListTile.onTap` | bus | BusTime | ListTile | 最近 | 點擊 | `onTap` | 開啟 Dialog | 未測試 |
| `bus.bus_time_page.L1612C12.Dialog.showDialog` | bus | BusTime | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉目前頁面／對話框 `closes` | 未測試 |
| `bus.bus_time_page.L1625C22.SingleChildScrollView.inherent` | bus | BusTime | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_time_page.L1768C14.InkWell.onTap` | bus | BusTime | InkWell | Icon(arrow_forward_ios) | 點擊 | `onTap` | 更新選取／切換狀態 | 未測試 |
| `bus.bus_time_page.L1830C16.InkWell.onTap` | bus | BusTime | InkWell | 關閉 | 點擊 | `onTap` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `bus.bus_time_page.L1889C19.AppCustomBar.usage` | bus | BusTime | AppCustomBar | 下班車資訊 | 共用元件實例 | `(實例)` | 在 BusTime 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L1893C17.ListView.inherent` | bus | BusTime | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_time_page.L1973C35.BusStopInfo.usage` | bus | BusTime | BusStopInfo | {stopName} | 頁面內嵌（實例） | `(實例)` | 於 BusTime 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_time_page.L1992C17.SnackBar.showSnackBar` | bus | BusTime | SnackBar | 已取消下車提醒 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「已取消下車提醒」 | 未測試 |
| `bus.bus_time_page.L2002C17.SnackBar.showSnackBar` | bus | BusTime | SnackBar | 這個站牌沒有座標，無法使用下車提醒 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「這個站牌沒有座標，無法使用下車提醒」 | 未測試 |
| `bus.bus_time_page.L2019C19.SnackBar.showSnackBar` | bus | BusTime | SnackBar | 已開始下車提醒：{stop} | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「已開始下車提醒：{stop}」 | 未測試 |
| `bus.bus_time_page.L2022C19.SnackBarAction.onPressed` | bus | BusTime | SnackBarAction | 取消 | 點擊 | `onPressed` | 待人工確認：=> unawaited(controller.cancel()) ⚠️ | 未測試 |
| `bus.bus_time_page.L2028C19.SnackBar.showSnackBar` | bus | BusTime | SnackBar | 需要定位權限才能使用下車提醒 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「需要定位權限才能使用下車提醒」 | 未測試 |
| `bus.bus_time_page.L2031C19.SnackBar.showSnackBar` | bus | BusTime | SnackBar | 無法開始下車提醒，請稍後再試 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「無法開始下車提醒，請稍後再試」 | 未測試 |
| `bus.bus_time_page.L2052C17.SnackBar.showSnackBar` | bus | BusTime | SnackBar | 站牌資料不完整，無法建立提醒 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「站牌資料不完整，無法建立提醒」 | 未測試 |
| `bus.bus_time_page.L2064C31.Dialog.showDialog` | bus | BusTime | Dialog | 要在到站前幾分鐘提醒？ | 彈出視窗 | `showDialog` | 開啟 Dialog「要在到站前幾分鐘提醒？」；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `bus.bus_time_page.L2070C13.SimpleDialogOption.onPressed` | bus | BusTime | SimpleDialogOption | 到站前 {minutes} 分鐘 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.bus_time_page.L2097C17.SnackBar.showSnackBar` | bus | BusTime | SnackBar | 已設定：{stop}，到站前 {minutes} 分鐘提醒 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「已設定：{stop}，到站前 {minutes} 分鐘提醒」 | 未測試 |
| `bus.bus_time_page.L2107C17.SnackBar.showSnackBar` | bus | BusTime | SnackBar | 提醒設定失敗，請稍後再試 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「提醒設定失敗，請稍後再試」 | 未測試 |
| `bus.intercity_bus_page.L152C12.AppCustomBar.usage` | bus | IntercityBus | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 IntercityBus 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L180C9.IconButton.onPressed` | bus | IntercityBus | IconButton | Icon(info_outline_rounded) | 點擊 | `onPressed` | 開啟 BottomSheet；更新選取／切換狀態 | 未測試 |
| `bus.intercity_bus_page.L189C5.BottomSheet.showModalBottomSheet` | bus | IntercityBus | BottomSheet | 票價說明 | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet「票價說明」；開啟 BottomSheet；更新選取／切換狀態 | 未測試 |
| `bus.intercity_bus_page.L195C16.SingleChildScrollView.inherent` | bus | IntercityBus | SingleChildScrollView | 票價說明 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.intercity_bus_page.L209C15.ƒ_buildMenuOption.onTap` | bus | IntercityBus | ƒ_buildMenuOption | 票價說明 | 點擊 | `onTap` | 導航至 Column；更新選取／切換狀態 | 未測試 |
| `bus.intercity_bus_page.L216C15.ƒ_buildMenuOption.onTap` | bus | IntercityBus | ƒ_buildMenuOption | 通阻消息 | 點擊 | `onTap` | 導航至新頁面（目的地需人工確認）；載入／查詢資料 | 未測試 |
| `bus.intercity_bus_page.L237C14.InkWell.onTap` | bus | IntercityBus | InkWell | Icon(arrow_forward_ios) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.intercity_bus_page.L310C19.AppCustomBar.usage` | bus | IntercityBus | AppCustomBar | 票價說明 | 共用元件實例 | `(實例)` | 在 IntercityBus 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L320C12.SingleChildScrollView.inherent` | bus | IntercityBus | SingleChildScrollView | 票價細則 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.intercity_bus_page.L390C19.AppCustomBar.usage` | bus | IntercityBus | AppCustomBar | 通阻消息 | 共用元件實例 | `(實例)` | 在 IntercityBus 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L404C28.AppErrorView.usage` | bus | IntercityBus | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 IntercityBus 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L429C20.ListView.inherent` | bus | IntercityBus | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.intercity_bus_page.L509C13.GestureDetector.onTap` | bus | IntercityBus | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 收起鍵盤 | 未測試 |
| `bus.intercity_bus_page.L556C26.CustomDropdown.onChanged` | bus | IntercityBus | CustomDropdown | (未命名 CustomDropdown) | 選擇 | `onChanged` | 更新選取值（ValueNotifier） | 未測試 |
| `bus.intercity_bus_page.L585C22.TextField.onChanged` | bus | IntercityBus | TextField | 搜尋公車路線或站牌... | 輸入 | `onChanged` | 呼叫 BusProvider.searchTaiwanTripStops()；更新頁面狀態（setState）；更新選取值（ValueNotifier）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `bus.intercity_bus_page.L622C31.IconButton.onPressed` | bus | IntercityBus | IconButton | Icon(clear) | 點擊 | `onPressed` | 更新選取值（ValueNotifier）；變更輸入框內容 `destructive` | 未測試 |
| `bus.intercity_bus_page.L682C14.ListView.inherent` | bus | IntercityBus | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.intercity_bus_page.L695C14.GestureDetector.onTap` | bus | IntercityBus | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `bus.intercity_bus_page.L795C12.PageView.inherent` | bus | IntercityBus | PageView | (未命名 PageView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `bus.intercity_bus_page.L857C12.ƒ_buildInfoCard.onTap` | bus | IntercityBus | ƒ_buildInfoCard | ${route["DepartureStopNameZh"]} - ${route["DestinationStopNameZh"]} | 點擊 | `onTap` | 呼叫 BusProvider.fetchTaiwanTripRouteDetail()；載入／查詢資料 | 未測試 |
| `bus.intercity_bus_page.L868C12.ƒ_buildInfoCard.onTap` | bus | IntercityBus | ƒ_buildInfoCard | (未命名 ƒ_buildInfoCard) | 點擊 | `onTap` | 導航至 BusStopInfo | 未測試 |
| `bus.intercity_bus_page.L894C14.ListTile.onTap` | bus | IntercityBus | ListTile | {title} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.intercity_bus_page.L926C15.IconButton.onPressed` | bus | IntercityBus | IconButton | Icon(favorite) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onRemove`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.intercity_bus_page.L1031C18.Buslist.usage` | bus | IntercityBus | Buslist | (未命名 Buslist) | 共用元件實例 | `(實例)` | 在 IntercityBus 中使用 Buslist；其內部互動元件（見 lib/features/bus/data/widgets/bus_list.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L1040C14.BusStopList.usage` | bus | IntercityBus | BusStopList | {suggestions.value} | 共用元件實例 | `(實例)` | 在 IntercityBus 中使用 BusStopList；其內部互動元件（見 lib/features/nearby_stations/data/pages/nearby_stations_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L1078C31.BusStopInfo.usage` | bus | IntercityBus | BusStopInfo | (未命名 BusStopInfo) | 頁面內嵌（實例） | `(實例)` | 於 IntercityBus 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.intercity_bus_page.L1088C5.QuickAlert.onCancelBtnTap` | bus | IntercityBus | QuickAlert | 確定取消收藏嗎 | 取消 | `onCancelBtnTap` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.intercity_bus_page.L1088C5.QuickAlert.onConfirmBtnTap` | bus | IntercityBus | QuickAlert | 確定取消收藏嗎 | 確認 | `onConfirmBtnTap` | 關閉並回傳結果；寫入偏好設定 `destructive,closes` | 未測試 |
| `bus.intercity_bus_page.L1115C12.ListView.inherent` | bus | IntercityBus | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.intercity_bus_page.L1124C18.ListTile.onTap` | bus | IntercityBus | ListTile | Icon(place) | 點擊 | `onTap` | 導航至 BusStopInfo | 未測試 |
| `bus.intercity_bus_page.L1142C41.BusStopInfo.usage` | bus | IntercityBus | BusStopInfo | (未命名 BusStopInfo) | 頁面內嵌（實例） | `(實例)` | 於 IntercityBus 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.route_planning_page.L114C5.Dialog.showDialog` | bus | RoutePlanner | Dialog | 選擇站牌 | 彈出視窗 | `showDialog` | 開啟 Dialog「選擇站牌」；開啟 Dialog；關閉目前頁面／對話框；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 `closes` | 未測試 |
| `bus.route_planning_page.L131C19.TextField.onChanged` | bus | RoutePlanner | TextField | 搜尋站牌 | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.route_planning_page.L154C24.ListView.inherent` | bus | RoutePlanner | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.route_planning_page.L157C28.ListTile.onTap` | bus | RoutePlanner | ListTile | (未命名 ListTile) | 點擊 | `onTap` | 關閉目前頁面／對話框；變更輸入框內容 `closes` | 未測試 |
| `bus.route_planning_page.L168C17.TextButton.onPressed` | bus | RoutePlanner | TextButton | 關閉 | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `bus.route_planning_page.L210C18.SingleChildScrollView.inherent` | bus | RoutePlanner | SingleChildScrollView | 選擇城市 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.route_planning_page.L224C17.ƒ_buildPickerButton.onPressed` | bus | RoutePlanner | ƒ_buildPickerButton | 請選擇路線 | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態 `closes` | 未測試 |
| `bus.route_planning_page.L243C28.ElevatedButton.onPressed` | bus | RoutePlanner | ElevatedButton | 確認行程 | 點擊 | `onPressed` | 更新選取／切換狀態 | 未測試 |
| `bus.route_planning_page.L310C14.DropdownButtonFormField.inherent` | bus | RoutePlanner | DropdownButtonFormField | (未命名 DropdownButtonFormField) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.route_planning_page.L310C14.DropdownButtonFormField.onChanged` | bus | RoutePlanner | DropdownButtonFormField | (未命名 DropdownButtonFormField) | 選擇 | `onChanged` | 呼叫 BusProvider.fetchRouteNames()；更新選取值（ValueNotifier）；載入／查詢資料 | 未測試 |
| `bus.route_planning_page.L362C14.InkWell.onTap` | bus | RoutePlanner | InkWell | Icon(unfold_more) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.route_planning_page.L407C15.ƒ_buildTimelineStep.onTap` | bus | RoutePlanner | ƒ_buildTimelineStep | 出發站 | 點擊 | `onTap` | 開啟 Dialog；更新頁面狀態（setState）；更新選取／切換狀態；切換分頁；載入／查詢資料 | 未測試 |
| `bus.route_planning_page.L416C17.ƒ_buildTimelineStep.onTap` | bus | RoutePlanner | ƒ_buildTimelineStep | 到達站 | 點擊 | `onTap` | 開啟 Dialog；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `bus.route_planning_page.L478C17.ƒ_buildPickerButton.onPressed` | bus | RoutePlanner | ƒ_buildPickerButton | {content} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.route_planning_page.L500C16.TabBar.inherent` | bus | RoutePlanner | TabBar | (未命名 TabBar) | 分頁切換 | `(內建)` | 點擊分頁切換內容 | 未測試 |
| `bus.route_planning_page.L540C26.Dialog.showDialog` | bus | RoutePlanner | Dialog | DepartureStopNameZh | 彈出視窗 | `showDialog` | 開啟 Dialog「DepartureStopNameZh」；開啟 Dialog；切換分頁 | 未測試 |
| `bus.route_planning_page.L542C29.StationPickerDialog.usage` | bus | RoutePlanner | StationPickerDialog | 選擇出發站（往 {destination} 方向） | 共用元件實例 | `(實例)` | 在 RoutePlanner 中使用 StationPickerDialog；其內部互動元件（見 lib/features/bus/data/pages/route_planning_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.route_planning_page.L597C26.Dialog.showDialog` | bus | RoutePlanner | Dialog | 選擇到達站 | 彈出視窗 | `showDialog` | 開啟 Dialog「選擇到達站」；開啟 Dialog | 未測試 |
| `bus.route_planning_page.L599C29.StationPickerDialog.usage` | bus | RoutePlanner | StationPickerDialog | 選擇到達站 | 共用元件實例 | `(實例)` | 在 RoutePlanner 中使用 StationPickerDialog；其內部互動元件（見 lib/features/bus/data/pages/route_planning_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.route_planning_page.L621C14.TextField.onChanged` | bus | RoutePlanner | TextField | 搜尋站點 | 輸入 | `onChanged` | 委派：執行使用端傳入的 `onSearch`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.route_planning_page.L637C12.ListView.inherent` | bus | RoutePlanner | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.route_planning_page.L641C16.ListTile.onTap` | bus | RoutePlanner | ListTile | {stationName} | 點擊 | `onTap` | 更新選取／切換狀態 | 未測試 |
| `bus.route_planning_page.L652C30.Dialog.showDialog` | bus | RoutePlanner | Dialog | route | 彈出視窗 | `showDialog` | 開啟 Dialog「route」；開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態 `closes` | 未測試 |
| `bus.route_planning_page.L673C19.TextField.onChanged` | bus | RoutePlanner | TextField | 搜尋路線 | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.route_planning_page.L697C24.ListView.inherent` | bus | RoutePlanner | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.route_planning_page.L700C28.ListTile.onTap` | bus | RoutePlanner | ListTile | (未命名 ListTile) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.route_planning_page.L713C17.TextButton.onPressed` | bus | RoutePlanner | TextButton | 關閉 | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `bus.route_planning_page.L755C5.Dialog.showDialog` | bus | RoutePlanner | Dialog | 選擇類別 | 彈出視窗 | `showDialog` | 開啟 Dialog「選擇類別」；開啟 Dialog；開啟 SnackBar；關閉並回傳結果 `closes` | 未測試 |
| `bus.route_planning_page.L762C13.TextButton.onPressed` | bus | RoutePlanner | TextButton | 添加到旅行 | 點擊 | `onPressed` | 開啟 SnackBar；關閉並回傳結果 `closes` | 未測試 |
| `bus.route_planning_page.L788C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 該行程已經存在。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「該行程已經存在。」 | 未測試 |
| `bus.route_planning_page.L792C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 行程添加成功！ | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「行程添加成功！」 | 未測試 |
| `bus.route_planning_page.L796C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 添加行程失敗。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「添加行程失敗。」 | 未測試 |
| `bus.route_planning_page.L802C13.TextButton.onPressed` | bus | RoutePlanner | TextButton | 添加到上班通勤 | 點擊 | `onPressed` | 開啟 SnackBar；關閉並回傳結果 `closes` | 未測試 |
| `bus.route_planning_page.L829C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 該行程已經存在。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「該行程已經存在。」 | 未測試 |
| `bus.route_planning_page.L833C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 行程添加成功！ | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「行程添加成功！」 | 未測試 |
| `bus.route_planning_page.L837C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 添加行程失敗。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「添加行程失敗。」 | 未測試 |
| `bus.route_planning_page.L947C12.TextField.onChanged` | bus | StationPickerDialog | TextField | 輸入站名搜尋... | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.route_planning_page.L954C15.IconButton.onPressed` | bus | StationPickerDialog | IconButton | Icon(clear) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 `destructive` | 未測試 |
| `bus.route_planning_page.L983C13.ListView.inherent` | bus | StationPickerDialog | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.route_planning_page.L993C26.ListTile.onTap` | bus | StationPickerDialog | ListTile | {name} | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.route_planning_page.L1037C7.TextButton.onPressed` | bus | StationPickerDialog | TextButton | 取消 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.route_planning_page.L1046C7.ElevatedButton.onPressed` | bus | StationPickerDialog | ElevatedButton | 確認選擇 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.bubble.L19C12.InkWell.onTap` | bus | bubble | InkWell | {plateNum} | 點擊 | `onTap` | 開啟 Dialog；關閉並回傳結果；更新選取／切換狀態 `closes` | 未測試 |
| `bus.bubble.L22C9.Dialog.showDialog` | bus | bubble | Dialog | 車牌詳細資訊 | 彈出視窗 | `showDialog` | 開啟 Dialog「車牌詳細資訊」；開啟 Dialog；關閉並回傳結果；更新選取／切換狀態 `closes` | 未測試 |
| `bus.bubble.L28C15.TextButton.onPressed` | bus | bubble | TextButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.bus_favorites_tab_strip.L50C16.InkWell.onTap` | bus | BusFavoritesTabStrip | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 更新選取／切換狀態 | 未測試 |
| `bus.bus_list.L32C11.ListView.inherent` | bus | Buslist | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_list.L123C16.InkWell.onTap` | bus | Buslist | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 BusTime；更新選取／切換狀態 | 未測試 |
| `bus.bus_list.L282C66.BusTime.usage` | bus | Buslist | BusTime | (未命名 BusTime) | 頁面內嵌（實例） | `(實例)` | 於 Buslist 內嵌 BusTime，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_list.L313C12.IconButton.onPressed` | bus | Buslist | IconButton | Icon(favorite) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 `destructive` | 未測試 |

### diagnostics（18）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `diagnostics.diagnostics_page.L57C15.AppCustomBar.usage` | diagnostics | DiagnosticsPage | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 DiagnosticsPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `diagnostics.diagnostics_page.L61C13.ListView.inherent` | diagnostics | DiagnosticsPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `diagnostics.diagnostics_page.L69C11.FilledButton.onPressed` | diagnostics | DiagnosticsPage | FilledButton | 送出測試用非致命錯誤 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `diagnostics.diagnostics_page.L86C11.FilledButton.onPressed` | diagnostics | DiagnosticsPage | FilledButton | 觸發 FlutterError（fatal 分類） | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `diagnostics.diagnostics_page.L99C11.FilledButton.onPressed` | diagnostics | DiagnosticsPage | FilledButton | 測試用 Crash（原生閃退） | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `diagnostics.diagnostics_page.L107C38.Dialog.showDialog` | diagnostics | DiagnosticsPage | Dialog | 確定要讓 App 閃退？ | 彈出視窗 | `showDialog` | 開啟 Dialog「確定要讓 App 閃退？」；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `diagnostics.diagnostics_page.L114C27.TextButton.onPressed` | diagnostics | DiagnosticsPage | TextButton | 取消 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `diagnostics.diagnostics_page.L118C27.FilledButton.onPressed` | diagnostics | DiagnosticsPage | FilledButton | 閃退 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `diagnostics.metro_map_test_page.L168C15.AppCustomBar.usage` | diagnostics | MetroMapScreen | AppCustomBar | 動態捷運路線圖 | 共用元件實例 | `(實例)` | 在 MetroMapScreen 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `diagnostics.metro_map_test_page.L173C11.InteractiveViewer.inherent` | diagnostics | MetroMapScreen | InteractiveViewer | (未命名 InteractiveViewer) | 縮放／拖曳 | `(內建)` | 雙指縮放與拖曳 | 未測試 |
| `diagnostics.metro_map_test_page.L182C22.GestureDetector.onTapUp` | diagnostics | MetroMapScreen | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTapUp` | 更新選取／切換狀態 | 未測試 |
| `diagnostics.metro_map_test_page.L229C14.GestureDetector.onTap` | diagnostics | MetroMapScreen | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 開啟 BottomSheet；開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `diagnostics.metro_map_test_page.L266C5.Dialog.showDialog` | diagnostics | MetroMapScreen | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果；載入／查詢資料 `closes` | 未測試 |
| `diagnostics.metro_map_test_page.L279C11.TextButton.onPressed` | diagnostics | MetroMapScreen | TextButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `diagnostics.metro_map_test_page.L431C3.BottomSheet.showModalBottomSheet` | diagnostics | (top-level) | BottomSheet | ExitName | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet「ExitName」；開啟 BottomSheet；開啟 SnackBar；載入／查詢資料 | 未測試 |
| `diagnostics.metro_map_test_page.L445C20.SingleChildScrollView.inherent` | diagnostics | (top-level) | SingleChildScrollView | 車站設施 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `diagnostics.metro_map_test_page.L456C30.ListTile.onTap` | diagnostics | (top-level) | ListTile | Icon(stairs) | 點擊 | `onTap` | 開啟 SnackBar | 未測試 |
| `diagnostics.metro_map_test_page.L477C57.SnackBar.showSnackBar` | diagnostics | (top-level) | SnackBar | ExitName | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「ExitName」 | 未測試 |

### ev_charging（20）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `ev_charging.ev_station_page.L131C22.Marker.onTap` | ev_charging | EVStation | Marker | (未命名 Marker) | 點擊地圖 Marker | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；捲動／移動畫面或地圖；載入／查詢資料 | 未測試 |
| `ev_charging.ev_station_page.L198C17.AppCustomBar.usage` | ev_charging | EVStation | AppCustomBar | 充電樁資訊 | 共用元件實例 | `(實例)` | 在 EVStation 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `ev_charging.ev_station_page.L208C24.DropdownButton.inherent` | ev_charging | EVStation | DropdownButton | Icon(keyboard_arrow_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `ev_charging.ev_station_page.L208C24.DropdownButton.onChanged` | ev_charging | EVStation | DropdownButton | Icon(keyboard_arrow_down_rounded) | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `ev_charging.ev_station_page.L294C13.ƒmap.onMapCreated` | ev_charging | EVStation | ƒmap | (未命名 ƒmap) | 地圖載入 | `onMapCreated` | 待人工確認：{_mapController = controller;} ⚠️ | 未測試 |
| `ev_charging.ev_station_page.L299C13.DraggableScrollableSheet.inherent` | ev_charging | EVStation | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `ev_charging.ev_station_page.L331C34.TextField.onChanged` | ev_charging | EVStation | TextField | 搜尋站點名稱或地址 | 輸入 | `onChanged` | 呼叫 MarkerProvider.setMarkers()；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；捲動／移動畫面或地圖；載入／查詢資料 | 未測試 |
| `ev_charging.ev_station_page.L353C37.IconButton.onPressed` | ev_charging | EVStation | IconButton | Icon(clear_rounded) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；捲動／移動畫面或地圖；載入／查詢資料 `destructive` | 未測試 |
| `ev_charging.ev_station_page.L391C12.ListView.inherent` | ev_charging | EVStation | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ev_charging.ev_station_page.L408C14.SingleChildScrollView.inherent` | ev_charging | EVStation | SingleChildScrollView | 找不到符合的充電站 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ev_charging.ev_station_page.L461C16.InkWell.onTap` | ev_charging | EVStation | InkWell | 未命名充電站 | 點擊 | `onTap` | 導航至 StationDetailPage | 未測試 |
| `ev_charging.ev_station_page.L466C37.StationDetailPage.usage` | ev_charging | EVStation | StationDetailPage | (未命名 StationDetailPage) | 頁面內嵌（實例） | `(實例)` | 於 EVStation 內嵌 StationDetailPage，其互動元件在此情境下皆可操作 | 未測試 |
| `ev_charging.ev_station_page.L570C23.ƒ_buildActionChip.onTap` | ev_charging | EVStation | ƒ_buildActionChip | 聯絡 | 點擊 | `onTap` | 待人工確認：=> StationActions.makeCall(station['Telephone']) ⚠️ | 未測試 |
| `ev_charging.ev_station_page.L577C21.ƒ_buildActionChip.onTap` | ev_charging | EVStation | ƒ_buildActionChip | 導航 | 點擊 | `onTap` | 待人工確認：{double lat = double.tryParse(station['PositionLat'].toString()) ?? 0.0; double … ⚠️ | 未測試 |
| `ev_charging.ev_station_page.L594C21.ƒ_buildActionChip.onTap` | ev_charging | EVStation | ƒ_buildActionChip | 分享 | 點擊 | `onTap` | 待人工確認：=> StationActions.shareStation(station) ⚠️ | 未測試 |
| `ev_charging.ev_station_page.L661C14.InkWell.onTap` | ev_charging | EVStation | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `ev_charging.ev_station_page.L831C15.AppCustomBar.usage` | ev_charging | StationDetailPage | AppCustomBar | 充電站詳情 | 共用元件實例 | `(實例)` | 在 StationDetailPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `ev_charging.ev_station_page.L837C13.CustomScrollView.inherent` | ev_charging | StationDetailPage | CustomScrollView | (未命名 CustomScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ev_charging.ev_station_page.L865C16.ExpansionTile.inherent` | ev_charging | StationDetailPage | ExpansionTile | {count} 個接口 | 展開／收合 | `(內建)` | 點擊展開／收合內容 | 未測試 |
| `ev_charging.ev_station_page.L1206C14.SingleChildScrollView.inherent` | ev_charging | StationDetailPage | SingleChildScrollView | 沒有可用的充電接口 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |

### home（27）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `home.home.L43C20._HomeContent.usage` | home | Home | _HomeContent | (未命名 _HomeContent) | 頁面內嵌（實例） | `(實例)` | 於 Home 內嵌 _HomeContent，其互動元件在此情境下皆可操作 | 未測試 |
| `home.home.L144C23.Marker.onTap` | home | _HomeContent | Marker | {customIcon} | 點擊地圖 Marker | `onTap` | 更新選取／切換狀態；捲動／移動畫面或地圖；載入／查詢資料 `destructive` | 未測試 |
| `home.home.L167C24.BottomSheet.showBottomSheet` | home | _HomeContent | BottomSheet | (showBottomSheet) | 彈出視窗 | `showBottomSheet` | 開啟 BottomSheet；開啟 BottomSheet；呼叫 ChangeNotifierProvider.value() | 未測試 |
| `home.home.L173C18.DraggableScrollableSheet.inherent` | home | _HomeContent | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `home.home.L237C22.HomeMap.onMapCreated` | home | _HomeContent | HomeMap | (未命名 HomeMap) | 地圖載入 | `onMapCreated` | 待人工確認：=> _mapController = controller ⚠️ | 未測試 |
| `home.home.L252C22.MapLocateButton.usage` | home | _HomeContent | MapLocateButton | home_locate | 共用元件實例 | `(實例)` | 在 _HomeContent 中使用 MapLocateButton；其內部互動元件（見 lib/core/widgets/map_locate_button.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home.L259C54.HomeBottomSheet.usage` | home | _HomeContent | HomeBottomSheet | (未命名 HomeBottomSheet) | 共用元件實例 | `(實例)` | 在 _HomeContent 中使用 HomeBottomSheet；其內部互動元件（見 lib/features/home/data/widgets/home_bottom_sheet.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home.L314C27.BikeDefaultContent.usage` | home | _HomeContent | BikeDefaultContent | (未命名 BikeDefaultContent) | 共用元件實例 | `(實例)` | 在 _HomeContent 中使用 BikeDefaultContent；其內部互動元件（見 lib/features/youbike/data/widgets/bike_default_content.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home.L364C13.TextButton.onPressed` | home | _HomeContent | TextButton | 重試 | 點擊 | `onPressed` | 更新選取／切換狀態；捲動／移動畫面或地圖；載入／查詢資料 `destructive` | 未測試 |
| `home.home.L381C16.TextButton.onPressed` | home | _HomeContent | TextButton | 無法載入站點，點此重試 | 點擊 | `onPressed` | 呼叫 BikeProvider.loadStations()；呼叫 provider.setMarkers()；呼叫 provider.setItems()；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `home.home.L471C12.ListView.inherent` | home | _HomeContent | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `home.home.L563C13.ElevatedButton.onPressed` | home | _HomeContent | ElevatedButton | 路線指引 | 點擊 | `onPressed` | 待人工確認：async {final url = 'https://www.google.com/maps/dir/?api=1&destination=${station… ⚠️ | 未測試 |
| `home.home.L720C9.BikePredictionCard.usage` | home | _HomeContent | BikePredictionCard | (未命名 BikePredictionCard) | 共用元件實例 | `(實例)` | 在 _HomeContent 中使用 BikePredictionCard；其內部互動元件（見 lib/features/youbike/data/widgets/bike_prediction_card.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home.L749C20.ListView.inherent` | home | _HomeContent | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `home.home.L758C24.GestureDetector.onTap` | home | _HomeContent | GestureDetector | {count} 柱 | 點擊 | `onTap` | 更新選取／切換狀態；捲動／移動畫面或地圖；載入／查詢資料 `destructive` | 未測試 |
| `home.home_bottom_sheet.L46C12.DraggableScrollableSheet.inherent` | home | HomeBottomSheet | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `home.home_bottom_sheet.L77C20.CustomScrollView.inherent` | home | HomeBottomSheet | CustomScrollView | (未命名 CustomScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `home.home_bottom_sheet.L99C26.TransportGrid.usage` | home | HomeBottomSheet | TransportGrid | (未命名 TransportGrid) | 共用元件實例 | `(實例)` | 在 HomeBottomSheet 中使用 TransportGrid；其內部互動元件（見 lib/features/home/data/widgets/transport_grid.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home_bottom_sheet.L114C30.WeatherAlertCard.usage` | home | HomeBottomSheet | WeatherAlertCard | (未命名 WeatherAlertCard) | 共用元件實例 | `(實例)` | 在 HomeBottomSheet 中使用 WeatherAlertCard；其內部互動元件（見 lib/features/weather/data/widgets/weather_card.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home_bottom_sheet.L125C28.TransitAlertCenter.usage` | home | HomeBottomSheet | TransitAlertCenter | (未命名 TransitAlertCenter) | 共用元件實例 | `(實例)` | 在 HomeBottomSheet 中使用 TransitAlertCenter；其內部互動元件（見 lib/features/transit_alerts/data/widgets/transit_alert_center.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home_map.L38C16.GoogleMap.inherent` | home | HomeMap | GoogleMap | (未命名 GoogleMap) | 地圖縮放／拖曳 | `(內建)` | 地圖可縮放、拖曳，Marker 可點擊 | 未測試 |
| `home.home_map.L38C16.GoogleMap.onMapCreated` | home | HomeMap | GoogleMap | (未命名 GoogleMap) | 地圖載入 | `onMapCreated` | 委派：執行使用端傳入的 `onMapCreated`（行為見各使用位置的「實例」項目） | 未測試 |
| `home.transport_grid.L106C14.ListView.inherent` | home | TransportGrid | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `home.transport_grid.L152C22.PageView.onPageChanged` | home | TransportGrid | PageView | (未命名 PageView) | 左右滑動切頁 | `onPageChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `home.transport_grid.L208C14.InkWell.onTap` | home | TransportGrid | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 Bus、route:route | 未測試 |
| `home.transport_grid.L263C14.InkWell.onTap` | home | TransportGrid | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 Bus、route:route | 未測試 |
| `home.transport_grid.L335C66.Bus.usage` | home | TransportGrid | Bus | (未命名 Bus) | 頁面內嵌（實例） | `(實例)` | 於 TransportGrid 內嵌 Bus，其互動元件在此情境下皆可操作 | 未測試 |

### metro（86）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `metro.metro_page.L92C15.AppCustomBar.usage` | metro | Metro | AppCustomBar | {s.title} | 共用元件實例 | `(實例)` | 在 Metro 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L95C11.ƒappBarActionButton.onPressed` | metro | Metro | ƒappBarActionButton | Icon(refresh_rounded) | 點擊 | `onPressed` | 呼叫 MetroProvider.load()；載入／查詢資料 | 未測試 |
| `metro.metro_page.L103C13.GestureDetector.onTap` | metro | Metro | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 收起鍵盤 | 未測試 |
| `metro.metro_page.L108C36.MetroErrorView.usage` | metro | Metro | MetroErrorView | (未命名 MetroErrorView) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroErrorView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L125C11.MetroNoticeBar.usage` | metro | Metro | MetroNoticeBar | Icon(cloud_off_rounded) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroNoticeBar；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L131C75.MetroSystemDropdown.usage` | metro | Metro | MetroSystemDropdown | (未命名 MetroSystemDropdown) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroSystemDropdown；其內部互動元件（見 lib/features/metro/data/widgets/metro_header.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L132C75.MetroSearchSection.usage` | metro | Metro | MetroSearchSection | (未命名 MetroSearchSection) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroSearchSection；其內部互動元件（見 lib/features/metro/data/widgets/metro_header.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L143C23._PageTabBar.usage` | metro | Metro | _PageTabBar | (未命名 _PageTabBar) | 共用元件實例 | `(實例)` | 在 Metro 中使用 _PageTabBar；其內部互動元件（見 lib/features/metro/data/pages/metro_page.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L145C32.TabBarView.inherent` | metro | Metro | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `metro.metro_page.L150C29.MetroGeoMap.usage` | metro | Metro | MetroGeoMap | (未命名 MetroGeoMap) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroGeoMap；其內部互動元件（見 lib/features/metro/data/widgets/metro_geo_map.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L151C29.MetroPlanTab.usage` | metro | Metro | MetroPlanTab | (未命名 MetroPlanTab) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroPlanTab；其內部互動元件（見 lib/features/metro/data/widgets/metro_plan_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L152C29.MetroLinesTab.usage` | metro | Metro | MetroLinesTab | (未命名 MetroLinesTab) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroLinesTab；其內部互動元件（見 lib/features/metro/data/widgets/metro_lines_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L153C35.MetroNearbyTab.usage` | metro | Metro | MetroNearbyTab | (未命名 MetroNearbyTab) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroNearbyTab；其內部互動元件（見 lib/features/metro/data/widgets/metro_nearby_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L160C17.MetroSuggestionsOverlay.usage` | metro | Metro | MetroSuggestionsOverlay | (未命名 MetroSuggestionsOverlay) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroSuggestionsOverlay；其內部互動元件（見 lib/features/metro/data/widgets/metro_suggestions.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L190C12.MetroTabBar.usage` | metro | _PageTabBar | MetroTabBar | (未命名 MetroTabBar) | 共用元件實例 | `(實例)` | 在 _PageTabBar 中使用 MetroTabBar；其內部互動元件（見 lib/features/metro/data/widgets/metro_tab_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_board_view_model.L27C18.PeriodicRefresher.onRefresh` | metro | MetroStationBoardViewModel | PeriodicRefresher | (未命名 PeriodicRefresher) | 下拉刷新 | `onRefresh` | 更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `metro.metro_geo_map.L199C28.MetroEmptyView.usage` | metro | MetroGeoMap | MetroEmptyView | Icon(map_outlined) | 共用元件實例 | `(實例)` | 在 MetroGeoMap 中使用 MetroEmptyView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_geo_map.L240C13.InteractiveViewer.inherent` | metro | MetroGeoMap | InteractiveViewer | (未命名 InteractiveViewer) | 縮放／拖曳 | `(內建)` | 雙指縮放與拖曳 | 未測試 |
| `metro.metro_geo_map.L246C22.GestureDetector.onTapUp` | metro | MetroGeoMap | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTapUp` | 捲動／移動畫面或地圖 | 未測試 |
| `metro.metro_geo_map.L283C19.IconButton.onPressed` | metro | MetroGeoMap | IconButton | Icon(add) | 點擊 | `onPressed` | 捲動／移動畫面或地圖 | 未測試 |
| `metro.metro_geo_map.L285C19.IconButton.onPressed` | metro | MetroGeoMap | IconButton | Icon(remove) | 點擊 | `onPressed` | 捲動／移動畫面或地圖 | 未測試 |
| `metro.metro_geo_map.L287C19.IconButton.onPressed` | metro | MetroGeoMap | IconButton | Icon(center_focus_strong) | 點擊 | `onPressed` | 捲動／移動畫面或地圖 | 未測試 |
| `metro.metro_geo_map.L297C24._PlanChip.onTap` | metro | MetroGeoMap | _PlanChip | (未命名 _PlanChip) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onOpenPlan`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_geo_map.L304C24.MetroNoticeBar.usage` | metro | MetroGeoMap | MetroNoticeBar | Icon(hourglass_empty_rounded) | 共用元件實例 | `(實例)` | 在 MetroGeoMap 中使用 MetroNoticeBar；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_geo_map.L370C14.InkWell.onTap` | metro | _PlanChip | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_header.L56C26.DropdownButton.inherent` | metro | MetroSystemDropdown | DropdownButton | Icon(keyboard_arrow_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `metro.metro_header.L56C26.DropdownButton.onChanged` | metro | MetroSystemDropdown | DropdownButton | Icon(keyboard_arrow_down_rounded) | 選擇 | `onChanged` | 呼叫 MetroProvider.selectSystem()；更新選取／切換狀態 | 未測試 |
| `metro.metro_header.L152C22.DropdownButton.inherent` | metro | MetroSearchSection | DropdownButton | Icon(keyboard_arrow_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `metro.metro_header.L152C22.DropdownButton.onChanged` | metro | MetroSearchSection | DropdownButton | Icon(keyboard_arrow_down_rounded) | 選擇 | `onChanged` | 呼叫 MetroProvider.selectLine()；更新選取／切換狀態 | 未測試 |
| `metro.metro_header.L176C22.TextField.onChanged` | metro | MetroSearchSection | TextField | Icon(search_rounded) | 輸入 | `onChanged` | 委派：執行使用端傳入的 `setQuery`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_header.L192C30.IconButton.onPressed` | metro | MetroSearchSection | IconButton | Icon(close_rounded) | 點擊 | `onPressed` | 呼叫 MetroProvider.setQuery()；更新選取／切換狀態；變更輸入框內容 `destructive` | 未測試 |
| `metro.metro_lines_tab.L22C51.MetroEmptyView.usage` | metro | MetroLinesTab | MetroEmptyView | (未命名 MetroEmptyView) | 共用元件實例 | `(實例)` | 在 MetroLinesTab 中使用 MetroEmptyView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_lines_tab.L27C12.ListView.inherent` | metro | MetroLinesTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_lines_tab.L32C32._LineCard.usage` | metro | MetroLinesTab | _LineCard | (未命名 _LineCard) | 共用元件實例 | `(實例)` | 在 MetroLinesTab 中使用 _LineCard；其內部互動元件（見 lib/features/metro/data/widgets/metro_lines_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_lines_tab.L125C14.InkWell.onTap` | metro | _LineCard | InkWell | Icon(map_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onShow`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_lines_tab.L160C15.IconButton.onPressed` | metro | _LineCard | IconButton | Icon(map_rounded) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onShow`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_nearby_tab.L53C17._LocationProblem.usage` | metro | MetroNearbyTab | _LocationProblem | (未命名 _LocationProblem) | 共用元件實例 | `(實例)` | 在 MetroNearbyTab 中使用 _LocationProblem；其內部互動元件（見 lib/features/metro/data/widgets/metro_nearby_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_nearby_tab.L55C17.AppEmptyState.usage` | metro | MetroNearbyTab | AppEmptyState | Icon(location_searching_rounded) | 共用元件實例 | `(實例)` | 在 MetroNearbyTab 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_nearby_tab.L58C17.OutlinedButton.onPressed` | metro | MetroNearbyTab | OutlinedButton | 重新定位 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `relocate`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_nearby_tab.L66C17.ListView.inherent` | metro | MetroNearbyTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_nearby_tab.L71C32._StationCard.usage` | metro | MetroNearbyTab | _StationCard | (未命名 _StationCard) | 共用元件實例 | `(實例)` | 在 MetroNearbyTab 中使用 _StationCard；其內部互動元件（見 lib/features/metro/data/widgets/metro_nearby_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_nearby_tab.L76C46._StationCard.usage` | metro | MetroNearbyTab | _StationCard | (未命名 _StationCard) | 共用元件實例 | `(實例)` | 在 MetroNearbyTab 中使用 _StationCard；其內部互動元件（見 lib/features/metro/data/widgets/metro_nearby_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_nearby_tab.L89C20.TextButton.onPressed` | metro | MetroNearbyTab | TextButton | 重新定位 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `relocate`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_nearby_tab.L117C14.InkWell.onTap` | metro | _StationCard | InkWell | Icon(subway_rounded) | 點擊 | `onTap` | 待人工確認：=> showMetroGroupSheet(context, g.id) ⚠️ | 未測試 |
| `metro.metro_nearby_tab.L156C12.AppLoadingError.usage` | metro | _LocationProblem | AppLoadingError | Icon(location_off_rounded) | 共用元件實例 | `(實例)` | 在 _LocationProblem 中使用 AppLoadingError；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L29C12.ListView.inherent` | metro | MetroPlanTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_plan_tab.L32C9._EndpointCard.onTap` | metro | MetroPlanTab | _EndpointCard | {s.startPoint} | 點擊 | `onTap` | 開啟 BottomSheet | 未測試 |
| `metro.metro_plan_tab.L41C18.IconButton.onPressed` | metro | MetroPlanTab | IconButton | Icon(swap_vert_rounded) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `swapEndpoints`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_plan_tab.L47C9._EndpointCard.onTap` | metro | MetroPlanTab | _EndpointCard | {s.endPoint} | 點擊 | `onTap` | 開啟 BottomSheet | 未測試 |
| `metro.metro_plan_tab.L57C20.TextButton.onPressed` | metro | MetroPlanTab | TextButton | {s.clear} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `clearRoute`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_plan_tab.L67C20.MetroEmptyView.usage` | metro | MetroPlanTab | MetroEmptyView | Icon(alt_route_rounded) | 共用元件實例 | `(實例)` | 在 MetroPlanTab 中使用 MetroEmptyView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L70C11._PlanResult.usage` | metro | MetroPlanTab | _PlanResult | (未命名 _PlanResult) | 共用元件實例 | `(實例)` | 在 MetroPlanTab 中使用 _PlanResult；其內部互動元件（見 lib/features/metro/data/widgets/metro_plan_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L74C20.MetroEmptyView.usage` | metro | MetroPlanTab | MetroEmptyView | Icon(alt_route_rounded) | 共用元件實例 | `(實例)` | 在 MetroPlanTab 中使用 MetroEmptyView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L95C14.InkWell.onTap` | metro | _EndpointCard | InkWell | Icon(search_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_plan_tab.L169C15.FilledButton.onPressed` | metro | _PlanResult | FilledButton | {s.showOnMap} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onShowOnMap`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_plan_tab.L175C32._LegCard.usage` | metro | _PlanResult | _LegCard | (未命名 _LegCard) | 共用元件實例 | `(實例)` | 在 _PlanResult 中使用 _LegCard；其內部互動元件（見 lib/features/metro/data/widgets/metro_plan_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L230C22.ExpansionTile.inherent` | metro | _LegCard | ExpansionTile | (未命名 ExpansionTile) | 展開／收合 | `(內建)` | 點擊展開／收合內容 | 未測試 |
| `metro.metro_plan_tab.L309C10.BottomSheet.showModalBottomSheet` | metro | (top-level) | BottomSheet | (showModalBottomSheet) | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet；開啟 BottomSheet | 未測試 |
| `metro.metro_plan_tab.L316C14._PickerSheet.usage` | metro | (top-level) | _PickerSheet | (未命名 _PickerSheet) | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 _PickerSheet；其內部互動元件（見 lib/features/metro/data/widgets/metro_plan_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L367C24.TextField.onChanged` | metro | _PickerSheet | TextField | Icon(search_rounded) | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `metro.metro_plan_tab.L390C21.MetroEmptyView.usage` | metro | _PickerSheet | MetroEmptyView | (未命名 MetroEmptyView) | 共用元件實例 | `(實例)` | 在 _PickerSheet 中使用 MetroEmptyView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L391C21.ListView.inherent` | metro | _PickerSheet | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_plan_tab.L393C52.MetroGroupTile.onTap` | metro | _PickerSheet | MetroGroupTile | (未命名 MetroGroupTile) | 點擊 | `onTap` | 關閉並回傳結果；更新選取／切換狀態 `closes` | 未測試 |
| `metro.metro_state_views.L25C12.AppLoadingError.usage` | metro | MetroErrorView | AppLoadingError | (未命名 AppLoadingError) | 共用元件實例 | `(實例)` | 在 MetroErrorView 中使用 AppLoadingError；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_state_views.L40C12.AppEmptyState.usage` | metro | MetroEmptyView | AppEmptyState | {icon} | 共用元件實例 | `(實例)` | 在 MetroEmptyView 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_state_views.L66C56.TextButton.onPressed` | metro | MetroNoticeBar | TextButton | (未命名 TextButton) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onAction`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_station_board_section.L46C11.TextButton.onPressed` | metro | MetroStationBoardSection | TextButton | 重試 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `load`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_station_sheet.L29C10.BottomSheet.showModalBottomSheet` | metro | (top-level) | BottomSheet | (showModalBottomSheet) | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet；開啟 BottomSheet；載入／查詢資料 | 未測試 |
| `metro.metro_station_sheet.L45C20.MetroStationBoardViewModel.usage` | metro | (top-level) | MetroStationBoardViewModel | (未命名 MetroStationBoardViewModel) | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 MetroStationBoardViewModel；其內部互動元件（見 lib/features/metro/data/state/metro_station_board_view_model.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L49C14.MetroGroupSheet.usage` | metro | (top-level) | MetroGroupSheet | (未命名 MetroGroupSheet) | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 MetroGroupSheet；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_sheet.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L105C14.SingleChildScrollView.inherent` | metro | MetroGroupSheet | SingleChildScrollView | 座標 {lat}, {lng} | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_station_sheet.L133C17.FavoriteStationButton.usage` | metro | MetroGroupSheet | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 MetroGroupSheet 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L186C26.FilledButton.onPressed` | metro | MetroGroupSheet | FilledButton | {s.setStart} | 點擊 | `onPressed` | 關閉並回傳結果；呼叫 provider.setStartGroup()；更新選取／切換狀態 `closes` | 未測試 |
| `metro.metro_station_sheet.L197C26.OutlinedButton.onPressed` | metro | MetroGroupSheet | OutlinedButton | {s.setEnd} | 點擊 | `onPressed` | 關閉並回傳結果；呼叫 provider.setEndGroup()；更新選取／切換狀態 `closes` | 未測試 |
| `metro.metro_station_sheet.L210C13.MetroStationBoardSection.usage` | metro | MetroGroupSheet | MetroStationBoardSection | (未命名 MetroStationBoardSection) | 共用元件實例 | `(實例)` | 在 MetroGroupSheet 中使用 MetroStationBoardSection；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_board_section.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L249C28.MetroErrorView.usage` | metro | MetroGroupSheet | MetroErrorView | (未命名 MetroErrorView) | 共用元件實例 | `(實例)` | 在 MetroGroupSheet 中使用 MetroErrorView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L265C24._DetailBody.usage` | metro | MetroGroupSheet | _DetailBody | (未命名 _DetailBody) | 共用元件實例 | `(實例)` | 在 MetroGroupSheet 中使用 _DetailBody；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_sheet.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L429C44._MapLinks.usage` | metro | _DetailBody | _MapLinks | {s.stationMaps} | 共用元件實例 | `(實例)` | 在 _DetailBody 中使用 _MapLinks；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_sheet.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L431C38._MapLinks.usage` | metro | _DetailBody | _MapLinks | {s.interiorMaps} | 共用元件實例 | `(實例)` | 在 _DetailBody 中使用 _MapLinks；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_sheet.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L440C22.ExpansionTile.inherent` | metro | _DetailBody | ExpansionTile | ${s.modeLabel(e.key)} (${e.value.length}) | 展開／收合 | `(內建)` | 點擊展開／收合內容 | 未測試 |
| `metro.metro_station_sheet.L519C13.TextButton.onPressed` | metro | _MapLinks | TextButton | Icon(map_outlined) | 點擊 | `onPressed` | 待人工確認：=> openExternalLink(context, Uri.parse(m.url)) ⚠️ | 未測試 |
| `metro.metro_suggestions.L34C14.ListTile.onTap` | metro | MetroGroupTile | ListTile | Icon(place) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_suggestions.L89C15.ListView.inherent` | metro | MetroSuggestionsOverlay | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_suggestions.L92C46.MetroGroupTile.onTap` | metro | MetroSuggestionsOverlay | MetroGroupTile | (未命名 MetroGroupTile) | 點擊 | `onTap` | 待人工確認：=> onPick(results[i]) ⚠️ | 未測試 |
| `metro.metro_tab_bar.L39C26._TabButton.onTap` | metro | MetroTabBar | _TabButton | (未命名 _TabButton) | 點擊 | `onTap` | 捲動／移動畫面或地圖 | 未測試 |
| `metro.metro_tab_bar.L69C16.InkWell.onTap` | metro | _TabButton | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |

### mileage（20）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `mileage.mileage_page.L221C53.RailQrScannerPage.usage` | mileage | MileagePage | RailQrScannerPage | (未命名 RailQrScannerPage) | 頁面內嵌（實例） | `(實例)` | 於 MileagePage 內嵌 RailQrScannerPage，其互動元件在此情境下皆可操作 | 未測試 |
| `mileage.mileage_page.L501C35.SnackBar.showSnackBar` | mileage | MileagePage | SnackBar | (ScaffoldMessenger.of(context)showSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `mileage.mileage_page.L524C15.AppCustomBar.usage` | mileage | MileagePage | AppCustomBar | 鐵道與航空里程 | 共用元件實例 | `(實例)` | 在 MileagePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_page.L529C13.RefreshIndicator.onRefresh` | mileage | MileagePage | RefreshIndicator | (未命名 RefreshIndicator) | 下拉刷新 | `onRefresh` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `mileage.mileage_page.L531C22.ListView.inherent` | mileage | MileagePage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `mileage.mileage_page.L618C12.SegmentedButton.onSelectionChanged` | mileage | MileagePage | SegmentedButton | (未命名 SegmentedButton) | 選擇 | `onSelectionChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `mileage.mileage_page.L671C11.SegmentedButton.onSelectionChanged` | mileage | MileagePage | SegmentedButton | (未命名 SegmentedButton) | 選擇 | `onSelectionChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `mileage.mileage_page.L709C24.InkWell.onTap` | mileage | MileagePage | InkWell | 時間 | 點擊 | `onTap` | 開啟 DatePicker；開啟 TimePicker；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `mileage.mileage_page.L711C40.DatePicker.showDatePicker` | mileage | MileagePage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `mileage.mileage_page.L719C40.TimePicker.showTimePicker` | mileage | MileagePage | TimePicker | (showTimePicker) | 彈出視窗 | `showTimePicker` | 開啟 TimePicker；開啟 TimePicker | 未測試 |
| `mileage.mileage_page.L746C24.FilledButton.onPressed` | mileage | MileagePage | FilledButton | 掃描 QR | 點擊 | `onPressed` | 導航至 RailQrScannerPage；開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 `destructive` | 未測試 |
| `mileage.mileage_page.L754C24.OutlinedButton.onPressed` | mileage | MileagePage | OutlinedButton | 新增紀錄 | 點擊 | `onPressed` | 開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料；寫入偏好設定 `destructive` | 未測試 |
| `mileage.mileage_page.L809C24.InkWell.onTap` | mileage | MileagePage | InkWell | 搭乘日期 | 點擊 | `onTap` | 開啟 DatePicker；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `mileage.mileage_page.L811C40.DatePicker.showDatePicker` | mileage | MileagePage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `mileage.mileage_page.L840C20.FilledButton.onPressed` | mileage | MileagePage | FilledButton | 新增航空紀錄 | 點擊 | `onPressed` | 開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 `destructive` | 未測試 |
| `mileage.mileage_page.L852C12.TextField.inherent` | mileage | MileagePage | TextField | (未命名 TextField) | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `mileage.mileage_page.L912C12.Dismissible.onDismissed` | mileage | MileagePage | Dismissible | 台鐵 | 滑動刪除 | `onDismissed` | 更新頁面狀態（setState）；更新選取／切換狀態 `destructive` | 未測試 |
| `mileage.mileage_page.L949C12.Dismissible.onDismissed` | mileage | MileagePage | Dismissible | ${record.airline} ${record.flightNo} | 滑動刪除 | `onDismissed` | 更新頁面狀態（setState）；更新選取／切換狀態 `destructive` | 未測試 |
| `mileage.mileage_page.L997C15.AppCustomBar.usage` | mileage | RailQrScannerPage | AppCustomBar | 掃描車票 QR | 共用元件實例 | `(實例)` | 在 RailQrScannerPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_page.L1000C13.MobileScanner.inherent` | mileage | RailQrScannerPage | MobileScanner | (未命名 MobileScanner) | 相機掃描 | `(內建)` | 開啟相機掃描條碼（需實機） `camera` | 未測試 |

### nearby_stations（63）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `nearby_stations.nearby_stations_page.L142C16.NearbyDeparturesViewModel.usage` | nearby_stations | NearbyStationsPage | NearbyDeparturesViewModel | (未命名 NearbyDeparturesViewModel) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 NearbyDeparturesViewModel；其內部互動元件（見 lib/features/nearby_stations/data/state/nearby_departures_view_model.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L347C22.Marker.onTap` | nearby_stations | NearbyStationsPage | Marker | (未命名 Marker) | 點擊地圖 Marker | `onTap` | 更新選取值（ValueNotifier）；更新選取／切換狀態；捲動／移動畫面或地圖 `destructive` | 未測試 |
| `nearby_stations.nearby_stations_page.L513C28.ƒmap.onMapCreated` | nearby_stations | NearbyStationsPage | ƒmap | (未命名 ƒmap) | 地圖載入 | `onMapCreated` | 待人工確認：{_mapController = controller;} ⚠️ | 未測試 |
| `nearby_stations.nearby_stations_page.L534C13.DraggableScrollableSheet.inherent` | nearby_stations | NearbyStationsPage | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `nearby_stations.nearby_stations_page.L547C30.GestureDetector.onPanUpdate` | nearby_stations | NearbyStationsPage | GestureDetector | (未命名 GestureDetector) | 拖曳 | `onPanUpdate` | 捲動／移動畫面或地圖 | 未測試 |
| `nearby_stations.nearby_stations_page.L588C31.TabWidget.usage` | nearby_stations | NearbyStationsPage | TabWidget | (未命名 TabWidget) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 TabWidget；其內部互動元件（見 lib/core/widgets/tab.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L611C42.PageView.inherent` | nearby_stations | NearbyStationsPage | PageView | (未命名 PageView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `nearby_stations.nearby_stations_page.L626C50.NearbyFastestSection.onTap` | nearby_stations | NearbyStationsPage | NearbyFastestSection | (未命名 NearbyFastestSection) | 點擊 | `onTap` | 更新選取值（ValueNotifier） | 未測試 |
| `nearby_stations.nearby_stations_page.L638C50.SingleChildScrollView.inherent` | nearby_stations | NearbyStationsPage | SingleChildScrollView | 找不到附近的站牌 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_stations_page.L688C57.ElevatedButton.onPressed` | nearby_stations | NearbyStationsPage | ElevatedButton | 重試 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `nearby_stations.nearby_stations_page.L833C50.SingleChildScrollView.inherent` | nearby_stations | NearbyStationsPage | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_stations_page.L835C52.NearbyMetroList.usage` | nearby_stations | NearbyStationsPage | NearbyMetroList | (未命名 NearbyMetroList) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 NearbyMetroList；其內部互動元件（見 lib/features/nearby_stations/data/widgets/nearby_metro_section.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L850C50.SingleChildScrollView.inherent` | nearby_stations | NearbyStationsPage | SingleChildScrollView | 找不到附近的站牌 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_stations_page.L893C57.ElevatedButton.onPressed` | nearby_stations | NearbyStationsPage | ElevatedButton | 重試 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `nearby_stations.nearby_stations_page.L940C66.NearbyStationCard.onTap` | nearby_stations | NearbyStationsPage | NearbyStationCard | Icon(train_rounded) | 點擊 | `onTap` | 導航至 StationPage | 未測試 |
| `nearby_stations.nearby_stations_page.L975C65.FavoriteStationButton.usage` | nearby_stations | NearbyStationsPage | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1010C75.StationPage.usage` | nearby_stations | NearbyStationsPage | StationPage | (未命名 StationPage) | 頁面內嵌（實例） | `(實例)` | 於 NearbyStationsPage 內嵌 StationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1061C50.NearbyHsrList.usage` | nearby_stations | NearbyStationsPage | NearbyHsrList | (未命名 NearbyHsrList) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 NearbyHsrList；其內部互動元件（見 lib/features/nearby_stations/data/widgets/nearby_hsr_section.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1098C24.InkWell.onTap` | nearby_stations | NearbyStationsPage | InkWell | Icon(refresh_rounded) | 點擊 | `onTap` | 更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `nearby_stations.nearby_stations_page.L1169C12.GestureDetector.onHorizontalDragEnd` | nearby_stations | NearbyStationsPage | GestureDetector | Icon(directions_bus_rounded) | 水平滑動 | `onHorizontalDragEnd` | 更新選取值（ValueNotifier） | 未測試 |
| `nearby_stations.nearby_stations_page.L1169C12.GestureDetector.onTap` | nearby_stations | NearbyStationsPage | GestureDetector | Icon(directions_bus_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onCardTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_stations_page.L1178C14.NearbyStationCard.onTap` | nearby_stations | NearbyStationsPage | NearbyStationCard | Icon(directions_bus_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onCardTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_stations_page.L1238C18.BusStopList.usage` | nearby_stations | NearbyStationsPage | BusStopList | {_stopName.value} | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 BusStopList；其內部互動元件（見 lib/features/nearby_stations/data/pages/nearby_stations_page.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1254C17.NearbyMetroStationDetail.usage` | nearby_stations | NearbyStationsPage | NearbyMetroStationDetail | (未命名 NearbyMetroStationDetail) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 NearbyMetroStationDetail；其內部互動元件（見 lib/features/nearby_stations/data/widgets/nearby_metro_section.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1523C18.AppErrorView.usage` | nearby_stations | BusStopList | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 BusStopList 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1554C24.AppCustomBar.usage` | nearby_stations | BusStopList | AppCustomBar | Icon(close_rounded) | 共用元件實例 | `(實例)` | 在 BusStopList 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1559C28.IconButton.onPressed` | nearby_stations | BusStopList | IconButton | Icon(close_rounded) | 點擊 | `onPressed` | 待人工確認：{if (_indexNotifier.value > 0) {_indexNotifier.value--; _NearbyStationsPageState… `destructive` ⚠️ | 未測試 |
| `nearby_stations.nearby_stations_page.L1578C30.IconButton.onPressed` | nearby_stations | BusStopList | IconButton | Icon(refresh_rounded) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `nearby_stations.nearby_stations_page.L1598C30.PopupMenuButton.inherent` | nearby_stations | BusStopList | PopupMenuButton | Icon(more_vert_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `nearby_stations.nearby_stations_page.L1598C30.PopupMenuButton.onSelected` | nearby_stations | BusStopList | PopupMenuButton | Icon(more_vert_rounded) | 選擇 | `onSelected` | 開啟 Dialog；開啟 QuickAlert 對話框 | 未測試 |
| `nearby_stations.nearby_stations_page.L1680C22.TabBarView.inherent` | nearby_stations | BusStopList | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `nearby_stations.nearby_stations_page.L1706C34.AppErrorView.usage` | nearby_stations | BusStopList | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 BusStopList 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1784C28.GestureDetector.onTap` | nearby_stations | BusStopList | GestureDetector | {label} | 點擊 | `onTap` | 切換分頁；捲動／移動畫面或地圖 | 未測試 |
| `nearby_stations.nearby_stations_page.L1870C12.RefreshIndicator.onRefresh` | nearby_stations | BusStopList | RefreshIndicator | 未知 | 下拉刷新 | `onRefresh` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `nearby_stations.nearby_stations_page.L1899C26.InkWell.onTap` | nearby_stations | BusStopList | InkWell | 未知 | 點擊 | `onTap` | 導航至 BusTime | 未測試 |
| `nearby_stations.nearby_stations_page.L1912C49.BusTime.usage` | nearby_stations | BusStopList | BusTime | (未命名 BusTime) | 頁面內嵌（實例） | `(實例)` | 於 BusStopList 內嵌 BusTime，其互動元件在此情境下皆可操作 | 未測試 |
| `nearby_stations.nearby_stations_page.L2070C5.Dialog.showDialog` | nearby_stations | BusStopList | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果；更新選取值（ValueNotifier） `closes` | 未測試 |
| `nearby_stations.nearby_stations_page.L2158C16.InkWell.onTap` | nearby_stations | BusStopList | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 關閉並回傳結果；更新選取值（ValueNotifier） `closes` | 未測試 |
| `nearby_stations.nearby_departures_view_model.L23C9.PeriodicRefresher.onRefresh` | nearby_stations | NearbyDeparturesViewModel | PeriodicRefresher | (未命名 PeriodicRefresher) | 下拉刷新 | `onRefresh` | 載入／查詢資料 | 未測試 |
| `nearby_stations.nearby_fastest_section.L52C17.AppErrorView.usage` | nearby_stations | NearbyFastestSection | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 NearbyFastestSection 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_fastest_section.L59C18._Results.onTap` | nearby_stations | NearbyFastestSection | _Results | (未命名 _Results) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_fastest_section.L67C16.RefreshIndicator.onRefresh` | nearby_stations | NearbyFastestSection | RefreshIndicator | (未命名 RefreshIndicator) | 下拉刷新 | `onRefresh` | 委派：執行使用端傳入的 `refresh`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_fastest_section.L69C18.ListView.inherent` | nearby_stations | NearbyFastestSection | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_fastest_section.L147C20.AppErrorView.usage` | nearby_stations | _Results | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 _Results 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_fastest_section.L162C13._DepartureCard.onTap` | nearby_stations | _Results | _DepartureCard | (未命名 _DepartureCard) | 點擊 | `onTap` | 待人工確認：=> onTap!(item) ⚠️ | 未測試 |
| `nearby_stations.nearby_fastest_section.L215C12.NearbyStationCard.onTap` | nearby_stations | _DepartureCard | NearbyStationCard | 往 {destination} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_hsr_section.L31C12.SingleChildScrollView.inherent` | nearby_stations | NearbyHsrList | SingleChildScrollView | 附近 60 公里內沒有高鐵站 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_hsr_section.L45C22.AppErrorView.usage` | nearby_stations | NearbyHsrList | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 NearbyHsrList 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_hsr_section.L81C12.NearbyStationCard.onTap` | nearby_stations | NearbyHsrList | NearbyStationCard | {title} | 點擊 | `onTap` | 導航至 HsrStationPage | 未測試 |
| `nearby_stations.nearby_hsr_section.L90C13.FavoriteStationButton.usage` | nearby_stations | NearbyHsrList | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 NearbyHsrList 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_hsr_section.L99C33.HsrStationPage.usage` | nearby_stations | NearbyHsrList | HsrStationPage | (未命名 HsrStationPage) | 頁面內嵌（實例） | `(實例)` | 於 NearbyHsrList 內嵌 HsrStationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `nearby_stations.nearby_metro_section.L86C19.FilledButton.onPressed` | nearby_stations | NearbyMetroList | FilledButton | 重試 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onRetry`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_metro_section.L112C17.NearbyMetroStationCard.onTap` | nearby_stations | NearbyMetroList | NearbyMetroStationCard | (未命名 NearbyMetroStationCard) | 點擊 | `onTap` | 待人工確認：=> onStationTap(catalog, s) ⚠️ | 未測試 |
| `nearby_stations.nearby_metro_section.L143C24.MetroStationBoardViewModel.usage` | nearby_stations | NearbyMetroStationCard | MetroStationBoardViewModel | (未命名 MetroStationBoardViewModel) | 共用元件實例 | `(實例)` | 在 NearbyMetroStationCard 中使用 MetroStationBoardViewModel；其內部互動元件（見 lib/features/metro/data/state/metro_station_board_view_model.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_metro_section.L149C14._CardBody.onTap` | nearby_stations | NearbyMetroStationCard | _CardBody | (未命名 _CardBody) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_metro_section.L175C12.NearbyStationCard.onTap` | nearby_stations | _CardBody | NearbyStationCard | {name} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_metro_section.L368C24.MetroStationBoardViewModel.usage` | nearby_stations | NearbyMetroStationDetail | MetroStationBoardViewModel | (未命名 MetroStationBoardViewModel) | 共用元件實例 | `(實例)` | 在 NearbyMetroStationDetail 中使用 MetroStationBoardViewModel；其內部互動元件（見 lib/features/metro/data/state/metro_station_board_view_model.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_metro_section.L375C11.AppCustomBar.usage` | nearby_stations | NearbyMetroStationDetail | AppCustomBar | Icon(close_rounded) | 共用元件實例 | `(實例)` | 在 NearbyMetroStationDetail 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_metro_section.L381C19.IconButton.onPressed` | nearby_stations | NearbyMetroStationDetail | IconButton | Icon(close_rounded) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onClose`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_metro_section.L390C20.ListView.inherent` | nearby_stations | NearbyMetroStationDetail | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_metro_section.L419C17.MetroStationBoardSection.usage` | nearby_stations | NearbyMetroStationDetail | MetroStationBoardSection | (未命名 MetroStationBoardSection) | 共用元件實例 | `(實例)` | 在 NearbyMetroStationDetail 中使用 MetroStationBoardSection；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_board_section.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_metro_section.L433C52.FavoriteStationButton.usage` | nearby_stations | (top-level) | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_station_card.L53C16.InkWell.onTap` | nearby_stations | NearbyStationCard | InkWell | Icon(chevron_right_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |

### notification（4）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `notification.notification_page.L56C15.AppCustomBar.usage` | notification | NotificationPage | AppCustomBar | 通知中心 | 共用元件實例 | `(實例)` | 在 NotificationPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `notification.notification_page.L76C14.SingleChildScrollView.inherent` | notification | NotificationPage | SingleChildScrollView | 暫無新通知 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `notification.notification_page.L152C18.ListView.inherent` | notification | NotificationPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `notification.notification_page.L229C16.InkWell.onTap` | notification | NotificationPage | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 待人工確認：=> _handleNotificationTap(notification) ⚠️ | 未測試 |

### parking（23）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `parking.parking_page.L390C14.Marker.onTap` | parking | Parking | Marker | (未命名 Marker) | 點擊地圖 Marker | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；捲動／移動畫面或地圖；載入／查詢資料 | 未測試 |
| `parking.parking_page.L484C17.AppCustomBar.usage` | parking | Parking | AppCustomBar | 停車資訊 | 共用元件實例 | `(實例)` | 在 Parking 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `parking.parking_page.L509C19.ƒmap.onMapCreated` | parking | Parking | ƒmap | (未命名 ƒmap) | 地圖載入 | `onMapCreated` | 待人工確認：{_mapController = controller;} ⚠️ | 未測試 |
| `parking.parking_page.L531C16.DropdownButton.inherent` | parking | Parking | DropdownButton | Icon(keyboard_arrow_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `parking.parking_page.L531C16.DropdownButton.onChanged` | parking | Parking | DropdownButton | Icon(keyboard_arrow_down_rounded) | 選擇 | `onChanged` | 呼叫 parkingProvider.offStreetCarParks()；呼叫 parkingProvider.liveStatus()；更新頁面狀態（setState）；更新選取值（ValueNotifier）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `parking.parking_page.L618C12.DraggableScrollableSheet.inherent` | parking | Parking | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `parking.parking_page.L662C26.TextField.inherent` | parking | Parking | TextField | 搜尋站點名稱或地址 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `parking.parking_page.L679C29.IconButton.onPressed` | parking | Parking | IconButton | Icon(clear_rounded) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；捲動／移動畫面或地圖；載入／查詢資料 `destructive` | 未測試 |
| `parking.parking_page.L705C23.ListView.inherent` | parking | Parking | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `parking.parking_page.L734C16.InkWell.onTap` | parking | Parking | InkWell | 聯絡 | 點擊 | `onTap` | 導航至 StationDetailPage | 未測試 |
| `parking.parking_page.L739C39.StationDetailPage.usage` | parking | Parking | StationDetailPage | (未命名 StationDetailPage) | 頁面內嵌（實例） | `(實例)` | 於 Parking 內嵌 StationDetailPage，其互動元件在此情境下皆可操作 | 未測試 |
| `parking.parking_page.L880C30.ƒ_buildSmallActionButton.onTap` | parking | Parking | ƒ_buildSmallActionButton | 聯絡 | 點擊 | `onTap` | 待人工確認：=> StationActions.makeCall(park.phone) ⚠️ | 未測試 |
| `parking.parking_page.L889C30.ƒ_buildSmallActionButton.onTap` | parking | Parking | ƒ_buildSmallActionButton | 導航 | 點擊 | `onTap` | 待人工確認：{StationActions.openNavigation(park.lat, park.lng, parkName);} ⚠️ | 未測試 |
| `parking.parking_page.L905C30.ƒ_buildSmallActionButton.onTap` | parking | Parking | ƒ_buildSmallActionButton | 分享 | 點擊 | `onTap` | 待人工確認：=> StationActions.shareStation(park.toMap()) ⚠️ | 未測試 |
| `parking.parking_page.L1021C14.InkWell.onTap` | parking | Parking | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `parking.parking_page.L1053C14.SingleChildScrollView.inherent` | parking | Parking | SingleChildScrollView | 無法載入停車資訊，請稍後再試。 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `parking.parking_page.L1084C15.OutlinedButton.onPressed` | parking | Parking | OutlinedButton | 重新載入 | 點擊 | `onPressed` | 呼叫 parkingProvider.offStreetCarParks()；呼叫 parkingProvider.liveStatus()；呼叫 MarkerProvider.setMarkers()；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 | 未測試 |
| `parking.parking_page.L1118C15.AppCustomBar.usage` | parking | StationDetailPage | AppCustomBar | {stationName} | 共用元件實例 | `(實例)` | 在 StationDetailPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `parking.parking_page.L1122C11.IconButton.onPressed` | parking | StationDetailPage | IconButton | Icon(share_rounded) | 點擊 | `onPressed` | 待人工確認：=> StationActions.shareStation(station.toMap()) ⚠️ | 未測試 |
| `parking.parking_page.L1139C13.SingleChildScrollView.inherent` | parking | StationDetailPage | SingleChildScrollView | 基本資訊 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `parking.parking_page.L1525C11.IconButton.onPressed` | parking | StationDetailPage | IconButton | Icon(navigation_rounded) | 點擊 | `onPressed` | 待人工確認：=> StationActions.openNavigation(station.lat, station.lng, stationName) ⚠️ | 未測試 |
| `parking.parking_page.L1546C20.ElevatedButton.onPressed` | parking | StationDetailPage | ElevatedButton | 撥打電話 | 點擊 | `onPressed` | 待人工確認：=> StationActions.makeCall(station.phone) ⚠️ | 未測試 |
| `parking.parking_page.L1562C20.ElevatedButton.onPressed` | parking | StationDetailPage | ElevatedButton | 開始導航 | 點擊 | `onPressed` | 待人工確認：=> StationActions.openNavigation(station.lat, station.lng, stationName) ⚠️ | 未測試 |

### profile（17）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `profile.info_pages.L33C12.SingleChildScrollView.inherent` | profile | InfoPages | SingleChildScrollView | 登入或建立帳戶 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `profile.info_pages.L59C30.InkWell.onTap` | profile | InfoPages | InkWell | 登入或建立帳戶 | 點擊 | `onTap` | 導航至 route:user | 未測試 |
| `profile.info_pages.L142C30.IconButton.onPressed` | profile | InfoPages | IconButton | Icon(settings_rounded) | 點擊 | `onPressed` | 導航至 SettingsPage；更新選取／切換狀態 | 未測試 |
| `profile.info_pages.L152C53.SettingsPage.usage` | profile | InfoPages | SettingsPage | (未命名 SettingsPage) | 頁面內嵌（實例） | `(實例)` | 於 InfoPages 內嵌 SettingsPage，其互動元件在此情境下皆可操作 | 未測試 |
| `profile.info_pages.L192C15.ƒ_buildActionCard.onTap` | profile | InfoPages | ƒ_buildActionCard | 版本資訊 | 點擊 | `onTap` | 開啟 SnackBar；開啟 QuickAlert 對話框；關閉目前頁面／對話框；更新選取／切換狀態；複製到剪貼簿 `closes` | 未測試 |
| `profile.info_pages.L201C19.QuickAlert.onConfirmBtnTap` | profile | InfoPages | QuickAlert | 版本號：{version} 建構號：{build} | 確認 | `onConfirmBtnTap` | 開啟 SnackBar；關閉目前頁面／對話框；更新選取／切換狀態；複製到剪貼簿 `closes` | 未測試 |
| `profile.info_pages.L219C55.SnackBar.showSnackBar` | profile | InfoPages | SnackBar | Token 複製到剪貼簿 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「Token 複製到剪貼簿」 | 未測試 |
| `profile.info_pages.L238C15.ƒ_buildActionCard.onTap` | profile | InfoPages | ƒ_buildActionCard | 回報BUG 和建議 | 點擊 | `onTap` | 待人工確認：async {const url = 'https://forms.gle/CfjfDBkFe1vxeAH17'; await openExternalLink… ⚠️ | 未測試 |
| `profile.info_pages.L253C17.ƒ_buildActionCard.onTap` | profile | InfoPages | ƒ_buildActionCard | 觸發通知 | 點擊 | `onTap` | 委派：執行使用端傳入的 `testTask`（行為見各使用位置的「實例」項目） | 未測試 |
| `profile.info_pages.L278C14.InkWell.onTap` | profile | InfoPages | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 TaiwanCitiesPage、MileagePage | 未測試 |
| `profile.info_pages.L283C55.TaiwanCitiesPage.usage` | profile | InfoPages | TaiwanCitiesPage | (未命名 TaiwanCitiesPage) | 頁面內嵌（實例） | `(實例)` | 於 InfoPages 內嵌 TaiwanCitiesPage，其互動元件在此情境下皆可操作 | 未測試 |
| `profile.info_pages.L288C61.MileagePage.usage` | profile | InfoPages | MileagePage | (未命名 MileagePage) | 頁面內嵌（實例） | `(實例)` | 於 InfoPages 內嵌 MileagePage，其互動元件在此情境下皆可操作 | 未測試 |
| `profile.info_pages.L339C14.InkWell.onTap` | profile | InfoPages | InkWell | Icon(arrow_forward_ios_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `profile.taiwan_cities_page.L56C37.SnackBar.showSnackBar` | profile | TaiwanCitiesPage | SnackBar | 成功在 {city} 打卡！📍 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「成功在 {city} 打卡！📍」 | 未測試 |
| `profile.taiwan_cities_page.L73C15.AppCustomBar.usage` | profile | TaiwanCitiesPage | AppCustomBar | 探索台灣城市 | 共用元件實例 | `(實例)` | 在 TaiwanCitiesPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `profile.taiwan_cities_page.L77C13.GridView.inherent` | profile | TaiwanCitiesPage | GridView | (未命名 GridView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `profile.taiwan_cities_page.L165C22.GestureDetector.onTap` | profile | TaiwanCitiesPage | GestureDetector | Icon(beenhere_rounded) | 點擊 | `onTap` | 開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |

### railway（197）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `railway.commute_page.L118C12.RefreshIndicator.onRefresh` | railway | Commute | RefreshIndicator | (未命名 RefreshIndicator) | 下拉刷新 | `onRefresh` | 呼叫 RailwayProvider.loadSchedules()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.commute_page.L123C13.ListView.inherent` | railway | Commute | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.commute_page.L137C14.SingleChildScrollView.inherent` | railway | Commute | SingleChildScrollView | 還沒有規劃的行程 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.commute_page.L159C13.ElevatedButton.onPressed` | railway | Commute | ElevatedButton | 新增行程 | 點擊 | `onPressed` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `railway.commute_page.L181C12.Dialog.showDialog` | railway | Commute | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；開啟 SnackBar；關閉並回傳結果；呼叫 RailwayProvider.removeSchedule()；更新選取／切換狀態；載入／查詢資料 `destructive,closes` | 未測試 |
| `railway.commute_page.L298C30.ElevatedButton.onPressed` | railway | Commute | ElevatedButton | 關閉 | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `railway.commute_page.L333C12.InkWell.onTap` | railway | Commute | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 開啟 Dialog；開啟 SnackBar；關閉並回傳結果；呼叫 RailwayProvider.removeSchedule()；呼叫 RailwayProvider.loadSchedules()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 `destructive,closes` | 未測試 |
| `railway.commute_page.L346C43.SnackBar.showSnackBar` | railway | Commute | SnackBar | 行程錯誤！ | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「行程錯誤！」 | 未測試 |
| `railway.commute_page.L350C43.SnackBar.showSnackBar` | railway | Commute | SnackBar | 行程刪除成功！ | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「行程刪除成功！」 | 未測試 |
| `railway.commute_page.L353C43.SnackBar.showSnackBar` | railway | Commute | SnackBar | 行程刪除失败。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「行程刪除失败。」 | 未測試 |
| `railway.commute_page.L360C11.Dialog.showDialog` | railway | Commute | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉目前頁面／對話框；更新選取／切換狀態 `closes` | 未測試 |
| `railway.commute_page.L470C36.ElevatedButton.onPressed` | railway | Commute | ElevatedButton | 關閉 | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `railway.commute_page.L568C18.InkWell.onLongPress` | railway | Commute | InkWell | 未知路線 | 長按 | `onLongPress` | 開啟 Dialog；關閉目前頁面／對話框；更新選取／切換狀態 `destructive,closes` | 未測試 |
| `railway.commute_page.L568C18.InkWell.onTap` | railway | Commute | InkWell | 未知路線 | 點擊 | `onTap` | 導航至 BusTime；開啟 SnackBar；載入／查詢資料 | 未測試 |
| `railway.commute_page.L581C49.SnackBar.showSnackBar` | railway | Commute | SnackBar | 獲取公車路線資料失敗，請稍後再試 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「獲取公車路線資料失敗，請稍後再試」 | 未測試 |
| `railway.commute_page.L589C43.BusTime.usage` | railway | Commute | BusTime | (未命名 BusTime) | 頁面內嵌（實例） | `(實例)` | 於 Commute 內嵌 BusTime，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.commute_page.L734C5.Dialog.showDialog` | railway | Commute | Dialog | 更新失敗。 | 彈出視窗 | `showDialog` | 開啟 Dialog「更新失敗。」；開啟 Dialog；開啟 SnackBar；關閉並回傳結果；呼叫 RailwayProvider.updateSchedule() `closes` | 未測試 |
| `railway.commute_page.L772C17.TextField.inherent` | railway | Commute | TextField | 請輸入座位號 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `railway.commute_page.L797C30.ElevatedButton.onPressed` | railway | Commute | ElevatedButton | 取消 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.commute_page.L818C30.ElevatedButton.onPressed` | railway | Commute | ElevatedButton | 確認 | 點擊 | `onPressed` | 開啟 SnackBar；關閉並回傳結果；呼叫 RailwayProvider.updateSchedule() `closes` | 未測試 |
| `railway.commute_page.L835C61.SnackBar.showSnackBar` | railway | Commute | SnackBar | 更新失敗。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「更新失敗。」 | 未測試 |
| `railway.commute_page.L841C61.SnackBar.showSnackBar` | railway | Commute | SnackBar | 更新成功！ | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「更新成功！」 | 未測試 |
| `railway.commute_page.L847C61.SnackBar.showSnackBar` | railway | Commute | SnackBar | 更新失敗。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「更新失敗。」 | 未測試 |
| `railway.commute_page.L904C18.InkWell.onLongPress` | railway | Commute | InkWell | (未命名 InkWell) | 長按 | `onLongPress` | 開啟 Dialog；關閉目前頁面／對話框；更新選取／切換狀態 `destructive,closes` | 未測試 |
| `railway.commute_page.L904C18.InkWell.onTap` | railway | Commute | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 TrainSchedulePage、HSRSchedulePage；呼叫 RailwayProvider.thsrTrain() | 未測試 |
| `railway.commute_page.L917C43.TrainSchedulePage.usage` | railway | Commute | TrainSchedulePage | (未命名 TrainSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 Commute 內嵌 TrainSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.commute_page.L928C43.HSRSchedulePage.usage` | railway | Commute | HSRSchedulePage | (未命名 HSRSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 Commute 內嵌 HSRSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.commute_page.L1142C12.GestureDetector.onTap` | railway | Commute | GestureDetector | 填寫座位 | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.commute_page.L1269C9.CustomBottomNavigationBar.onTap` | railway | Commute | CustomBottomNavigationBar | (未命名 CustomBottomNavigationBar) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `railway.commute_page.L1274C18.PageView.onPageChanged` | railway | Commute | PageView | (未命名 PageView) | 左右滑動切頁 | `onPageChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.commute_page.L1340C12.GestureDetector.onTap` | railway | CustomBottomNavigationBar | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 待人工確認：=> onTap(index) ⚠️ | 未測試 |
| `railway.hsr_page.L88C15.AppCustomBar.usage` | railway | HSR | AppCustomBar | 高鐵查詢系統 | 共用元件實例 | `(實例)` | 在 HSR 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L90C17.TabBar.inherent` | railway | HSR | TabBar | (未命名 TabBar) | 分頁切換 | `(內建)` | 點擊分頁切換內容 | 未測試 |
| `railway.hsr_page.L103C13.TabBarView.inherent` | railway | HSR | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `railway.hsr_page.L106C11.TripNumberSearchPage.usage` | railway | HSR | TripNumberSearchPage | (未命名 TripNumberSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 HSR 內嵌 TripNumberSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L107C11.RouteSearchPage.usage` | railway | HSR | RouteSearchPage | (未命名 RouteSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 HSR 內嵌 RouteSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L111C11.StationSearchPage.usage` | railway | HSR | StationSearchPage | (未命名 StationSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 HSR 內嵌 StationSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L152C26.DatePicker.showDatePicker` | railway | TripNumberSearchPage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `railway.hsr_page.L190C16.SingleChildScrollView.inherent` | railway | TripNumberSearchPage | SingleChildScrollView | 高鐵車次查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_page.L216C30.TextField.onChanged` | railway | TripNumberSearchPage | TextField | 輸入高鐵車次，例如：1110 | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.hsr_page.L256C30.InkWell.onTap` | railway | TripNumberSearchPage | InkWell | Icon(calendar_today_rounded) | 點擊 | `onTap` | 開啟 DatePicker；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.hsr_page.L303C21.ƒ_buildPrimaryButton.onTap` | railway | TripNumberSearchPage | ƒ_buildPrimaryButton | 立即查詢 | 點擊 | `onTap` | 導航至 HSRSchedulePage；開啟 SnackBar；呼叫 RailwayProvider.thsrTrain() | 未測試 |
| `railway.hsr_page.L325C61.HSRSchedulePage.usage` | railway | TripNumberSearchPage | HSRSchedulePage | (未命名 HSRSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 TripNumberSearchPage 內嵌 HSRSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L370C45.ƒ_buildChip.onTap` | railway | TripNumberSearchPage | ƒ_buildChip | {context} | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L418C30.DatePicker.showDatePicker` | railway | RouteSearchPage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `railway.hsr_page.L445C30.TimePicker.showTimePicker` | railway | RouteSearchPage | TimePicker | (showTimePicker) | 彈出視窗 | `showTimePicker` | 開啟 TimePicker；開啟 TimePicker | 未測試 |
| `railway.hsr_page.L519C28.StationDialog.usage` | railway | RouteSearchPage | StationDialog | {context} | 共用元件實例 | `(實例)` | 在 RouteSearchPage 中使用 StationDialog；其內部互動元件（見 lib/features/railway/data/widgets/train_station_dialog.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L549C16.SingleChildScrollView.inherent` | railway | RouteSearchPage | SingleChildScrollView | 高鐵站站查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_page.L565C21._PickerTile.onTap` | railway | RouteSearchPage | _PickerTile | 出發站 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L577C30.IconButton.onPressed` | railway | RouteSearchPage | IconButton | Icon(swap_vert_rounded) | 點擊 | `onPressed` | 開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L600C21._PickerTile.onTap` | railway | RouteSearchPage | _PickerTile | 到達站 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L610C21._PickerTile.onTap` | railway | RouteSearchPage | _PickerTile | 出發時間 | 點擊 | `onTap` | 開啟 DatePicker；開啟 TimePicker；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.hsr_page.L620C21.ƒ_buildPrimaryButton.onTap` | railway | RouteSearchPage | ƒ_buildPrimaryButton | 查詢班次 | 點擊 | `onTap` | 導航至 RoutePage；開啟 SnackBar | 未測試 |
| `railway.hsr_page.L635C51.RoutePage.usage` | railway | RouteSearchPage | RoutePage | (未命名 RoutePage) | 頁面內嵌（實例） | `(實例)` | 於 RouteSearchPage 內嵌 RoutePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L760C23.HsrStationPage.usage` | railway | StationSearchPage | HsrStationPage | (未命名 HsrStationPage) | 頁面內嵌（實例） | `(實例)` | 於 StationSearchPage 內嵌 HsrStationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L770C28.StationDialog.usage` | railway | StationSearchPage | StationDialog | {context} | 共用元件實例 | `(實例)` | 在 StationSearchPage 中使用 StationDialog；其內部互動元件（見 lib/features/railway/data/widgets/train_station_dialog.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L787C16.SingleChildScrollView.inherent` | railway | StationSearchPage | SingleChildScrollView | 高鐵車站查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_page.L803C21._PickerTile.onTap` | railway | StationSearchPage | _PickerTile | 高鐵車站 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L812C21.ƒ_buildPrimaryButton.onTap` | railway | StationSearchPage | ƒ_buildPrimaryButton | 查詢車站 | 點擊 | `onTap` | 開啟外部連結 `external` | 未測試 |
| `railway.hsr_page.L824C36.OutlinedButton.onPressed` | railway | StationSearchPage | OutlinedButton | 查看本站時刻 | 點擊 | `onPressed` | 導航至 HsrStationPage；更新選取／切換狀態 | 未測試 |
| `railway.hsr_page.L830C27.FavoriteStationButton.usage` | railway | StationSearchPage | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 StationSearchPage 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L876C42.ƒ_buildChip.onTap` | railway | StationSearchPage | ƒ_buildChip | {context} | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L954C15.AppCustomBar.usage` | railway | RoutePage | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 RoutePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L1048C24.ScrollablePositionedList.inherent` | railway | RoutePage | ScrollablePositionedList | (未命名 ScrollablePositionedList) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_page.L1309C16.InkWell.onTap` | railway | RoutePage | InkWell | Icon(train_rounded) | 點擊 | `onTap` | 導航至 HSRSchedulePage；呼叫 RailwayProvider.thsrTrain() | 未測試 |
| `railway.hsr_page.L1319C39.HSRSchedulePage.usage` | railway | RoutePage | HSRSchedulePage | (未命名 HSRSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 RoutePage 內嵌 HSRSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L1600C14.InkWell.onTap` | railway | _PickerTile | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.hsr_page.L1754C16.InkWell.onTap` | railway | (top-level) | InkWell | Icon(search_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.hsr_page.L1855C12.InkWell.onTap` | railway | (top-level) | InkWell | {label} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.hsr_page.L1884C33.SnackBar.showSnackBar` | railway | (top-level) | SnackBar | (ScaffoldMessenger.of(context)showSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `railway.hsr_schedule_page.L44C15.AppCustomBar.usage` | railway | HSRSchedulePage | AppCustomBar | 高鐵列車時刻表 | 共用元件實例 | `(實例)` | 在 HSRSchedulePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_schedule_page.L50C20.IconButton.onPressed` | railway | HSRSchedulePage | IconButton | Icon(add_rounded) | 點擊 | `onPressed` | 開啟 Dialog；開啟 SnackBar；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.hsr_schedule_page.L57C38.Dialog.showDialog` | railway | HSRSchedulePage | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；更新選取／切換狀態 | 未測試 |
| `railway.hsr_schedule_page.L60C28.StationSelectionDialog.usage` | railway | HSRSchedulePage | StationSelectionDialog | (未命名 StationSelectionDialog) | 共用元件實例 | `(實例)` | 在 HSRSchedulePage 中使用 StationSelectionDialog；其內部互動元件（見 lib/features/railway/data/widgets/route_planner.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_schedule_page.L102C51.SnackBar.showSnackBar` | railway | HSRSchedulePage | SnackBar | 該行程已經存在 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「該行程已經存在」 | 未測試 |
| `railway.hsr_schedule_page.L113C51.SnackBar.showSnackBar` | railway | HSRSchedulePage | SnackBar | 行程添加成功 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「行程添加成功」 | 未測試 |
| `railway.hsr_schedule_page.L124C51.SnackBar.showSnackBar` | railway | HSRSchedulePage | SnackBar | 添加行程失敗 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「添加行程失敗」 | 未測試 |
| `railway.hsr_schedule_page.L153C20.IconButton.onPressed` | railway | HSRSchedulePage | IconButton | Icon(info_outline_rounded) | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `railway.hsr_schedule_page.L173C13.SingleChildScrollView.inherent` | railway | HSRSchedulePage | SingleChildScrollView | 停靠站資訊 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_schedule_page.L214C5.Dialog.showDialog` | railway | HSRSchedulePage | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `railway.hsr_schedule_page.L225C20.SingleChildScrollView.inherent` | railway | HSRSchedulePage | SingleChildScrollView | 台灣高鐵700T | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_schedule_page.L297C28.TextButton.onPressed` | railway | HSRSchedulePage | TextButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.hsr_station_page.L102C15.AppCustomBar.usage` | railway | HsrStationPage | AppCustomBar | 高鐵{station}站 | 共用元件實例 | `(實例)` | 在 HsrStationPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_station_page.L105C11.FavoriteStationButton.usage` | railway | HsrStationPage | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 HsrStationPage 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_station_page.L113C13.RefreshIndicator.onRefresh` | railway | HsrStationPage | RefreshIndicator | (未命名 RefreshIndicator) | 下拉刷新 | `onRefresh` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.hsr_station_page.L122C28.AppErrorView.usage` | railway | HsrStationPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 HsrStationPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_station_page.L133C12.ListView.inherent` | railway | HsrStationPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_station_page.L142C17.AppErrorView.usage` | railway | HsrStationPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 HsrStationPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_station_page.L157C44.SingleChildScrollView.inherent` | railway | HsrStationPage | SingleChildScrollView | {child} | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L107C15.AppCustomBar.usage` | railway | Train | AppCustomBar | 火車查詢系統 | 共用元件實例 | `(實例)` | 在 Train 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L136C17.TabBar.inherent` | railway | Train | TabBar | (未命名 TabBar) | 分頁切換 | `(內建)` | 點擊分頁切換內容 | 未測試 |
| `railway.train_page.L153C13.TabBarView.inherent` | railway | Train | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `railway.train_page.L156C11.TripNumberSearchPage.usage` | railway | Train | TripNumberSearchPage | (未命名 TripNumberSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 Train 內嵌 TripNumberSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L157C11.RouteSearchPage.usage` | railway | Train | RouteSearchPage | (未命名 RouteSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 Train 內嵌 RouteSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L161C11.StationSearchPage.usage` | railway | Train | StationSearchPage | (未命名 StationSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 Train 內嵌 StationSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L201C36.DatePicker.showDatePicker` | railway | TripNumberSearchPage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `railway.train_page.L243C16.SingleChildScrollView.inherent` | railway | TripNumberSearchPage | SingleChildScrollView | 車次查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L290C32.TextField.inherent` | railway | TripNumberSearchPage | TextField | 輸入車次號碼，例如：101 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `railway.train_page.L313C32.InkWell.onTap` | railway | TripNumberSearchPage | InkWell | Icon(calendar_today_rounded) | 點擊 | `onTap` | 開啟 DatePicker；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L366C34.InkWell.onTap` | railway | TripNumberSearchPage | InkWell | 立即查詢 | 點擊 | `onTap` | 導航至 TrainSchedulePage；開啟 SnackBar；呼叫 RailwayProvider.traTrain()；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L369C63.SnackBar.showSnackBar` | railway | TripNumberSearchPage | SnackBar | 請輸入車次號碼 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「請輸入車次號碼」 | 未測試 |
| `railway.train_page.L384C63.SnackBar.showSnackBar` | railway | TripNumberSearchPage | SnackBar | 請輸入有效的車次編號 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「請輸入有效的車次編號」 | 未測試 |
| `railway.train_page.L403C65.SnackBar.showSnackBar` | railway | TripNumberSearchPage | SnackBar | 查無此車次資訊 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「查無此車次資訊」 | 未測試 |
| `railway.train_page.L418C61.TrainSchedulePage.usage` | railway | TripNumberSearchPage | TrainSchedulePage | (未命名 TrainSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 TripNumberSearchPage 內嵌 TrainSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L428C63.SnackBar.showSnackBar` | railway | TripNumberSearchPage | SnackBar | (ScaffoldMessenger.of(context)showSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `railway.train_page.L608C30.DatePicker.showDatePicker` | railway | RouteSearchPage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `railway.train_page.L633C30.TimePicker.showTimePicker` | railway | RouteSearchPage | TimePicker | (showTimePicker) | 彈出視窗 | `showTimePicker` | 開啟 TimePicker；開啟 TimePicker | 未測試 |
| `railway.train_page.L645C37.SnackBar.showSnackBar` | railway | RouteSearchPage | SnackBar | 不能選擇過去的時間，請重新選擇。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「不能選擇過去的時間，請重新選擇。」 | 未測試 |
| `railway.train_page.L675C39.SnackBar.showSnackBar` | railway | RouteSearchPage | SnackBar | 出發地和目的地不能相同 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「出發地和目的地不能相同」 | 未測試 |
| `railway.train_page.L700C14.InkWell.onTap` | railway | RouteSearchPage | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.train_page.L776C16.SingleChildScrollView.inherent` | railway | RouteSearchPage | SingleChildScrollView | 站站查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L817C23.ƒ_buildPickerTile.onTap` | railway | RouteSearchPage | ƒ_buildPickerTile | 出發地 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.train_page.L828C37.StationDialog.usage` | railway | RouteSearchPage | StationDialog | {context} | 共用元件實例 | `(實例)` | 在 RouteSearchPage 中使用 StationDialog；其內部互動元件（見 lib/features/railway/data/widgets/train_station_dialog.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L849C32.IconButton.onPressed` | railway | RouteSearchPage | IconButton | Icon(swap_vert_rounded) | 點擊 | `onPressed` | 開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.train_page.L868C23.ƒ_buildPickerTile.onTap` | railway | RouteSearchPage | ƒ_buildPickerTile | 目的地 | 點擊 | `onTap` | 開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.train_page.L879C37.StationDialog.usage` | railway | RouteSearchPage | StationDialog | {context} | 共用元件實例 | `(實例)` | 在 RouteSearchPage 中使用 StationDialog；其內部互動元件（見 lib/features/railway/data/widgets/train_station_dialog.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L898C61.SnackBar.showSnackBar` | railway | RouteSearchPage | SnackBar | 出發地和目的地不能相同 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「出發地和目的地不能相同」 | 未測試 |
| `railway.train_page.L912C23.ƒ_buildPickerTile.onTap` | railway | RouteSearchPage | ƒ_buildPickerTile | 出發時間 | 點擊 | `onTap` | 開啟 DatePicker；開啟 TimePicker；開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L940C36.InkWell.onTap` | railway | RouteSearchPage | InkWell | 查詢班次 | 點擊 | `onTap` | 導航至 RoutePage；開啟 SnackBar | 未測試 |
| `railway.train_page.L944C40.SnackBar.showSnackBar` | railway | RouteSearchPage | SnackBar | 請選擇出發地 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「請選擇出發地」 | 未測試 |
| `railway.train_page.L956C40.SnackBar.showSnackBar` | railway | RouteSearchPage | SnackBar | 請選擇目的地 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「請選擇目的地」 | 未測試 |
| `railway.train_page.L969C59.RoutePage.usage` | railway | RouteSearchPage | RoutePage | (未命名 RoutePage) | 頁面內嵌（實例） | `(實例)` | 於 RouteSearchPage 內嵌 RoutePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L1155C30.DatePicker.showDatePicker` | railway | StationSearchPage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `railway.train_page.L1180C30.TimePicker.showTimePicker` | railway | StationSearchPage | TimePicker | (showTimePicker) | 彈出視窗 | `showTimePicker` | 開啟 TimePicker；開啟 TimePicker | 未測試 |
| `railway.train_page.L1192C37.SnackBar.showSnackBar` | railway | StationSearchPage | SnackBar | 不能選擇過去的時間，請重新選擇。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「不能選擇過去的時間，請重新選擇。」 | 未測試 |
| `railway.train_page.L1216C14.InkWell.onTap` | railway | StationSearchPage | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.train_page.L1291C16.SingleChildScrollView.inherent` | railway | StationSearchPage | SingleChildScrollView | 車站查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L1332C23.ƒ_buildPickerTile.onTap` | railway | StationSearchPage | ƒ_buildPickerTile | 車站名稱 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.train_page.L1343C37.StationDialog.usage` | railway | StationSearchPage | StationDialog | {context} | 共用元件實例 | `(實例)` | 在 StationSearchPage 中使用 StationDialog；其內部互動元件（見 lib/features/railway/data/widgets/train_station_dialog.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L1357C23.ƒ_buildPickerTile.onTap` | railway | StationSearchPage | ƒ_buildPickerTile | 出發時間 | 點擊 | `onTap` | 開啟 DatePicker；開啟 TimePicker；開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L1385C36.InkWell.onTap` | railway | StationSearchPage | InkWell | 查詢列車 | 點擊 | `onTap` | 導航至 StationPage；開啟 SnackBar | 未測試 |
| `railway.train_page.L1389C40.SnackBar.showSnackBar` | railway | StationSearchPage | SnackBar | 請選擇車站 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「請選擇車站」 | 未測試 |
| `railway.train_page.L1411C46.StationPage.usage` | railway | StationSearchPage | StationPage | (未命名 StationPage) | 頁面內嵌（實例） | `(實例)` | 於 StationSearchPage 內嵌 StationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L1522C36.InkWell.onTap` | railway | StationSearchPage | InkWell | {stationName} | 點擊 | `onTap` | 變更輸入框內容 | 未測試 |
| `railway.train_page.L1662C15.AppCustomBar.usage` | railway | StationPage | AppCustomBar | {station} 車站 | 共用元件實例 | `(實例)` | 在 StationPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L1669C13.FavoriteStationButton.usage` | railway | StationPage | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 StationPage 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L1678C17.TabBar.inherent` | railway | StationPage | TabBar | (未命名 TabBar) | 分頁切換 | `(內建)` | 點擊分頁切換內容 | 未測試 |
| `railway.train_page.L1693C13.TabBarView.inherent` | railway | StationPage | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `railway.train_page.L1804C18.SingleChildScrollView.inherent` | railway | StationPage | SingleChildScrollView | 未知車站 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L2168C26.TabBarView.inherent` | railway | StationPage | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `railway.train_page.L2368C18.TabBar.inherent` | railway | StationPage | TabBar | (未命名 TabBar) | 分頁切換 | `(內建)` | 點擊分頁切換內容 | 未測試 |
| `railway.train_page.L2368C18.TabBar.onTap` | railway | StationPage | TabBar | (未命名 TabBar) | 點擊 | `onTap` | 待人工確認：{_scrollToClosest(isNorth: index == 0, delayMs: 200);} ⚠️ | 未測試 |
| `railway.train_page.L2435C12.ScrollablePositionedList.inherent` | railway | StationPage | ScrollablePositionedList | (未命名 ScrollablePositionedList) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L2471C16.InkWell.onTap` | railway | StationPage | InkWell | 往 {station} | 點擊 | `onTap` | 導航至 TrainSchedulePage；開啟 SnackBar；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L2475C45.SnackBar.showSnackBar` | railway | StationPage | SnackBar | 車次號碼無效：{trainNo} | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「車次號碼無效：{trainNo}」 | 未測試 |
| `railway.train_page.L2488C39.TrainSchedulePage.usage` | railway | StationPage | TrainSchedulePage | (未命名 TrainSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 StationPage 內嵌 TrainSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L2755C12.InkWell.onTap` | railway | RoutePage | InkWell | 出發 | 點擊 | `onTap` | 導航至 TrainSchedulePage；開啟 SnackBar；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L2760C41.SnackBar.showSnackBar` | railway | RoutePage | SnackBar | 車次號碼無效：{trainNo} | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「車次號碼無效：{trainNo}」 | 未測試 |
| `railway.train_page.L2774C39.TrainSchedulePage.usage` | railway | RoutePage | TrainSchedulePage | (未命名 TrainSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 RoutePage 內嵌 TrainSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L2784C43.SnackBar.showSnackBar` | railway | RoutePage | SnackBar | 查詢車次 {trainNo} 失敗 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「查詢車次 {trainNo} 失敗」 | 未測試 |
| `railway.train_page.L2996C28.InkWell.onTap` | railway | RoutePage | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 TrainSchedulePage；開啟 SnackBar；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L3010C28.InkWell.onTap` | railway | RoutePage | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 TrainSchedulePage；開啟 SnackBar；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L3033C37.SnackBar.showSnackBar` | railway | RoutePage | SnackBar | 車次號碼無效：{trainNo} | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「車次號碼無效：{trainNo}」 | 未測試 |
| `railway.train_page.L3046C35.TrainSchedulePage.usage` | railway | RoutePage | TrainSchedulePage | (未命名 TrainSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 RoutePage 內嵌 TrainSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L3056C39.SnackBar.showSnackBar` | railway | RoutePage | SnackBar | 查詢車次 {trainNo} 失敗 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「查詢車次 {trainNo} 失敗」 | 未測試 |
| `railway.train_page.L3227C15.AppCustomBar.usage` | railway | RoutePage | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 RoutePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L3404C24.ScrollablePositionedList.inherent` | railway | RoutePage | ScrollablePositionedList | (未命名 ScrollablePositionedList) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_schedule_page.L237C54.PeriodicRefresher.onRefresh` | railway | TrainSchedulePage | PeriodicRefresher | (未命名 PeriodicRefresher) | 下拉刷新 | `onRefresh` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.train_schedule_page.L653C17.AppCustomBar.usage` | railway | TrainSchedulePage | AppCustomBar | 車次 {trainNo} | 共用元件實例 | `(實例)` | 在 TrainSchedulePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_schedule_page.L656C15.AppErrorView.usage` | railway | TrainSchedulePage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 TrainSchedulePage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_schedule_page.L682C9.DraggableScrollableSheet.inherent` | railway | TrainSchedulePage | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `railway.train_schedule_page.L689C23.AppCustomBar.usage` | railway | TrainSchedulePage | AppCustomBar | 列車時刻表 | 共用元件實例 | `(實例)` | 在 TrainSchedulePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_schedule_page.L698C28.IconButton.onPressed` | railway | TrainSchedulePage | IconButton | 加入行程 | 點擊 | `onPressed` | 開啟 Dialog；開啟 SnackBar；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.train_schedule_page.L706C46.Dialog.showDialog` | railway | TrainSchedulePage | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；更新選取／切換狀態 | 未測試 |
| `railway.train_schedule_page.L709C36.StationSelectionDialog.usage` | railway | TrainSchedulePage | StationSelectionDialog | (未命名 StationSelectionDialog) | 共用元件實例 | `(實例)` | 在 TrainSchedulePage 中使用 StationSelectionDialog；其內部互動元件（見 lib/features/railway/data/widgets/route_planner.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_schedule_page.L759C59.SnackBar.showSnackBar` | railway | TrainSchedulePage | SnackBar | 該行程已經存在 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「該行程已經存在」 | 未測試 |
| `railway.train_schedule_page.L771C59.SnackBar.showSnackBar` | railway | TrainSchedulePage | SnackBar | 行程添加成功 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「行程添加成功」 | 未測試 |
| `railway.train_schedule_page.L783C59.SnackBar.showSnackBar` | railway | TrainSchedulePage | SnackBar | 添加行程失敗 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「添加行程失敗」 | 未測試 |
| `railway.train_schedule_page.L810C28.IconButton.onPressed` | railway | TrainSchedulePage | IconButton | 列車資訊 | 點擊 | `onPressed` | 開啟 Dialog；關閉目前頁面／對話框 `closes` | 未測試 |
| `railway.train_schedule_page.L813C25.Dialog.showDialog` | railway | TrainSchedulePage | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉目前頁面／對話框 `closes` | 未測試 |
| `railway.train_schedule_page.L919C46.TextButton.onPressed` | railway | TrainSchedulePage | TextButton | 關閉 | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `railway.train_schedule_page.L947C21.RefreshIndicator.onRefresh` | railway | TrainSchedulePage | RefreshIndicator | 停靠站資訊 | 下拉刷新 | `onRefresh` | 呼叫 RailwayProvider.traTrain()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.train_schedule_page.L952C24.SingleChildScrollView.inherent` | railway | TrainSchedulePage | SingleChildScrollView | 停靠站資訊 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_station_dialog.L28C12.Dialog.showDialog` | railway | StationDialog | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態 `closes` | 未測試 |
| `railway.hsr_station_dialog.L122C38.InkWell.onTap` | railway | StationDialog | InkWell | Icon(close_rounded) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.hsr_station_dialog.L197C40.ListView.inherent` | railway | StationDialog | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_station_dialog.L227C48.InkWell.onTap` | railway | StationDialog | InkWell | Icon(train_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.hsr_station_dialog.L398C42.InkWell.onTap` | railway | StationDialog | InkWell | 取消 | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.hsr_station_dialog.L458C42.InkWell.onTap` | railway | StationDialog | InkWell | 確認選擇 | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.route_planner.L53C16.SingleChildScrollView.inherent` | railway | StationSelectionDialog | SingleChildScrollView | 出發站 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.route_planner.L58C15.DropdownButtonFormField.inherent` | railway | StationSelectionDialog | DropdownButtonFormField | 出發站 | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `railway.route_planner.L58C15.DropdownButtonFormField.onChanged` | railway | StationSelectionDialog | DropdownButtonFormField | 出發站 | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.route_planner.L84C15.DropdownButtonFormField.inherent` | railway | StationSelectionDialog | DropdownButtonFormField | 到達站 | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `railway.route_planner.L84C15.DropdownButtonFormField.onChanged` | railway | StationSelectionDialog | DropdownButtonFormField | 到達站 | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.route_planner.L110C15.DropdownButtonFormField.inherent` | railway | StationSelectionDialog | DropdownButtonFormField | 類型 | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `railway.route_planner.L110C15.DropdownButtonFormField.onChanged` | railway | StationSelectionDialog | DropdownButtonFormField | 類型 | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.route_planner.L136C15.TextFormField.onChanged` | railway | StationSelectionDialog | TextFormField | 座位號碼 | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.route_planner.L157C9.TextButton.onPressed` | railway | StationSelectionDialog | TextButton | 取消 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.route_planner.L163C9.TextButton.onPressed` | railway | StationSelectionDialog | TextButton | 確認 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.train_station_dialog.L28C12.Dialog.showDialog` | railway | StationDialog | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 `closes` | 未測試 |
| `railway.train_station_dialog.L117C38.InkWell.onTap` | railway | StationDialog | InkWell | Icon(close_rounded) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.train_station_dialog.L189C46.ListView.inherent` | railway | StationDialog | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_station_dialog.L210C54.InkWell.onTap` | railway | StationDialog | InkWell | Icon(location_on_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.train_station_dialog.L383C47.ListView.inherent` | railway | StationDialog | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_station_dialog.L437C62.InkWell.onTap` | railway | StationDialog | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.train_station_dialog.L595C42.InkWell.onTap` | railway | StationDialog | InkWell | 取消 | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.train_station_dialog.L637C42.InkWell.onTap` | railway | StationDialog | InkWell | 確認選擇 | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |

### settings（38）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `settings.legal_page.L37C15.AppCustomBar.usage` | settings | LegalPage | AppCustomBar | 隱私權政策 | 共用元件實例 | `(實例)` | 在 LegalPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.legal_page.L42C13.ListView.inherent` | settings | LegalPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `settings.settings_page.L94C28.Dialog.showDialog` | settings | SettingsPage | Dialog | 主題模式 | 彈出視窗 | `showDialog` | 開啟 Dialog「主題模式」；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `settings.settings_page.L103C22.ListTile.onTap` | settings | SettingsPage | ListTile | Icon(radio_button_checked) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `settings.settings_page.L128C15.AppCustomBar.usage` | settings | SettingsPage | AppCustomBar | 設定 | 共用元件實例 | `(實例)` | 在 SettingsPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.settings_page.L131C13.ListView.inherent` | settings | SettingsPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `settings.settings_page.L136C17.AuthAccountSection.usage` | settings | SettingsPage | AuthAccountSection | (未命名 AuthAccountSection) | 共用元件實例 | `(實例)` | 在 SettingsPage 中使用 AuthAccountSection；其內部互動元件（見 lib/features/auth/data/widgets/auth_account_section.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.settings_page.L143C24.SwitchListTile.onChanged` | settings | SettingsPage | SwitchListTile | 啟用即時通知 | 切換 | `onChanged` | 更新選取／切換狀態 | 未測試 |
| `settings.settings_page.L159C24.ListTile.onTap` | settings | SettingsPage | ListTile | 深色模式 | 點擊 | `onTap` | 開啟 Dialog；關閉並回傳結果；呼叫 appProvider.setThemeMode()；更新選取／切換狀態 `closes` | 未測試 |
| `settings.settings_page.L176C50.ListTile.onTap` | settings | SettingsPage | ListTile | 語言設定 | 點擊 | `onTap` | 開啟 Dialog；關閉並回傳結果；呼叫 appProvider.setLanguagePreference()；更新選取／切換狀態 `closes` | 未測試 |
| `settings.settings_page.L190C49.SwitchListTile.onChanged` | settings | SettingsPage | SwitchListTile | 依位置自動切換城市 | 切換 | `onChanged` | 呼叫 CityProvider.setAutoDetectEnabled()；更新選取／切換狀態 | 未測試 |
| `settings.settings_page.L203C13.ListTile.onTap` | settings | SettingsPage | ListTile | 重新查看導覽 | 點擊 | `onTap` | 待人工確認：=> OnboardingLauncher.open(context) ⚠️ | 未測試 |
| `settings.settings_page.L211C28.OnboardingLauncher.usage` | settings | SettingsPage | OnboardingLauncher | {context} | 共用元件實例 | `(實例)` | 在 SettingsPage 中使用 OnboardingLauncher；其內部互動元件（見 lib/features/startup/data/pages/startup_gate.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.settings_page.L213C13.ListTile.onTap` | settings | SettingsPage | ListTile | 資料來源說明 | 點擊 | `onTap` | 開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `settings.settings_page.L221C13.ListTile.onTap` | settings | SettingsPage | ListTile | 隱私權政策 | 點擊 | `onTap` | 導航至 LegalPage | 未測試 |
| `settings.settings_page.L229C29.LegalPage.usage` | settings | SettingsPage | LegalPage | (未命名 LegalPage) | 頁面內嵌（實例） | `(實例)` | 於 SettingsPage 內嵌 LegalPage，其互動元件在此情境下皆可操作 | 未測試 |
| `settings.settings_page.L233C13.ListTile.onTap` | settings | SettingsPage | ListTile | 服務條款 | 點擊 | `onTap` | 導航至 LegalPage | 未測試 |
| `settings.settings_page.L240C41.LegalPage.usage` | settings | SettingsPage | LegalPage | (未命名 LegalPage) | 頁面內嵌（實例） | `(實例)` | 於 SettingsPage 內嵌 LegalPage，其互動元件在此情境下皆可操作 | 未測試 |
| `settings.settings_page.L244C13.ListTile.onTap` | settings | SettingsPage | ListTile | 清除數據庫 | 點擊 | `onTap` | 開啟 Dialog；開啟 SnackBar；關閉並回傳結果 `destructive,closes` | 未測試 |
| `settings.settings_page.L259C20.AppUpdateSection.usage` | settings | SettingsPage | AppUpdateSection | (未命名 AppUpdateSection) | 共用元件實例 | `(實例)` | 在 SettingsPage 中使用 AppUpdateSection；其內部互動元件（見 lib/features/settings/data/widgets/app_update_section.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.settings_page.L268C13.ListTile.onTap` | settings | SettingsPage | ListTile | 問題回饋 | 點擊 | `onTap` | 待人工確認：=> openExternalLink(context, Uri.parse('https://github.com/RSMN574/APP/issues')) ⚠️ | 未測試 |
| `settings.settings_page.L278C13.ListTile.onTap` | settings | SettingsPage | ListTile | 關於我們 | 點擊 | `onTap` | 開啟 Dialog | 未測試 |
| `settings.settings_page.L287C17.Dialog.showAboutDialog` | settings | SettingsPage | Dialog | (showAboutDialog) | 彈出視窗 | `showAboutDialog` | 開啟 Dialog；開啟 Dialog | 未測試 |
| `settings.settings_page.L300C15.ListTile.onTap` | settings | SettingsPage | ListTile | QA 診斷（Crashlytics / 效能） | 點擊 | `onTap` | 導航至 DiagnosticsPage | 未測試 |
| `settings.settings_page.L306C43.DiagnosticsPage.usage` | settings | SettingsPage | DiagnosticsPage | (未命名 DiagnosticsPage) | 頁面內嵌（實例） | `(實例)` | 於 SettingsPage 內嵌 DiagnosticsPage，其互動元件在此情境下皆可操作 | 未測試 |
| `settings.settings_page.L379C28.Dialog.showDialog` | settings | SettingsPage | Dialog | 選擇語言 | 彈出視窗 | `showDialog` | 開啟 Dialog「選擇語言」；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `settings.settings_page.L388C22.ListTile.onTap` | settings | SettingsPage | ListTile | Icon(radio_button_checked) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `settings.settings_page.L412C5.Dialog.showDialog` | settings | SettingsPage | Dialog | 確認清除？ | 彈出視窗 | `showDialog` | 開啟 Dialog「確認清除？」；開啟 Dialog；開啟 SnackBar；關閉並回傳結果 `destructive,closes` | 未測試 |
| `settings.settings_page.L437C13.TextButton.onPressed` | settings | SettingsPage | TextButton | 取消 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `settings.settings_page.L441C13.TextButton.onPressed` | settings | SettingsPage | TextButton | 確定清除 | 點擊 | `onPressed` | 開啟 SnackBar；關閉並回傳結果 `destructive,closes` | 未測試 |
| `settings.settings_page.L452C53.SnackBar.showSnackBar` | settings | SettingsPage | SnackBar | ✅ 數據庫已清除 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「✅ 數據庫已清除」 | 未測試 |
| `settings.settings_page.L465C53.SnackBar.showSnackBar` | settings | SettingsPage | SnackBar | 清除行程失敗，請稍後再試。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「清除行程失敗，請稍後再試。」 `destructive` | 未測試 |
| `settings.settings_page.L495C5.Dialog.showDialog` | settings | SettingsPage | Dialog | 資料來源 | 彈出視窗 | `showDialog` | 開啟 Dialog「資料來源」；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `settings.settings_page.L503C20.SingleChildScrollView.inherent` | settings | SettingsPage | SingleChildScrollView | 本應用的數據來源於以下平台： | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `settings.settings_page.L534C13.TextButton.onPressed` | settings | SettingsPage | TextButton | 確定 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `settings.app_update_section.L163C17.IconButton.onPressed` | settings | AppUpdateSection | IconButton | 檢查更新 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `settings.app_update_section.L193C24.FilledButton.onPressed` | settings | AppUpdateSection | FilledButton | 重新啟動 | 點擊 | `onPressed` | 待人工確認：=> restartForCodePush(ScaffoldMessenger.of(context), l10n.codePushRestartFailed) ⚠️ | 未測試 |
| `settings.app_update_section.L225C24.FilledButton.onPressed` | settings | AppUpdateSection | FilledButton | 查看更新 | 點擊 | `onPressed` | 待人工確認：async {final uri = _releaseUrl; if (uri == null) return; await openExternalLink(… ⚠️ | 未測試 |

### shared:core（33）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `core.code_push_restart_prompt.L57C15.SnackBarAction.onPressed` | shared:core | CodePushRestartPrompt | SnackBarAction | 重新啟動 | 點擊 | `onPressed` | 開啟 SnackBar | 未測試 |
| `core.code_push_restart_prompt.L63C15.SnackBar.showSnackBar` | shared:core | CodePushRestartPrompt | SnackBar | (messengershowSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `core.code_push_restart_prompt.L90C15.SnackBar.showSnackBar` | shared:core | (top-level) | SnackBar | (messengershowSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `core.code_push_restart_prompt.L92C15.SnackBar.showSnackBar` | shared:core | (top-level) | SnackBar | (messengershowSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `core.external_link.L18C35.SnackBar.showSnackBar` | shared:core | (top-level) | SnackBar | 無法開啟連結，請稍後再試。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「無法開啟連結，請稍後再試。」 | 未測試 |
| `core.app_error_view.L47C11.FilledButton.onPressed` | shared:core | AppErrorView | FilledButton | 重試 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onRetry`（行為見各使用位置的「實例」項目） | 未測試 |
| `core.app_error_view.L60C14.SingleChildScrollView.inherent` | shared:core | AppErrorView | SingleChildScrollView | {content} | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `core.app_loading.L248C12._StateLayout.usage` | shared:core | AppEmptyState | _StateLayout | {title} | 共用元件實例 | `(實例)` | 在 AppEmptyState 中使用 _StateLayout；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `core.app_loading.L277C12._StateLayout.usage` | shared:core | AppLoadingError | _StateLayout | {title} | 共用元件實例 | `(實例)` | 在 AppLoadingError 中使用 _StateLayout；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `core.app_loading.L284C13.FilledButton.onPressed` | shared:core | AppLoadingError | FilledButton | Icon(refresh_rounded) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onRetry`（行為見各使用位置的「實例」項目） | 未測試 |
| `core.app_loading.L333C34.AppEmptyState.usage` | shared:core | AppLoadStateView | AppEmptyState | (未命名 AppEmptyState) | 共用元件實例 | `(實例)` | 在 AppLoadStateView 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `core.app_loading.L336C16.AppEmptyState.usage` | shared:core | AppLoadStateView | AppEmptyState | (未命名 AppEmptyState) | 共用元件實例 | `(實例)` | 在 AppLoadStateView 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `core.app_loading.L339C34.AppLoadingError.usage` | shared:core | AppLoadStateView | AppLoadingError | (未命名 AppLoadingError) | 共用元件實例 | `(實例)` | 在 AppLoadStateView 中使用 AppLoadingError；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `core.app_loading.L341C11._ErrorBanner.usage` | shared:core | AppLoadStateView | _ErrorBanner | (未命名 _ErrorBanner) | 共用元件實例 | `(實例)` | 在 AppLoadStateView 中使用 _ErrorBanner；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `core.app_loading.L365C13.TextButton.onPressed` | shared:core | _ErrorBanner | TextButton | (未命名 TextButton) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onRetry`（行為見各使用位置的「實例」項目） | 未測試 |
| `core.app_loading.L397C14.SingleChildScrollView.inherent` | shared:core | _StateLayout | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `core.favorite_station_button.L85C18.SnackBar.showSnackBar` | shared:core | FavoriteStationButton | SnackBar | 已取消收藏：{name} | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「已取消收藏：{name}」 `destructive` | 未測試 |
| `core.favorite_station_button.L94C13.SnackBar.showSnackBar` | shared:core | FavoriteStationButton | SnackBar | 收藏失敗，請稍後再試 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「收藏失敗，請稍後再試」 | 未測試 |
| `core.favorite_station_button.L104C12.IconButton.onPressed` | shared:core | FavoriteStationButton | IconButton | 取消收藏 | 點擊 | `onPressed` | 開啟 SnackBar；更新頁面狀態（setState）；更新選取／切換狀態 `destructive` | 未測試 |
| `core.map.L216C14.GoogleMap.onCameraIdle` | shared:core | map | GoogleMap | (未命名 GoogleMap) | 地圖縮放／拖曳 | `onCameraIdle` | 待人工確認：{_cameraMoveTimer?.cancel(); if (mounted && widget.onCameraIdle != null) {widget… ⚠️ | 未測試 |
| `core.map.L216C14.GoogleMap.onCameraMove` | shared:core | map | GoogleMap | (未命名 GoogleMap) | 地圖縮放／拖曳 | `onCameraMove` | 待人工確認：{if (_cameraMoveTimer?.isActive ?? false) {_cameraMoveTimer?.cancel();} _cameraM… ⚠️ | 未測試 |
| `core.map.L216C14.GoogleMap.onMapCreated` | shared:core | map | GoogleMap | (未命名 GoogleMap) | 地圖載入 | `onMapCreated` | 呼叫 LocationService.current()；呼叫 LocationProvider.setLocation()；更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖；載入／查詢資料 `permission` | 未測試 |
| `core.map.L271C34.MapLocateButton.usage` | shared:core | map | MapLocateButton | (未命名 MapLocateButton) | 共用元件實例 | `(實例)` | 在 map 中使用 MapLocateButton；其內部互動元件（見 lib/core/widgets/map_locate_button.dart）在此頁面情境可正常運作 | 未測試 |
| `core.map_locate_button.L69C18.SnackBar.showSnackBar` | shared:core | MapLocateButton | SnackBar | 定位精度不足（約 {meters} 公尺） | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「定位精度不足（約 {meters} 公尺）」 | 未測試 |
| `core.map_locate_button.L79C22.SnackBar.showSnackBar` | shared:core | MapLocateButton | SnackBar | 已依目前位置切換到{city} | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「已依目前位置切換到{city}」 | 未測試 |
| `core.map_locate_button.L89C12.Dialog.showDialog` | shared:core | MapLocateButton | Dialog | 定位到目前位置 | 彈出視窗 | `showDialog` | 開啟 Dialog「定位到目前位置」；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `core.map_locate_button.L96C11.TextButton.onPressed` | shared:core | MapLocateButton | TextButton | {MaterialLocalizations.of(ctx).cancelButt} | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `core.map_locate_button.L100C11.FilledButton.onPressed` | shared:core | MapLocateButton | FilledButton | {MaterialLocalizations.of(ctx).continueBu} | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `core.map_locate_button.L113C16.SnackBar.showSnackBar` | shared:core | MapLocateButton | SnackBar | (messengershowSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `core.map_locate_button.L116C13.SnackBarAction.onPressed` | shared:core | MapLocateButton | SnackBarAction | 開啟設定 | 點擊 | `onPressed` | 更新選取／切換狀態 | 未測試 |
| `core.map_locate_button.L127C12.FloatingActionButton.onPressed` | shared:core | MapLocateButton | FloatingActionButton | 定位到目前位置 | 點擊 | `onPressed` | 開啟 Dialog；開啟 SnackBar；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態 `permission,closes` | 未測試 |
| `core.tab.L46C18.ListView.inherent` | shared:core | TabWidget | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `core.tab.L70C14.GestureDetector.onTap` | shared:core | TabWidget | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |

### shared:design_system（56）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `design_system.app_banner.L90C32.TextButton.onPressed` | shared:design_system | AppBanner | TextButton | (未命名 TextButton) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onAction`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_banner.L106C15.IconButton.onPressed` | shared:design_system | AppBanner | IconButton | Icon(close_rounded) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onDismiss`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_components.L63C18.InkWell.onTap` | shared:design_system | AppCard | InkWell | {child} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_components.L122C14.InkWell.onTap` | shared:design_system | AppIconContainer | InkWell | {child} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_components.L139C32.Tooltip.inherent` | shared:design_system | AppIconContainer | Tooltip | {box} | 長按提示 | `(內建)` | 長按顯示提示文字 | 未測試 |
| `design_system.app_components.L208C39.TextField.onChanged` | shared:design_system | AppSearchField | TextField | Icon(search_rounded) | 輸入 | `onChanged` | 委派：執行使用端傳入的 `onChanged`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_components.L208C39.TextField.onSubmitted` | shared:design_system | AppSearchField | TextField | Icon(search_rounded) | 鍵盤送出 | `onSubmitted` | 委派：執行使用端傳入的 `onSubmitted`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_components.L219C17.IconButton.onPressed` | shared:design_system | AppSearchField | IconButton | Icon(close_rounded) | 點擊 | `onPressed` | 變更輸入框內容 `destructive` | 未測試 |
| `design_system.app_components.L246C10.Dialog.showDialog` | shared:design_system | (top-level) | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `design_system.app_components.L253C11.TextButton.onPressed` | shared:design_system | (top-level) | TextButton | (未命名 TextButton) | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `design_system.app_components.L257C9.FilledButton.onPressed` | shared:design_system | (top-level) | FilledButton | (未命名 FilledButton) | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `design_system.app_components.L278C10.BottomSheet.showModalBottomSheet` | shared:design_system | (top-level) | BottomSheet | (showModalBottomSheet) | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet；開啟 BottomSheet | 未測試 |
| `design_system.app_custom_bar.L68C17.AppBarBackButton.usage` | shared:design_system | AppCustomBar | AppBarBackButton | {context} | 共用元件實例 | `(實例)` | 在 AppCustomBar 中使用 AppBarBackButton；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_custom_bar.L139C17.AppBarBackButton.usage` | shared:design_system | AppCustomSliverBar | AppBarBackButton | {context} | 共用元件實例 | `(實例)` | 在 AppCustomSliverBar 中使用 AppBarBackButton；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_custom_bar.L205C21.AppBarBackButton.usage` | shared:design_system | AppBarBackButton | AppBarBackButton | (未命名 AppBarBackButton) | 共用元件實例 | `(實例)` | 在 AppBarBackButton 中使用 AppBarBackButton；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_custom_bar.L217C14.IconButton.onPressed` | shared:design_system | AppBarBackButton | IconButton | Icon(arrow_back_ios_new_rounded) | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `design_system.app_custom_bar.L242C12.IconButton.onPressed` | shared:design_system | (top-level) | IconButton | {icon} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_data_display.L40C16.InkWell.onTap` | shared:design_system | AppMetricTile | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_data_display.L267C14.InkWell.onTap` | shared:design_system | AppTimelineTile | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_data_display.L365C16.InkWell.onTap` | shared:design_system | AppInfoCard | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_feedback.L20C20.SnackBar.showSnackBar` | shared:design_system | (top-level) | SnackBar | (messengershowSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `design_system.app_feedback.L46C13.SnackBarAction.onPressed` | shared:design_system | (top-level) | SnackBarAction | {actionLabel} | 點擊 | `onPressed` | 待人工確認：onAction ?? () {} ⚠️ | 未測試 |
| `design_system.app_list_tile.L53C15.AppIconContainer.usage` | shared:design_system | AppListTile | AppIconContainer | {leadingIcon} | 共用元件實例 | `(實例)` | 在 AppListTile 中使用 AppIconContainer；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_list_tile.L63C16.InkWell.onTap` | shared:design_system | AppListTile | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_segmented_control.L43C18._SegmentTile.onTap` | shared:design_system | AppSegmentedControl | _SegmentTile | (未命名 _SegmentTile) | 點擊 | `onTap` | 待人工確認：=> onChanged(s.value) ⚠️ | 未測試 |
| `design_system.app_segmented_control.L98C16.InkWell.onTap` | shared:design_system | _SegmentTile | InkWell | {segment.label} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_segmented_control.L128C16.InkWell.onTap` | shared:design_system | _SegmentTile | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_segmented_control.L198C12.SingleChildScrollView.inherent` | shared:design_system | AppChoiceChipBar | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `design_system.app_segmented_control.L205C13.ChoiceChip.onSelected` | shared:design_system | AppChoiceChipBar | ChoiceChip | {options[i].label} | 切換 | `onSelected` | 更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L28C19.AppCustomBar.usage` | shared:design_system | DesignSystemGallery | AppCustomBar | Design System | 共用元件實例 | `(實例)` | 在 DesignSystemGallery 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L31C15.IconButton.onPressed` | shared:design_system | DesignSystemGallery | IconButton | Light preview | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L39C23._GalleryBody.usage` | shared:design_system | DesignSystemGallery | _GalleryBody | (未命名 _GalleryBody) | 共用元件實例 | `(實例)` | 在 DesignSystemGallery 中使用 _GalleryBody；其內部互動元件（見 lib/design_system/gallery/design_system_gallery.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L70C12.ListView.inherent` | shared:design_system | _GalleryBody | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `design_system.design_system_gallery.L78C15.AppBanner.usage` | shared:design_system | _GalleryBody | AppBanner | Service notice | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppBanner；其內部互動元件（見 lib/design_system/components/app_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L87C19.AppBanner.usage` | shared:design_system | _GalleryBody | AppBanner | (未命名 AppBanner) | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppBanner；其內部互動元件（見 lib/design_system/components/app_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L90C19.AppBanner.usage` | shared:design_system | _GalleryBody | AppBanner | (未命名 AppBanner) | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppBanner；其內部互動元件（見 lib/design_system/components/app_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L93C19.AppBanner.usage` | shared:design_system | _GalleryBody | AppBanner | (未命名 AppBanner) | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppBanner；其內部互動元件（見 lib/design_system/components/app_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L122C18.AppSegmentedControl.onChanged` | shared:design_system | _GalleryBody | AppSegmentedControl | (未命名 AppSegmentedControl) | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L135C18.AppSegmentedControl.onChanged` | shared:design_system | _GalleryBody | AppSegmentedControl | (未命名 AppSegmentedControl) | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L146C9.AppChoiceChipBar.onSelected` | shared:design_system | _GalleryBody | AppChoiceChipBar | (未命名 AppChoiceChipBar) | 切換 | `onSelected` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L159C18.AppSearchField.usage` | shared:design_system | _GalleryBody | AppSearchField | Search stops | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppSearchField；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L162C9.AppListTile.onTap` | shared:design_system | _GalleryBody | AppListTile | Taipei Main Station | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L168C9.AppListTile.onTap` | shared:design_system | _GalleryBody | AppListTile | Language | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L175C9.AppListTile.usage` | shared:design_system | _GalleryBody | AppListTile | Arrival reminders | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppListTile；其內部互動元件（見 lib/design_system/components/app_list_tile.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L179C21.Switch.onChanged` | shared:design_system | _GalleryBody | Switch | (未命名 Switch) | 切換 | `onChanged` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L184C18.AppInfoCard.usage` | shared:design_system | _GalleryBody | AppInfoCard | YouBike · City Hall | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppInfoCard；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L192C26.AppMetricTile.usage` | shared:design_system | _GalleryBody | AppMetricTile | Available | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppMetricTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L198C26.AppMetricTile.usage` | shared:design_system | _GalleryBody | AppMetricTile | Return | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppMetricTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L220C15.AppTimelineTile.usage` | shared:design_system | _GalleryBody | AppTimelineTile | Zhongxiao Xinsheng | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppTimelineTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L222C15.AppTimelineTile.usage` | shared:design_system | _GalleryBody | AppTimelineTile | Shandao Temple | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppTimelineTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L229C15.AppTimelineTile.usage` | shared:design_system | _GalleryBody | AppTimelineTile | Taipei Main Station | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppTimelineTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L241C15.FilledButton.onPressed` | shared:design_system | _GalleryBody | FilledButton | Snackbar | 點擊 | `onPressed` | 待人工確認：=> showAppSnackBar(context, message: 'Added to favourites', tone: AppTone.succes… ⚠️ | 未測試 |
| `design_system.design_system_gallery.L247C15.OutlinedButton.onPressed` | shared:design_system | _GalleryBody | OutlinedButton | Dialog | 點擊 | `onPressed` | 待人工確認：=> showAppDialog(context, title: 'Delete favourite?', message: 'This cannot be u… `destructive` ⚠️ | 未測試 |
| `design_system.design_system_gallery.L255C15.TextButton.onPressed` | shared:design_system | _GalleryBody | TextButton | Bottom sheet | 點擊 | `onPressed` | 待人工確認：=> showAppBottomSheet<void>(context, builder: (_) => const Padding(padding: Edge… ⚠️ | 未測試 |
| `design_system.design_system_gallery.L259C34.AppEmptyState.usage` | shared:design_system | _GalleryBody | AppEmptyState | No saved stops | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L271C18.AppEmptyState.usage` | shared:design_system | _GalleryBody | AppEmptyState | No results | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |

### startup（10）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `startup.onboarding_page.L140C21.TextButton.onPressed` | startup | OnboardingPage | TextButton | 略過 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `startup.onboarding_page.L154C22.PageView.onPageChanged` | startup | OnboardingPage | PageView | (未命名 PageView) | 左右滑動切頁 | `onPageChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `startup.onboarding_page.L158C50._OnboardingSlide.usage` | startup | OnboardingPage | _OnboardingSlide | (未命名 _OnboardingSlide) | 共用元件實例 | `(實例)` | 在 OnboardingPage 中使用 _OnboardingSlide；其內部互動元件（見 lib/features/startup/data/pages/onboarding_page.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L195C34.OutlinedButton.onPressed` | startup | OnboardingPage | OutlinedButton | 上一步 | 點擊 | `onPressed` | 捲動／移動畫面或地圖 | 未測試 |
| `startup.onboarding_page.L207C32.FilledButton.onPressed` | startup | OnboardingPage | FilledButton | 開始使用 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `startup.onboarding_page.L292C12.SingleChildScrollView.inherent` | startup | _OnboardingSlide | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `startup.startup_gate.L29C14._StartupContent.usage` | startup | StartupGate | _StartupContent | (未命名 _StartupContent) | 頁面內嵌（實例） | `(實例)` | 於 StartupGate 內嵌 _StartupContent，其互動元件在此情境下皆可操作 | 未測試 |
| `startup.startup_gate.L62C17.FilledButton.onPressed` | startup | _StartupContent | FilledButton | 重試 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `retryLoad`（行為見各使用位置的「實例」項目） | 未測試 |
| `startup.startup_gate.L79C14.OnboardingPage.usage` | startup | _StartupContent | OnboardingPage | (未命名 OnboardingPage) | 頁面內嵌（實例） | `(實例)` | 於 _StartupContent 內嵌 OnboardingPage，其互動元件在此情境下皆可操作 | 未測試 |
| `startup.startup_gate.L93C25.OnboardingPage.usage` | startup | OnboardingLauncher | OnboardingPage | (未命名 OnboardingPage) | 頁面內嵌（實例） | `(實例)` | 於 OnboardingLauncher 內嵌 OnboardingPage，其互動元件在此情境下皆可操作 | 未測試 |

### taxi（7）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `taxi.taxi_page.L48C39.SnackBar.showSnackBar` | taxi | TaxiPage | SnackBar | (ScaffoldMessenger.of(context)showSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `taxi.taxi_page.L65C35.SnackBar.showSnackBar` | taxi | TaxiPage | SnackBar | 無法開啟 Uber 連結，請稍後再試。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「無法開啟 Uber 連結，請稍後再試。」 | 未測試 |
| `taxi.taxi_page.L77C15.AppCustomBar.usage` | taxi | TaxiPage | AppCustomBar | 計程車 | 共用元件實例 | `(實例)` | 在 TaxiPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `taxi.taxi_page.L81C16.ListView.inherent` | taxi | TaxiPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `taxi.taxi_page.L106C21.OutlinedButton.onPressed` | taxi | TaxiPage | OutlinedButton | 已取得目前位置 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `useCurrentLocation`（行為見各使用位置的「實例」項目） | 未測試 |
| `taxi.taxi_page.L134C21.TextField.inherent` | taxi | TaxiPage | TextField | 目的地 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `taxi.taxi_page.L145C21.FilledButton.onPressed` | taxi | TaxiPage | FilledButton | 在 Uber 中查看行程 | 點擊 | `onPressed` | 開啟 SnackBar；呼叫 provider.buildRideLink()；開啟外部連結 `external` | 未測試 |

### tools（39）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `tools.speedometer_page.L286C37.SnackBar.showSnackBar` | tools | Speedometer | SnackBar | 校準完成：{factor}x | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「校準完成：{factor}x」 | 未測試 |
| `tools.speedometer_page.L330C15.AppCustomBar.usage` | tools | Speedometer | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 Speedometer 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `tools.speedometer_page.L356C11.IconButton.onPressed` | tools | Speedometer | IconButton | Icon(settings) | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料；寫入偏好設定 `closes` | 未測試 |
| `tools.speedometer_page.L360C11.IconButton.onPressed` | tools | Speedometer | IconButton | Icon(history) | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果；更新選取／切換狀態；變更輸入框內容；載入／查詢資料；寫入偏好設定 `destructive,closes` | 未測試 |
| `tools.speedometer_page.L388C20.SingleChildScrollView.inherent` | tools | Speedometer | SingleChildScrollView | 最高速度 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `tools.speedometer_page.L644C25._ControlButton.onPressed` | tools | Speedometer | _ControlButton | 重置 | 點擊 | `onPressed` | 開啟 Dialog；開啟 SnackBar；關閉並回傳結果；更新選取／切換狀態 `destructive,closes` | 未測試 |
| `tools.speedometer_page.L654C25._ControlButton.onPressed` | tools | Speedometer | _ControlButton | 校準 | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果；載入／查詢資料 `closes` | 未測試 |
| `tools.speedometer_page.L664C25._ControlButton.onPressed` | tools | Speedometer | _ControlButton | 記錄 | 點擊 | `onPressed` | 開啟 SnackBar `destructive` | 未測試 |
| `tools.speedometer_page.L684C61.SnackBar.showSnackBar` | tools | Speedometer | SnackBar | 速度記錄已保存 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「速度記錄已保存」 | 未測試 |
| `tools.speedometer_page.L693C61.SnackBar.showSnackBar` | tools | Speedometer | SnackBar | 定位中… | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「定位中…」 | 未測試 |
| `tools.speedometer_page.L765C5.Dialog.showDialog` | tools | Speedometer | Dialog | 設置 | 彈出視窗 | `showDialog` | 開啟 Dialog「設置」；開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料；寫入偏好設定 `closes` | 未測試 |
| `tools.speedometer_page.L773C22.SingleChildScrollView.inherent` | tools | Speedometer | SingleChildScrollView | 速度單位 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `tools.speedometer_page.L780C28.DropdownButton.inherent` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `tools.speedometer_page.L780C28.DropdownButton.onChanged` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 選擇 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L804C28.DropdownButton.inherent` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `tools.speedometer_page.L804C28.DropdownButton.onChanged` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 選擇 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L829C28.Slider.onChangeEnd` | tools | Speedometer | Slider | (未命名 Slider) | 滑桿 | `onChangeEnd` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L829C28.Slider.onChanged` | tools | Speedometer | Slider | (未命名 Slider) | 滑桿 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `tools.speedometer_page.L849C28.DropdownButton.inherent` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `tools.speedometer_page.L849C28.DropdownButton.onChanged` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 選擇 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L894C29.Switch.onChanged` | tools | Speedometer | Switch | (未命名 Switch) | 切換 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L913C29.Switch.onChanged` | tools | Speedometer | Switch | (未命名 Switch) | 切換 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L932C29.Switch.onChanged` | tools | Speedometer | Switch | (未命名 Switch) | 切換 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L953C28.Slider.onChangeEnd` | tools | Speedometer | Slider | (未命名 Slider) | 滑桿 | `onChangeEnd` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L953C28.Slider.onChanged` | tools | Speedometer | Slider | (未命名 Slider) | 滑桿 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `tools.speedometer_page.L973C15.TextButton.onPressed` | tools | Speedometer | TextButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `tools.speedometer_page.L986C5.Dialog.showDialog` | tools | Speedometer | Dialog | 速度記錄 | 彈出視窗 | `showDialog` | 開啟 Dialog「速度記錄」；開啟 Dialog；關閉並回傳結果；更新選取／切換狀態；變更輸入框內容；載入／查詢資料；寫入偏好設定 `destructive,closes` | 未測試 |
| `tools.speedometer_page.L1011C17.ListView.inherent` | tools | Speedometer | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `tools.speedometer_page.L1075C11.TextButton.onPressed` | tools | Speedometer | TextButton | 清除記錄 | 點擊 | `onPressed` | 關閉並回傳結果；更新選取／切換狀態；變更輸入框內容；載入／查詢資料；寫入偏好設定 `destructive,closes` | 未測試 |
| `tools.speedometer_page.L1085C11.TextButton.onPressed` | tools | Speedometer | TextButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `tools.speedometer_page.L1096C5.Dialog.showDialog` | tools | Speedometer | Dialog | 重置確認 | 彈出視窗 | `showDialog` | 開啟 Dialog「重置確認」；開啟 Dialog；開啟 SnackBar；關閉並回傳結果；更新選取／切換狀態；變更輸入框內容 `destructive,closes` | 未測試 |
| `tools.speedometer_page.L1107C11.TextButton.onPressed` | tools | Speedometer | TextButton | 取消 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `tools.speedometer_page.L1112C11.TextButton.onPressed` | tools | Speedometer | TextButton | 重置 | 點擊 | `onPressed` | 開啟 SnackBar；關閉並回傳結果；更新選取／切換狀態；變更輸入框內容 `destructive,closes` | 未測試 |
| `tools.speedometer_page.L1116C45.SnackBar.showSnackBar` | tools | Speedometer | SnackBar | 行程數據已重置 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「行程數據已重置」 | 未測試 |
| `tools.speedometer_page.L1133C5.Dialog.showDialog` | tools | Speedometer | Dialog | 速度計校準 | 彈出視窗 | `showDialog` | 開啟 Dialog「速度計校準」；開啟 Dialog；開啟 SnackBar；關閉並回傳結果；更新選取／切換狀態；載入／查詢資料 `closes` | 未測試 |
| `tools.speedometer_page.L1149C17.TextField.onChanged` | tools | Speedometer | TextField | 參考速度（{unit}） | 輸入 | `onChanged` | 待人工確認：{referenceSpeed = double.tryParse(value) ?? 0;} ⚠️ | 未測試 |
| `tools.speedometer_page.L1175C15.TextButton.onPressed` | tools | Speedometer | TextButton | 取消 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `tools.speedometer_page.L1180C15.TextButton.onPressed` | tools | Speedometer | TextButton | 校準 | 點擊 | `onPressed` | 開啟 SnackBar；關閉並回傳結果；更新選取／切換狀態 `closes` | 未測試 |
| `tools.speedometer_page.L1391C12.GestureDetector.onTap` | tools | _ControlButton | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |

### traffic（16）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `traffic.traffic_page.L226C15.AppCustomBar.usage` | traffic | Traffic | AppCustomBar | 高速公路行車助理系統 (範例) | 共用元件實例 | `(實例)` | 在 Traffic 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L232C20.IconButton.onPressed` | traffic | Traffic | IconButton | Icon(more_vert_rounded) | 點擊 | `onPressed` | 開啟 BottomSheet；關閉並回傳結果；更新選取／切換狀態 `closes` | 未測試 |
| `traffic.traffic_page.L250C13.RefreshIndicator.onRefresh` | traffic | Traffic | RefreshIndicator | 目前位置 | 下拉刷新 | `onRefresh` | 呼叫 TrafficProvider.freewayRoadEvents()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `traffic.traffic_page.L252C16.SingleChildScrollView.inherent` | traffic | Traffic | SingleChildScrollView | 目前位置 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `traffic.traffic_page.L294C30.AppErrorView.usage` | traffic | Traffic | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 Traffic 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L319C34.TextButton.onPressed` | traffic | Traffic | TextButton | 查看全部（{count}） | 點擊 | `onPressed` | 導航至 FreeWayInfoPage | 未測試 |
| `traffic.traffic_page.L322C77.FreeWayInfoPage.usage` | traffic | Traffic | FreeWayInfoPage | (未命名 FreeWayInfoPage) | 頁面內嵌（實例） | `(實例)` | 於 Traffic 內嵌 FreeWayInfoPage，其互動元件在此情境下皆可操作 | 未測試 |
| `traffic.traffic_page.L337C26.CupertinoButton.onPressed` | traffic | Traffic | CupertinoButton | 重新整理 | 點擊 | `onPressed` | 呼叫 TrafficProvider.freewayRoadEvents()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `traffic.traffic_page.L367C14.InkWell.onTap` | traffic | Traffic | InkWell | Icon(arrow_forward_ios_rounded) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `traffic.traffic_page.L458C31.FreeWayInfoPage.usage` | traffic | Traffic | FreeWayInfoPage | (未命名 FreeWayInfoPage) | 頁面內嵌（實例） | `(實例)` | 於 Traffic 內嵌 FreeWayInfoPage，其互動元件在此情境下皆可操作 | 未測試 |
| `traffic.traffic_page.L464C5.BottomSheet.showModalBottomSheet` | traffic | Traffic | BottomSheet | 高速公路道路事件資訊 | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet「高速公路道路事件資訊」；開啟 BottomSheet；關閉並回傳結果；更新選取／切換狀態 `closes` | 未測試 |
| `traffic.traffic_page.L479C16.SingleChildScrollView.inherent` | traffic | Traffic | SingleChildScrollView | 高速公路道路事件資訊 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `traffic.traffic_page.L497C15.ƒ_buildMenuOption.onTap` | traffic | Traffic | ƒ_buildMenuOption | 高速公路道路事件資訊 | 點擊 | `onTap` | 導航至 FreeWayInfoPage | 未測試 |
| `traffic.traffic_page.L556C15.AppCustomBar.usage` | traffic | FreeWayInfoPage | AppCustomBar | 高速公路道路事件資訊 | 共用元件實例 | `(實例)` | 在 FreeWayInfoPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L567C20.AppErrorView.usage` | traffic | FreeWayInfoPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 FreeWayInfoPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L573C18.ListView.inherent` | traffic | FreeWayInfoPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |

### transit_alerts（17）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `transit_alerts.transit_alert_center.L122C26.InkWell.onTap` | transit_alerts | TransitAlertCenter | InkWell | 重新整理公告 | 點擊 | `onTap` | 呼叫 provider.load()；載入／查詢資料 | 未測試 |
| `transit_alerts.transit_alert_center.L127C28.Tooltip.inherent` | transit_alerts | TransitAlertCenter | Tooltip | Icon(refresh_rounded) | 長按提示 | `(內建)` | 長按顯示提示文字 | 未測試 |
| `transit_alerts.transit_alert_center.L148C26.InkWell.onTap` | transit_alerts | TransitAlertCenter | InkWell | 查看全部 | 點擊 | `onTap` | 開啟 BottomSheet | 未測試 |
| `transit_alerts.transit_alert_center.L181C20.ListView.inherent` | transit_alerts | TransitAlertCenter | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `transit_alerts.transit_alert_center.L202C41._AlertCard.usage` | transit_alerts | TransitAlertCenter | _AlertCard | (未命名 _AlertCard) | 共用元件實例 | `(實例)` | 在 TransitAlertCenter 中使用 _AlertCard；其內部互動元件（見 lib/features/transit_alerts/data/widgets/transit_alert_center.dart）在此頁面情境可正常運作 | 未測試 |
| `transit_alerts.transit_alert_center.L270C16.InkWell.onTap` | transit_alerts | TransitAlertCenter | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `transit_alerts.transit_alert_center.L392C5.BottomSheet.showModalBottomSheet` | transit_alerts | TransitAlertCenter | BottomSheet | (showModalBottomSheet) | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet；開啟 Dialog；開啟 BottomSheet；開啟 SnackBar；關閉並回傳結果；開啟外部連結 `external,closes` | 未測試 |
| `transit_alerts.transit_alert_center.L466C24.ListView.inherent` | transit_alerts | TransitAlertCenter | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `transit_alerts.transit_alert_center.L470C23._AlertCard.onTap` | transit_alerts | TransitAlertCenter | _AlertCard | (未命名 _AlertCard) | 點擊 | `onTap` | 開啟 Dialog；開啟 SnackBar；關閉並回傳結果；開啟外部連結 `external,closes` | 未測試 |
| `transit_alerts.transit_alert_center.L492C3.Dialog.showDialog` | transit_alerts | (top-level) | Dialog | 無法開啟原始公告連結 | 彈出視窗 | `showDialog` | 開啟 Dialog「無法開啟原始公告連結」；開啟 Dialog；開啟 SnackBar；關閉並回傳結果；開啟外部連結 `external,closes` | 未測試 |
| `transit_alerts.transit_alert_center.L500C16.SingleChildScrollView.inherent` | transit_alerts | (top-level) | SingleChildScrollView | 影響範圍 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `transit_alerts.transit_alert_center.L552C28.InkWell.onTap` | transit_alerts | (top-level) | InkWell | Icon(close_rounded) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `transit_alerts.transit_alert_center.L629C30.OutlinedButton.onPressed` | transit_alerts | (top-level) | OutlinedButton | 查看原始公告 | 點擊 | `onPressed` | 開啟 SnackBar；開啟外部連結 `external` | 未測試 |
| `transit_alerts.transit_alert_center.L636C65.SnackBar.showSnackBar` | transit_alerts | (top-level) | SnackBar | 無法開啟原始公告連結 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「無法開啟原始公告連結」 | 未測試 |
| `transit_alerts.transit_alert_center.L662C28._PrimaryButton.onPressed` | transit_alerts | (top-level) | _PrimaryButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `transit_alerts.transit_alert_center.L761C16.InkWell.onTap` | transit_alerts | _AlertCard | InkWell | 最後更新 | 點擊 | `onTap` | 開啟 Dialog；開啟 SnackBar；關閉並回傳結果；開啟外部連結 `external,closes` | 未測試 |
| `transit_alerts.transit_alert_center.L932C16.InkWell.onTap` | transit_alerts | _PrimaryButton | InkWell | {label} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |

### weather（6）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `weather.weather_card.L306C5.Dialog.showDialog` | weather | WeatherAlertCard | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `weather.weather_card.L349C24.SingleChildScrollView.inherent` | weather | WeatherAlertCard | SingleChildScrollView | 目前無詳細說明。 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `weather.weather_card.L369C26.InkWell.onTap` | weather | WeatherAlertCard | InkWell | 關閉 | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `weather.weather_card.L497C13.TextButton.onPressed` | weather | WeatherAlertCard | TextButton | 重試 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `weather.weather_card.L528C16.InkWell.onTap` | weather | WeatherAlertCard | InkWell | 點擊查看完整警報資訊 | 點擊 | `onTap` | 開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `weather.weather_card.L623C16.InkWell.onTap` | weather | WeatherAlertCard | InkWell | 最低溫 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |

### youbike（10）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `youbike.bike_default_content.L68C12.SingleChildScrollView.inherent` | youbike | BikeDefaultContent | SingleChildScrollView | 最近搜尋 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `youbike.bike_default_content.L156C14.InkWell.onTap` | youbike | BikeDefaultContent | InkWell | Icon(close_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `youbike.bike_default_content.L194C15.GestureDetector.onTap` | youbike | BikeDefaultContent | GestureDetector | Icon(close_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 `destructive` | 未測試 |
| `youbike.bike_default_content.L240C26.TextField.onChanged` | youbike | BikeDefaultContent | TextField | 搜尋站點... | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `youbike.bike_default_content.L263C38.InkWell.onTap` | youbike | BikeDefaultContent | InkWell | Icon(clear_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 `destructive` | 未測試 |
| `youbike.bike_default_content.L348C12.ListView.inherent` | youbike | BikeDefaultContent | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `youbike.bike_default_content.L357C18.InkWell.onTap` | youbike | BikeDefaultContent | InkWell | Icon(electric_bike_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 `destructive` | 未測試 |
| `youbike.bike_prediction_card.L231C14.ListView.inherent` | youbike | BikePredictionCard | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `youbike.bike_prediction_card.L242C18.GestureDetector.onTap` | youbike | BikePredictionCard | GestureDetector | {t} | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖；載入／查詢資料 | 未測試 |
| `youbike.bike_prediction_card.L542C13.TextButton.onPressed` | youbike | BikePredictionCard | TextButton | 重試 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |

## 圖例

- ⚠️：無法從原始碼確認行為，需人工確認。
- `destructive`／`external`／`exit`／`permission`／`camera`：風險標記；爬蟲把這類操作排在同頁最後，外部動作（網址、分享、相機）以 mock 攔截。
- 「共用元件實例」：專案自訂元件在某頁面中的使用位置；其內部互動元件被操作時，所有外層實例會一併記為已測試。

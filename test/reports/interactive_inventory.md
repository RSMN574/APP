# 台灣通互動元件盤點報告

> 由 `dart run tool/interactive_scanner/bin/scan.dart` 自動產生（2026-12-11T23:43:14.482462）。
> 測試狀態由 `dart run tool/interactive_scanner/bin/merge_results.dart` 依自動化測試結果回填。

## 摘要

| 項目 | 數量 |
|---|---|
| 掃描檔案（lib/，排除產生檔） | 356 |
| 互動元件項目總數 | 1224 |
| 事件回呼（callback） | 494 |
| 內建互動（輸入／捲動／選單…） | 190 |
| 彈出視窗／提示（popup） | 56 |
| 共用元件實例（usage） | 438 |
| 待人工確認 | 93 |

### 依操作類型

| 操作 | 數量 |
|---|---|
| 點擊 | 403 |
| 共用元件實例 | 373 |
| 捲動 | 124 |
| 頁面內嵌（實例） | 65 |
| 彈出視窗 | 42 |
| 選擇 | 30 |
| 輸入 | 24 |
| 下拉刷新 | 21 |
| 開啟選單 | 20 |
| 左右滑動切頁 | 20 |
| 切換 | 17 |
| 變更 | 15 |
| 顯示提示 | 14 |
| 地圖載入 | 10 |
| 地圖縮放／拖曳 | 7 |
| 點擊地圖 Marker | 7 |
| 拖曳面板 | 7 |
| 分頁切換 | 5 |
| 鍵盤送出 | 4 |
| 滑桿 | 4 |
| 長按提示 | 3 |
| 縮放／拖曳 | 2 |
| 長按 | 2 |
| 底部導航切換 | 1 |
| 展開／收合 | 1 |
| 相機掃描 | 1 |
| 垂直滑動 | 1 |
| 水平滑動 | 1 |

## 明細（依 Feature 分組）

### airport（20）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `airport.airport_page.L225C17.AppCustomBar.usage` | airport | Plane | AppCustomBar |  | 共用元件實例 | `(實例)` | 在 Plane 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `airport.airport_page.L265C30.DropdownButton.inherent` | airport | Plane | DropdownButton | Icon(arrow_drop_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `airport.airport_page.L265C30.DropdownButton.onChanged` | airport | Plane | DropdownButton | Icon(arrow_drop_down_rounded) | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `airport.airport_page.L469C14.ListView.inherent` | airport | Plane | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `airport.airport_page.L483C14.GestureDetector.onTap` | airport | Plane | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `airport.airport_page.L549C12.PageView.inherent` | airport | Plane | PageView | (未命名 PageView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `airport.airport_page.L587C14.AppErrorView.usage` | airport | Plane | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 Plane 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `airport.airport_page.L601C12.SingleChildScrollView.inherent` | airport | Plane | SingleChildScrollView | {name}概況 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `airport.airport_page.L1100C14.InkWell.onTap` | airport | Plane | InkWell | Icon(phone_rounded) | 點擊 | `onTap` | 待人工確認：=> openExternalLink(context, Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'… ⚠️ | 未測試 |
| `airport.airport_page.L1181C12.FlightDashboard.usage` | airport | Plane | FlightDashboard | (未命名 FlightDashboard) | 共用元件實例 | `(實例)` | 在 Plane 中使用 FlightDashboard；其內部互動元件（見 lib/features/airport/data/pages/airport_page.dart）在此頁面情境可正常運作 | 未測試 |
| `airport.airport_page.L1185C12.SingleChildScrollView.inherent` | airport | Plane | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `airport.airport_page.L1245C26.TextField.inherent` | airport | Plane | TextField | 輸入航班號碼，例如：CI123 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `airport.airport_page.L1245C26.TextField.onSubmitted` | airport | Plane | TextField | 輸入航班號碼，例如：CI123 | 鍵盤送出 | `onSubmitted` | 載入／查詢資料 | 未測試 |
| `airport.airport_page.L1282C26.InkWell.onTap` | airport | Plane | InkWell | 查詢 | 點擊 | `onTap` | 載入／查詢資料 | 未測試 |
| `airport.airport_page.L1366C20.FlightInfoCard.usage` | airport | Plane | FlightInfoCard | (未命名 FlightInfoCard) | 共用元件實例 | `(實例)` | 在 Plane 中使用 FlightInfoCard；其內部互動元件（見 lib/features/airport/data/pages/airport_page.dart）在此頁面情境可正常運作 | 未測試 |
| `airport.airport_page.L1588C18.ListView.inherent` | airport | FlightDashboard | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `airport.airport_page.L1631C11.IconButton.onPressed` | airport | FlightDashboard | IconButton | Icon(chevron_left) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `airport.airport_page.L1652C11.IconButton.onPressed` | airport | FlightDashboard | IconButton | Icon(chevron_right) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `airport.airport_page.L2186C12.AppCard.onTap` | airport | FlightInfoCard | AppCard | 出發 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `airport.airport_page.L2281C28.SingleChildScrollView.inherent` | airport | FlightInfoCard | SingleChildScrollView | 登機門 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |

### app（21）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `app.main.L346C36.BusStopInfo.usage` | app | ProviderSetup | BusStopInfo | {link.stopName} | 頁面內嵌（實例） | `(實例)` | 於 ProviderSetup 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L349C22.StationPage.usage` | app | ProviderSetup | StationPage | (未命名 StationPage) | 頁面內嵌（實例） | `(實例)` | 於 ProviderSetup 內嵌 StationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L358C39.HsrStationPage.usage` | app | ProviderSetup | HsrStationPage | (未命名 HsrStationPage) | 頁面內嵌（實例） | `(實例)` | 於 ProviderSetup 內嵌 HsrStationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L376C27.FootprintTracker.usage` | app | ProviderSetup | FootprintTracker | (未命名 FootprintTracker) | 共用元件實例 | `(實例)` | 在 ProviderSetup 中使用 FootprintTracker；其內部互動元件（見 lib/features/footprint/data/state/footprint_tracker.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L489C16.ProviderSetup.usage` | app | (top-level) | ProviderSetup | {appProvider} | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 ProviderSetup；其內部互動元件（見 lib/main.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L494C18.NavigationBarApp.usage` | app | (top-level) | NavigationBarApp | (未命名 NavigationBarApp) | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 NavigationBarApp；其內部互動元件（見 lib/main.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L566C12.GestureDetector.onTap` | app | NavigationBarApp | GestureDetector | 台灣通 | 點擊 | `onTap` | 收起鍵盤 | 未測試 |
| `app.main.L589C20.FootprintUnlockListener.usage` | app | NavigationBarApp | FootprintUnlockListener | (未命名 FootprintUnlockListener) | 共用元件實例 | `(實例)` | 在 NavigationBarApp 中使用 FootprintUnlockListener；其內部互動元件（見 lib/features/footprint/data/widgets/footprint_unlock_listener.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L652C23.StartupGate.usage` | app | NavigationBarApp | StartupGate | (未命名 StartupGate) | 共用元件實例 | `(實例)` | 在 NavigationBarApp 中使用 StartupGate；其內部互動元件（見 lib/features/startup/data/pages/startup_gate.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L652C41.TaiwanPass.usage` | app | NavigationBarApp | TaiwanPass | (未命名 TaiwanPass) | 頁面內嵌（實例） | `(實例)` | 於 NavigationBarApp 內嵌 TaiwanPass，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L741C16.Home.usage` | app | TaiwanPass | Home | (未命名 Home) | 頁面內嵌（實例） | `(實例)` | 於 TaiwanPass 內嵌 Home，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L743C16.Commute.usage` | app | TaiwanPass | Commute | (未命名 Commute) | 共用元件實例 | `(實例)` | 在 TaiwanPass 中使用 Commute；其內部互動元件（見 lib/features/railway/data/pages/commute_page.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L745C22.NearbyStationsPage.usage` | app | TaiwanPass | NearbyStationsPage | (未命名 NearbyStationsPage) | 頁面內嵌（實例） | `(實例)` | 於 TaiwanPass 內嵌 NearbyStationsPage，其互動元件在此情境下皆可操作 | 未測試 |
| `app.main.L747C16.InfoPages.usage` | app | TaiwanPass | InfoPages | (未命名 InfoPages) | 共用元件實例 | `(實例)` | 在 TaiwanPass 中使用 InfoPages；其內部互動元件（見 lib/features/profile/data/pages/info_pages.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L761C15.AppCustomBar.usage` | app | TaiwanPass | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 TaiwanPass 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `app.main.L804C30.DropdownButton.inherent` | app | TaiwanPass | DropdownButton | Icon(arrow_drop_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `app.main.L804C30.DropdownButton.onChanged` | app | TaiwanPass | DropdownButton | Icon(arrow_drop_down_rounded) | 選擇 | `onChanged` | 呼叫 cityProvider.setCity()；更新選取／切換狀態 | 未測試 |
| `app.main.L950C22.InkWell.onTap` | app | TaiwanPass | InkWell | {SvgAssets.notifications} | 點擊 | `onTap` | 導航至 NotificationPage | 未測試 |
| `app.main.L970C13.GestureDetector.onTap` | app | TaiwanPass | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 收起鍵盤 | 未測試 |
| `app.main.L972C16.PageView.onPageChanged` | app | TaiwanPass | PageView | (未命名 PageView) | 左右滑動切頁 | `onPageChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `app.main.L992C12.AppNavigationBar.onSelected` | app | TaiwanPass | AppNavigationBar | (未命名 AppNavigationBar) | 選擇 | `onSelected` | 捲動／移動畫面或地圖 | 未測試 |

### auth（50）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `auth.forgot_password_page.L53C12.AuthFormLayout.usage` | auth | ForgotPasswordPage | AuthFormLayout | 重設密碼 | 頁面內嵌（實例） | `(實例)` | 於 ForgotPasswordPage 內嵌 AuthFormLayout，其互動元件在此情境下皆可操作 | 未測試 |
| `auth.forgot_password_page.L62C15.AuthErrorBanner.usage` | auth | ForgotPasswordPage | AuthErrorBanner | (未命名 AuthErrorBanner) | 共用元件實例 | `(實例)` | 在 ForgotPasswordPage 中使用 AuthErrorBanner；其內部互動元件（見 lib/features/auth/data/widgets/auth_error_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.forgot_password_page.L98C13.AuthEmailField.usage` | auth | ForgotPasswordPage | AuthEmailField | (未命名 AuthEmailField) | 共用元件實例 | `(實例)` | 在 ForgotPasswordPage 中使用 AuthEmailField；其內部互動元件（見 lib/features/auth/data/widgets/auth_email_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.forgot_password_page.L103C13.AuthSubmitButton.onPressed` | auth | ForgotPasswordPage | AuthSubmitButton | 寄送重設連結 | 點擊 | `onPressed` | 呼叫 AuthProvider.sendPasswordResetEmail()；更新選取／切換狀態 `destructive` | 未測試 |
| `auth.forgot_password_page.L111C15.TextButton.onPressed` | auth | ForgotPasswordPage | TextButton | 返回登入 | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `auth.login_page.L59C12.AuthFormLayout.usage` | auth | LoginPage | AuthFormLayout | 登入台灣通 | 頁面內嵌（實例） | `(實例)` | 於 LoginPage 內嵌 AuthFormLayout，其互動元件在此情境下皆可操作 | 未測試 |
| `auth.login_page.L70C17.AuthErrorBanner.usage` | auth | LoginPage | AuthErrorBanner | (未命名 AuthErrorBanner) | 共用元件實例 | `(實例)` | 在 LoginPage 中使用 AuthErrorBanner；其內部互動元件（見 lib/features/auth/data/widgets/auth_error_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.login_page.L75C15.AuthEmailField.usage` | auth | LoginPage | AuthEmailField | (未命名 AuthEmailField) | 共用元件實例 | `(實例)` | 在 LoginPage 中使用 AuthEmailField；其內部互動元件（見 lib/features/auth/data/widgets/auth_email_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.login_page.L82C15.AuthPasswordField.usage` | auth | LoginPage | AuthPasswordField | 密碼 | 共用元件實例 | `(實例)` | 在 LoginPage 中使用 AuthPasswordField；其內部互動元件（見 lib/features/auth/data/widgets/auth_password_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.login_page.L93C24.TextButton.onPressed` | auth | LoginPage | TextButton | 忘記密碼？ | 點擊 | `onPressed` | 導航至 ForgotPasswordPage | 未測試 |
| `auth.login_page.L98C45.ForgotPasswordPage.usage` | auth | LoginPage | ForgotPasswordPage | (未命名 ForgotPasswordPage) | 共用元件實例 | `(實例)` | 在 LoginPage 中使用 ForgotPasswordPage；其內部互動元件（見 lib/features/auth/data/pages/forgot_password_page.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.login_page.L124C15.AuthSubmitButton.onPressed` | auth | LoginPage | AuthSubmitButton | 登入 | 點擊 | `onPressed` | 關閉目前頁面／對話框；呼叫 AuthProvider.signIn() `closes` | 未測試 |
| `auth.login_page.L147C13.TextButton.onPressed` | auth | LoginPage | TextButton | 立即註冊 | 點擊 | `onPressed` | 導航至 RegisterPage | 未測試 |
| `auth.login_page.L152C41.RegisterPage.usage` | auth | LoginPage | RegisterPage | (未命名 RegisterPage) | 共用元件實例 | `(實例)` | 在 LoginPage 中使用 RegisterPage；其內部互動元件（見 lib/features/auth/data/pages/register_page.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.profile_page.L146C13.TextField.inherent` | auth | ProfilePage | TextField | 請輸入密碼以確認 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `auth.profile_page.L201C17.AppCustomBar.usage` | auth | ProfilePage | AppCustomBar | 個人帳號 | 共用元件實例 | `(實例)` | 在 ProfilePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.profile_page.L207C17.FilledButton.onPressed` | auth | ProfilePage | FilledButton | 登入或建立帳戶 | 點擊 | `onPressed` | 導航至 LoginPage | 未測試 |
| `auth.profile_page.L239C15.AppCustomBar.usage` | auth | ProfilePage | AppCustomBar | 個人帳號 | 共用元件實例 | `(實例)` | 在 ProfilePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.profile_page.L242C13.ListView.inherent` | auth | ProfilePage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `auth.profile_page.L287C28.IconButton.onPressed` | auth | ProfilePage | IconButton | 更換頭像 | 點擊 | `onPressed` | 開啟 SnackBar `camera` | 未測試 |
| `auth.profile_page.L304C13.AuthErrorBanner.usage` | auth | ProfilePage | AuthErrorBanner | (未命名 AuthErrorBanner) | 共用元件實例 | `(實例)` | 在 ProfilePage 中使用 AuthErrorBanner；其內部互動元件（見 lib/features/auth/data/widgets/auth_error_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.profile_page.L321C20.TextField.inherent` | auth | ProfilePage | TextField | 暱稱 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `auth.profile_page.L321C20.TextField.onSubmitted` | auth | ProfilePage | TextField | 暱稱 | 鍵盤送出 | `onSubmitted` | 開啟 SnackBar；呼叫 AuthProvider.updateProfile()；收起鍵盤 | 未測試 |
| `auth.profile_page.L335C29.IconButton.onPressed` | auth | ProfilePage | IconButton | 儲存 | 點擊 | `onPressed` | 開啟 SnackBar；呼叫 AuthProvider.updateProfile()；收起鍵盤 | 未測試 |
| `auth.profile_page.L412C28._PrimaryButton.onPressed` | auth | ProfilePage | _PrimaryButton | 重新寄送驗證信 | 點擊 | `onPressed` | 開啟 SnackBar | 未測試 |
| `auth.profile_page.L422C26.OutlinedButton.onPressed` | auth | ProfilePage | OutlinedButton | 重新檢查驗證狀態 | 點擊 | `onPressed` | 開啟 SnackBar；載入／查詢資料 | 未測試 |
| `auth.profile_page.L492C26.OutlinedButton.onPressed` | auth | ProfilePage | OutlinedButton | 立即同步行程 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `syncNow`（行為見各使用位置的「實例」項目） | 未測試 |
| `auth.profile_page.L524C11.TextButton.onPressed` | auth | ProfilePage | TextButton | 刪除帳號 | 點擊 | `onPressed` | 開啟 SnackBar；關閉目前頁面／對話框 `destructive,closes` | 未測試 |
| `auth.profile_page.L692C16.InkWell.onTap` | auth | _PrimaryButton | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |
| `auth.register_page.L81C12.AuthFormLayout.usage` | auth | RegisterPage | AuthFormLayout | 建立帳戶 | 頁面內嵌（實例） | `(實例)` | 於 RegisterPage 內嵌 AuthFormLayout，其互動元件在此情境下皆可操作 | 未測試 |
| `auth.register_page.L91C17.AuthErrorBanner.usage` | auth | RegisterPage | AuthErrorBanner | (未命名 AuthErrorBanner) | 共用元件實例 | `(實例)` | 在 RegisterPage 中使用 AuthErrorBanner；其內部互動元件（見 lib/features/auth/data/widgets/auth_error_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.register_page.L94C15.AuthEmailField.usage` | auth | RegisterPage | AuthEmailField | (未命名 AuthEmailField) | 共用元件實例 | `(實例)` | 在 RegisterPage 中使用 AuthEmailField；其內部互動元件（見 lib/features/auth/data/widgets/auth_email_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.register_page.L99C15.AuthPasswordField.usage` | auth | RegisterPage | AuthPasswordField | 密碼 | 共用元件實例 | `(實例)` | 在 RegisterPage 中使用 AuthPasswordField；其內部互動元件（見 lib/features/auth/data/widgets/auth_password_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.register_page.L110C15.AuthPasswordField.usage` | auth | RegisterPage | AuthPasswordField | 確認密碼 | 共用元件實例 | `(實例)` | 在 RegisterPage 中使用 AuthPasswordField；其內部互動元件（見 lib/features/auth/data/widgets/auth_password_field.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.register_page.L119C15.AuthSubmitButton.onPressed` | auth | RegisterPage | AuthSubmitButton | 註冊 | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `auth.register_page.L139C11.TextButton.onPressed` | auth | RegisterPage | TextButton | 登入 | 點擊 | `onPressed` | 導航至 LoginPage | 未測試 |
| `auth.register_page.L144C47.LoginPage.usage` | auth | RegisterPage | LoginPage | (未命名 LoginPage) | 頁面內嵌（實例） | `(實例)` | 於 RegisterPage 內嵌 LoginPage，其互動元件在此情境下皆可操作 | 未測試 |
| `auth.auth_account_section.L28C12.AppCard.usage` | auth | AuthAccountSection | AppCard | 訪客模式 | 共用元件實例 | `(實例)` | 在 AuthAccountSection 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.auth_account_section.L76C13.AuthErrorBanner.usage` | auth | AuthAccountSection | AuthErrorBanner | (未命名 AuthErrorBanner) | 共用元件實例 | `(實例)` | 在 AuthAccountSection 中使用 AuthErrorBanner；其內部互動元件（見 lib/features/auth/data/widgets/auth_error_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.auth_account_section.L80C13.OutlinedButton.onPressed` | auth | AuthAccountSection | OutlinedButton | 登入或建立帳戶 | 點擊 | `onPressed` | 導航至 LoginPage | 未測試 |
| `auth.auth_account_section.L88C13.OutlinedButton.onPressed` | auth | AuthAccountSection | OutlinedButton | 檢視個人資料 | 點擊 | `onPressed` | 導航至 ProfilePage | 未測試 |
| `auth.auth_account_section.L95C13.OutlinedButton.onPressed` | auth | AuthAccountSection | OutlinedButton | 登出 | 點擊 | `onPressed` | 呼叫 AuthProvider.signOut() `destructive` | 未測試 |
| `auth.auth_email_field.L18C12.TextFormField.inherent` | auth | AuthEmailField | TextFormField | Email | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `auth.auth_error_banner.L36C12.AppBanner.usage` | auth | AuthErrorBanner | AppBanner | (未命名 AppBanner) | 共用元件實例 | `(實例)` | 在 AuthErrorBanner 中使用 AppBanner；其內部互動元件（見 lib/design_system/components/app_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.auth_form_layout.L23C15.AppCustomBar.usage` | auth | AuthFormLayout | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 AuthFormLayout 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.auth_form_layout.L29C22.SingleChildScrollView.inherent` | auth | AuthFormLayout | SingleChildScrollView | Icon(directions_transit_rounded) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `auth.auth_form_layout.L38C26.AppCard.usage` | auth | AuthFormLayout | AppCard | Icon(directions_transit_rounded) | 共用元件實例 | `(實例)` | 在 AuthFormLayout 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `auth.auth_password_field.L29C12.TextFormField.inherent` | auth | AuthPasswordField | TextFormField | 顯示密碼 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `auth.auth_password_field.L42C21.IconButton.onPressed` | auth | AuthPasswordField | IconButton | 顯示密碼 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `auth.auth_submit_button.L23C14.FilledButton.onPressed` | auth | AuthSubmitButton | FilledButton | 處理中… | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |

### bus（182）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `bus.bus_history_page.L100C15.AppCustomBar.usage` | bus | BusDetailPage | AppCustomBar | 公車歷史資料 | 共用元件實例 | `(實例)` | 在 BusDetailPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_history_page.L107C20.TextField.onChanged` | bus | BusDetailPage | TextField | 搜尋站點名稱 | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.bus_history_page.L142C23.ListView.inherent` | bus | BusDetailPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L345C34.SingleChildScrollView.inherent` | bus | Bus | SingleChildScrollView | 票價說明 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L350C13.AppListTile.onTap` | bus | Bus | AppListTile | 票價說明 | 點擊 | `onTap` | 導航至 Column | 未測試 |
| `bus.bus_page.L356C13.AppListTile.onTap` | bus | Bus | AppListTile | 通阻消息 | 點擊 | `onTap` | 導航至新頁面（目的地需人工確認）；載入／查詢資料 | 未測試 |
| `bus.bus_page.L373C19.AppCustomBar.usage` | bus | Bus | AppCustomBar | 票價說明 | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L388C16.SingleChildScrollView.inherent` | bus | Bus | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L395C15.BusFareInfoView.usage` | bus | Bus | BusFareInfoView | (未命名 BusFareInfoView) | 共用元件實例 | `(實例)` | 在 Bus 中使用 BusFareInfoView；其內部互動元件（見 lib/features/bus/data/widgets/bus_fare_info_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L411C19.AppCustomBar.usage` | bus | Bus | AppCustomBar | 通阻消息 | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L425C28.AppErrorView.usage` | bus | Bus | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L450C20.ListView.inherent` | bus | Bus | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L464C12.AppCard.usage` | bus | Bus | AppCard | 無標題 | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L469C17.AppIconContainer.usage` | bus | Bus | AppIconContainer | Icon(warning_amber_rounded) | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppIconContainer；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L499C12.AppEmptyState.usage` | bus | Bus | AppEmptyState | Icon(info_outline) | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L567C22.DropdownButton.inherent` | bus | Bus | DropdownButton | Icon(keyboard_arrow_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.bus_page.L567C22.DropdownButton.onChanged` | bus | Bus | DropdownButton | Icon(keyboard_arrow_down_rounded) | 選擇 | `onChanged` | 呼叫 CityProvider.setCity()；更新頁面狀態（setState）；更新選取值（ValueNotifier）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `bus.bus_page.L684C15.AppCustomBar.usage` | bus | Bus | AppCustomBar | 公車資訊 | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L687C11.ƒappBarActionButton.onPressed` | bus | Bus | ƒappBarActionButton | 資訊 | 點擊 | `onPressed` | 待人工確認：{final l10n = AppLocalizations.of(context)!; showAppBottomSheet<void>(context, b… ⚠️ | 未測試 |
| `bus.bus_page.L695C13.GestureDetector.onTap` | bus | Bus | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 收起鍵盤 | 未測試 |
| `bus.bus_page.L755C28.DropdownButton.inherent` | bus | Bus | DropdownButton | Icon(keyboard_arrow_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.bus_page.L755C28.DropdownButton.onChanged` | bus | Bus | DropdownButton | Icon(keyboard_arrow_down_rounded) | 選擇 | `onChanged` | 更新選取值（ValueNotifier） | 未測試 |
| `bus.bus_page.L912C24.TextField.onChanged` | bus | Bus | TextField | 搜尋公車路線或站牌... | 輸入 | `onChanged` | 呼叫 provider.searchRoutes()；呼叫 provider.searchStops()；更新選取值（ValueNotifier）；載入／查詢資料 | 未測試 |
| `bus.bus_page.L941C34.GestureDetector.onTap` | bus | Bus | GestureDetector | Icon(close_rounded) | 點擊 | `onTap` | 更新選取值（ValueNotifier）；變更輸入框內容 `destructive` | 未測試 |
| `bus.bus_page.L1012C14.AppSegmentedControl.onChanged` | bus | Bus | AppSegmentedControl | (未命名 AppSegmentedControl) | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `bus.bus_page.L1055C12.PageView.inherent` | bus | Bus | PageView | (未命名 PageView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `bus.bus_page.L1066C20.RoutePlanner.usage` | bus | Bus | RoutePlanner | (未命名 RoutePlanner) | 共用元件實例 | `(實例)` | 在 Bus 中使用 RoutePlanner；其內部互動元件（見 lib/features/bus/data/pages/route_planning_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L1099C16.ListView.inherent` | bus | Bus | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L1115C12.ƒ_buildInfoCard.onTap` | bus | Bus | ƒ_buildInfoCard | (未命名 ƒ_buildInfoCard) | 點擊 | `onTap` | 導航至 BusTime；呼叫 BusProvider.fetchRouteDetail()；載入／查詢資料 | 未測試 |
| `bus.bus_page.L1132C12.ƒ_buildInfoCard.onTap` | bus | Bus | ƒ_buildInfoCard | (未命名 ƒ_buildInfoCard) | 點擊 | `onTap` | 導航至 BusStopInfo | 未測試 |
| `bus.bus_page.L1146C12.AppCard.usage` | bus | Bus | AppCard | 取消收藏 | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L1149C14.AppListTile.onTap` | bus | Bus | AppListTile | {title} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.bus_page.L1154C15.AppIconButton.onPressed` | bus | Bus | AppIconButton | 取消收藏 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onRemove`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.bus_page.L1167C12.AppEmptyState.usage` | bus | Bus | AppEmptyState | 暫無{subject} | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L1202C26.AppErrorView.usage` | bus | Bus | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 Bus 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L1220C26.BusStopList.usage` | bus | Bus | BusStopList | {list} | 共用元件實例 | `(實例)` | 在 Bus 中使用 BusStopList；其內部互動元件（見 lib/features/nearby_stations/data/pages/nearby_stations_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L1222C24.Buslist.usage` | bus | Bus | Buslist | (未命名 Buslist) | 共用元件實例 | `(實例)` | 在 Bus 中使用 Buslist；其內部互動元件（見 lib/features/bus/data/widgets/bus_list.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_page.L1320C25.BusTime.usage` | bus | Bus | BusTime | (未命名 BusTime) | 頁面內嵌（實例） | `(實例)` | 於 Bus 內嵌 BusTime，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_page.L1340C31.BusStopInfo.usage` | bus | Bus | BusStopInfo | (未命名 BusStopInfo) | 頁面內嵌（實例） | `(實例)` | 於 Bus 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_page.L1392C12.ListView.inherent` | bus | Bus | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_page.L1399C16.AppListTile.onTap` | bus | Bus | AppListTile | {name} | 點擊 | `onTap` | 導航至 BusStopInfo | 未測試 |
| `bus.bus_page.L1415C39.BusStopInfo.usage` | bus | Bus | BusStopInfo | {name} | 頁面內嵌（實例） | `(實例)` | 於 Bus 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_schedule_page.L49C14._BusScheduleView.usage` | bus | BusSchedulePage | _BusScheduleView | (未命名 _BusScheduleView) | 頁面內嵌（實例） | `(實例)` | 於 BusSchedulePage 內嵌 _BusScheduleView，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_schedule_page.L81C15.AppCustomBar.usage` | bus | _BusScheduleView | AppCustomBar | {route} 班表 | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L85C13.IconButton.onPressed` | bus | _BusScheduleView | IconButton | 重新整理班表 | 點擊 | `onPressed` | 呼叫 provider.load()；載入／查詢資料 | 未測試 |
| `bus.bus_schedule_page.L109C16._ScheduleContent.usage` | bus | _BusScheduleView | _ScheduleContent | (未命名 _ScheduleContent) | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 _ScheduleContent；其內部互動元件（見 lib/features/bus/data/pages/bus_schedule_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L116C16.AppEmptyState.usage` | bus | _BusScheduleView | AppEmptyState | 此縣市尚未提供班表 | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L122C16.RefreshIndicator.onRefresh` | bus | _BusScheduleView | RefreshIndicator | 此路線目前沒有提供每日班表。 | 下拉刷新 | `onRefresh` | 呼叫 provider.load()；載入／查詢資料 | 未測試 |
| `bus.bus_schedule_page.L124C18.ListView.inherent` | bus | _BusScheduleView | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_schedule_page.L128C15.AppEmptyState.usage` | bus | _BusScheduleView | AppEmptyState | Icon(schedule_rounded) | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L136C16.AppLoadingError.usage` | bus | _BusScheduleView | AppLoadingError | (未命名 AppLoadingError) | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 AppLoadingError；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L141C16._ScheduleContent.usage` | bus | _BusScheduleView | _ScheduleContent | (未命名 _ScheduleContent) | 共用元件實例 | `(實例)` | 在 _BusScheduleView 中使用 _ScheduleContent；其內部互動元件（見 lib/features/bus/data/pages/bus_schedule_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L161C14.AppEmptyState.usage` | bus | _ScheduleContent | AppEmptyState | (未命名 AppEmptyState) | 共用元件實例 | `(實例)` | 在 _ScheduleContent 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L173C12.RefreshIndicator.onRefresh` | bus | _ScheduleContent | RefreshIndicator | 此為業者提供的每日預定班表，並非即時預估到站時間。 | 下拉刷新 | `onRefresh` | 呼叫 provider.load()；載入／查詢資料 | 未測試 |
| `bus.bus_schedule_page.L175C14.CustomScrollView.inherent` | bus | _ScheduleContent | CustomScrollView | (未命名 CustomScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_schedule_page.L210C23.ChoiceChip.onSelected` | bus | _ScheduleContent | ChoiceChip | (未命名 ChoiceChip) | 切換 | `onSelected` | 呼叫 provider.selectDirection()；更新選取／切換狀態 | 未測試 |
| `bus.bus_schedule_page.L228C17.DropdownButtonFormField.inherent` | bus | _ScheduleContent | DropdownButtonFormField | 站牌 | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.bus_schedule_page.L228C17.DropdownButtonFormField.onChanged` | bus | _ScheduleContent | DropdownButtonFormField | 站牌 | 選擇 | `onChanged` | 呼叫 provider.selectStop()；更新選取／切換狀態 | 未測試 |
| `bus.bus_schedule_page.L256C15._SummaryCard.usage` | bus | _ScheduleContent | _SummaryCard | (未命名 _SummaryCard) | 共用元件實例 | `(實例)` | 在 _ScheduleContent 中使用 _SummaryCard；其內部互動元件（見 lib/features/bus/data/pages/bus_schedule_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_schedule_page.L355C12.AppCard.usage` | bus | _SummaryCard | AppCard | 今日已無班次 | 共用元件實例 | `(實例)` | 在 _SummaryCard 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_stop_info_page.L357C9.NearbyBikeTransferBar.usage` | bus | BusStopInfo | NearbyBikeTransferBar | (未命名 NearbyBikeTransferBar) | 共用元件實例 | `(實例)` | 在 BusStopInfo 中使用 NearbyBikeTransferBar；其內部互動元件（見 lib/features/youbike/data/widgets/nearby_bike_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_stop_info_page.L402C12.RefreshIndicator.onRefresh` | bus | BusStopInfo | RefreshIndicator | 獲取公車路線資料失敗，請稍後再試 | 下拉刷新 | `onRefresh` | 呼叫 BusProvider.loadStopInfo()；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `bus.bus_stop_info_page.L422C26.ListTile.onTap` | bus | BusStopInfo | ListTile | 未知站名 | 點擊 | `onTap` | 導航至 BusTime；呼叫 BusProvider.fetchRouteById()；載入／查詢資料 | 未測試 |
| `bus.bus_stop_info_page.L452C49.BusTime.usage` | bus | BusStopInfo | BusTime | (未命名 BusTime) | 頁面內嵌（實例） | `(實例)` | 於 BusStopInfo 內嵌 BusTime，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_stop_info_page.L677C19.AppLoadingError.usage` | bus | BusStopInfo | AppLoadingError | (未命名 AppLoadingError) | 共用元件實例 | `(實例)` | 在 BusStopInfo 中使用 AppLoadingError；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_stop_info_page.L689C19.AppEmptyState.usage` | bus | BusStopInfo | AppEmptyState | Icon(departure_board_rounded) | 共用元件實例 | `(實例)` | 在 BusStopInfo 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_stop_info_page.L700C19.AppCustomBar.usage` | bus | BusStopInfo | AppCustomBar | {widget.stop} | 共用元件實例 | `(實例)` | 在 BusStopInfo 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_stop_info_page.L705C15.ƒappBarActionButton.onPressed` | bus | BusStopInfo | ƒappBarActionButton | 重新整理 | 點擊 | `onPressed` | 呼叫 BusProvider.loadStopInfo()；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `bus.bus_stop_info_page.L721C24.PopupMenuButton.inherent` | bus | BusStopInfo | PopupMenuButton | 更多選項 | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.bus_stop_info_page.L721C24.PopupMenuButton.onSelected` | bus | BusStopInfo | PopupMenuButton | 更多選項 | 選擇 | `onSelected` | 更新選取值（ValueNotifier） | 未測試 |
| `bus.bus_stop_info_page.L791C26.TabBarView.inherent` | bus | BusStopInfo | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `bus.bus_stop_info_page.L877C32.GestureDetector.onTap` | bus | BusStopInfo | GestureDetector | {seconds} 秒 | 點擊 | `onTap` | 呼叫 BusProvider.loadStopInfo()；更新選取值（ValueNotifier）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `bus.bus_stop_info_page.L958C22.ƒ_buildTabButton.onTap` | bus | BusStopInfo | ƒ_buildTabButton | Icon(directions_bus) | 點擊 | `onTap` | 切換分頁；捲動／移動畫面或地圖 | 未測試 |
| `bus.bus_stop_info_page.L992C21.SingleChildScrollView.inherent` | bus | BusStopInfo | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_stop_info_page.L1028C14.InkWell.onTap` | bus | BusStopInfo | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.bus_time_page.L737C25.BusSchedulePage.usage` | bus | BusTime | BusSchedulePage | (未命名 BusSchedulePage) | 共用元件實例 | `(實例)` | 在 BusTime 中使用 BusSchedulePage；其內部互動元件（見 lib/features/bus/data/pages/bus_schedule_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L750C66.BusDetailPage.usage` | bus | BusTime | BusDetailPage | (未命名 BusDetailPage) | 頁面內嵌（實例） | `(實例)` | 於 BusTime 內嵌 BusDetailPage，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.bus_time_page.L795C23.AppCustomBar.usage` | bus | BusTime | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 BusTime 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L809C15.DraggableScrollableSheet.inherent` | bus | BusTime | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `bus.bus_time_page.L815C26.SingleChildScrollView.inherent` | bus | BusTime | SingleChildScrollView | 加入收藏 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_time_page.L822C35.AppCustomBar.usage` | bus | BusTime | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 BusTime 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L833C40.PopupMenuButton.inherent` | bus | BusTime | PopupMenuButton | Icon(more_vert_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.bus_time_page.L833C40.PopupMenuButton.onSelected` | bus | BusTime | PopupMenuButton | Icon(more_vert_rounded) | 選擇 | `onSelected` | 導航至 BusDetailPage、BusSchedulePage；更新選取／切換狀態 | 未測試 |
| `bus.bus_time_page.L909C40.TabBarView.inherent` | bus | BusTime | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `bus.bus_time_page.L1009C48.GestureDetector.onTap` | bus | BusTime | GestureDetector | {seconds} 秒 | 點擊 | `onTap` | 呼叫 _vm.load()；呼叫 _vm.takeInitialTabIndex()；呼叫 _vm.stopsForTab()；更新選取值（ValueNotifier）；切換分頁；捲動／移動畫面或地圖；載入／查詢資料 | 未測試 |
| `bus.bus_time_page.L1123C13.FilledButton.onPressed` | bus | BusTime | FilledButton | 重試 | 點擊 | `onPressed` | 呼叫 _vm.load()；呼叫 _vm.takeInitialTabIndex()；呼叫 _vm.stopsForTab()；呼叫 provider.fetchRouteShape()；呼叫 PolylineProvider.setPolylines()；呼叫 BusProvider.fetchRealtimePositions()；更新選取值（ValueNotifier）；更新選取／切換狀態；切換分頁；變更輸入框內容；捲動／移動畫面或地圖；載入／查詢資料 `destructive` | 未測試 |
| `bus.bus_time_page.L1164C28.ƒ_buildTabButton.onTap` | bus | BusTime | ƒ_buildTabButton | {tab0Text} | 點擊 | `onTap` | 切換分頁；捲動／移動畫面或地圖 | 未測試 |
| `bus.bus_time_page.L1174C28.ƒ_buildTabButton.onTap` | bus | BusTime | ƒ_buildTabButton | {tab1Text} | 點擊 | `onTap` | 切換分頁；捲動／移動畫面或地圖 | 未測試 |
| `bus.bus_time_page.L1199C14.InkWell.onTap` | bus | BusTime | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.bus_time_page.L1279C12.RefreshIndicator.onRefresh` | bus | BusTime | RefreshIndicator | 最近 | 下拉刷新 | `onRefresh` | 呼叫 _vm.restartCountdownIfLive()；呼叫 _vm.load()；呼叫 _vm.takeInitialTabIndex()；呼叫 _vm.stopsForTab()；更新選取值（ValueNotifier）；切換分頁；捲動／移動畫面或地圖；載入／查詢資料 | 未測試 |
| `bus.bus_time_page.L1284C14.ListView.inherent` | bus | BusTime | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_time_page.L1308C20.ListTile.onTap` | bus | BusTime | ListTile | 最近 | 點擊 | `onTap` | 開啟 Dialog | 未測試 |
| `bus.bus_time_page.L1400C12.Dialog.showDialog` | bus | BusTime | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉目前頁面／對話框 `closes` | 未測試 |
| `bus.bus_time_page.L1413C22.SingleChildScrollView.inherent` | bus | BusTime | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_time_page.L1556C14.InkWell.onTap` | bus | BusTime | InkWell | Icon(arrow_forward_ios) | 點擊 | `onTap` | 更新選取／切換狀態 | 未測試 |
| `bus.bus_time_page.L1618C16.InkWell.onTap` | bus | BusTime | InkWell | 關閉 | 點擊 | `onTap` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `bus.bus_time_page.L1677C19.AppCustomBar.usage` | bus | BusTime | AppCustomBar | 下班車資訊 | 共用元件實例 | `(實例)` | 在 BusTime 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L1681C17.ListView.inherent` | bus | BusTime | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_time_page.L1693C28.AppCard.usage` | bus | BusTime | AppCard | 公車 {plate} | 共用元件實例 | `(實例)` | 在 BusTime 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L1696C30.AppListTile.usage` | bus | BusTime | AppListTile | 公車 {plate} | 共用元件實例 | `(實例)` | 在 BusTime 中使用 AppListTile；其內部互動元件（見 lib/design_system/components/app_list_tile.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L1711C17.AppEmptyState.usage` | bus | BusTime | AppEmptyState | Icon(directions_bus_outlined) | 共用元件實例 | `(實例)` | 在 BusTime 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_time_page.L1724C35.BusStopInfo.usage` | bus | BusTime | BusStopInfo | {stopName} | 頁面內嵌（實例） | `(實例)` | 於 BusTime 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.intercity_bus_page.L41C15.AppCustomBar.usage` | bus | IntercityBus | AppCustomBar | 客運 | 共用元件實例 | `(實例)` | 在 IntercityBus 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L43C17.AppTabBar.usage` | bus | IntercityBus | AppTabBar | (未命名 AppTabBar) | 共用元件實例 | `(實例)` | 在 IntercityBus 中使用 AppTabBar；其內部互動元件（見 lib/design_system/components/app_navigation.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L54C13.TabBarView.inherent` | bus | IntercityBus | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `bus.intercity_bus_page.L56C26._TaiwanTripTab.usage` | bus | IntercityBus | _TaiwanTripTab | (未命名 _TaiwanTripTab) | 共用元件實例 | `(實例)` | 在 IntercityBus 中使用 _TaiwanTripTab；其內部互動元件（見 lib/features/bus/data/pages/intercity_bus_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L56C44._InterCityTab.usage` | bus | IntercityBus | _InterCityTab | (未命名 _InterCityTab) | 共用元件實例 | `(實例)` | 在 IntercityBus 中使用 _InterCityTab；其內部互動元件（見 lib/features/bus/data/pages/intercity_bus_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L109C18.AppSearchField.onChanged` | bus | _TaiwanTripTab | AppSearchField | 搜尋路線、景點或業者 | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.intercity_bus_page.L120C24.AppErrorView.usage` | bus | _TaiwanTripTab | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 _TaiwanTripTab 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L142C24.AppEmptyState.usage` | bus | _TaiwanTripTab | AppEmptyState | Icon(search_off_rounded) | 共用元件實例 | `(實例)` | 在 _TaiwanTripTab 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L151C22.ListView.inherent` | bus | _TaiwanTripTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.intercity_bus_page.L158C23.AppListTile.onTap` | bus | _TaiwanTripTab | AppListTile | (未命名 AppListTile) | 點擊 | `onTap` | 導航至 TaiwanTripRoutePage | 未測試 |
| `bus.intercity_bus_page.L170C45.TaiwanTripRoutePage.usage` | bus | _TaiwanTripTab | TaiwanTripRoutePage | (未命名 TaiwanTripRoutePage) | 頁面內嵌（實例） | `(實例)` | 於 _TaiwanTripTab 內嵌 TaiwanTripRoutePage，其互動元件在此情境下皆可操作 | 未測試 |
| `bus.intercity_bus_page.L253C18.AppSearchField.onChanged` | bus | _InterCityTab | AppSearchField | 搜尋路線編號或起訖站 | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.intercity_bus_page.L264C24.AppErrorView.usage` | bus | _InterCityTab | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 _InterCityTab 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.intercity_bus_page.L275C22.Buslist.usage` | bus | _InterCityTab | Buslist | (未命名 Buslist) | 共用元件實例 | `(實例)` | 在 _InterCityTab 中使用 Buslist；其內部互動元件（見 lib/features/bus/data/widgets/bus_list.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.route_planning_page.L130C20.AppErrorView.usage` | bus | RoutePlanner | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 RoutePlanner 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.route_planning_page.L133C20.AppEmptyState.usage` | bus | RoutePlanner | AppEmptyState | Icon(directions_bus_outlined) | 共用元件實例 | `(實例)` | 在 RoutePlanner 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.route_planning_page.L157C18.SingleChildScrollView.inherent` | bus | RoutePlanner | SingleChildScrollView | 選擇城市 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.route_planning_page.L171C17.ƒ_buildPickerButton.onPressed` | bus | RoutePlanner | ƒ_buildPickerButton | 請選擇路線 | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態 `closes` | 未測試 |
| `bus.route_planning_page.L190C28.ElevatedButton.onPressed` | bus | RoutePlanner | ElevatedButton | 確認行程 | 點擊 | `onPressed` | 更新選取／切換狀態 | 未測試 |
| `bus.route_planning_page.L257C14.DropdownButtonFormField.inherent` | bus | RoutePlanner | DropdownButtonFormField | (未命名 DropdownButtonFormField) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `bus.route_planning_page.L257C14.DropdownButtonFormField.onChanged` | bus | RoutePlanner | DropdownButtonFormField | (未命名 DropdownButtonFormField) | 選擇 | `onChanged` | 呼叫 BusProvider.fetchRouteNames()；更新選取值（ValueNotifier）；載入／查詢資料 | 未測試 |
| `bus.route_planning_page.L309C14.InkWell.onTap` | bus | RoutePlanner | InkWell | Icon(unfold_more) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.route_planning_page.L354C15.ƒ_buildTimelineStep.onTap` | bus | RoutePlanner | ƒ_buildTimelineStep | 出發站 | 點擊 | `onTap` | 開啟 Dialog；更新頁面狀態（setState）；更新選取／切換狀態；切換分頁；載入／查詢資料 | 未測試 |
| `bus.route_planning_page.L363C17.ƒ_buildTimelineStep.onTap` | bus | RoutePlanner | ƒ_buildTimelineStep | 到達站 | 點擊 | `onTap` | 開啟 Dialog；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `bus.route_planning_page.L425C17.ƒ_buildPickerButton.onPressed` | bus | RoutePlanner | ƒ_buildPickerButton | {content} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.route_planning_page.L457C37.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | (ScaffoldMessenger.of(context)showSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `bus.route_planning_page.L477C26.Dialog.showDialog` | bus | RoutePlanner | Dialog | DepartureStopNameZh | 彈出視窗 | `showDialog` | 開啟 Dialog「DepartureStopNameZh」；開啟 Dialog；切換分頁 | 未測試 |
| `bus.route_planning_page.L479C29.StationPickerDialog.usage` | bus | RoutePlanner | StationPickerDialog | 選擇出發站（往 {destination} 方向） | 共用元件實例 | `(實例)` | 在 RoutePlanner 中使用 StationPickerDialog；其內部互動元件（見 lib/features/bus/data/pages/route_planning_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.route_planning_page.L535C26.Dialog.showDialog` | bus | RoutePlanner | Dialog | 選擇到達站 | 彈出視窗 | `showDialog` | 開啟 Dialog「選擇到達站」；開啟 Dialog | 未測試 |
| `bus.route_planning_page.L537C29.StationPickerDialog.usage` | bus | RoutePlanner | StationPickerDialog | 選擇到達站 | 共用元件實例 | `(實例)` | 在 RoutePlanner 中使用 StationPickerDialog；其內部互動元件（見 lib/features/bus/data/pages/route_planning_page.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.route_planning_page.L556C30.Dialog.showDialog` | bus | RoutePlanner | Dialog | route | 彈出視窗 | `showDialog` | 開啟 Dialog「route」；開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態 `closes` | 未測試 |
| `bus.route_planning_page.L576C19.TextField.onChanged` | bus | RoutePlanner | TextField | 搜尋路線 | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.route_planning_page.L599C24.ListView.inherent` | bus | RoutePlanner | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.route_planning_page.L602C28.ListTile.onTap` | bus | RoutePlanner | ListTile | (未命名 ListTile) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.route_planning_page.L617C17.TextButton.onPressed` | bus | RoutePlanner | TextButton | 關閉 | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `bus.route_planning_page.L659C5.Dialog.showDialog` | bus | RoutePlanner | Dialog | 選擇類別 | 彈出視窗 | `showDialog` | 開啟 Dialog「選擇類別」；開啟 Dialog；開啟 SnackBar；關閉並回傳結果 `closes` | 未測試 |
| `bus.route_planning_page.L666C13.TextButton.onPressed` | bus | RoutePlanner | TextButton | 添加到旅行 | 點擊 | `onPressed` | 開啟 SnackBar；關閉並回傳結果 `closes` | 未測試 |
| `bus.route_planning_page.L692C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 該行程已經存在。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「該行程已經存在。」 | 未測試 |
| `bus.route_planning_page.L696C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 行程添加成功！ | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「行程添加成功！」 | 未測試 |
| `bus.route_planning_page.L700C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 添加行程失敗。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「添加行程失敗。」 | 未測試 |
| `bus.route_planning_page.L706C13.TextButton.onPressed` | bus | RoutePlanner | TextButton | 添加到上班通勤 | 點擊 | `onPressed` | 開啟 SnackBar；關閉並回傳結果 `closes` | 未測試 |
| `bus.route_planning_page.L733C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 該行程已經存在。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「該行程已經存在。」 | 未測試 |
| `bus.route_planning_page.L737C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 行程添加成功！ | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「行程添加成功！」 | 未測試 |
| `bus.route_planning_page.L741C49.SnackBar.showSnackBar` | bus | RoutePlanner | SnackBar | 添加行程失敗。 | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「添加行程失敗。」 | 未測試 |
| `bus.route_planning_page.L851C12.TextField.onChanged` | bus | StationPickerDialog | TextField | 輸入站名搜尋... | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.route_planning_page.L858C15.IconButton.onPressed` | bus | StationPickerDialog | IconButton | Icon(clear) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 `destructive` | 未測試 |
| `bus.route_planning_page.L887C13.ListView.inherent` | bus | StationPickerDialog | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.route_planning_page.L897C26.ListTile.onTap` | bus | StationPickerDialog | ListTile | {name} | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `bus.route_planning_page.L941C7.TextButton.onPressed` | bus | StationPickerDialog | TextButton | 取消 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.route_planning_page.L950C7.ElevatedButton.onPressed` | bus | StationPickerDialog | ElevatedButton | 確認選擇 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `bus.taiwan_trip_route_page.L38C45.PeriodicRefresher.onRefresh` | bus | TaiwanTripRoutePage | PeriodicRefresher | (未命名 PeriodicRefresher) | 下拉刷新 | `onRefresh` | 呼叫 BusProvider.fetchTaiwanTripEta()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `bus.taiwan_trip_route_page.L92C15.AppErrorView.usage` | bus | TaiwanTripRoutePage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 TaiwanTripRoutePage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.taiwan_trip_route_page.L102C23.AppEmptyState.usage` | bus | TaiwanTripRoutePage | AppEmptyState | Icon(signpost_outlined) | 共用元件實例 | `(實例)` | 在 TaiwanTripRoutePage 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.taiwan_trip_route_page.L106C23.TabBarView.inherent` | bus | TaiwanTripRoutePage | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `bus.taiwan_trip_route_page.L109C29._DirectionView.onRefresh` | bus | TaiwanTripRoutePage | _DirectionView | (未命名 _DirectionView) | 下拉刷新 | `onRefresh` | 呼叫 BusProvider.fetchTaiwanTripEta()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `bus.taiwan_trip_route_page.L124C21.AppCustomBar.usage` | bus | TaiwanTripRoutePage | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 TaiwanTripRoutePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.taiwan_trip_route_page.L128C19.ƒappBarActionButton.onPressed` | bus | TaiwanTripRoutePage | ƒappBarActionButton | 官方路線圖 | 點擊 | `onPressed` | 待人工確認：=> unawaited(openExternalLink(context, Uri.parse(route.routeMapImageUrl!))) ⚠️ | 未測試 |
| `bus.taiwan_trip_route_page.L138C21.AppTabBar.usage` | bus | TaiwanTripRoutePage | AppTabBar | (未命名 AppTabBar) | 共用元件實例 | `(實例)` | 在 TaiwanTripRoutePage 中使用 AppTabBar；其內部互動元件（見 lib/design_system/components/app_navigation.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.taiwan_trip_route_page.L187C12.RefreshIndicator.onRefresh` | bus | _DirectionView | RefreshIndicator | {time} 更新 | 下拉刷新 | `onRefresh` | 委派：執行使用端傳入的 `onRefresh`（行為見各使用位置的「實例」項目） | 未測試 |
| `bus.taiwan_trip_route_page.L189C14.ListView.inherent` | bus | _DirectionView | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.taiwan_trip_route_page.L201C49.AppMapView.inherent` | bus | _DirectionView | AppMapView | (未命名 AppMapView) | 地圖縮放／拖曳 | `(內建)` | 地圖可縮放、拖曳，Marker 可點擊 | 未測試 |
| `bus.taiwan_trip_route_page.L201C49.AppMapView.onMapCreated` | bus | _DirectionView | AppMapView | (未命名 AppMapView) | 地圖載入 | `onMapCreated` | 待人工確認：=> unawaited(c.tryAnimateCamera(CameraUpdate.newLatLngBounds(_bounds(located), 3… ⚠️ | 未測試 |
| `bus.taiwan_trip_route_page.L238C22.AppErrorView.usage` | bus | _DirectionView | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 _DirectionView 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.taiwan_trip_route_page.L268C22.AppListTile.usage` | bus | _DirectionView | AppListTile | ${s.sequence} | 共用元件實例 | `(實例)` | 在 _DirectionView 中使用 AppListTile；其內部互動元件（見 lib/design_system/components/app_list_tile.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bubble.L21C12.InkWell.onTap` | bus | bubble | InkWell | {plateNum} | 點擊 | `onTap` | 更新選取／切換狀態 | 未測試 |
| `bus.bus_fare_info_view.L70C11._Section.usage` | bus | BusFareInfoView | _Section | 計費方式 | 共用元件實例 | `(實例)` | 在 BusFareInfoView 中使用 _Section；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L75C17._ETicketSection.usage` | bus | BusFareInfoView | _ETicketSection | (未命名 _ETicketSection) | 共用元件實例 | `(實例)` | 在 BusFareInfoView 中使用 _ETicketSection；其內部互動元件（見 lib/features/bus/data/widgets/bus_fare_info_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L86C20.AppErrorView.usage` | bus | BusFareInfoView | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 BusFareInfoView 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L110C9._Section.usage` | bus | BusFareInfoView | _Section | 計費方式 | 共用元件實例 | `(實例)` | 在 BusFareInfoView 中使用 _Section；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L115C15._ETicketSection.usage` | bus | BusFareInfoView | _ETicketSection | (未命名 _ETicketSection) | 共用元件實例 | `(實例)` | 在 BusFareInfoView 中使用 _ETicketSection；其內部互動元件（見 lib/features/bus/data/widgets/bus_fare_info_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L123C9._Section.usage` | bus | BusFareInfoView | _Section | 計費方式 | 共用元件實例 | `(實例)` | 在 BusFareInfoView 中使用 _Section；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L138C9._Section.usage` | bus | BusFareInfoView | _Section | 一段票票價 | 共用元件實例 | `(實例)` | 在 BusFareInfoView 中使用 _Section；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L153C9._Section.usage` | bus | BusFareInfoView | _Section | 免費路線 | 共用元件實例 | `(實例)` | 在 BusFareInfoView 中使用 _Section；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L159C9._Section.usage` | bus | BusFareInfoView | _Section | {city}市民優惠 | 共用元件實例 | `(實例)` | 在 BusFareInfoView 中使用 _Section；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L164C13._ETicketSection.usage` | bus | BusFareInfoView | _ETicketSection | (未命名 _ETicketSection) | 共用元件實例 | `(實例)` | 在 BusFareInfoView 中使用 _ETicketSection；其內部互動元件（見 lib/features/bus/data/widgets/bus_fare_info_view.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L224C12.AppInfoCard.usage` | bus | _Section | AppInfoCard | {title} | 共用元件實例 | `(實例)` | 在 _Section 中使用 AppInfoCard；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_fare_info_view.L246C12._Section.usage` | bus | _ETicketSection | _Section | 電子票證 | 共用元件實例 | `(實例)` | 在 _ETicketSection 中使用 _Section；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `bus.bus_list.L31C11.ListView.inherent` | bus | Buslist | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `bus.bus_list.L122C16.InkWell.onTap` | bus | Buslist | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 BusTime；更新選取／切換狀態 | 未測試 |
| `bus.bus_list.L281C66.BusTime.usage` | bus | Buslist | BusTime | (未命名 BusTime) | 頁面內嵌（實例） | `(實例)` | 於 Buslist 內嵌 BusTime，其互動元件在此情境下皆可操作 | 未測試 |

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

### ev_charging（23）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `ev_charging.ev_station_page.L219C22.Marker.onTap` | ev_charging | EVStation | Marker | (未命名 Marker) | 點擊地圖 Marker | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 | 未測試 |
| `ev_charging.ev_station_page.L291C17.AppCustomBar.usage` | ev_charging | EVStation | AppCustomBar | 充電樁資訊 | 共用元件實例 | `(實例)` | 在 EVStation 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `ev_charging.ev_station_page.L301C24.DropdownButton.inherent` | ev_charging | EVStation | DropdownButton | Icon(keyboard_arrow_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `ev_charging.ev_station_page.L301C24.DropdownButton.onChanged` | ev_charging | EVStation | DropdownButton | Icon(keyboard_arrow_down_rounded) | 選擇 | `onChanged` | 呼叫 EvStationProvider.stations()；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `ev_charging.ev_station_page.L396C19.ƒmap.onMapCreated` | ev_charging | EVStation | ƒmap | (未命名 ƒmap) | 地圖載入 | `onMapCreated` | 待人工確認：{_mapController = controller;} ⚠️ | 未測試 |
| `ev_charging.ev_station_page.L408C19.DraggableScrollableSheet.inherent` | ev_charging | EVStation | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `ev_charging.ev_station_page.L442C40.TextField.onChanged` | ev_charging | EVStation | TextField | 搜尋站點名稱或地址 | 輸入 | `onChanged` | 呼叫 MarkerProvider.setMarkers()；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 | 未測試 |
| `ev_charging.ev_station_page.L464C47.IconButton.onPressed` | ev_charging | EVStation | IconButton | Icon(clear_rounded) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `ev_charging.ev_station_page.L486C42.FilterChip.onSelected` | ev_charging | EVStation | FilterChip | 只看有空槍 | 切換 | `onSelected` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `ev_charging.ev_station_page.L518C14.SingleChildScrollView.inherent` | ev_charging | EVStation | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ev_charging.ev_station_page.L521C16.AppErrorView.usage` | ev_charging | EVStation | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 EVStation 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `ev_charging.ev_station_page.L528C12.ListView.inherent` | ev_charging | EVStation | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ev_charging.ev_station_page.L580C14.SingleChildScrollView.inherent` | ev_charging | EVStation | SingleChildScrollView | 找不到符合的充電站 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ev_charging.ev_station_page.L632C16.InkWell.onTap` | ev_charging | EVStation | InkWell | 未命名充電站 | 點擊 | `onTap` | 導航至 StationDetailPage | 未測試 |
| `ev_charging.ev_station_page.L637C37.StationDetailPage.usage` | ev_charging | EVStation | StationDetailPage | (未命名 StationDetailPage) | 頁面內嵌（實例） | `(實例)` | 於 EVStation 內嵌 StationDetailPage，其互動元件在此情境下皆可操作 | 未測試 |
| `ev_charging.ev_station_page.L745C23.ƒ_buildActionChip.onTap` | ev_charging | EVStation | ƒ_buildActionChip | 聯絡 | 點擊 | `onTap` | 待人工確認：=> StationActions.makeCall(station['Telephone']) ⚠️ | 未測試 |
| `ev_charging.ev_station_page.L752C21.ƒ_buildActionChip.onTap` | ev_charging | EVStation | ƒ_buildActionChip | 導航 | 點擊 | `onTap` | 待人工確認：{double lat = double.tryParse(station['PositionLat'].toString()) ?? 0.0; double … ⚠️ | 未測試 |
| `ev_charging.ev_station_page.L767C21.ƒ_buildActionChip.onTap` | ev_charging | EVStation | ƒ_buildActionChip | 分享 | 點擊 | `onTap` | 待人工確認：=> StationActions.shareStation(station) ⚠️ | 未測試 |
| `ev_charging.ev_station_page.L834C14.InkWell.onTap` | ev_charging | EVStation | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `ev_charging.ev_station_page.L1011C15.AppCustomBar.usage` | ev_charging | StationDetailPage | AppCustomBar | 充電站詳情 | 共用元件實例 | `(實例)` | 在 StationDetailPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `ev_charging.ev_station_page.L1017C13.CustomScrollView.inherent` | ev_charging | StationDetailPage | CustomScrollView | (未命名 CustomScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ev_charging.ev_station_page.L1045C14.AppExpansionTile.usage` | ev_charging | StationDetailPage | AppExpansionTile | (未命名 AppExpansionTile) | 共用元件實例 | `(實例)` | 在 StationDetailPage 中使用 AppExpansionTile；其內部互動元件（見 lib/design_system/components/app_utility_components.dart）在此頁面情境可正常運作 | 未測試 |
| `ev_charging.ev_station_page.L1285C14.SingleChildScrollView.inherent` | ev_charging | StationDetailPage | SingleChildScrollView | 沒有可用的充電接口 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |

### ferry（25）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `ferry.ferry_page.L47C15.AppCustomBar.usage` | ferry | FerryPage | AppCustomBar | 船運 | 共用元件實例 | `(實例)` | 在 FerryPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L51C11.IconButton.onPressed` | ferry | FerryPage | IconButton | 重新整理 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `ferry.ferry_page.L60C11.AppTabBar.usage` | ferry | FerryPage | AppTabBar | (未命名 AppTabBar) | 共用元件實例 | `(實例)` | 在 FerryPage 中使用 AppTabBar；其內部互動元件（見 lib/design_system/components/app_navigation.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L69C20.TabBarView.inherent` | ferry | FerryPage | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `ferry.ferry_page.L74C17._CatalogView.usage` | ferry | FerryPage | _CatalogView | (未命名 _CatalogView) | 共用元件實例 | `(實例)` | 在 FerryPage 中使用 _CatalogView；其內部互動元件（見 lib/features/ferry/data/pages/ferry_page.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L77C37._RoutesTab.usage` | ferry | FerryPage | _RoutesTab | (未命名 _RoutesTab) | 共用元件實例 | `(實例)` | 在 FerryPage 中使用 _RoutesTab；其內部互動元件（見 lib/features/ferry/data/pages/ferry_page.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L78C17._CatalogView.usage` | ferry | FerryPage | _CatalogView | (未命名 _CatalogView) | 共用元件實例 | `(實例)` | 在 FerryPage 中使用 _CatalogView；其內部互動元件（見 lib/features/ferry/data/pages/ferry_page.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L81C37._PortsTab.usage` | ferry | FerryPage | _PortsTab | (未命名 _PortsTab) | 共用元件實例 | `(實例)` | 在 FerryPage 中使用 _PortsTab；其內部互動元件（見 lib/features/ferry/data/pages/ferry_page.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L82C17._NewsTab.usage` | ferry | FerryPage | _NewsTab | (未命名 _NewsTab) | 共用元件實例 | `(實例)` | 在 FerryPage 中使用 _NewsTab；其內部互動元件（見 lib/features/ferry/data/pages/ferry_page.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L108C18.AppErrorView.usage` | ferry | _CatalogView | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 _CatalogView 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L177C16.ListView.inherent` | ferry | _RoutesTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ferry.ferry_page.L185C24.AppSearchField.usage` | ferry | _RoutesTab | AppSearchField | 搜尋航線或港口 | 共用元件實例 | `(實例)` | 在 _RoutesTab 中使用 AppSearchField；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L211C20._RouteCard.usage` | ferry | _RoutesTab | _RouteCard | (未命名 _RouteCard) | 共用元件實例 | `(實例)` | 在 _RoutesTab 中使用 _RouteCard；其內部互動元件（見 lib/features/ferry/data/pages/ferry_page.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L234C14.AppCard.onTap` | ferry | _RouteCard | AppCard | 暫停營運 | 點擊 | `onTap` | 待人工確認：=> showFerryRouteSheet(context, catalog, route) ⚠️ | 未測試 |
| `ferry.ferry_page.L275C63.AppButton.onPressed` | ferry | (top-level) | AppButton | {label} | 點擊 | `onPressed` | 待人工確認：=> openExternalLink(sheet, Uri.parse(url)) ⚠️ | 未測試 |
| `ferry.ferry_page.L281C14.SingleChildScrollView.inherent` | ferry | (top-level) | SingleChildScrollView | 暫停營運 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ferry.ferry_page.L371C27.SingleChildScrollView.inherent` | ferry | _PortsTab | SingleChildScrollView | {count} 條航線 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ferry.ferry_page.L386C37._RouteCard.usage` | ferry | _PortsTab | _RouteCard | (未命名 _RouteCard) | 共用元件實例 | `(實例)` | 在 _PortsTab 中使用 _RouteCard；其內部互動元件（見 lib/features/ferry/data/pages/ferry_page.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L398C9.Marker.onTap` | ferry | _PortsTab | Marker | (未命名 Marker) | 點擊地圖 Marker | `onTap` | 待人工確認：=> _showPort(context, p) ⚠️ | 未測試 |
| `ferry.ferry_page.L438C18.AppErrorView.usage` | ferry | _NewsTab | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 _NewsTab 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L442C18.AppEmptyState.usage` | ferry | _NewsTab | AppEmptyState | Icon(campaign_outlined) | 共用元件實例 | `(實例)` | 在 _NewsTab 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L445C16.ListView.inherent` | ferry | _NewsTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `ferry.ferry_page.L448C40._NewsCard.usage` | ferry | _NewsTab | _NewsCard | (未命名 _NewsCard) | 共用元件實例 | `(實例)` | 在 _NewsTab 中使用 _NewsCard；其內部互動元件（見 lib/features/ferry/data/pages/ferry_page.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L474C14.AppCard.usage` | ferry | _NewsCard | AppCard | 查看公告 | 共用元件實例 | `(實例)` | 在 _NewsCard 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `ferry.ferry_page.L493C24.AppButton.onPressed` | ferry | _NewsCard | AppButton | 查看公告 | 點擊 | `onPressed` | 待人工確認：=> openExternalLink(context, Uri.parse(news.url!)) ⚠️ | 未測試 |

### footprint（35）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `footprint.footprint_page.L61C14.TabBarView.inherent` | footprint | FootprintPage | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `footprint.footprint_page.L64C11._CitiesTab.usage` | footprint | FootprintPage | _CitiesTab | (未命名 _CitiesTab) | 共用元件實例 | `(實例)` | 在 FootprintPage 中使用 _CitiesTab；其內部互動元件（見 lib/features/footprint/data/pages/footprint_page.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L65C11._CheckInsTab.usage` | footprint | FootprintPage | _CheckInsTab | (未命名 _CheckInsTab) | 共用元件實例 | `(實例)` | 在 FootprintPage 中使用 _CheckInsTab；其內部互動元件（見 lib/features/footprint/data/pages/footprint_page.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L66C11._AchievementsTab.usage` | footprint | FootprintPage | _AchievementsTab | (未命名 _AchievementsTab) | 共用元件實例 | `(實例)` | 在 FootprintPage 中使用 _AchievementsTab；其內部互動元件（見 lib/features/footprint/data/pages/footprint_page.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L70C14.AppErrorView.usage` | footprint | FootprintPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 FootprintPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L76C15.AppCustomBar.usage` | footprint | FootprintPage | AppCustomBar | 我的足跡 | 共用元件實例 | `(實例)` | 在 FootprintPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L79C11.AppIconButton.onPressed` | footprint | FootprintPage | AppIconButton | 足跡設定 | 點擊 | `onPressed` | 更新選取／切換狀態 | 未測試 |
| `footprint.footprint_page.L86C30.FootprintSettingsSheet.usage` | footprint | FootprintPage | FootprintSettingsSheet | (未命名 FootprintSettingsSheet) | 共用元件實例 | `(實例)` | 在 FootprintPage 中使用 FootprintSettingsSheet；其內部互動元件（見 lib/features/footprint/data/pages/footprint_page.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L91C17.AppTabBar.usage` | footprint | FootprintPage | AppTabBar | (未命名 AppTabBar) | 共用元件實例 | `(實例)` | 在 FootprintPage 中使用 AppTabBar；其內部互動元件（見 lib/design_system/components/app_navigation.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L112C41.AppEmptyState.usage` | footprint | _Empty | AppEmptyState | 還沒有足跡 | 共用元件實例 | `(實例)` | 在 _Empty 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L132C12.ListView.inherent` | footprint | _CitiesTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `footprint.footprint_page.L145C24.AppMetricTile.usage` | footprint | _CitiesTab | AppMetricTile | 行政區 | 共用元件實例 | `(實例)` | 在 _CitiesTab 中使用 AppMetricTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L153C24.AppMetricTile.usage` | footprint | _CitiesTab | AppMetricTile | 縣市 | 共用元件實例 | `(實例)` | 在 _CitiesTab 中使用 AppMetricTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L162C24.AppMetricTile.usage` | footprint | _CitiesTab | AppMetricTile | 成就 | 共用元件實例 | `(實例)` | 在 _CitiesTab 中使用 AppMetricTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L177C20.AppErrorView.usage` | footprint | _CitiesTab | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 _CitiesTab 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L185C17._Empty.usage` | footprint | _CitiesTab | _Empty | (未命名 _Empty) | 共用元件實例 | `(實例)` | 在 _CitiesTab 中使用 _Empty；其內部互動元件（見 lib/features/footprint/data/pages/footprint_page.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L188C13.AppCard.onTap` | footprint | _CitiesTab | AppCard | {visited}/{total} 區・{percent}% | 點擊 | `onTap` | 待人工確認：=> showAppBottomSheet<void>(context, builder: (_) => _CityTownsSheet(city: c)) ⚠️ | 未測試 |
| `footprint.footprint_page.L193C33._CityTownsSheet.usage` | footprint | _CitiesTab | _CityTownsSheet | (未命名 _CityTownsSheet) | 共用元件實例 | `(實例)` | 在 _CitiesTab 中使用 _CityTownsSheet；其內部互動元件（見 lib/features/footprint/data/pages/footprint_page.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L220C14.ListView.inherent` | footprint | _CityTownsSheet | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `footprint.footprint_page.L280C40._Empty.usage` | footprint | _CheckInsTab | _Empty | (未命名 _Empty) | 共用元件實例 | `(實例)` | 在 _CheckInsTab 中使用 _Empty；其內部互動元件（見 lib/features/footprint/data/pages/footprint_page.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L284C12.ListView.inherent` | footprint | _CheckInsTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `footprint.footprint_page.L290C16.AppListTile.usage` | footprint | _CheckInsTab | AppListTile | {c.town} | 共用元件實例 | `(實例)` | 在 _CheckInsTab 中使用 AppListTile；其內部互動元件（見 lib/design_system/components/app_list_tile.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L321C12.ListView.inherent` | footprint | _AchievementsTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `footprint.footprint_page.L332C37.AchievementTile.usage` | footprint | _AchievementsTab | AchievementTile | (未命名 AchievementTile) | 共用元件實例 | `(實例)` | 在 _AchievementsTab 中使用 AchievementTile；其內部互動元件（見 lib/features/footprint/data/widgets/achievement_tile.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L339C35.AchievementTile.usage` | footprint | _AchievementsTab | AchievementTile | (未命名 AchievementTile) | 共用元件實例 | `(實例)` | 在 _AchievementsTab 中使用 AchievementTile；其內部互動元件（見 lib/features/footprint/data/widgets/achievement_tile.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L382C14.ListView.inherent` | footprint | FootprintSettingsSheet | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `footprint.footprint_page.L390C11.AppSwitchTile.onChanged` | footprint | FootprintSettingsSheet | AppSwitchTile | 自動打卡 | 變更 | `onChanged` | 呼叫 vm.setAutoCheckIn()；更新選取／切換狀態 | 未測試 |
| `footprint.footprint_page.L397C11.AppSwitchTile.onChanged` | footprint | FootprintSettingsSheet | AppSwitchTile | 同步到雲端 | 變更 | `onChanged` | 呼叫 vm.setCloudSync()；更新選取／切換狀態 | 未測試 |
| `footprint.footprint_page.L408C13.AppListTile.onTap` | footprint | FootprintSettingsSheet | AppListTile | 同步中… | 點擊 | `onTap` | 呼叫 vm.syncNow() | 未測試 |
| `footprint.footprint_page.L421C22.AppErrorView.usage` | footprint | FootprintSettingsSheet | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 FootprintSettingsSheet 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_page.L428C11.AppListTile.onTap` | footprint | FootprintSettingsSheet | AppListTile | 清除足跡 | 點擊 | `onTap` | 呼叫 vm.clear()；變更輸入框內容 `destructive` | 未測試 |
| `footprint.footprint_tracker.L42C18.PeriodicRefresher.onRefresh` | footprint | FootprintTracker | PeriodicRefresher | (未命名 PeriodicRefresher) | 下拉刷新 | `onRefresh` | 待人工確認：async {if (!_started \|\| _inBackground) return; final result = await _location.cu… `permission` ⚠️ | 未測試 |
| `footprint.achievement_tile.L29C12.AppCard.usage` | footprint | AchievementTile | AppCard | 已解鎖 | 共用元件實例 | `(實例)` | 在 AchievementTile 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.achievement_tile.L35C11.AppIconContainer.usage` | footprint | AchievementTile | AppIconContainer | Icon(lock_outline_rounded) | 共用元件實例 | `(實例)` | 在 AchievementTile 中使用 AppIconContainer；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `footprint.footprint_unlock_listener.L65C49.FootprintPage.usage` | footprint | FootprintUnlockListener | FootprintPage | (未命名 FootprintPage) | 頁面內嵌（實例） | `(實例)` | 於 FootprintUnlockListener 內嵌 FootprintPage，其互動元件在此情境下皆可操作 | 未測試 |

### home（31）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `home.home.L57C20._HomeContent.usage` | home | Home | _HomeContent | (未命名 _HomeContent) | 頁面內嵌（實例） | `(實例)` | 於 Home 內嵌 _HomeContent，其互動元件在此情境下皆可操作 | 未測試 |
| `home.home.L217C23.Marker.onTap` | home | _HomeContent | Marker | {customIcon} | 點擊地圖 Marker | `onTap` | 更新選取／切換狀態；載入／查詢資料 `destructive` | 未測試 |
| `home.home.L239C24.BottomSheet.showBottomSheet` | home | _HomeContent | BottomSheet | (showBottomSheet) | 彈出視窗 | `showBottomSheet` | 開啟 BottomSheet；開啟 BottomSheet；呼叫 ChangeNotifierProvider.value() | 未測試 |
| `home.home.L245C18.DraggableScrollableSheet.inherent` | home | _HomeContent | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `home.home.L311C22.HomeMap.onMapCreated` | home | _HomeContent | HomeMap | (未命名 HomeMap) | 地圖載入 | `onMapCreated` | 待人工確認：{_mapController = controller; _centeredOnUser = false; _centerOnUserIfReady();} ⚠️ | 未測試 |
| `home.home.L330C22.MapLocateButton.usage` | home | _HomeContent | MapLocateButton | home_locate | 共用元件實例 | `(實例)` | 在 _HomeContent 中使用 MapLocateButton；其內部互動元件（見 lib/core/widgets/map_locate_button.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home.L346C28.MapAttribution.usage` | home | _HomeContent | MapAttribution | (未命名 MapAttribution) | 共用元件實例 | `(實例)` | 在 _HomeContent 中使用 MapAttribution；其內部互動元件（見 lib/core/widgets/map/app_map_view.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home.L353C54.HomeBottomSheet.usage` | home | _HomeContent | HomeBottomSheet | (未命名 HomeBottomSheet) | 共用元件實例 | `(實例)` | 在 _HomeContent 中使用 HomeBottomSheet；其內部互動元件（見 lib/features/home/data/widgets/home_bottom_sheet.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home.L408C27.BikeDefaultContent.usage` | home | _HomeContent | BikeDefaultContent | (未命名 BikeDefaultContent) | 共用元件實例 | `(實例)` | 在 _HomeContent 中使用 BikeDefaultContent；其內部互動元件（見 lib/features/youbike/data/widgets/bike_default_content.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home.L461C13.TextButton.onPressed` | home | _HomeContent | TextButton | 重試 | 點擊 | `onPressed` | 更新選取／切換狀態；載入／查詢資料 `destructive` | 未測試 |
| `home.home.L478C16.TextButton.onPressed` | home | _HomeContent | TextButton | 無法載入站點，點此重試 | 點擊 | `onPressed` | 呼叫 BikeProvider.loadStations()；呼叫 provider.setMarkers()；呼叫 provider.setItems()；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `home.home.L568C12.ListView.inherent` | home | _HomeContent | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `home.home.L660C13.ElevatedButton.onPressed` | home | _HomeContent | ElevatedButton | 路線指引 | 點擊 | `onPressed` | 待人工確認：async {final url = 'https://www.google.com/maps/dir/?api=1&destination=${station… ⚠️ | 未測試 |
| `home.home.L826C9.BikePredictionCard.usage` | home | _HomeContent | BikePredictionCard | (未命名 BikePredictionCard) | 共用元件實例 | `(實例)` | 在 _HomeContent 中使用 BikePredictionCard；其內部互動元件（見 lib/features/youbike/data/widgets/bike_prediction_card.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home.L830C9.AppButton.onPressed` | home | _HomeContent | AppButton | 附近公車站 | 點擊 | `onPressed` | 導航至 YouBikeStationPage | 未測試 |
| `home.home.L837C31.YouBikeStationPage.usage` | home | _HomeContent | YouBikeStationPage | (未命名 YouBikeStationPage) | 頁面內嵌（實例） | `(實例)` | 於 _HomeContent 內嵌 YouBikeStationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `home.home.L875C20.ListView.inherent` | home | _HomeContent | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `home.home.L884C24.GestureDetector.onTap` | home | _HomeContent | GestureDetector | {count} 柱 | 點擊 | `onTap` | 更新選取／切換狀態；載入／查詢資料 `destructive` | 未測試 |
| `home.home_bottom_sheet.L46C12.DraggableScrollableSheet.inherent` | home | HomeBottomSheet | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `home.home_bottom_sheet.L77C20.CustomScrollView.inherent` | home | HomeBottomSheet | CustomScrollView | (未命名 CustomScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `home.home_bottom_sheet.L99C26.TransportGrid.usage` | home | HomeBottomSheet | TransportGrid | (未命名 TransportGrid) | 共用元件實例 | `(實例)` | 在 HomeBottomSheet 中使用 TransportGrid；其內部互動元件（見 lib/features/home/data/widgets/transport_grid.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home_bottom_sheet.L114C30.WeatherAlertCard.usage` | home | HomeBottomSheet | WeatherAlertCard | (未命名 WeatherAlertCard) | 共用元件實例 | `(實例)` | 在 HomeBottomSheet 中使用 WeatherAlertCard；其內部互動元件（見 lib/features/weather/data/widgets/weather_card.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home_bottom_sheet.L125C28.TransitAlertCenter.usage` | home | HomeBottomSheet | TransitAlertCenter | (未命名 TransitAlertCenter) | 共用元件實例 | `(實例)` | 在 HomeBottomSheet 中使用 TransitAlertCenter；其內部互動元件（見 lib/features/transit_alerts/data/widgets/transit_alert_center.dart）在此頁面情境可正常運作 | 未測試 |
| `home.home_map.L25C12.AppMapView.inherent` | home | HomeMap | AppMapView | (未命名 AppMapView) | 地圖縮放／拖曳 | `(內建)` | 地圖可縮放、拖曳，Marker 可點擊 | 未測試 |
| `home.home_map.L25C12.AppMapView.onMapCreated` | home | HomeMap | AppMapView | (未命名 AppMapView) | 地圖載入 | `onMapCreated` | 委派：執行使用端傳入的 `onMapCreated`（行為見各使用位置的「實例」項目） | 未測試 |
| `home.transport_grid.L131C14.ListView.inherent` | home | TransportGrid | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `home.transport_grid.L177C22.PageView.onPageChanged` | home | TransportGrid | PageView | (未命名 PageView) | 左右滑動切頁 | `onPageChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `home.transport_grid.L233C14.InkWell.onTap` | home | TransportGrid | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 Bus、route:route | 未測試 |
| `home.transport_grid.L288C14.InkWell.onTap` | home | TransportGrid | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 Bus、route:route | 未測試 |
| `home.transport_grid.L328C12.AppPageIndicator.onSelected` | home | TransportGrid | AppPageIndicator | (未命名 AppPageIndicator) | 選擇 | `onSelected` | 捲動／移動畫面或地圖 | 未測試 |
| `home.transport_grid.L352C66.Bus.usage` | home | TransportGrid | Bus | (未命名 Bus) | 頁面內嵌（實例） | `(實例)` | 於 TransportGrid 內嵌 Bus，其互動元件在此情境下皆可操作 | 未測試 |

### metro（87）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `metro.metro_page.L92C15.AppCustomBar.usage` | metro | Metro | AppCustomBar | {s.title} | 共用元件實例 | `(實例)` | 在 Metro 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L95C11.ƒappBarActionButton.onPressed` | metro | Metro | ƒappBarActionButton | Icon(refresh_rounded) | 點擊 | `onPressed` | 呼叫 MetroProvider.load()；載入／查詢資料 | 未測試 |
| `metro.metro_page.L103C13.GestureDetector.onTap` | metro | Metro | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 收起鍵盤 | 未測試 |
| `metro.metro_page.L108C36.MetroErrorView.usage` | metro | Metro | MetroErrorView | (未命名 MetroErrorView) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroErrorView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L130C14.SingleChildScrollView.inherent` | metro | Metro | SingleChildScrollView | {page} | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_page.L143C11.MetroNoticeBar.usage` | metro | Metro | MetroNoticeBar | Icon(cloud_off_rounded) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroNoticeBar；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L151C20.MetroSystemDropdown.usage` | metro | Metro | MetroSystemDropdown | (未命名 MetroSystemDropdown) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroSystemDropdown；其內部互動元件（見 lib/features/metro/data/widgets/metro_header.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L154C20.MetroSearchSection.usage` | metro | Metro | MetroSearchSection | (未命名 MetroSearchSection) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroSearchSection；其內部互動元件（見 lib/features/metro/data/widgets/metro_header.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L169C25._PageTabBar.usage` | metro | Metro | _PageTabBar | (未命名 _PageTabBar) | 共用元件實例 | `(實例)` | 在 Metro 中使用 _PageTabBar；其內部互動元件（見 lib/features/metro/data/pages/metro_page.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L171C34.TabBarView.inherent` | metro | Metro | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `metro.metro_page.L176C31.MetroGeoMap.usage` | metro | Metro | MetroGeoMap | (未命名 MetroGeoMap) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroGeoMap；其內部互動元件（見 lib/features/metro/data/widgets/metro_geo_map.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L177C31.MetroPlanTab.usage` | metro | Metro | MetroPlanTab | (未命名 MetroPlanTab) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroPlanTab；其內部互動元件（見 lib/features/metro/data/widgets/metro_plan_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L178C31.MetroLinesTab.usage` | metro | Metro | MetroLinesTab | (未命名 MetroLinesTab) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroLinesTab；其內部互動元件（見 lib/features/metro/data/widgets/metro_lines_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L179C37.MetroNearbyTab.usage` | metro | Metro | MetroNearbyTab | (未命名 MetroNearbyTab) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroNearbyTab；其內部互動元件（見 lib/features/metro/data/widgets/metro_nearby_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L186C19.MetroSuggestionsOverlay.usage` | metro | Metro | MetroSuggestionsOverlay | (未命名 MetroSuggestionsOverlay) | 共用元件實例 | `(實例)` | 在 Metro 中使用 MetroSuggestionsOverlay；其內部互動元件（見 lib/features/metro/data/widgets/metro_suggestions.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_page.L221C12.MetroTabBar.usage` | metro | _PageTabBar | MetroTabBar | (未命名 MetroTabBar) | 共用元件實例 | `(實例)` | 在 _PageTabBar 中使用 MetroTabBar；其內部互動元件（見 lib/features/metro/data/widgets/metro_tab_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_board_view_model.L27C18.PeriodicRefresher.onRefresh` | metro | MetroStationBoardViewModel | PeriodicRefresher | (未命名 PeriodicRefresher) | 下拉刷新 | `onRefresh` | 更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `metro.metro_geo_map.L209C14.MetroEmptyView.usage` | metro | MetroGeoMap | MetroEmptyView | Icon(map_outlined) | 共用元件實例 | `(實例)` | 在 MetroGeoMap 中使用 MetroEmptyView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_geo_map.L258C13.InteractiveViewer.inherent` | metro | MetroGeoMap | InteractiveViewer | (未命名 InteractiveViewer) | 縮放／拖曳 | `(內建)` | 雙指縮放與拖曳 | 未測試 |
| `metro.metro_geo_map.L264C22.GestureDetector.onTapUp` | metro | MetroGeoMap | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTapUp` | 捲動／移動畫面或地圖 | 未測試 |
| `metro.metro_geo_map.L304C19.IconButton.onPressed` | metro | MetroGeoMap | IconButton | Icon(add) | 點擊 | `onPressed` | 捲動／移動畫面或地圖 | 未測試 |
| `metro.metro_geo_map.L309C19.IconButton.onPressed` | metro | MetroGeoMap | IconButton | Icon(remove) | 點擊 | `onPressed` | 捲動／移動畫面或地圖 | 未測試 |
| `metro.metro_geo_map.L314C19.IconButton.onPressed` | metro | MetroGeoMap | IconButton | Icon(center_focus_strong) | 點擊 | `onPressed` | 捲動／移動畫面或地圖 | 未測試 |
| `metro.metro_geo_map.L327C24._PlanChip.onTap` | metro | MetroGeoMap | _PlanChip | (未命名 _PlanChip) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onOpenPlan`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_geo_map.L334C24.MetroNoticeBar.usage` | metro | MetroGeoMap | MetroNoticeBar | Icon(hourglass_empty_rounded) | 共用元件實例 | `(實例)` | 在 MetroGeoMap 中使用 MetroNoticeBar；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_geo_map.L411C14.InkWell.onTap` | metro | _PlanChip | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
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
| `metro.metro_plan_tab.L34C12.ListView.inherent` | metro | MetroPlanTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_plan_tab.L37C9._EndpointCard.onTap` | metro | MetroPlanTab | _EndpointCard | {s.startPoint} | 點擊 | `onTap` | 開啟 BottomSheet | 未測試 |
| `metro.metro_plan_tab.L46C18.IconButton.onPressed` | metro | MetroPlanTab | IconButton | Icon(swap_vert_rounded) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `swapEndpoints`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_plan_tab.L53C9._EndpointCard.onTap` | metro | MetroPlanTab | _EndpointCard | {s.endPoint} | 點擊 | `onTap` | 開啟 BottomSheet | 未測試 |
| `metro.metro_plan_tab.L63C20.TextButton.onPressed` | metro | MetroPlanTab | TextButton | {s.clear} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `clearRoute`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_plan_tab.L73C20.MetroEmptyView.usage` | metro | MetroPlanTab | MetroEmptyView | Icon(alt_route_rounded) | 共用元件實例 | `(實例)` | 在 MetroPlanTab 中使用 MetroEmptyView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L77C11._PlanResult.usage` | metro | MetroPlanTab | _PlanResult | (未命名 _PlanResult) | 共用元件實例 | `(實例)` | 在 MetroPlanTab 中使用 _PlanResult；其內部互動元件（見 lib/features/metro/data/widgets/metro_plan_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L81C20.MetroEmptyView.usage` | metro | MetroPlanTab | MetroEmptyView | Icon(alt_route_rounded) | 共用元件實例 | `(實例)` | 在 MetroPlanTab 中使用 MetroEmptyView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L108C14.InkWell.onTap` | metro | _EndpointCard | InkWell | Icon(search_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_plan_tab.L191C15.FilledButton.onPressed` | metro | _PlanResult | FilledButton | {s.showOnMap} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onShowOnMap`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_plan_tab.L201C13._LegCard.usage` | metro | _PlanResult | _LegCard | (未命名 _LegCard) | 共用元件實例 | `(實例)` | 在 _PlanResult 中使用 _LegCard；其內部互動元件（見 lib/features/metro/data/widgets/metro_plan_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L277C13.AppExpansionTile.usage` | metro | _LegCard | AppExpansionTile | (未命名 AppExpansionTile) | 共用元件實例 | `(實例)` | 在 _LegCard 中使用 AppExpansionTile；其內部互動元件（見 lib/design_system/components/app_utility_components.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L379C10.BottomSheet.showModalBottomSheet` | metro | (top-level) | BottomSheet | (showModalBottomSheet) | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet；開啟 BottomSheet | 未測試 |
| `metro.metro_plan_tab.L386C14._PickerSheet.usage` | metro | (top-level) | _PickerSheet | (未命名 _PickerSheet) | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 _PickerSheet；其內部互動元件（見 lib/features/metro/data/widgets/metro_plan_tab.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L442C24.TextField.onChanged` | metro | _PickerSheet | TextField | Icon(search_rounded) | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `metro.metro_plan_tab.L469C21.MetroEmptyView.usage` | metro | _PickerSheet | MetroEmptyView | (未命名 MetroEmptyView) | 共用元件實例 | `(實例)` | 在 _PickerSheet 中使用 MetroEmptyView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_plan_tab.L470C21.ListView.inherent` | metro | _PickerSheet | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_plan_tab.L472C52.MetroGroupTile.onTap` | metro | _PickerSheet | MetroGroupTile | (未命名 MetroGroupTile) | 點擊 | `onTap` | 關閉並回傳結果；更新選取／切換狀態 `closes` | 未測試 |
| `metro.metro_state_views.L25C12.AppLoadingError.usage` | metro | MetroErrorView | AppLoadingError | (未命名 AppLoadingError) | 共用元件實例 | `(實例)` | 在 MetroErrorView 中使用 AppLoadingError；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_state_views.L40C12.AppEmptyState.usage` | metro | MetroEmptyView | AppEmptyState | {icon} | 共用元件實例 | `(實例)` | 在 MetroEmptyView 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_state_views.L66C56.TextButton.onPressed` | metro | MetroNoticeBar | TextButton | (未命名 TextButton) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onAction`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_station_board_section.L46C11.TextButton.onPressed` | metro | MetroStationBoardSection | TextButton | 重試 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `load`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_station_sheet.L30C10.BottomSheet.showModalBottomSheet` | metro | (top-level) | BottomSheet | (showModalBottomSheet) | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet；開啟 BottomSheet；載入／查詢資料 | 未測試 |
| `metro.metro_station_sheet.L48C20.MetroStationBoardViewModel.usage` | metro | (top-level) | MetroStationBoardViewModel | (未命名 MetroStationBoardViewModel) | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 MetroStationBoardViewModel；其內部互動元件（見 lib/features/metro/data/state/metro_station_board_view_model.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L54C14.MetroGroupSheet.usage` | metro | (top-level) | MetroGroupSheet | (未命名 MetroGroupSheet) | 共用元件實例 | `(實例)` | 在 (top-level) 中使用 MetroGroupSheet；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_sheet.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L117C14.SingleChildScrollView.inherent` | metro | MetroGroupSheet | SingleChildScrollView | 座標 {lat}, {lng} | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_station_sheet.L149C17.FavoriteStationButton.usage` | metro | MetroGroupSheet | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 MetroGroupSheet 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L210C26.FilledButton.onPressed` | metro | MetroGroupSheet | FilledButton | {s.setStart} | 點擊 | `onPressed` | 關閉並回傳結果；呼叫 provider.setStartGroup()；更新選取／切換狀態 `closes` | 未測試 |
| `metro.metro_station_sheet.L221C26.OutlinedButton.onPressed` | metro | MetroGroupSheet | OutlinedButton | {s.setEnd} | 點擊 | `onPressed` | 關閉並回傳結果；呼叫 provider.setEndGroup()；更新選取／切換狀態 `closes` | 未測試 |
| `metro.metro_station_sheet.L234C13.MetroStationBoardSection.usage` | metro | MetroGroupSheet | MetroStationBoardSection | (未命名 MetroStationBoardSection) | 共用元件實例 | `(實例)` | 在 MetroGroupSheet 中使用 MetroStationBoardSection；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_board_section.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L293C28.MetroErrorView.usage` | metro | MetroGroupSheet | MetroErrorView | (未命名 MetroErrorView) | 共用元件實例 | `(實例)` | 在 MetroGroupSheet 中使用 MetroErrorView；其內部互動元件（見 lib/features/metro/data/widgets/metro_state_views.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L309C24._DetailBody.usage` | metro | MetroGroupSheet | _DetailBody | (未命名 _DetailBody) | 共用元件實例 | `(實例)` | 在 MetroGroupSheet 中使用 _DetailBody；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_sheet.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L510C15._MapLinks.usage` | metro | _DetailBody | _MapLinks | {s.stationMaps} | 共用元件實例 | `(實例)` | 在 _DetailBody 中使用 _MapLinks；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_sheet.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L513C11._MapLinks.usage` | metro | _DetailBody | _MapLinks | {s.interiorMaps} | 共用元件實例 | `(實例)` | 在 _DetailBody 中使用 _MapLinks；其內部互動元件（見 lib/features/metro/data/widgets/metro_station_sheet.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L521C13.AppExpansionTile.usage` | metro | _DetailBody | AppExpansionTile | ${s.modeLabel(e.key)} (${e.value.length}) | 共用元件實例 | `(實例)` | 在 _DetailBody 中使用 AppExpansionTile；其內部互動元件（見 lib/design_system/components/app_utility_components.dart）在此頁面情境可正常運作 | 未測試 |
| `metro.metro_station_sheet.L607C13.TextButton.onPressed` | metro | _MapLinks | TextButton | Icon(map_outlined) | 點擊 | `onPressed` | 待人工確認：=> openExternalLink(context, Uri.parse(m.url)) ⚠️ | 未測試 |
| `metro.metro_suggestions.L34C14.ListTile.onTap` | metro | MetroGroupTile | ListTile | Icon(place) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `metro.metro_suggestions.L89C15.ListView.inherent` | metro | MetroSuggestionsOverlay | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `metro.metro_suggestions.L92C46.MetroGroupTile.onTap` | metro | MetroSuggestionsOverlay | MetroGroupTile | (未命名 MetroGroupTile) | 點擊 | `onTap` | 待人工確認：=> onPick(results[i]) ⚠️ | 未測試 |
| `metro.metro_tab_bar.L39C26._TabButton.onTap` | metro | MetroTabBar | _TabButton | (未命名 _TabButton) | 點擊 | `onTap` | 捲動／移動畫面或地圖 | 未測試 |
| `metro.metro_tab_bar.L69C16.InkWell.onTap` | metro | _TabButton | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |

### mileage（41）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `mileage.mileage_history_page.L45C26.DatePicker.showDateRangePicker` | mileage | MileageHistoryPage | DatePicker | (showDateRangePicker) | 彈出視窗 | `showDateRangePicker` | 開啟 DatePicker；開啟 DatePicker `destructive` | 未測試 |
| `mileage.mileage_history_page.L101C15.AppCustomBar.usage` | mileage | MileageHistoryPage | AppCustomBar | 歷史查詢 | 共用元件實例 | `(實例)` | 在 MileageHistoryPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_history_page.L104C11.AppIconButton.onPressed` | mileage | MileageHistoryPage | AppIconButton | 清除查詢結果 | 點擊 | `onPressed` | 呼叫 vm.clearMatching() `destructive` | 未測試 |
| `mileage.mileage_history_page.L111C13.RefreshIndicator.onRefresh` | mileage | MileageHistoryPage | RefreshIndicator | (未命名 RefreshIndicator) | 下拉刷新 | `onRefresh` | 委派：執行使用端傳入的 `search`（行為見各使用位置的「實例」項目） | 未測試 |
| `mileage.mileage_history_page.L113C16.CustomScrollView.inherent` | mileage | MileageHistoryPage | CustomScrollView | (未命名 CustomScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `mileage.mileage_history_page.L117C22._FilterBar.usage` | mileage | MileageHistoryPage | _FilterBar | (未命名 _FilterBar) | 共用元件實例 | `(實例)` | 在 MileageHistoryPage 中使用 _FilterBar；其內部互動元件（見 lib/features/mileage/data/pages/mileage_history_page.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_history_page.L143C18.AppErrorView.usage` | mileage | MileageHistoryPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 MileageHistoryPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_history_page.L155C20.AppErrorView.usage` | mileage | MileageHistoryPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 MileageHistoryPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_history_page.L162C18.AppEmptyState.usage` | mileage | MileageHistoryPage | AppEmptyState | 這段期間沒有紀錄 | 共用元件實例 | `(實例)` | 在 MileageHistoryPage 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_history_page.L196C20.AppCard.usage` | mileage | MileageHistoryPage | AppCard | (未命名 AppCard) | 共用元件實例 | `(實例)` | 在 MileageHistoryPage 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_history_page.L203C21.MileageTripTile.onTap` | mileage | MileageHistoryPage | MileageTripTile | Key(mileage-history-${t.id}) | 點擊 | `onTap` | 待人工確認：=> openMileageTrip(context, vm, t) ⚠️ | 未測試 |
| `mileage.mileage_history_page.L247C11.AppChoiceChipBar.onSelected` | mileage | _FilterBar | AppChoiceChipBar | (未命名 AppChoiceChipBar) | 切換 | `onSelected` | 委派：執行使用端傳入的 `onPreset`（行為見各使用位置的「實例」項目） | 未測試 |
| `mileage.mileage_history_page.L267C11.AppChoiceChipBar.onSelected` | mileage | _FilterBar | AppChoiceChipBar | (未命名 AppChoiceChipBar) | 切換 | `onSelected` | 委派：執行使用端傳入的 `onKind`（行為見各使用位置的「實例」項目） | 未測試 |
| `mileage.mileage_page.L123C53.RailQrScannerPage.usage` | mileage | MileagePage | RailQrScannerPage | (未命名 RailQrScannerPage) | 頁面內嵌（實例） | `(實例)` | 於 MileagePage 內嵌 RailQrScannerPage，其互動元件在此情境下皆可操作 | 未測試 |
| `mileage.mileage_page.L386C47.MileageHistoryPage.usage` | mileage | MileagePage | MileageHistoryPage | (未命名 MileageHistoryPage) | 頁面內嵌（實例） | `(實例)` | 於 MileagePage 內嵌 MileageHistoryPage，其互動元件在此情境下皆可操作 | 未測試 |
| `mileage.mileage_page.L397C15.AppCustomBar.usage` | mileage | MileagePage | AppCustomBar | 鐵道與航空里程 | 共用元件實例 | `(實例)` | 在 MileagePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_page.L400C11.AppIconButton.onPressed` | mileage | MileagePage | AppIconButton | 查詢歷史紀錄 | 點擊 | `onPressed` | 導航至 MileageHistoryPage | 未測試 |
| `mileage.mileage_page.L409C17.AppErrorView.usage` | mileage | MileagePage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 MileagePage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_page.L411C13.RefreshIndicator.onRefresh` | mileage | MileagePage | RefreshIndicator | (未命名 RefreshIndicator) | 下拉刷新 | `onRefresh` | 呼叫 vm.pullFromCloud()；呼叫 vm.load()；載入／查詢資料 | 未測試 |
| `mileage.mileage_page.L413C22.ListView.inherent` | mileage | MileagePage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `mileage.mileage_page.L417C21.AppErrorView.usage` | mileage | MileagePage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 MileagePage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_page.L503C12.SegmentedButton.onSelectionChanged` | mileage | MileagePage | SegmentedButton | (未命名 SegmentedButton) | 選擇 | `onSelectionChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `mileage.mileage_page.L556C11.SegmentedButton.onSelectionChanged` | mileage | MileagePage | SegmentedButton | (未命名 SegmentedButton) | 選擇 | `onSelectionChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `mileage.mileage_page.L594C24.InkWell.onTap` | mileage | MileagePage | InkWell | 時間 | 點擊 | `onTap` | 開啟 DatePicker；開啟 TimePicker；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `mileage.mileage_page.L596C40.DatePicker.showDatePicker` | mileage | MileagePage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `mileage.mileage_page.L604C40.TimePicker.showTimePicker` | mileage | MileagePage | TimePicker | (showTimePicker) | 彈出視窗 | `showTimePicker` | 開啟 TimePicker；開啟 TimePicker | 未測試 |
| `mileage.mileage_page.L631C24.FilledButton.onPressed` | mileage | MileagePage | FilledButton | 掃描 QR | 點擊 | `onPressed` | 導航至 RailQrScannerPage；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 `destructive` | 未測試 |
| `mileage.mileage_page.L639C24.OutlinedButton.onPressed` | mileage | MileagePage | OutlinedButton | 新增紀錄 | 點擊 | `onPressed` | 呼叫 MileageHistoryProvider.add()；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `mileage.mileage_page.L694C24.InkWell.onTap` | mileage | MileagePage | InkWell | 搭乘日期 | 點擊 | `onTap` | 開啟 DatePicker；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `mileage.mileage_page.L696C40.DatePicker.showDatePicker` | mileage | MileagePage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `mileage.mileage_page.L725C20.FilledButton.onPressed` | mileage | MileagePage | FilledButton | 新增航空紀錄 | 點擊 | `onPressed` | 呼叫 MileageHistoryProvider.add()；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 `destructive` | 未測試 |
| `mileage.mileage_page.L737C12.TextField.inherent` | mileage | MileagePage | TextField | (未命名 TextField) | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `mileage.mileage_page.L760C14.AppEmptyState.usage` | mileage | MileagePage | AppEmptyState | Icon(train_rounded) | 共用元件實例 | `(實例)` | 在 MileagePage 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_page.L772C9.AppCard.usage` | mileage | MileagePage | AppCard | (未命名 AppCard) | 共用元件實例 | `(實例)` | 在 MileagePage 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_page.L777C17.MileageTripTile.onTap` | mileage | MileagePage | MileageTripTile | Key(mileage-recent-${t.id}) | 點擊 | `onTap` | 待人工確認：=> openMileageTrip(context, vm, t) ⚠️ | 未測試 |
| `mileage.mileage_page.L788C18.AppButton.onPressed` | mileage | MileagePage | AppButton | 查看全部 {count} 筆 | 點擊 | `onPressed` | 導航至 MileageHistoryPage | 未測試 |
| `mileage.mileage_page.L813C15.AppCustomBar.usage` | mileage | RailQrScannerPage | AppCustomBar | 掃描車票 QR | 共用元件實例 | `(實例)` | 在 RailQrScannerPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `mileage.mileage_page.L816C13.MobileScanner.inherent` | mileage | RailQrScannerPage | MobileScanner | (未命名 MobileScanner) | 相機掃描 | `(內建)` | 開啟相機掃描條碼（需實機） `camera` | 未測試 |
| `mileage.mileage_trip_tile.L61C12.AppListTile.onTap` | mileage | MileageTripTile | AppListTile | {subtitle} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `mileage.mileage_trip_tile.L84C14.SingleChildScrollView.inherent` | mileage | (top-level) | SingleChildScrollView | 類型 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `mileage.mileage_trip_tile.L117C13.AppButton.onPressed` | mileage | (top-level) | AppButton | 刪除這筆紀錄 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |

### nearby_stations（69）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `nearby_stations.nearby_stations_page.L146C16.NearbyDeparturesViewModel.usage` | nearby_stations | NearbyStationsPage | NearbyDeparturesViewModel | (未命名 NearbyDeparturesViewModel) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 NearbyDeparturesViewModel；其內部互動元件（見 lib/features/nearby_stations/data/state/nearby_departures_view_model.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L361C22.Marker.onTap` | nearby_stations | NearbyStationsPage | Marker | (未命名 Marker) | 點擊地圖 Marker | `onTap` | 更新選取值（ValueNotifier）；更新選取／切換狀態 `destructive` | 未測試 |
| `nearby_stations.nearby_stations_page.L527C28.ƒmap.onMapCreated` | nearby_stations | NearbyStationsPage | ƒmap | (未命名 ƒmap) | 地圖載入 | `onMapCreated` | 待人工確認：{_mapController = controller;} ⚠️ | 未測試 |
| `nearby_stations.nearby_stations_page.L548C13.DraggableScrollableSheet.inherent` | nearby_stations | NearbyStationsPage | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `nearby_stations.nearby_stations_page.L563C26.GestureDetector.onVerticalDragUpdate` | nearby_stations | NearbyStationsPage | GestureDetector | (未命名 GestureDetector) | 垂直滑動 | `onVerticalDragUpdate` | 捲動／移動畫面或地圖 | 未測試 |
| `nearby_stations.nearby_stations_page.L616C31.TabWidget.usage` | nearby_stations | NearbyStationsPage | TabWidget | (未命名 TabWidget) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 TabWidget；其內部互動元件（見 lib/core/widgets/tab.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L639C42.PageView.inherent` | nearby_stations | NearbyStationsPage | PageView | (未命名 PageView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `nearby_stations.nearby_stations_page.L653C50.NearbyFastestSection.onTap` | nearby_stations | NearbyStationsPage | NearbyFastestSection | (未命名 NearbyFastestSection) | 點擊 | `onTap` | 更新選取值（ValueNotifier） | 未測試 |
| `nearby_stations.nearby_stations_page.L665C50.SingleChildScrollView.inherent` | nearby_stations | NearbyStationsPage | SingleChildScrollView | 找不到附近的站牌 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_stations_page.L717C57.ElevatedButton.onPressed` | nearby_stations | NearbyStationsPage | ElevatedButton | 重試 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `nearby_stations.nearby_stations_page.L862C50.SingleChildScrollView.inherent` | nearby_stations | NearbyStationsPage | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_stations_page.L866C52.NearbyMetroList.usage` | nearby_stations | NearbyStationsPage | NearbyMetroList | (未命名 NearbyMetroList) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 NearbyMetroList；其內部互動元件（見 lib/features/nearby_stations/data/widgets/nearby_metro_section.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L881C50.SingleChildScrollView.inherent` | nearby_stations | NearbyStationsPage | SingleChildScrollView | 找不到附近的站牌 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_stations_page.L926C57.ElevatedButton.onPressed` | nearby_stations | NearbyStationsPage | ElevatedButton | 重試 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `nearby_stations.nearby_stations_page.L973C66.NearbyStationCard.onTap` | nearby_stations | NearbyStationsPage | NearbyStationCard | Icon(train_rounded) | 點擊 | `onTap` | 導航至 StationPage | 未測試 |
| `nearby_stations.nearby_stations_page.L1008C65.FavoriteStationButton.usage` | nearby_stations | NearbyStationsPage | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1047C75.StationPage.usage` | nearby_stations | NearbyStationsPage | StationPage | (未命名 StationPage) | 頁面內嵌（實例） | `(實例)` | 於 NearbyStationsPage 內嵌 StationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1098C50.NearbyHsrList.usage` | nearby_stations | NearbyStationsPage | NearbyHsrList | (未命名 NearbyHsrList) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 NearbyHsrList；其內部互動元件（見 lib/features/nearby_stations/data/widgets/nearby_hsr_section.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1141C26.InkWell.onTap` | nearby_stations | NearbyStationsPage | InkWell | Icon(refresh_rounded) | 點擊 | `onTap` | 更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `nearby_stations.nearby_stations_page.L1213C12.GestureDetector.onHorizontalDragEnd` | nearby_stations | NearbyStationsPage | GestureDetector | Icon(directions_bus_rounded) | 水平滑動 | `onHorizontalDragEnd` | 更新選取值（ValueNotifier） | 未測試 |
| `nearby_stations.nearby_stations_page.L1213C12.GestureDetector.onTap` | nearby_stations | NearbyStationsPage | GestureDetector | Icon(directions_bus_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onCardTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_stations_page.L1222C14.NearbyStationCard.onTap` | nearby_stations | NearbyStationsPage | NearbyStationCard | Icon(directions_bus_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onCardTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_stations_page.L1283C18.BusStopList.usage` | nearby_stations | NearbyStationsPage | BusStopList | {_stopName.value} | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 BusStopList；其內部互動元件（見 lib/features/nearby_stations/data/pages/nearby_stations_page.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1299C17.NearbyMetroStationDetail.usage` | nearby_stations | NearbyStationsPage | NearbyMetroStationDetail | (未命名 NearbyMetroStationDetail) | 共用元件實例 | `(實例)` | 在 NearbyStationsPage 中使用 NearbyMetroStationDetail；其內部互動元件（見 lib/features/nearby_stations/data/widgets/nearby_metro_section.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1568C18.AppErrorView.usage` | nearby_stations | BusStopList | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 BusStopList 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1602C24.AppCustomBar.usage` | nearby_stations | BusStopList | AppCustomBar | Icon(close_rounded) | 共用元件實例 | `(實例)` | 在 BusStopList 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1607C28.IconButton.onPressed` | nearby_stations | BusStopList | IconButton | Icon(close_rounded) | 點擊 | `onPressed` | 待人工確認：{if (_indexNotifier.value > 0) {_indexNotifier.value--; _NearbyStationsPageState… `destructive` ⚠️ | 未測試 |
| `nearby_stations.nearby_stations_page.L1626C30.IconButton.onPressed` | nearby_stations | BusStopList | IconButton | Icon(refresh_rounded) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `nearby_stations.nearby_stations_page.L1646C30.PopupMenuButton.inherent` | nearby_stations | BusStopList | PopupMenuButton | Icon(more_vert_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `nearby_stations.nearby_stations_page.L1646C30.PopupMenuButton.onSelected` | nearby_stations | BusStopList | PopupMenuButton | Icon(more_vert_rounded) | 選擇 | `onSelected` | 更新選取值（ValueNotifier） | 未測試 |
| `nearby_stations.nearby_stations_page.L1714C22.TabBarView.inherent` | nearby_stations | BusStopList | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `nearby_stations.nearby_stations_page.L1740C34.AppErrorView.usage` | nearby_stations | BusStopList | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 BusStopList 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_stations_page.L1845C28.GestureDetector.onTap` | nearby_stations | BusStopList | GestureDetector | {label} | 點擊 | `onTap` | 切換分頁；捲動／移動畫面或地圖 | 未測試 |
| `nearby_stations.nearby_stations_page.L1931C12.RefreshIndicator.onRefresh` | nearby_stations | BusStopList | RefreshIndicator | 未知 | 下拉刷新 | `onRefresh` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `nearby_stations.nearby_stations_page.L1962C26.InkWell.onTap` | nearby_stations | BusStopList | InkWell | 未知 | 點擊 | `onTap` | 導航至 BusTime | 未測試 |
| `nearby_stations.nearby_stations_page.L1975C49.BusTime.usage` | nearby_stations | BusStopList | BusTime | (未命名 BusTime) | 頁面內嵌（實例） | `(實例)` | 於 BusStopList 內嵌 BusTime，其互動元件在此情境下皆可操作 | 未測試 |
| `nearby_stations.nearby_departures_view_model.L23C9.PeriodicRefresher.onRefresh` | nearby_stations | NearbyDeparturesViewModel | PeriodicRefresher | (未命名 PeriodicRefresher) | 下拉刷新 | `onRefresh` | 載入／查詢資料 | 未測試 |
| `nearby_stations.nearby_fastest_section.L53C17.AppErrorView.usage` | nearby_stations | NearbyFastestSection | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 NearbyFastestSection 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_fastest_section.L60C18._Results.onTap` | nearby_stations | NearbyFastestSection | _Results | (未命名 _Results) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_fastest_section.L68C16.RefreshIndicator.onRefresh` | nearby_stations | NearbyFastestSection | RefreshIndicator | (未命名 RefreshIndicator) | 下拉刷新 | `onRefresh` | 委派：執行使用端傳入的 `refresh`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_fastest_section.L70C18.ListView.inherent` | nearby_stations | NearbyFastestSection | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_fastest_section.L148C20.AppErrorView.usage` | nearby_stations | _Results | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 _Results 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_fastest_section.L163C13._DepartureCard.onTap` | nearby_stations | _Results | _DepartureCard | (未命名 _DepartureCard) | 點擊 | `onTap` | 待人工確認：=> onTap!(item) ⚠️ | 未測試 |
| `nearby_stations.nearby_fastest_section.L216C12.NearbyStationCard.onTap` | nearby_stations | _DepartureCard | NearbyStationCard | 往 {destination} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.nearby_hsr_section.L31C12.SingleChildScrollView.inherent` | nearby_stations | NearbyHsrList | SingleChildScrollView | 附近 60 公里內沒有高鐵站 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.nearby_hsr_section.L46C22.AppErrorView.usage` | nearby_stations | NearbyHsrList | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 NearbyHsrList 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_hsr_section.L82C12.NearbyStationCard.onTap` | nearby_stations | NearbyHsrList | NearbyStationCard | {title} | 點擊 | `onTap` | 導航至 HsrStationPage | 未測試 |
| `nearby_stations.nearby_hsr_section.L91C13.FavoriteStationButton.usage` | nearby_stations | NearbyHsrList | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 NearbyHsrList 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.nearby_hsr_section.L100C33.HsrStationPage.usage` | nearby_stations | NearbyHsrList | HsrStationPage | (未命名 HsrStationPage) | 頁面內嵌（實例） | `(實例)` | 於 NearbyHsrList 內嵌 HsrStationPage，其互動元件在此情境下皆可操作 | 未測試 |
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
| `nearby_stations.nearby_station_card.L57C16.InkWell.onTap` | nearby_stations | NearbyStationCard | InkWell | Icon(chevron_right_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `nearby_stations.station_transfers.L161C18.SnackBar.showSnackBar` | nearby_stations | StationTransfersButton | SnackBar | (messengershowSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `nearby_stations.station_transfers.L167C27.SingleChildScrollView.inherent` | nearby_stations | StationTransfersButton | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `nearby_stations.station_transfers.L170C16.StationTransfers.usage` | nearby_stations | StationTransfersButton | StationTransfers | (未命名 StationTransfers) | 共用元件實例 | `(實例)` | 在 StationTransfersButton 中使用 StationTransfers；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.station_transfers.L177C12.IconButton.onPressed` | nearby_stations | StationTransfersButton | IconButton | 轉乘建議 | 點擊 | `onPressed` | 開啟 SnackBar | 未測試 |
| `nearby_stations.station_transfers.L248C9._Section.usage` | nearby_stations | StationTransfers | _Section | 捷運 | 共用元件實例 | `(實例)` | 在 StationTransfers 中使用 _Section；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.station_transfers.L258C9._Section.usage` | nearby_stations | StationTransfers | _Section | 公車 | 共用元件實例 | `(實例)` | 在 StationTransfers 中使用 _Section；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.station_transfers.L268C9.NearbyBikeTransfers.usage` | nearby_stations | StationTransfers | NearbyBikeTransfers | (未命名 NearbyBikeTransfers) | 共用元件實例 | `(實例)` | 在 StationTransfers 中使用 NearbyBikeTransfers；其內部互動元件（見 lib/features/youbike/data/widgets/nearby_bike_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `nearby_stations.station_transfers.L313C22.AppErrorView.usage` | nearby_stations | _Section | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 _Section 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |

### notification（6）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `notification.notification_page.L57C15.AppCustomBar.usage` | notification | NotificationPage | AppCustomBar | 通知中心 | 共用元件實例 | `(實例)` | 在 NotificationPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `notification.notification_page.L76C14.AppErrorView.usage` | notification | NotificationPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 NotificationPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `notification.notification_page.L82C9.AppErrorView.usage` | notification | NotificationPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 NotificationPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `notification.notification_page.L93C14.SingleChildScrollView.inherent` | notification | NotificationPage | SingleChildScrollView | 暫無新通知 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `notification.notification_page.L169C18.ListView.inherent` | notification | NotificationPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `notification.notification_page.L246C16.InkWell.onTap` | notification | NotificationPage | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 待人工確認：=> _handleNotificationTap(notification) ⚠️ | 未測試 |

### parking（36）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `parking.on_street_parking_page.L73C15.AppCustomBar.usage` | parking | OnStreetParkingPage | AppCustomBar | ${l10n.parkingOnStreetTitle} · $_cityName | 共用元件實例 | `(實例)` | 在 OnStreetParkingPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `parking.on_street_parking_page.L77C11.IconButton.onPressed` | parking | OnStreetParkingPage | IconButton | 重新整理 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `parking.on_street_parking_page.L91C20.AppErrorView.usage` | parking | OnStreetParkingPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 OnStreetParkingPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `parking.on_street_parking_page.L95C20.AppEmptyState.usage` | parking | OnStreetParkingPage | AppEmptyState | Icon(local_parking_rounded) | 共用元件實例 | `(實例)` | 在 OnStreetParkingPage 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `parking.on_street_parking_page.L180C18.ƒmap.onMapCreated` | parking | OnStreetParkingPage | ƒmap | (未命名 ƒmap) | 地圖載入 | `onMapCreated` | 待人工確認：=> _map = c ⚠️ | 未測試 |
| `parking.on_street_parking_page.L197C20.AppErrorView.usage` | parking | OnStreetParkingPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 OnStreetParkingPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `parking.on_street_parking_page.L209C17.FilterChip.onSelected` | parking | OnStreetParkingPage | FilterChip | 只看有空位 | 切換 | `onSelected` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `parking.on_street_parking_page.L233C17.AppEmptyState.usage` | parking | OnStreetParkingPage | AppEmptyState | Icon(local_parking_rounded) | 共用元件實例 | `(實例)` | 在 OnStreetParkingPage 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `parking.on_street_parking_page.L236C17.ListView.inherent` | parking | OnStreetParkingPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `parking.on_street_parking_page.L239C48._SpotTile.onTap` | parking | OnStreetParkingPage | _SpotTile | (未命名 _SpotTile) | 點擊 | `onTap` | 捲動／移動畫面或地圖 | 未測試 |
| `parking.on_street_parking_page.L296C14.AppCard.onTap` | parking | _SpotTile | AppCard | (未命名 AppCard) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `parking.parking_page.L422C14.Marker.onTap` | parking | Parking | Marker | (未命名 Marker) | 點擊地圖 Marker | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 | 未測試 |
| `parking.parking_page.L507C17.AppCustomBar.usage` | parking | Parking | AppCustomBar | 停車資訊 | 共用元件實例 | `(實例)` | 在 Parking 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `parking.parking_page.L532C19.ƒmap.onMapCreated` | parking | Parking | ƒmap | (未命名 ƒmap) | 地圖載入 | `onMapCreated` | 待人工確認：{_mapController = controller;} ⚠️ | 未測試 |
| `parking.parking_page.L561C16.DropdownButton.inherent` | parking | Parking | DropdownButton | Icon(keyboard_arrow_down_rounded) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `parking.parking_page.L561C16.DropdownButton.onChanged` | parking | Parking | DropdownButton | Icon(keyboard_arrow_down_rounded) | 選擇 | `onChanged` | 呼叫 parkingProvider.offStreetCarParks()；呼叫 parkingProvider.liveStatus()；更新頁面狀態（setState）；更新選取值（ValueNotifier）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `parking.parking_page.L645C12.DraggableScrollableSheet.inherent` | parking | Parking | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `parking.parking_page.L686C21.IconButton.onPressed` | parking | Parking | IconButton | 路邊停車格與即時空位 | 點擊 | `onPressed` | 導航至 OnStreetParkingPage | 未測試 |
| `parking.parking_page.L691C43.OnStreetParkingPage.usage` | parking | Parking | OnStreetParkingPage | (未命名 OnStreetParkingPage) | 頁面內嵌（實例） | `(實例)` | 於 Parking 內嵌 OnStreetParkingPage，其互動元件在此情境下皆可操作 | 未測試 |
| `parking.parking_page.L705C23.ListView.inherent` | parking | Parking | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `parking.parking_page.L733C14.TextField.inherent` | parking | Parking | TextField | 搜尋站點名稱或地址 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `parking.parking_page.L750C17.IconButton.onPressed` | parking | Parking | IconButton | Icon(clear_rounded) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 `destructive` | 未測試 |
| `parking.parking_page.L783C16.InkWell.onTap` | parking | Parking | InkWell | 聯絡 | 點擊 | `onTap` | 導航至 StationDetailPage | 未測試 |
| `parking.parking_page.L788C39.StationDetailPage.usage` | parking | Parking | StationDetailPage | (未命名 StationDetailPage) | 頁面內嵌（實例） | `(實例)` | 於 Parking 內嵌 StationDetailPage，其互動元件在此情境下皆可操作 | 未測試 |
| `parking.parking_page.L929C30.ƒ_buildSmallActionButton.onTap` | parking | Parking | ƒ_buildSmallActionButton | 聯絡 | 點擊 | `onTap` | 待人工確認：=> StationActions.makeCall(park.phone) ⚠️ | 未測試 |
| `parking.parking_page.L938C30.ƒ_buildSmallActionButton.onTap` | parking | Parking | ƒ_buildSmallActionButton | 導航 | 點擊 | `onTap` | 待人工確認：{StationActions.openNavigation(park.lat, park.lng, parkName);} ⚠️ | 未測試 |
| `parking.parking_page.L954C30.ƒ_buildSmallActionButton.onTap` | parking | Parking | ƒ_buildSmallActionButton | 分享 | 點擊 | `onTap` | 待人工確認：=> StationActions.shareStation(park.toMap()) ⚠️ | 未測試 |
| `parking.parking_page.L1070C14.InkWell.onTap` | parking | Parking | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `parking.parking_page.L1102C14.SingleChildScrollView.inherent` | parking | Parking | SingleChildScrollView | 無法載入停車資訊，請稍後再試。 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `parking.parking_page.L1133C15.OutlinedButton.onPressed` | parking | Parking | OutlinedButton | 重新載入 | 點擊 | `onPressed` | 呼叫 parkingProvider.offStreetCarParks()；呼叫 parkingProvider.liveStatus()；更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 | 未測試 |
| `parking.parking_page.L1167C15.AppCustomBar.usage` | parking | StationDetailPage | AppCustomBar | {stationName} | 共用元件實例 | `(實例)` | 在 StationDetailPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `parking.parking_page.L1171C11.IconButton.onPressed` | parking | StationDetailPage | IconButton | Icon(share_rounded) | 點擊 | `onPressed` | 待人工確認：=> StationActions.shareStation(station.toMap()) ⚠️ | 未測試 |
| `parking.parking_page.L1188C13.SingleChildScrollView.inherent` | parking | StationDetailPage | SingleChildScrollView | 基本資訊 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `parking.parking_page.L1577C11.IconButton.onPressed` | parking | StationDetailPage | IconButton | Icon(navigation_rounded) | 點擊 | `onPressed` | 待人工確認：=> StationActions.openNavigation(station.lat, station.lng, stationName) ⚠️ | 未測試 |
| `parking.parking_page.L1598C20.ElevatedButton.onPressed` | parking | StationDetailPage | ElevatedButton | 撥打電話 | 點擊 | `onPressed` | 待人工確認：=> StationActions.makeCall(station.phone) ⚠️ | 未測試 |
| `parking.parking_page.L1614C20.ElevatedButton.onPressed` | parking | StationDetailPage | ElevatedButton | 開始導航 | 點擊 | `onPressed` | 待人工確認：=> StationActions.openNavigation(station.lat, station.lng, stationName) ⚠️ | 未測試 |

### profile（11）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `profile.info_pages.L34C12.SingleChildScrollView.inherent` | profile | InfoPages | SingleChildScrollView | 登入或建立帳戶 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `profile.info_pages.L60C30.InkWell.onTap` | profile | InfoPages | InkWell | 登入或建立帳戶 | 點擊 | `onTap` | 導航至 route:user | 未測試 |
| `profile.info_pages.L143C30.IconButton.onPressed` | profile | InfoPages | IconButton | 設定 | 點擊 | `onPressed` | 導航至 SettingsPage；更新選取／切換狀態 | 未測試 |
| `profile.info_pages.L154C53.SettingsPage.usage` | profile | InfoPages | SettingsPage | (未命名 SettingsPage) | 頁面內嵌（實例） | `(實例)` | 於 InfoPages 內嵌 SettingsPage，其互動元件在此情境下皆可操作 | 未測試 |
| `profile.info_pages.L196C15.ƒ_buildActionCard.onTap` | profile | InfoPages | ƒ_buildActionCard | 版本資訊 | 點擊 | `onTap` | 更新選取／切換狀態；複製到剪貼簿 | 未測試 |
| `profile.info_pages.L228C15.ƒ_buildActionCard.onTap` | profile | InfoPages | ƒ_buildActionCard | 回報BUG 和建議 | 點擊 | `onTap` | 待人工確認：async {const url = 'https://forms.gle/CfjfDBkFe1vxeAH17'; await openExternalLink… ⚠️ | 未測試 |
| `profile.info_pages.L243C17.ƒ_buildActionCard.onTap` | profile | InfoPages | ƒ_buildActionCard | 觸發通知 | 點擊 | `onTap` | 委派：執行使用端傳入的 `testTask`（行為見各使用位置的「實例」項目） | 未測試 |
| `profile.info_pages.L268C14.InkWell.onTap` | profile | InfoPages | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 MileagePage、FootprintPage | 未測試 |
| `profile.info_pages.L273C61.MileagePage.usage` | profile | InfoPages | MileagePage | (未命名 MileagePage) | 頁面內嵌（實例） | `(實例)` | 於 InfoPages 內嵌 MileagePage，其互動元件在此情境下皆可操作 | 未測試 |
| `profile.info_pages.L278C61.FootprintPage.usage` | profile | InfoPages | FootprintPage | (未命名 FootprintPage) | 頁面內嵌（實例） | `(實例)` | 於 InfoPages 內嵌 FootprintPage，其互動元件在此情境下皆可操作 | 未測試 |
| `profile.info_pages.L329C14.InkWell.onTap` | profile | InfoPages | InkWell | Icon(arrow_forward_ios_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |

### railway（171）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `railway.commute_page.L131C12.RefreshIndicator.onRefresh` | railway | Commute | RefreshIndicator | (未命名 RefreshIndicator) | 下拉刷新 | `onRefresh` | 呼叫 RailwayProvider.loadSchedules()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.commute_page.L136C13.ListView.inherent` | railway | Commute | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.commute_page.L150C14.SingleChildScrollView.inherent` | railway | Commute | SingleChildScrollView | 還沒有規劃的行程 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.commute_page.L172C13.ElevatedButton.onPressed` | railway | Commute | ElevatedButton | 新增行程 | 點擊 | `onPressed` | 導航至 Train、HSR；關閉並回傳結果 `closes` | 未測試 |
| `railway.commute_page.L196C34.SingleChildScrollView.inherent` | railway | Commute | SingleChildScrollView | 從哪裡加入行程 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.commute_page.L214C13.AppListTile.onTap` | railway | Commute | AppListTile | 臺鐵時刻查詢 | 點擊 | `onTap` | 導航至 Train；關閉並回傳結果 `closes` | 未測試 |
| `railway.commute_page.L222C13.AppListTile.onTap` | railway | Commute | AppListTile | 高鐵時刻查詢 | 點擊 | `onTap` | 導航至 HSR；關閉並回傳結果 `closes` | 未測試 |
| `railway.commute_page.L243C34.SingleChildScrollView.inherent` | railway | Commute | SingleChildScrollView | 行程選項 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.commute_page.L250C13.AppListTile.onTap` | railway | Commute | AppListTile | 查看行程資訊 | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.commute_page.L258C13.AppListTile.onTap` | railway | Commute | AppListTile | 移除行程 | 點擊 | `onTap` | 關閉並回傳結果；呼叫 RailwayProvider.removeSchedule()；載入／查詢資料 `destructive,closes` | 未測試 |
| `railway.commute_page.L342C18.InkWell.onLongPress` | railway | Commute | InkWell | 未知路線 | 長按 | `onLongPress` | 關閉並回傳結果 `destructive,closes` | 未測試 |
| `railway.commute_page.L342C18.InkWell.onTap` | railway | Commute | InkWell | 未知路線 | 點擊 | `onTap` | 導航至 BusTime；載入／查詢資料 | 未測試 |
| `railway.commute_page.L366C43.BusTime.usage` | railway | Commute | BusTime | (未命名 BusTime) | 頁面內嵌（實例） | `(實例)` | 於 Commute 內嵌 BusTime，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.commute_page.L520C16.AppTextField.usage` | railway | Commute | AppTextField | 請輸入座位號 | 共用元件實例 | `(實例)` | 在 Commute 中使用 AppTextField；其內部互動元件（見 lib/design_system/components/app_form_controls.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.commute_page.L571C18.InkWell.onLongPress` | railway | Commute | InkWell | (未命名 InkWell) | 長按 | `onLongPress` | 關閉並回傳結果 `destructive,closes` | 未測試 |
| `railway.commute_page.L571C18.InkWell.onTap` | railway | Commute | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 TrainSchedulePage、HSRSchedulePage；呼叫 RailwayProvider.thsrTrain() | 未測試 |
| `railway.commute_page.L584C43.TrainSchedulePage.usage` | railway | Commute | TrainSchedulePage | (未命名 TrainSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 Commute 內嵌 TrainSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.commute_page.L595C43.HSRSchedulePage.usage` | railway | Commute | HSRSchedulePage | (未命名 HSRSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 Commute 內嵌 HSRSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.commute_page.L808C12.GestureDetector.onTap` | railway | Commute | GestureDetector | 填寫座位 | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.commute_page.L937C18.AppTabBar.onTap` | railway | Commute | AppTabBar | (未命名 AppTabBar) | 點擊 | `onTap` | 捲動／移動畫面或地圖 | 未測試 |
| `railway.commute_page.L953C18.PageView.onPageChanged` | railway | Commute | PageView | (未命名 PageView) | 左右滑動切頁 | `onPageChanged` | 切換分頁；捲動／移動畫面或地圖 | 未測試 |
| `railway.hsr_page.L93C15.AppCustomBar.usage` | railway | HSR | AppCustomBar | 高鐵查詢系統 | 共用元件實例 | `(實例)` | 在 HSR 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L95C17.TabBar.inherent` | railway | HSR | TabBar | (未命名 TabBar) | 分頁切換 | `(內建)` | 點擊分頁切換內容 | 未測試 |
| `railway.hsr_page.L108C13.TabBarView.inherent` | railway | HSR | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `railway.hsr_page.L111C11.TripNumberSearchPage.usage` | railway | HSR | TripNumberSearchPage | (未命名 TripNumberSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 HSR 內嵌 TripNumberSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L112C11.RouteSearchPage.usage` | railway | HSR | RouteSearchPage | (未命名 RouteSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 HSR 內嵌 RouteSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L116C11.StationSearchPage.usage` | railway | HSR | StationSearchPage | (未命名 StationSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 HSR 內嵌 StationSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L157C26.DatePicker.showDatePicker` | railway | TripNumberSearchPage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `railway.hsr_page.L195C16.SingleChildScrollView.inherent` | railway | TripNumberSearchPage | SingleChildScrollView | 高鐵車次查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_page.L221C30.TextField.onChanged` | railway | TripNumberSearchPage | TextField | 輸入高鐵車次，例如：1110 | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.hsr_page.L261C30.InkWell.onTap` | railway | TripNumberSearchPage | InkWell | Icon(calendar_today_rounded) | 點擊 | `onTap` | 開啟 DatePicker；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.hsr_page.L308C21.ƒ_buildPrimaryButton.onTap` | railway | TripNumberSearchPage | ƒ_buildPrimaryButton | 立即查詢 | 點擊 | `onTap` | 導航至 HSRSchedulePage；呼叫 RailwayProvider.thsrTrain() | 未測試 |
| `railway.hsr_page.L330C61.HSRSchedulePage.usage` | railway | TripNumberSearchPage | HSRSchedulePage | (未命名 HSRSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 TripNumberSearchPage 內嵌 HSRSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L375C45.ƒ_buildChip.onTap` | railway | TripNumberSearchPage | ƒ_buildChip | {context} | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L423C30.DatePicker.showDatePicker` | railway | RouteSearchPage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `railway.hsr_page.L450C30.TimePicker.showTimePicker` | railway | RouteSearchPage | TimePicker | (showTimePicker) | 彈出視窗 | `showTimePicker` | 開啟 TimePicker；開啟 TimePicker | 未測試 |
| `railway.hsr_page.L524C28.StationDialog.usage` | railway | RouteSearchPage | StationDialog | {context} | 共用元件實例 | `(實例)` | 在 RouteSearchPage 中使用 StationDialog；其內部互動元件（見 lib/features/railway/data/widgets/train_station_dialog.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L554C16.SingleChildScrollView.inherent` | railway | RouteSearchPage | SingleChildScrollView | 高鐵站站查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_page.L570C21._PickerTile.onTap` | railway | RouteSearchPage | _PickerTile | 出發站 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L582C30.IconButton.onPressed` | railway | RouteSearchPage | IconButton | Icon(swap_vert_rounded) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L605C21._PickerTile.onTap` | railway | RouteSearchPage | _PickerTile | 到達站 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L615C21._PickerTile.onTap` | railway | RouteSearchPage | _PickerTile | 出發時間 | 點擊 | `onTap` | 開啟 DatePicker；開啟 TimePicker；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.hsr_page.L625C21.ƒ_buildPrimaryButton.onTap` | railway | RouteSearchPage | ƒ_buildPrimaryButton | 查詢班次 | 點擊 | `onTap` | 導航至 RoutePage | 未測試 |
| `railway.hsr_page.L640C51.RoutePage.usage` | railway | RouteSearchPage | RoutePage | (未命名 RoutePage) | 頁面內嵌（實例） | `(實例)` | 於 RouteSearchPage 內嵌 RoutePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L765C23.HsrStationPage.usage` | railway | StationSearchPage | HsrStationPage | (未命名 HsrStationPage) | 頁面內嵌（實例） | `(實例)` | 於 StationSearchPage 內嵌 HsrStationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L806C28.StationDialog.usage` | railway | StationSearchPage | StationDialog | {context} | 共用元件實例 | `(實例)` | 在 StationSearchPage 中使用 StationDialog；其內部互動元件（見 lib/features/railway/data/widgets/train_station_dialog.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L823C16.SingleChildScrollView.inherent` | railway | StationSearchPage | SingleChildScrollView | 高鐵車站查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_page.L839C21._PickerTile.onTap` | railway | StationSearchPage | _PickerTile | 高鐵車站 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.hsr_page.L848C21.ƒ_buildPrimaryButton.onTap` | railway | StationSearchPage | ƒ_buildPrimaryButton | 查詢車站 | 點擊 | `onTap` | 開啟外部連結 `external` | 未測試 |
| `railway.hsr_page.L860C36.OutlinedButton.onPressed` | railway | StationSearchPage | OutlinedButton | 查看本站時刻 | 點擊 | `onPressed` | 導航至 HsrStationPage；更新選取／切換狀態 | 未測試 |
| `railway.hsr_page.L866C27.FavoriteStationButton.usage` | railway | StationSearchPage | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 StationSearchPage 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L912C42.ƒ_buildChip.onTap` | railway | StationSearchPage | ƒ_buildChip | {context} | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容；載入／查詢資料 | 未測試 |
| `railway.hsr_page.L982C15.AppCustomBar.usage` | railway | RoutePage | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 RoutePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L1075C15.RailFareStrip.usage` | railway | RoutePage | RailFareStrip | (未命名 RailFareStrip) | 共用元件實例 | `(實例)` | 在 RoutePage 中使用 RailFareStrip；其內部互動元件（見 lib/features/railway/data/widgets/rail_fare_strip.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_page.L1084C24.ScrollablePositionedList.inherent` | railway | RoutePage | ScrollablePositionedList | (未命名 ScrollablePositionedList) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_page.L1344C16.InkWell.onTap` | railway | RoutePage | InkWell | Icon(train_rounded) | 點擊 | `onTap` | 導航至 HSRSchedulePage；呼叫 RailwayProvider.thsrTrain() | 未測試 |
| `railway.hsr_page.L1354C39.HSRSchedulePage.usage` | railway | RoutePage | HSRSchedulePage | (未命名 HSRSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 RoutePage 內嵌 HSRSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.hsr_page.L1635C14.InkWell.onTap` | railway | _PickerTile | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.hsr_page.L1789C16.InkWell.onTap` | railway | (top-level) | InkWell | Icon(search_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.hsr_page.L1890C12.InkWell.onTap` | railway | (top-level) | InkWell | {label} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.hsr_schedule_page.L47C15.AppCustomBar.usage` | railway | HSRSchedulePage | AppCustomBar | 高鐵列車時刻表 | 共用元件實例 | `(實例)` | 在 HSRSchedulePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_schedule_page.L53C20.IconButton.onPressed` | railway | HSRSchedulePage | IconButton | Icon(add_rounded) | 點擊 | `onPressed` | 開啟 Dialog；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.hsr_schedule_page.L60C38.Dialog.showDialog` | railway | HSRSchedulePage | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；更新選取／切換狀態 | 未測試 |
| `railway.hsr_schedule_page.L63C28.StationSelectionDialog.usage` | railway | HSRSchedulePage | StationSelectionDialog | (未命名 StationSelectionDialog) | 共用元件實例 | `(實例)` | 在 HSRSchedulePage 中使用 StationSelectionDialog；其內部互動元件（見 lib/features/railway/data/widgets/route_planner.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_schedule_page.L135C20.IconButton.onPressed` | railway | HSRSchedulePage | IconButton | Icon(info_outline_rounded) | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `railway.hsr_schedule_page.L155C13.SingleChildScrollView.inherent` | railway | HSRSchedulePage | SingleChildScrollView | 停靠站資訊 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_schedule_page.L196C5.Dialog.showDialog` | railway | HSRSchedulePage | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `railway.hsr_schedule_page.L207C20.SingleChildScrollView.inherent` | railway | HSRSchedulePage | SingleChildScrollView | 台灣高鐵700T | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_schedule_page.L279C28.TextButton.onPressed` | railway | HSRSchedulePage | TextButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.hsr_station_page.L108C15.AppCustomBar.usage` | railway | HsrStationPage | AppCustomBar | 高鐵{station}站 | 共用元件實例 | `(實例)` | 在 HsrStationPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_station_page.L111C11.StationTransfersButton.usage` | railway | HsrStationPage | StationTransfersButton | (未命名 StationTransfersButton) | 共用元件實例 | `(實例)` | 在 HsrStationPage 中使用 StationTransfersButton；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_station_page.L117C11.FavoriteStationButton.usage` | railway | HsrStationPage | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 HsrStationPage 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_station_page.L125C13.RefreshIndicator.onRefresh` | railway | HsrStationPage | RefreshIndicator | (未命名 RefreshIndicator) | 下拉刷新 | `onRefresh` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.hsr_station_page.L134C28.AppErrorView.usage` | railway | HsrStationPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 HsrStationPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_station_page.L145C12.ListView.inherent` | railway | HsrStationPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_station_page.L154C17.AppErrorView.usage` | railway | HsrStationPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 HsrStationPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.hsr_station_page.L169C44.SingleChildScrollView.inherent` | railway | HsrStationPage | SingleChildScrollView | {child} | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L100C15.AppCustomBar.usage` | railway | Train | AppCustomBar | 火車查詢系統 | 共用元件實例 | `(實例)` | 在 Train 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L129C17.TabBar.inherent` | railway | Train | TabBar | (未命名 TabBar) | 分頁切換 | `(內建)` | 點擊分頁切換內容 | 未測試 |
| `railway.train_page.L146C13.TabBarView.inherent` | railway | Train | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `railway.train_page.L149C11.TripNumberSearchPage.usage` | railway | Train | TripNumberSearchPage | (未命名 TripNumberSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 Train 內嵌 TripNumberSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L150C11.RouteSearchPage.usage` | railway | Train | RouteSearchPage | (未命名 RouteSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 Train 內嵌 RouteSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L154C11.StationSearchPage.usage` | railway | Train | StationSearchPage | (未命名 StationSearchPage) | 頁面內嵌（實例） | `(實例)` | 於 Train 內嵌 StationSearchPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L194C36.DatePicker.showDatePicker` | railway | TripNumberSearchPage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `railway.train_page.L236C16.SingleChildScrollView.inherent` | railway | TripNumberSearchPage | SingleChildScrollView | 車次查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L283C32.TextField.inherent` | railway | TripNumberSearchPage | TextField | 輸入車次號碼，例如：101 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `railway.train_page.L306C32.InkWell.onTap` | railway | TripNumberSearchPage | InkWell | Icon(calendar_today_rounded) | 點擊 | `onTap` | 開啟 DatePicker；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L359C34.InkWell.onTap` | railway | TripNumberSearchPage | InkWell | 立即查詢 | 點擊 | `onTap` | 導航至 TrainSchedulePage；呼叫 RailwayProvider.traTrain()；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L395C61.TrainSchedulePage.usage` | railway | TripNumberSearchPage | TrainSchedulePage | (未命名 TrainSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 TripNumberSearchPage 內嵌 TrainSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L581C30.DatePicker.showDatePicker` | railway | RouteSearchPage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `railway.train_page.L606C30.TimePicker.showTimePicker` | railway | RouteSearchPage | TimePicker | (showTimePicker) | 彈出視窗 | `showTimePicker` | 開啟 TimePicker；開啟 TimePicker | 未測試 |
| `railway.train_page.L668C14.InkWell.onTap` | railway | RouteSearchPage | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.train_page.L744C16.SingleChildScrollView.inherent` | railway | RouteSearchPage | SingleChildScrollView | 站站查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L785C23.ƒ_buildPickerTile.onTap` | railway | RouteSearchPage | ƒ_buildPickerTile | 出發地 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.train_page.L796C37.StationDialog.usage` | railway | RouteSearchPage | StationDialog | {context} | 共用元件實例 | `(實例)` | 在 RouteSearchPage 中使用 StationDialog；其內部互動元件（見 lib/features/railway/data/widgets/train_station_dialog.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L817C32.IconButton.onPressed` | railway | RouteSearchPage | IconButton | Icon(swap_vert_rounded) | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.train_page.L836C23.ƒ_buildPickerTile.onTap` | railway | RouteSearchPage | ƒ_buildPickerTile | 目的地 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.train_page.L847C37.StationDialog.usage` | railway | RouteSearchPage | StationDialog | {context} | 共用元件實例 | `(實例)` | 在 RouteSearchPage 中使用 StationDialog；其內部互動元件（見 lib/features/railway/data/widgets/train_station_dialog.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L876C23.ƒ_buildPickerTile.onTap` | railway | RouteSearchPage | ƒ_buildPickerTile | 出發時間 | 點擊 | `onTap` | 開啟 DatePicker；開啟 TimePicker；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L904C36.InkWell.onTap` | railway | RouteSearchPage | InkWell | 查詢班次 | 點擊 | `onTap` | 導航至 RoutePage | 未測試 |
| `railway.train_page.L925C59.RoutePage.usage` | railway | RouteSearchPage | RoutePage | (未命名 RoutePage) | 頁面內嵌（實例） | `(實例)` | 於 RouteSearchPage 內嵌 RoutePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L1111C30.DatePicker.showDatePicker` | railway | StationSearchPage | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `railway.train_page.L1136C30.TimePicker.showTimePicker` | railway | StationSearchPage | TimePicker | (showTimePicker) | 彈出視窗 | `showTimePicker` | 開啟 TimePicker；開啟 TimePicker | 未測試 |
| `railway.train_page.L1171C14.InkWell.onTap` | railway | StationSearchPage | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `railway.train_page.L1246C16.SingleChildScrollView.inherent` | railway | StationSearchPage | SingleChildScrollView | 車站查詢 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L1287C23.ƒ_buildPickerTile.onTap` | railway | StationSearchPage | ƒ_buildPickerTile | 車站名稱 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `railway.train_page.L1298C37.StationDialog.usage` | railway | StationSearchPage | StationDialog | {context} | 共用元件實例 | `(實例)` | 在 StationSearchPage 中使用 StationDialog；其內部互動元件（見 lib/features/railway/data/widgets/train_station_dialog.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L1312C23.ƒ_buildPickerTile.onTap` | railway | StationSearchPage | ƒ_buildPickerTile | 出發時間 | 點擊 | `onTap` | 開啟 DatePicker；開啟 TimePicker；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L1340C36.InkWell.onTap` | railway | StationSearchPage | InkWell | 查詢列車 | 點擊 | `onTap` | 導航至 StationPage | 未測試 |
| `railway.train_page.L1362C46.StationPage.usage` | railway | StationSearchPage | StationPage | (未命名 StationPage) | 頁面內嵌（實例） | `(實例)` | 於 StationSearchPage 內嵌 StationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L1473C36.InkWell.onTap` | railway | StationSearchPage | InkWell | {stationName} | 點擊 | `onTap` | 變更輸入框內容 | 未測試 |
| `railway.train_page.L1613C15.AppCustomBar.usage` | railway | StationPage | AppCustomBar | {station} 車站 | 共用元件實例 | `(實例)` | 在 StationPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L1620C13.StationTransfersButton.usage` | railway | StationPage | StationTransfersButton | (未命名 StationTransfersButton) | 共用元件實例 | `(實例)` | 在 StationPage 中使用 StationTransfersButton；其內部互動元件（見 lib/features/nearby_stations/data/widgets/station_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L1627C13.FavoriteStationButton.usage` | railway | StationPage | FavoriteStationButton | (未命名 FavoriteStationButton) | 共用元件實例 | `(實例)` | 在 StationPage 中使用 FavoriteStationButton；其內部互動元件（見 lib/core/widgets/favorite_station_button.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L1636C17.TabBar.inherent` | railway | StationPage | TabBar | (未命名 TabBar) | 分頁切換 | `(內建)` | 點擊分頁切換內容 | 未測試 |
| `railway.train_page.L1651C13.TabBarView.inherent` | railway | StationPage | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `railway.train_page.L1765C18.SingleChildScrollView.inherent` | railway | StationPage | SingleChildScrollView | 未知車站 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L2122C26.TabBarView.inherent` | railway | StationPage | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `railway.train_page.L2322C18.TabBar.inherent` | railway | StationPage | TabBar | (未命名 TabBar) | 分頁切換 | `(內建)` | 點擊分頁切換內容 | 未測試 |
| `railway.train_page.L2322C18.TabBar.onTap` | railway | StationPage | TabBar | (未命名 TabBar) | 點擊 | `onTap` | 待人工確認：{_scrollToClosest(isNorth: index == 0, delayMs: 200);} ⚠️ | 未測試 |
| `railway.train_page.L2389C12.ScrollablePositionedList.inherent` | railway | StationPage | ScrollablePositionedList | (未命名 ScrollablePositionedList) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_page.L2425C16.InkWell.onTap` | railway | StationPage | InkWell | 往 {station} | 點擊 | `onTap` | 導航至 TrainSchedulePage；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L2440C39.TrainSchedulePage.usage` | railway | StationPage | TrainSchedulePage | (未命名 TrainSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 StationPage 內嵌 TrainSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L2707C12.InkWell.onTap` | railway | RoutePage | InkWell | 出發 | 點擊 | `onTap` | 導航至 TrainSchedulePage；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L2724C39.TrainSchedulePage.usage` | railway | RoutePage | TrainSchedulePage | (未命名 TrainSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 RoutePage 內嵌 TrainSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L2944C28.InkWell.onTap` | railway | RoutePage | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 TrainSchedulePage；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L2958C28.InkWell.onTap` | railway | RoutePage | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 導航至 TrainSchedulePage；更新選取／切換狀態 | 未測試 |
| `railway.train_page.L2992C35.TrainSchedulePage.usage` | railway | RoutePage | TrainSchedulePage | (未命名 TrainSchedulePage) | 頁面內嵌（實例） | `(實例)` | 於 RoutePage 內嵌 TrainSchedulePage，其互動元件在此情境下皆可操作 | 未測試 |
| `railway.train_page.L3171C15.AppCustomBar.usage` | railway | RoutePage | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 RoutePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L3346C15.RailFareStrip.usage` | railway | RoutePage | RailFareStrip | (未命名 RailFareStrip) | 共用元件實例 | `(實例)` | 在 RoutePage 中使用 RailFareStrip；其內部互動元件（見 lib/features/railway/data/widgets/rail_fare_strip.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_page.L3355C24.ScrollablePositionedList.inherent` | railway | RoutePage | ScrollablePositionedList | (未命名 ScrollablePositionedList) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.train_schedule_page.L241C54.PeriodicRefresher.onRefresh` | railway | TrainSchedulePage | PeriodicRefresher | (未命名 PeriodicRefresher) | 下拉刷新 | `onRefresh` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.train_schedule_page.L662C17.AppCustomBar.usage` | railway | TrainSchedulePage | AppCustomBar | 車次 {trainNo} | 共用元件實例 | `(實例)` | 在 TrainSchedulePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_schedule_page.L666C15.AppErrorView.usage` | railway | TrainSchedulePage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 TrainSchedulePage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_schedule_page.L695C9.DraggableScrollableSheet.inherent` | railway | TrainSchedulePage | DraggableScrollableSheet | (未命名 DraggableScrollableSheet) | 拖曳面板 | `(內建)` | 上下拖曳展開／收合面板 | 未測試 |
| `railway.train_schedule_page.L702C23.AppCustomBar.usage` | railway | TrainSchedulePage | AppCustomBar | 列車時刻表 | 共用元件實例 | `(實例)` | 在 TrainSchedulePage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_schedule_page.L711C28.IconButton.onPressed` | railway | TrainSchedulePage | IconButton | 加入行程 | 點擊 | `onPressed` | 開啟 Dialog；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.train_schedule_page.L719C46.Dialog.showDialog` | railway | TrainSchedulePage | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；更新選取／切換狀態 | 未測試 |
| `railway.train_schedule_page.L722C36.StationSelectionDialog.usage` | railway | TrainSchedulePage | StationSelectionDialog | (未命名 StationSelectionDialog) | 共用元件實例 | `(實例)` | 在 TrainSchedulePage 中使用 StationSelectionDialog；其內部互動元件（見 lib/features/railway/data/widgets/route_planner.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.train_schedule_page.L799C28.IconButton.onPressed` | railway | TrainSchedulePage | IconButton | 列車資訊 | 點擊 | `onPressed` | 開啟 Dialog；關閉目前頁面／對話框 `closes` | 未測試 |
| `railway.train_schedule_page.L802C25.Dialog.showDialog` | railway | TrainSchedulePage | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉目前頁面／對話框 `closes` | 未測試 |
| `railway.train_schedule_page.L908C46.TextButton.onPressed` | railway | TrainSchedulePage | TextButton | 關閉 | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `railway.train_schedule_page.L936C21.RefreshIndicator.onRefresh` | railway | TrainSchedulePage | RefreshIndicator | 停靠站資訊 | 下拉刷新 | `onRefresh` | 呼叫 RailwayProvider.traTrain()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `railway.train_schedule_page.L941C24.SingleChildScrollView.inherent` | railway | TrainSchedulePage | SingleChildScrollView | 停靠站資訊 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_station_dialog.L28C12.Dialog.showDialog` | railway | StationDialog | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態 `closes` | 未測試 |
| `railway.hsr_station_dialog.L122C38.InkWell.onTap` | railway | StationDialog | InkWell | Icon(close_rounded) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.hsr_station_dialog.L197C40.ListView.inherent` | railway | StationDialog | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `railway.hsr_station_dialog.L227C48.InkWell.onTap` | railway | StationDialog | InkWell | Icon(train_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `railway.hsr_station_dialog.L398C42.InkWell.onTap` | railway | StationDialog | InkWell | 取消 | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.hsr_station_dialog.L458C42.InkWell.onTap` | railway | StationDialog | InkWell | 確認選擇 | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `railway.rail_fare_strip.L42C20.AppErrorView.usage` | railway | RailFareStrip | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 RailFareStrip 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.rail_fare_strip.L47C20._FareCard.usage` | railway | RailFareStrip | _FareCard | (未命名 _FareCard) | 共用元件實例 | `(實例)` | 在 RailFareStrip 中使用 _FareCard；其內部互動元件（見 lib/features/railway/data/widgets/rail_fare_strip.dart）在此頁面情境可正常運作 | 未測試 |
| `railway.rail_fare_strip.L67C12.AppCard.usage` | railway | _FareCard | AppCard | 單程票價 | 共用元件實例 | `(實例)` | 在 _FareCard 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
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

### settings（30）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `settings.legal_page.L45C15.AppCustomBar.usage` | settings | LegalPage | AppCustomBar | 隱私權政策 | 共用元件實例 | `(實例)` | 在 LegalPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.legal_page.L50C13.ListView.inherent` | settings | LegalPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `settings.settings_page.L129C15.AppCustomBar.usage` | settings | SettingsPage | AppCustomBar | 設定 | 共用元件實例 | `(實例)` | 在 SettingsPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.settings_page.L132C13.ListView.inherent` | settings | SettingsPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `settings.settings_page.L137C17.AuthAccountSection.usage` | settings | SettingsPage | AuthAccountSection | (未命名 AuthAccountSection) | 共用元件實例 | `(實例)` | 在 SettingsPage 中使用 AuthAccountSection；其內部互動元件（見 lib/features/auth/data/widgets/auth_account_section.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.settings_page.L139C11.AppGroupedList.usage` | settings | SettingsPage | AppGroupedList | (未命名 AppGroupedList) | 共用元件實例 | `(實例)` | 在 SettingsPage 中使用 AppGroupedList；其內部互動元件（見 lib/design_system/components/app_utility_components.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.settings_page.L146C58.AppSwitchTile.onChanged` | settings | SettingsPage | AppSwitchTile | 啟用即時通知 | 變更 | `onChanged` | 委派：執行使用端傳入的 `setNotificationsEnabled`（行為見各使用位置的「實例」項目） | 未測試 |
| `settings.settings_page.L155C61.AppListTile.onTap` | settings | SettingsPage | AppListTile | 深色模式 | 點擊 | `onTap` | 呼叫 appProvider.setThemeMode()；更新選取／切換狀態 | 未測試 |
| `settings.settings_page.L168C54.AppListTile.onTap` | settings | SettingsPage | AppListTile | 語言設定 | 點擊 | `onTap` | 呼叫 appProvider.setLanguagePreference()；更新選取／切換狀態 | 未測試 |
| `settings.settings_page.L179C53.AppSwitchTile.onChanged` | settings | SettingsPage | AppSwitchTile | 依位置自動切換城市 | 變更 | `onChanged` | 呼叫 CityProvider.setAutoDetectEnabled()；更新選取／切換狀態 | 未測試 |
| `settings.settings_page.L192C53.AppSwitchTile.onChanged` | settings | SettingsPage | AppSwitchTile | 傳送使用統計 | 變更 | `onChanged` | 更新選取／切換狀態 | 未測試 |
| `settings.settings_page.L205C17.AppListTile.onTap` | settings | SettingsPage | AppListTile | 重新查看導覽 | 點擊 | `onTap` | 待人工確認：=> OnboardingLauncher.open(context) ⚠️ | 未測試 |
| `settings.settings_page.L209C32.OnboardingLauncher.usage` | settings | SettingsPage | OnboardingLauncher | {context} | 共用元件實例 | `(實例)` | 在 SettingsPage 中使用 OnboardingLauncher；其內部互動元件（見 lib/features/startup/data/pages/startup_gate.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.settings_page.L211C17.AppListTile.onTap` | settings | SettingsPage | AppListTile | 資料來源說明 | 點擊 | `onTap` | 待人工確認：=> _showInfoDialog(context) ⚠️ | 未測試 |
| `settings.settings_page.L216C17.AppListTile.onTap` | settings | SettingsPage | AppListTile | 隱私權政策 | 點擊 | `onTap` | 導航至 LegalPage | 未測試 |
| `settings.settings_page.L222C33.LegalPage.usage` | settings | SettingsPage | LegalPage | (未命名 LegalPage) | 頁面內嵌（實例） | `(實例)` | 於 SettingsPage 內嵌 LegalPage，其互動元件在此情境下皆可操作 | 未測試 |
| `settings.settings_page.L226C17.AppListTile.onTap` | settings | SettingsPage | AppListTile | 服務條款 | 點擊 | `onTap` | 導航至 LegalPage | 未測試 |
| `settings.settings_page.L232C33.LegalPage.usage` | settings | SettingsPage | LegalPage | (未命名 LegalPage) | 頁面內嵌（實例） | `(實例)` | 於 SettingsPage 內嵌 LegalPage，其互動元件在此情境下皆可操作 | 未測試 |
| `settings.settings_page.L236C17.AppListTile.onTap` | settings | SettingsPage | AppListTile | 清除數據庫 | 點擊 | `onTap` | 待人工確認：async {final l10n = context.l10n; final settings = context.read<SettingsProvider… `destructive` ⚠️ | 未測試 |
| `settings.settings_page.L252C20.AppUpdateSection.usage` | settings | SettingsPage | AppUpdateSection | (未命名 AppUpdateSection) | 共用元件實例 | `(實例)` | 在 SettingsPage 中使用 AppUpdateSection；其內部互動元件（見 lib/features/settings/data/widgets/app_update_section.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.settings_page.L255C11.AppGroupedList.usage` | settings | SettingsPage | AppGroupedList | (未命名 AppGroupedList) | 共用元件實例 | `(實例)` | 在 SettingsPage 中使用 AppGroupedList；其內部互動元件（見 lib/design_system/components/app_utility_components.dart）在此頁面情境可正常運作 | 未測試 |
| `settings.settings_page.L264C17.AppListTile.onTap` | settings | SettingsPage | AppListTile | 問題回饋 | 點擊 | `onTap` | 待人工確認：=> openExternalLink(context, Uri.parse('https://github.com/RSMN574/APP/issues')) ⚠️ | 未測試 |
| `settings.settings_page.L274C17.AppListTile.onTap` | settings | SettingsPage | AppListTile | 關於我們 | 點擊 | `onTap` | 開啟 Dialog | 未測試 |
| `settings.settings_page.L279C21.Dialog.showAboutDialog` | settings | SettingsPage | Dialog | (showAboutDialog) | 彈出視窗 | `showAboutDialog` | 開啟 Dialog；開啟 Dialog | 未測試 |
| `settings.settings_page.L293C19.AppListTile.onTap` | settings | SettingsPage | AppListTile | QA 診斷（Crashlytics / 效能） | 點擊 | `onTap` | 導航至 DiagnosticsPage | 未測試 |
| `settings.settings_page.L299C51.DiagnosticsPage.usage` | settings | SettingsPage | DiagnosticsPage | (未命名 DiagnosticsPage) | 頁面內嵌（實例） | `(實例)` | 於 SettingsPage 內嵌 DiagnosticsPage，其互動元件在此情境下皆可操作 | 未測試 |
| `settings.settings_page.L381C16.SingleChildScrollView.inherent` | settings | SettingsPage | SingleChildScrollView | 本應用的數據來源於以下平台： | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `settings.app_update_section.L163C17.IconButton.onPressed` | settings | AppUpdateSection | IconButton | 檢查更新 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `settings.app_update_section.L193C24.FilledButton.onPressed` | settings | AppUpdateSection | FilledButton | 重新啟動 | 點擊 | `onPressed` | 待人工確認：=> restartForCodePush(ScaffoldMessenger.of(context), l10n.codePushRestartFailed) ⚠️ | 未測試 |
| `settings.app_update_section.L225C24.FilledButton.onPressed` | settings | AppUpdateSection | FilledButton | 查看更新 | 點擊 | `onPressed` | 待人工確認：async {final uri = _releaseUrl; if (uri == null) return; await openExternalLink(… ⚠️ | 未測試 |

### shared:core（30）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `core.code_push_restart_prompt.L92C15.SnackBar.showSnackBar` | shared:core | (top-level) | SnackBar | (messengershowSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `core.code_push_restart_prompt.L94C15.SnackBar.showSnackBar` | shared:core | (top-level) | SnackBar | (messengershowSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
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
| `core.favorite_station_button.L113C12.AppFavoriteButton.onChanged` | shared:core | FavoriteStationButton | AppFavoriteButton | (未命名 AppFavoriteButton) | 變更 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 `destructive` | 未測試 |
| `core.map.L165C21.AppMapView.onCameraIdle` | shared:core | map | AppMapView | (未命名 AppMapView) | 地圖縮放／拖曳 | `onCameraIdle` | 待人工確認：{_cameraMoveTimer?.cancel(); if (mounted && widget.onCameraIdle != null) {widget… ⚠️ | 未測試 |
| `core.map.L165C21.AppMapView.onCameraMove` | shared:core | map | AppMapView | (未命名 AppMapView) | 地圖縮放／拖曳 | `onCameraMove` | 待人工確認：{if (_cameraMoveTimer?.isActive ?? false) {_cameraMoveTimer?.cancel();} _cameraM… ⚠️ | 未測試 |
| `core.map.L165C21.AppMapView.onMapCreated` | shared:core | map | AppMapView | (未命名 AppMapView) | 地圖載入 | `onMapCreated` | 呼叫 LocationService.current()；呼叫 LocationProvider.setLocation()；更新選取／切換狀態；載入／查詢資料 `permission` | 未測試 |
| `core.map.L194C22.MapLocateButton.usage` | shared:core | map | MapLocateButton | (未命名 MapLocateButton) | 共用元件實例 | `(實例)` | 在 map 中使用 MapLocateButton；其內部互動元件（見 lib/core/widgets/map_locate_button.dart）在此頁面情境可正常運作 | 未測試 |
| `core.app_map_view.L189C11.Marker.onTap` | shared:core | AppMapView | Marker | (未命名 Marker) | 點擊地圖 Marker | `onTap` | 捲動／移動畫面或地圖 | 未測試 |
| `core.app_map_view.L217C17.TaiwantongMap.onCameraIdle` | shared:core | AppMapView | TaiwantongMap | (未命名 TaiwantongMap) | 地圖縮放／拖曳 | `onCameraIdle` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `core.app_map_view.L217C17.TaiwantongMap.onCameraMove` | shared:core | AppMapView | TaiwantongMap | (未命名 TaiwantongMap) | 地圖縮放／拖曳 | `onCameraMove` | 待人工確認：{_camera = p; widget.onCameraMove?.call(p);} ⚠️ | 未測試 |
| `core.app_map_view.L217C17.TaiwantongMap.onMapCreated` | shared:core | AppMapView | TaiwantongMap | (未命名 TaiwantongMap) | 地圖載入 | `onMapCreated` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `core.app_map_view.L217C17.TaiwantongMap.onTap` | shared:core | AppMapView | TaiwantongMap | (未命名 TaiwantongMap) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `core.app_map_view.L245C56.MapAttribution.usage` | shared:core | AppMapView | MapAttribution | (未命名 MapAttribution) | 共用元件實例 | `(實例)` | 在 AppMapView 中使用 MapAttribution；其內部互動元件（見 lib/core/widgets/map/app_map_view.dart）在此頁面情境可正常運作 | 未測試 |
| `core.app_map_view.L250C22.AppErrorView.usage` | shared:core | AppMapView | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 AppMapView 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `core.app_map_view.L317C18.InkWell.onTap` | shared:core | MapAttribution | InkWell | {label} | 點擊 | `onTap` | 待人工確認：=> unawaited(openExternalLink(context, MapAttribution.copyrightUri)) ⚠️ | 未測試 |
| `core.map_locate_button.L132C12.FloatingActionButton.onPressed` | shared:core | MapLocateButton | FloatingActionButton | 定位到目前位置 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 `permission` | 未測試 |
| `core.tab.L46C18.ListView.inherent` | shared:core | TabWidget | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `core.tab.L70C14.GestureDetector.onTap` | shared:core | TabWidget | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |

### shared:design_system（165）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `design_system.app_banner.L90C32.TextButton.onPressed` | shared:design_system | AppBanner | TextButton | (未命名 TextButton) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onAction`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_banner.L106C15.IconButton.onPressed` | shared:design_system | AppBanner | IconButton | Icon(close_rounded) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onDismiss`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L84C13.FilledButton.onPressed` | shared:design_system | AppButton | FilledButton | {text} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `action`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L85C13.FilledButton.onPressed` | shared:design_system | AppButton | FilledButton | {text} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `action`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L88C13.FilledButton.onPressed` | shared:design_system | AppButton | FilledButton | {text} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `action`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L89C13.FilledButton.onPressed` | shared:design_system | AppButton | FilledButton | {text} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `action`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L92C13.OutlinedButton.onPressed` | shared:design_system | AppButton | OutlinedButton | {text} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `action`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L93C13.OutlinedButton.onPressed` | shared:design_system | AppButton | OutlinedButton | {text} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `action`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L96C13.TextButton.onPressed` | shared:design_system | AppButton | TextButton | {text} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `action`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L97C13.TextButton.onPressed` | shared:design_system | AppButton | TextButton | {text} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `action`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L139C40.IconButton.onPressed` | shared:design_system | AppIconButton | IconButton | {iconWidget} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L147C38.IconButton.onPressed` | shared:design_system | AppIconButton | IconButton | {iconWidget} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L154C37.IconButton.onPressed` | shared:design_system | AppIconButton | IconButton | {iconWidget} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_buttons.L161C40.IconButton.onPressed` | shared:design_system | AppIconButton | IconButton | {iconWidget} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_components.L63C18.InkWell.onTap` | shared:design_system | AppCard | InkWell | {child} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_components.L122C14.InkWell.onTap` | shared:design_system | AppIconContainer | InkWell | {child} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_components.L139C32.Tooltip.inherent` | shared:design_system | AppIconContainer | Tooltip | {box} | 長按提示 | `(內建)` | 長按顯示提示文字 | 未測試 |
| `design_system.app_components.L208C39.TextField.onChanged` | shared:design_system | AppSearchField | TextField | Icon(search_rounded) | 輸入 | `onChanged` | 委派：執行使用端傳入的 `onChanged`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_components.L208C39.TextField.onSubmitted` | shared:design_system | AppSearchField | TextField | Icon(search_rounded) | 鍵盤送出 | `onSubmitted` | 委派：執行使用端傳入的 `onSubmitted`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_components.L219C17.IconButton.onPressed` | shared:design_system | AppSearchField | IconButton | Icon(close_rounded) | 點擊 | `onPressed` | 變更輸入框內容 `destructive` | 未測試 |
| `design_system.app_components.L258C10.Dialog.showDialog` | shared:design_system | (top-level) | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `design_system.app_components.L267C11.TextButton.onPressed` | shared:design_system | (top-level) | TextButton | (未命名 TextButton) | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `design_system.app_components.L271C9.FilledButton.onPressed` | shared:design_system | (top-level) | FilledButton | (未命名 FilledButton) | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `design_system.app_components.L292C10.BottomSheet.showModalBottomSheet` | shared:design_system | (top-level) | BottomSheet | (showModalBottomSheet) | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet；開啟 BottomSheet | 未測試 |
| `design_system.app_custom_bar.L68C17.AppBarBackButton.usage` | shared:design_system | AppCustomBar | AppBarBackButton | {context} | 共用元件實例 | `(實例)` | 在 AppCustomBar 中使用 AppBarBackButton；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_custom_bar.L139C17.AppBarBackButton.usage` | shared:design_system | AppCustomSliverBar | AppBarBackButton | {context} | 共用元件實例 | `(實例)` | 在 AppCustomSliverBar 中使用 AppBarBackButton；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_custom_bar.L205C21.AppBarBackButton.usage` | shared:design_system | AppBarBackButton | AppBarBackButton | (未命名 AppBarBackButton) | 共用元件實例 | `(實例)` | 在 AppBarBackButton 中使用 AppBarBackButton；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_custom_bar.L218C14.IconButton.onPressed` | shared:design_system | AppBarBackButton | IconButton | Icon(arrow_back_ios_new_rounded) | 點擊 | `onPressed` | 關閉目前頁面／對話框 `closes` | 未測試 |
| `design_system.app_custom_bar.L259C12.IconButton.onPressed` | shared:design_system | (top-level) | IconButton | {icon} | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_data_display.L40C16.InkWell.onTap` | shared:design_system | AppMetricTile | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_data_display.L267C14.InkWell.onTap` | shared:design_system | AppTimelineTile | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_data_display.L365C16.InkWell.onTap` | shared:design_system | AppInfoCard | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_feedback.L26C20.SnackBar.showSnackBar` | shared:design_system | (top-level) | SnackBar | (messengershowSnackBar) | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息 | 未測試 |
| `design_system.app_feedback.L59C13.SnackBarAction.onPressed` | shared:design_system | (top-level) | SnackBarAction | {actionLabel} | 點擊 | `onPressed` | 待人工確認：onAction ?? () {} ⚠️ | 未測試 |
| `design_system.app_form_controls.L81C20.IconButton.onPressed` | shared:design_system | AppTextField | IconButton | 顯示密碼 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.app_form_controls.L91C20.IconButton.onPressed` | shared:design_system | AppTextField | IconButton | Icon(close_rounded) | 點擊 | `onPressed` | 變更輸入框內容 `destructive` | 未測試 |
| `design_system.app_form_controls.L102C16.TextField.onChanged` | shared:design_system | AppTextField | TextField | (未命名 TextField) | 輸入 | `onChanged` | 委派：執行使用端傳入的 `onChanged`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_form_controls.L102C16.TextField.onSubmitted` | shared:design_system | AppTextField | TextField | (未命名 TextField) | 鍵盤送出 | `onSubmitted` | 委派：執行使用端傳入的 `onSubmitted`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_form_controls.L184C14.InkWell.onTap` | shared:design_system | _ControlTile | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_form_controls.L204C19.AppIconContainer.usage` | shared:design_system | _ControlTile | AppIconContainer | {icon} | 共用元件實例 | `(實例)` | 在 _ControlTile 中使用 AppIconContainer；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_form_controls.L247C12._ControlTile.onTap` | shared:design_system | AppSwitchTile | _ControlTile | {title} | 點擊 | `onTap` | 待人工確認：=> onChanged!(!value) ⚠️ | 未測試 |
| `design_system.app_form_controls.L253C16.Switch.onChanged` | shared:design_system | AppSwitchTile | Switch | (未命名 Switch) | 切換 | `onChanged` | 委派：執行使用端傳入的 `onChanged`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_form_controls.L279C12._ControlTile.onTap` | shared:design_system | AppCheckboxTile | _ControlTile | {title} | 點擊 | `onTap` | 待人工確認：=> onChanged!(!value) ⚠️ | 未測試 |
| `design_system.app_form_controls.L286C16.Checkbox.onChanged` | shared:design_system | AppCheckboxTile | Checkbox | (未命名 Checkbox) | 切換 | `onChanged` | 待人工確認：=> onChanged!(v ?? false) ⚠️ | 未測試 |
| `design_system.app_form_controls.L329C12.RadioGroup.onChanged` | shared:design_system | AppRadioGroup | RadioGroup | (未命名 RadioGroup) | 切換 | `onChanged` | 待人工確認：{if (v != null) onChanged?.call(v);} ⚠️ | 未測試 |
| `design_system.app_form_controls.L338C13._ControlTile.onTap` | shared:design_system | AppRadioGroup | _ControlTile | {o.label} | 點擊 | `onTap` | 待人工確認：=> onChanged!(o.value) ⚠️ | 未測試 |
| `design_system.app_form_controls.L398C11.IconButton.onPressed` | shared:design_system | AppQuantityStepper | IconButton | 減少 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `dec`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_form_controls.L417C11.IconButton.onPressed` | shared:design_system | AppQuantityStepper | IconButton | 增加 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `inc`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_form_controls.L455C10.Dialog.showDialog` | shared:design_system | (top-level) | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果 `closes` | 未測試 |
| `design_system.app_form_controls.L460C9.AppRadioGroup.onChanged` | shared:design_system | (top-level) | AppRadioGroup | (未命名 AppRadioGroup) | 變更 | `onChanged` | 關閉並回傳結果 `closes` | 未測試 |
| `design_system.app_list_tile.L53C15.AppIconContainer.usage` | shared:design_system | AppListTile | AppIconContainer | {leadingIcon} | 共用元件實例 | `(實例)` | 在 AppListTile 中使用 AppIconContainer；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_list_tile.L63C16.InkWell.onTap` | shared:design_system | AppListTile | InkWell | Icon(check_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_navigation.L49C12.NavigationBar.onDestinationSelected` | shared:design_system | AppNavigationBar | NavigationBar | (未命名 NavigationBar) | 底部導航切換 | `onDestinationSelected` | 委派：執行使用端傳入的 `onSelected`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_navigation.L102C12.TabBar.inherent` | shared:design_system | AppTabBar | TabBar | (未命名 TabBar) | 分頁切換 | `(內建)` | 點擊分頁切換內容 | 未測試 |
| `design_system.app_navigation.L102C12.TabBar.onTap` | shared:design_system | AppTabBar | TabBar | (未命名 TabBar) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_navigation.L184C23._TransportCell.usage` | shared:design_system | AppTransportGrid | _TransportCell | (未命名 _TransportCell) | 共用元件實例 | `(實例)` | 在 AppTransportGrid 中使用 _TransportCell；其內部互動元件（見 lib/design_system/components/app_navigation.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_navigation.L207C11.AppIconContainer.usage` | shared:design_system | _TransportCell | AppIconContainer | {icon} | 共用元件實例 | `(實例)` | 在 _TransportCell 中使用 AppIconContainer；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_navigation.L224C14.InkWell.onTap` | shared:design_system | _TransportCell | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_navigation.L286C13.GestureDetector.onTap` | shared:design_system | AppPageIndicator | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 待人工確認：=> onSelected!(i) ⚠️ | 未測試 |
| `design_system.app_segmented_control.L43C18._SegmentTile.onTap` | shared:design_system | AppSegmentedControl | _SegmentTile | (未命名 _SegmentTile) | 點擊 | `onTap` | 待人工確認：=> onChanged(s.value) ⚠️ | 未測試 |
| `design_system.app_segmented_control.L98C16.InkWell.onTap` | shared:design_system | _SegmentTile | InkWell | {segment.label} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_segmented_control.L128C16.InkWell.onTap` | shared:design_system | _SegmentTile | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_segmented_control.L198C12.SingleChildScrollView.inherent` | shared:design_system | AppChoiceChipBar | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `design_system.app_segmented_control.L205C13.ChoiceChip.onSelected` | shared:design_system | AppChoiceChipBar | ChoiceChip | {options[i].label} | 切換 | `onSelected` | 更新選取／切換狀態 | 未測試 |
| `design_system.app_transit_cards.L160C12.AppCard.onTap` | shared:design_system | AppStopCard | AppCard | (未命名 AppCard) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_transit_cards.L258C12.AppCard.onTap` | shared:design_system | AppRouteCard | AppCard | Icon(arrow_forward_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_transit_cards.L377C12.AppCard.onTap` | shared:design_system | AppTripSummary | AppCard | {count, plural, =0{直達} other{轉乘 {count} 次}} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_transit_cards.L501C16.InkWell.onTap` | shared:design_system | AppDepartureRow | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_transit_cards.L647C12.AppCard.onTap` | shared:design_system | AppTicketCard | AppCard | Icon(arrow_forward_rounded) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_transit_cards.L772C12.AppCard.onTap` | shared:design_system | AppYouBikeStationCard | AppCard | 可借 {bikes}，可還 {docks} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_transit_cards.L793C26.AppMetricTile.usage` | shared:design_system | AppYouBikeStationCard | AppMetricTile | 可借車輛 | 共用元件實例 | `(實例)` | 在 AppYouBikeStationCard 中使用 AppMetricTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_transit_cards.L802C26.AppMetricTile.usage` | shared:design_system | AppYouBikeStationCard | AppMetricTile | 可還空位 | 共用元件實例 | `(實例)` | 在 AppYouBikeStationCard 中使用 AppMetricTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_transit_controls.L75C14.GestureDetector.onTap` | shared:design_system | AppStationMarker | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_transit_controls.L171C12.IconButton.onPressed` | shared:design_system | AppFavoriteButton | IconButton | 取消收藏 | 點擊 | `onPressed` | 待人工確認：=> onChanged!(!isFavorite) ⚠️ | 未測試 |
| `design_system.app_transit_controls.L260C19.TextButton.onPressed` | shared:design_system | AppMapToast | TextButton | (未命名 TextButton) | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onAction`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_transit_controls.L267C19.IconButton.onPressed` | shared:design_system | AppMapToast | IconButton | 關閉 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `onDismiss`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_utility_components.L27C12.Tooltip.inherent` | shared:design_system | AppTooltip | Tooltip | {child} | 長按提示 | `(內建)` | 長按顯示提示文字 | 未測試 |
| `design_system.app_utility_components.L355C12.ExpansionTile.onExpansionChanged` | shared:design_system | AppExpansionTile | ExpansionTile | (未命名 ExpansionTile) | 展開／收合 | `onExpansionChanged` | 委派：執行使用端傳入的 `onExpansionChanged`（行為見各使用位置的「實例」項目） | 未測試 |
| `design_system.app_utility_components.L385C17.AppIconContainer.usage` | shared:design_system | AppExpansionTile | AppIconContainer | {leadingIcon} | 共用元件實例 | `(實例)` | 在 AppExpansionTile 中使用 AppIconContainer；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.app_utility_components.L454C24.DatePicker.showDatePicker` | shared:design_system | AppDateTimeBar | DatePicker | (showDatePicker) | 彈出視窗 | `showDatePicker` | 開啟 DatePicker；開啟 DatePicker | 未測試 |
| `design_system.app_utility_components.L464C26.TimePicker.showTimePicker` | shared:design_system | AppDateTimeBar | TimePicker | (showTimePicker) | 彈出視窗 | `showTimePicker` | 開啟 TimePicker；開啟 TimePicker | 未測試 |
| `design_system.app_utility_components.L494C9.IconButton.onPressed` | shared:design_system | AppDateTimeBar | IconButton | 前一天 | 點擊 | `onPressed` | 待人工確認：=> onChanged(shift(-1)) ⚠️ | 未測試 |
| `design_system.app_utility_components.L504C20.InkWell.onTap` | shared:design_system | AppDateTimeBar | InkWell | Icon(event_rounded) | 點擊 | `onTap` | 開啟 DatePicker；開啟 TimePicker | 未測試 |
| `design_system.app_utility_components.L538C9.IconButton.onPressed` | shared:design_system | AppDateTimeBar | IconButton | 後一天 | 點擊 | `onPressed` | 待人工確認：=> onChanged(shift(1)) ⚠️ | 未測試 |
| `design_system.app_utility_components.L555C22.AppSegmentedControl.onChanged` | shared:design_system | AppDateTimeBar | AppSegmentedControl | (未命名 AppSegmentedControl) | 選擇 | `onChanged` | 待人工確認：onModeChanged! ⚠️ | 未測試 |
| `design_system.app_utility_components.L566C13.TextButton.onPressed` | shared:design_system | AppDateTimeBar | TextButton | 現在 | 點擊 | `onPressed` | 待人工確認：=> onChanged((now ?? DateTime.now)()) ⚠️ | 未測試 |
| `design_system.app_utility_components.L663C12.ListView.inherent` | shared:design_system | AppGroupedList | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `design_system.design_system_gallery.L28C19.AppCustomBar.usage` | shared:design_system | DesignSystemGallery | AppCustomBar | Design System | 共用元件實例 | `(實例)` | 在 DesignSystemGallery 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L31C15.IconButton.onPressed` | shared:design_system | DesignSystemGallery | IconButton | Light preview | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L39C23._GalleryBody.usage` | shared:design_system | DesignSystemGallery | _GalleryBody | (未命名 _GalleryBody) | 共用元件實例 | `(實例)` | 在 DesignSystemGallery 中使用 _GalleryBody；其內部互動元件（見 lib/design_system/gallery/design_system_gallery.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L70C12.ListView.inherent` | shared:design_system | _GalleryBody | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `design_system.design_system_gallery.L78C15.AppBanner.usage` | shared:design_system | _GalleryBody | AppBanner | Service notice | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppBanner；其內部互動元件（見 lib/design_system/components/app_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L87C19.AppBanner.usage` | shared:design_system | _GalleryBody | AppBanner | (未命名 AppBanner) | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppBanner；其內部互動元件（見 lib/design_system/components/app_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L90C19.AppBanner.usage` | shared:design_system | _GalleryBody | AppBanner | (未命名 AppBanner) | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppBanner；其內部互動元件（見 lib/design_system/components/app_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L92C19.AppBanner.usage` | shared:design_system | _GalleryBody | AppBanner | (未命名 AppBanner) | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppBanner；其內部互動元件（見 lib/design_system/components/app_banner.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L127C18.AppSegmentedControl.onChanged` | shared:design_system | _GalleryBody | AppSegmentedControl | (未命名 AppSegmentedControl) | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L149C18.AppSegmentedControl.onChanged` | shared:design_system | _GalleryBody | AppSegmentedControl | (未命名 AppSegmentedControl) | 選擇 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L160C9.AppChoiceChipBar.onSelected` | shared:design_system | _GalleryBody | AppChoiceChipBar | (未命名 AppChoiceChipBar) | 切換 | `onSelected` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L178C18.AppSearchField.usage` | shared:design_system | _GalleryBody | AppSearchField | Search stops | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppSearchField；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L181C9.AppListTile.onTap` | shared:design_system | _GalleryBody | AppListTile | Taipei Main Station | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L187C9.AppListTile.onTap` | shared:design_system | _GalleryBody | AppListTile | Language | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L194C9.AppListTile.usage` | shared:design_system | _GalleryBody | AppListTile | Arrival reminders | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppListTile；其內部互動元件（見 lib/design_system/components/app_list_tile.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L198C21.Switch.onChanged` | shared:design_system | _GalleryBody | Switch | (未命名 Switch) | 切換 | `onChanged` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L203C18.AppInfoCard.usage` | shared:design_system | _GalleryBody | AppInfoCard | YouBike · City Hall | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppInfoCard；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L211C26.AppMetricTile.usage` | shared:design_system | _GalleryBody | AppMetricTile | Available | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppMetricTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L220C26.AppMetricTile.usage` | shared:design_system | _GalleryBody | AppMetricTile | Return | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppMetricTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L250C15.AppTimelineTile.usage` | shared:design_system | _GalleryBody | AppTimelineTile | Zhongxiao Xinsheng | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppTimelineTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L254C15.AppTimelineTile.usage` | shared:design_system | _GalleryBody | AppTimelineTile | Shandao Temple | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppTimelineTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L262C15.AppTimelineTile.usage` | shared:design_system | _GalleryBody | AppTimelineTile | Taipei Main Station | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppTimelineTile；其內部互動元件（見 lib/design_system/components/app_data_display.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L274C15.FilledButton.onPressed` | shared:design_system | _GalleryBody | FilledButton | Snackbar | 點擊 | `onPressed` | 待人工確認：=> showAppSnackBar(context, message: 'Added to favourites', tone: AppTone.succes… ⚠️ | 未測試 |
| `design_system.design_system_gallery.L282C15.OutlinedButton.onPressed` | shared:design_system | _GalleryBody | OutlinedButton | Dialog | 點擊 | `onPressed` | 待人工確認：=> showAppDialog(context, title: 'Delete favourite?', message: 'This cannot be u… `destructive` ⚠️ | 未測試 |
| `design_system.design_system_gallery.L290C15.TextButton.onPressed` | shared:design_system | _GalleryBody | TextButton | Bottom sheet | 點擊 | `onPressed` | 待人工確認：=> showAppBottomSheet<void>(context, builder: (_) => const Padding(padding: Edge… ⚠️ | 未測試 |
| `design_system.design_system_gallery.L294C34.AppEmptyState.usage` | shared:design_system | _GalleryBody | AppEmptyState | No saved stops | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L303C15._ProposalSections.usage` | shared:design_system | _GalleryBody | _ProposalSections | (未命名 _ProposalSections) | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 _ProposalSections；其內部互動元件（見 lib/design_system/gallery/design_system_gallery.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L307C18.AppEmptyState.usage` | shared:design_system | _GalleryBody | AppEmptyState | No results | 共用元件實例 | `(實例)` | 在 _GalleryBody 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L353C15.AppButton.onPressed` | shared:design_system | _ProposalSections | AppButton | Plan trip | 點擊 | `onPressed` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L357C15.AppButton.onPressed` | shared:design_system | _ProposalSections | AppButton | Remind me | 點擊 | `onPressed` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L361C15.AppButton.onPressed` | shared:design_system | _ProposalSections | AppButton | Details | 點擊 | `onPressed` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L365C15.AppButton.onPressed` | shared:design_system | _ProposalSections | AppButton | Skip | 點擊 | `onPressed` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L369C15.AppButton.onPressed` | shared:design_system | _ProposalSections | AppButton | Delete | 點擊 | `onPressed` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L374C21.AppButton.usage` | shared:design_system | _ProposalSections | AppButton | Saving | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppButton；其內部互動元件（見 lib/design_system/components/app_buttons.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L375C15.AppIconButton.onPressed` | shared:design_system | _ProposalSections | AppIconButton | Refresh | 點擊 | `onPressed` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L379C15.AppIconButton.onPressed` | shared:design_system | _ProposalSections | AppIconButton | Reminder | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L386C15.AppIconButton.onPressed` | shared:design_system | _ProposalSections | AppIconButton | Swap | 點擊 | `onPressed` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L391C15.AppIconButton.onPressed` | shared:design_system | _ProposalSections | AppIconButton | Locate | 點擊 | `onPressed` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L402C18.AppButton.onPressed` | shared:design_system | _ProposalSections | AppButton | Buy ticket | 點擊 | `onPressed` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L408C13.AppTextField.usage` | shared:design_system | _ProposalSections | AppTextField | Email | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppTextField；其內部互動元件（見 lib/design_system/components/app_form_controls.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L413C13.AppTextField.usage` | shared:design_system | _ProposalSections | AppTextField | Password | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppTextField；其內部互動元件（見 lib/design_system/components/app_form_controls.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L418C13.AppTextField.usage` | shared:design_system | _ProposalSections | AppTextField | Train number | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppTextField；其內部互動元件（見 lib/design_system/components/app_form_controls.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L423C9.AppSwitchTile.onChanged` | shared:design_system | _ProposalSections | AppSwitchTile | Arrival reminders | 變更 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L430C9.AppCheckboxTile.onChanged` | shared:design_system | _ProposalSections | AppCheckboxTile | Wheelchair accessible only | 變更 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L435C9.AppRadioGroup.onChanged` | shared:design_system | _ProposalSections | AppRadioGroup | (未命名 AppRadioGroup) | 變更 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L451C18.AppQuantityStepper.onChanged` | shared:design_system | _ProposalSections | AppQuantityStepper | Adult tickets | 變更 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L461C9.AppNavigationBar.onSelected` | shared:design_system | _ProposalSections | AppNavigationBar | (未命名 AppNavigationBar) | 選擇 | `onSelected` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L487C18.AppTabBar.usage` | shared:design_system | _ProposalSections | AppTabBar | (未命名 AppTabBar) | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppTabBar；其內部互動元件（見 lib/design_system/components/app_navigation.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L496C18.AppTransportGrid.usage` | shared:design_system | _ProposalSections | AppTransportGrid | (未命名 AppTransportGrid) | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppTransportGrid；其內部互動元件（見 lib/design_system/components/app_navigation.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L497C13.AppTransportEntry.onTap` | shared:design_system | _ProposalSections | AppTransportEntry | Bus | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L499C13.AppTransportEntry.onTap` | shared:design_system | _ProposalSections | AppTransportEntry | Metro | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L503C13.AppTransportEntry.onTap` | shared:design_system | _ProposalSections | AppTransportEntry | Railway | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L507C13.AppTransportEntry.onTap` | shared:design_system | _ProposalSections | AppTransportEntry | High Speed Rail | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L511C13.AppTransportEntry.onTap` | shared:design_system | _ProposalSections | AppTransportEntry | YouBike | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L515C13.AppTransportEntry.onTap` | shared:design_system | _ProposalSections | AppTransportEntry | Parking | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L522C18.AppPageIndicator.onSelected` | shared:design_system | _ProposalSections | AppPageIndicator | (未命名 AppPageIndicator) | 選擇 | `onSelected` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L533C13.AppStopCard.onTap` | shared:design_system | _ProposalSections | AppStopCard | To City Hall | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L537C25.AppFavoriteButton.onChanged` | shared:design_system | _ProposalSections | AppFavoriteButton | (未命名 AppFavoriteButton) | 變更 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L561C13.AppRouteCard.onTap` | shared:design_system | _ProposalSections | AppRouteCard | Every 4–8 min | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L571C13.AppTripSummary.onTap` | shared:design_system | _ProposalSections | AppTripSummary | (未命名 AppTripSummary) | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L591C9.AppDepartureRow.onTap` | shared:design_system | _ProposalSections | AppDepartureRow | (未命名 AppDepartureRow) | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L599C15.AppDepartureRow.usage` | shared:design_system | _ProposalSections | AppDepartureRow | (未命名 AppDepartureRow) | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppDepartureRow；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L607C15.AppDepartureRow.usage` | shared:design_system | _ProposalSections | AppDepartureRow | (未命名 AppDepartureRow) | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppDepartureRow；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L616C19.AppTicketCard.usage` | shared:design_system | _ProposalSections | AppTicketCard | THSR 0123 | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppTicketCard；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L631C13.AppYouBikeStationCard.onTap` | shared:design_system | _ProposalSections | AppYouBikeStationCard | (未命名 AppYouBikeStationCard) | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L650C21.AppStationMarker.usage` | shared:design_system | _ProposalSections | AppStationMarker | City Hall | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppStationMarker；其內部互動元件（見 lib/design_system/components/app_transit_controls.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L652C21.AppStationMarker.usage` | shared:design_system | _ProposalSections | AppStationMarker | Taipei 101 | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppStationMarker；其內部互動元件（見 lib/design_system/components/app_transit_controls.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L656C21.AppStationMarker.usage` | shared:design_system | _ProposalSections | AppStationMarker | (未命名 AppStationMarker) | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppStationMarker；其內部互動元件（見 lib/design_system/components/app_transit_controls.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L658C15.AppStationMarker.usage` | shared:design_system | _ProposalSections | AppStationMarker | (未命名 AppStationMarker) | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppStationMarker；其內部互動元件（見 lib/design_system/components/app_transit_controls.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L669C22.AppMapToast.usage` | shared:design_system | _ProposalSections | AppMapToast | Icon(pause_circle_rounded) | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppMapToast；其內部互動元件（見 lib/design_system/components/app_transit_controls.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L689C13.AppTooltip.usage` | shared:design_system | _ProposalSections | AppTooltip | Icon(help_outline_rounded) | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppTooltip；其內部互動元件（見 lib/design_system/components/app_utility_components.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L714C13.AppButton.onPressed` | shared:design_system | _ProposalSections | AppButton | Back | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L719C13.AppButton.onPressed` | shared:design_system | _ProposalSections | AppButton | Next | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L726C15.AppExpansionTile.usage` | shared:design_system | _ProposalSections | AppExpansionTile | Fare details | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppExpansionTile；其內部互動元件（見 lib/design_system/components/app_utility_components.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L737C18.AppDateTimeBar.onChanged` | shared:design_system | _ProposalSections | AppDateTimeBar | (未命名 AppDateTimeBar) | 變更 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `design_system.design_system_gallery.L745C9.AppGroupedList.usage` | shared:design_system | _ProposalSections | AppGroupedList | (未命名 AppGroupedList) | 共用元件實例 | `(實例)` | 在 _ProposalSections 中使用 AppGroupedList；其內部互動元件（見 lib/design_system/components/app_utility_components.dart）在此頁面情境可正常運作 | 未測試 |
| `design_system.design_system_gallery.L753C17.AppListTile.onTap` | shared:design_system | _ProposalSections | AppListTile | Theme | 點擊 | `onTap` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `design_system.design_system_gallery.L758C17.AppSwitchTile.onChanged` | shared:design_system | _ProposalSections | AppSwitchTile | Large arrival times | 變更 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |

### startup（30）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `startup.onboarding_page.L35C26._HomeGridPreview.usage` | startup | OnboardingPage | _HomeGridPreview | (未命名 _HomeGridPreview) | 共用元件實例 | `(實例)` | 在 OnboardingPage 中使用 _HomeGridPreview；其內部互動元件（見 lib/features/startup/data/pages/onboarding_page.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L42C26._LiveArrivalPreview.usage` | startup | OnboardingPage | _LiveArrivalPreview | (未命名 _LiveArrivalPreview) | 共用元件實例 | `(實例)` | 在 OnboardingPage 中使用 _LiveArrivalPreview；其內部互動元件（見 lib/features/startup/data/pages/onboarding_page.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L49C26._TripPlanPreview.usage` | startup | OnboardingPage | _TripPlanPreview | (未命名 _TripPlanPreview) | 共用元件實例 | `(實例)` | 在 OnboardingPage 中使用 _TripPlanPreview；其內部互動元件（見 lib/features/startup/data/pages/onboarding_page.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L56C26._FavoritesPreview.usage` | startup | OnboardingPage | _FavoritesPreview | (未命名 _FavoritesPreview) | 共用元件實例 | `(實例)` | 在 OnboardingPage 中使用 _FavoritesPreview；其內部互動元件（見 lib/features/startup/data/pages/onboarding_page.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L131C28.TextButton.onPressed` | startup | OnboardingPage | TextButton | 略過 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `startup.onboarding_page.L146C22.PageView.onPageChanged` | startup | OnboardingPage | PageView | (未命名 PageView) | 左右滑動切頁 | `onPageChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `startup.onboarding_page.L150C50._OnboardingSlide.usage` | startup | OnboardingPage | _OnboardingSlide | (未命名 _OnboardingSlide) | 共用元件實例 | `(實例)` | 在 OnboardingPage 中使用 _OnboardingSlide；其內部互動元件（見 lib/features/startup/data/pages/onboarding_page.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L160C19.AppPageIndicator.usage` | startup | OnboardingPage | AppPageIndicator | (未命名 AppPageIndicator) | 共用元件實例 | `(實例)` | 在 OnboardingPage 中使用 AppPageIndicator；其內部互動元件（見 lib/design_system/components/app_navigation.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L170C34.OutlinedButton.onPressed` | startup | OnboardingPage | OutlinedButton | 上一步 | 點擊 | `onPressed` | 捲動／移動畫面或地圖 | 未測試 |
| `startup.onboarding_page.L182C32.FilledButton.onPressed` | startup | OnboardingPage | FilledButton | 開始使用 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `startup.onboarding_page.L209C25._LegalNotice.usage` | startup | OnboardingPage | _LegalNotice | (未命名 _LegalNotice) | 共用元件實例 | `(實例)` | 在 OnboardingPage 中使用 _LegalNotice；其內部互動元件（見 lib/features/startup/data/pages/onboarding_page.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L227C47.LegalPage.usage` | startup | _LegalNotice | LegalPage | (未命名 LegalPage) | 頁面內嵌（實例） | `(實例)` | 於 _LegalNotice 內嵌 LegalPage，其互動元件在此情境下皆可操作 | 未測試 |
| `startup.onboarding_page.L253C9.TextButton.onPressed` | startup | _LegalNotice | TextButton | 隱私權政策 | 點擊 | `onPressed` | 導航至 LegalPage | 未測試 |
| `startup.onboarding_page.L259C9.TextButton.onPressed` | startup | _LegalNotice | TextButton | 服務條款 | 點擊 | `onPressed` | 導航至 LegalPage | 未測試 |
| `startup.onboarding_page.L318C12.SingleChildScrollView.inherent` | startup | _OnboardingSlide | SingleChildScrollView | {eyebrow}：{title} | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `startup.onboarding_page.L483C9.AppCard.usage` | startup | _HomeGridPreview | AppCard | 高雄 | 共用元件實例 | `(實例)` | 在 _HomeGridPreview 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L490C15.AppDepartureRow.usage` | startup | _HomeGridPreview | AppDepartureRow | (未命名 AppDepartureRow) | 共用元件實例 | `(實例)` | 在 _HomeGridPreview 中使用 AppDepartureRow；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L497C15.AppDepartureRow.usage` | startup | _HomeGridPreview | AppDepartureRow | (未命名 AppDepartureRow) | 共用元件實例 | `(實例)` | 在 _HomeGridPreview 中使用 AppDepartureRow；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L561C9.AppStopCard.usage` | startup | _LiveArrivalPreview | AppStopCard | (未命名 AppStopCard) | 共用元件實例 | `(實例)` | 在 _LiveArrivalPreview 中使用 AppStopCard；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L580C9.AppYouBikeStationCard.usage` | startup | _LiveArrivalPreview | AppYouBikeStationCard | (未命名 AppYouBikeStationCard) | 共用元件實例 | `(實例)` | 在 _LiveArrivalPreview 中使用 AppYouBikeStationCard；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L600C9.AppTripSummary.usage` | startup | _TripPlanPreview | AppTripSummary | (未命名 AppTripSummary) | 共用元件實例 | `(實例)` | 在 _TripPlanPreview 中使用 AppTripSummary；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L611C9.AppTripSummary.usage` | startup | _TripPlanPreview | AppTripSummary | (未命名 AppTripSummary) | 共用元件實例 | `(實例)` | 在 _TripPlanPreview 中使用 AppTripSummary；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L633C18.AppFavoriteButton.onChanged` | startup | _FavoritesPreview | AppFavoriteButton | (未命名 AppFavoriteButton) | 變更 | `onChanged` | 待人工確認：空回呼（無動作） ⚠️ | 未測試 |
| `startup.onboarding_page.L636C9.AppRouteCard.usage` | startup | _FavoritesPreview | AppRouteCard | (未命名 AppRouteCard) | 共用元件實例 | `(實例)` | 在 _FavoritesPreview 中使用 AppRouteCard；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L643C9.AppRouteCard.usage` | startup | _FavoritesPreview | AppRouteCard | (未命名 AppRouteCard) | 共用元件實例 | `(實例)` | 在 _FavoritesPreview 中使用 AppRouteCard；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.onboarding_page.L651C9.AppRouteCard.usage` | startup | _FavoritesPreview | AppRouteCard | (未命名 AppRouteCard) | 共用元件實例 | `(實例)` | 在 _FavoritesPreview 中使用 AppRouteCard；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `startup.startup_gate.L29C14._StartupContent.usage` | startup | StartupGate | _StartupContent | (未命名 _StartupContent) | 頁面內嵌（實例） | `(實例)` | 於 StartupGate 內嵌 _StartupContent，其互動元件在此情境下皆可操作 | 未測試 |
| `startup.startup_gate.L62C17.FilledButton.onPressed` | startup | _StartupContent | FilledButton | 重試 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `retryLoad`（行為見各使用位置的「實例」項目） | 未測試 |
| `startup.startup_gate.L79C14.OnboardingPage.usage` | startup | _StartupContent | OnboardingPage | (未命名 OnboardingPage) | 頁面內嵌（實例） | `(實例)` | 於 _StartupContent 內嵌 OnboardingPage，其互動元件在此情境下皆可操作 | 未測試 |
| `startup.startup_gate.L93C25.OnboardingPage.usage` | startup | OnboardingLauncher | OnboardingPage | (未命名 OnboardingPage) | 頁面內嵌（實例） | `(實例)` | 於 OnboardingLauncher 內嵌 OnboardingPage，其互動元件在此情境下皆可操作 | 未測試 |

### taxi（6）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `taxi.taxi_page.L86C15.AppCustomBar.usage` | taxi | TaxiPage | AppCustomBar | 計程車 | 共用元件實例 | `(實例)` | 在 TaxiPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `taxi.taxi_page.L90C16.ListView.inherent` | taxi | TaxiPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `taxi.taxi_page.L109C13.AppCard.usage` | taxi | TaxiPage | AppCard | 已取得目前位置 | 共用元件實例 | `(實例)` | 在 TaxiPage 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `taxi.taxi_page.L114C19.OutlinedButton.onPressed` | taxi | TaxiPage | OutlinedButton | 已取得目前位置 | 點擊 | `onPressed` | 委派：執行使用端傳入的 `useCurrentLocation`（行為見各使用位置的「實例」項目） | 未測試 |
| `taxi.taxi_page.L142C19.TextField.inherent` | taxi | TaxiPage | TextField | 目的地 | 輸入 | `(內建)` | 可輸入文字並顯示；各類輸入不崩潰 | 未測試 |
| `taxi.taxi_page.L153C19.FilledButton.onPressed` | taxi | TaxiPage | FilledButton | 在 Uber 中查看行程 | 點擊 | `onPressed` | 呼叫 provider.buildRideLink()；開啟外部連結 `external` | 未測試 |

### tools（33）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `tools.speedometer_page.L331C15.AppCustomBar.usage` | tools | Speedometer | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 Speedometer 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `tools.speedometer_page.L360C11.IconButton.onPressed` | tools | Speedometer | IconButton | 設定 | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料；寫入偏好設定 `closes` | 未測試 |
| `tools.speedometer_page.L365C11.IconButton.onPressed` | tools | Speedometer | IconButton | 速度記錄 | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果；更新選取／切換狀態；變更輸入框內容；載入／查詢資料；寫入偏好設定 `destructive,closes` | 未測試 |
| `tools.speedometer_page.L394C20.SingleChildScrollView.inherent` | tools | Speedometer | SingleChildScrollView | 最高速度 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `tools.speedometer_page.L654C25._ControlButton.onPressed` | tools | Speedometer | _ControlButton | 重置 | 點擊 | `onPressed` | 更新選取／切換狀態 `destructive` | 未測試 |
| `tools.speedometer_page.L664C25._ControlButton.onPressed` | tools | Speedometer | _ControlButton | 校準 | 點擊 | `onPressed` | 開啟 Dialog；關閉並回傳結果；載入／查詢資料 `closes` | 未測試 |
| `tools.speedometer_page.L674C25._ControlButton.onPressed` | tools | Speedometer | _ControlButton | 記錄 | 點擊 | `onPressed` | 開啟 SnackBar `destructive` | 未測試 |
| `tools.speedometer_page.L700C61.SnackBar.showSnackBar` | tools | Speedometer | SnackBar | 定位中… | 顯示提示 | `showSnackBar` | 顯示 SnackBar 提示訊息「定位中…」 | 未測試 |
| `tools.speedometer_page.L777C5.Dialog.showDialog` | tools | Speedometer | Dialog | 設置 | 彈出視窗 | `showDialog` | 開啟 Dialog「設置」；開啟 Dialog；關閉並回傳結果；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料；寫入偏好設定 `closes` | 未測試 |
| `tools.speedometer_page.L785C22.SingleChildScrollView.inherent` | tools | Speedometer | SingleChildScrollView | 速度單位 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `tools.speedometer_page.L792C28.DropdownButton.inherent` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `tools.speedometer_page.L792C28.DropdownButton.onChanged` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 選擇 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L816C28.DropdownButton.inherent` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `tools.speedometer_page.L816C28.DropdownButton.onChanged` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 選擇 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L841C28.Slider.onChangeEnd` | tools | Speedometer | Slider | (未命名 Slider) | 滑桿 | `onChangeEnd` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L841C28.Slider.onChanged` | tools | Speedometer | Slider | (未命名 Slider) | 滑桿 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `tools.speedometer_page.L861C28.DropdownButton.inherent` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `tools.speedometer_page.L861C28.DropdownButton.onChanged` | tools | Speedometer | DropdownButton | (未命名 DropdownButton) | 選擇 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L906C29.Switch.onChanged` | tools | Speedometer | Switch | (未命名 Switch) | 切換 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L925C29.Switch.onChanged` | tools | Speedometer | Switch | (未命名 Switch) | 切換 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L944C29.Switch.onChanged` | tools | Speedometer | Switch | (未命名 Switch) | 切換 | `onChanged` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L965C28.Slider.onChangeEnd` | tools | Speedometer | Slider | (未命名 Slider) | 滑桿 | `onChangeEnd` | 更新選取／切換狀態；載入／查詢資料；寫入偏好設定 | 未測試 |
| `tools.speedometer_page.L965C28.Slider.onChanged` | tools | Speedometer | Slider | (未命名 Slider) | 滑桿 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `tools.speedometer_page.L985C15.TextButton.onPressed` | tools | Speedometer | TextButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `tools.speedometer_page.L998C5.Dialog.showDialog` | tools | Speedometer | Dialog | 速度記錄 | 彈出視窗 | `showDialog` | 開啟 Dialog「速度記錄」；開啟 Dialog；關閉並回傳結果；更新選取／切換狀態；變更輸入框內容；載入／查詢資料；寫入偏好設定 `destructive,closes` | 未測試 |
| `tools.speedometer_page.L1023C17.ListView.inherent` | tools | Speedometer | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `tools.speedometer_page.L1087C11.TextButton.onPressed` | tools | Speedometer | TextButton | 清除記錄 | 點擊 | `onPressed` | 關閉並回傳結果；更新選取／切換狀態；變更輸入框內容；載入／查詢資料；寫入偏好設定 `destructive,closes` | 未測試 |
| `tools.speedometer_page.L1097C11.TextButton.onPressed` | tools | Speedometer | TextButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `tools.speedometer_page.L1126C5.Dialog.showDialog` | tools | Speedometer | Dialog | 速度計校準 | 彈出視窗 | `showDialog` | 開啟 Dialog「速度計校準」；開啟 Dialog；關閉並回傳結果；更新選取／切換狀態；載入／查詢資料 `closes` | 未測試 |
| `tools.speedometer_page.L1142C17.TextField.onChanged` | tools | Speedometer | TextField | 參考速度（{unit}） | 輸入 | `onChanged` | 待人工確認：{referenceSpeed = double.tryParse(value) ?? 0;} ⚠️ | 未測試 |
| `tools.speedometer_page.L1168C15.TextButton.onPressed` | tools | Speedometer | TextButton | 取消 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `tools.speedometer_page.L1173C15.TextButton.onPressed` | tools | Speedometer | TextButton | 校準 | 點擊 | `onPressed` | 關閉並回傳結果；更新選取／切換狀態 `closes` | 未測試 |
| `tools.speedometer_page.L1384C12.GestureDetector.onTap` | tools | _ControlButton | GestureDetector | (未命名 GestureDetector) | 點擊 | `onTap` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |

### traffic（43）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `traffic.traffic_page.L270C15.AppCustomBar.usage` | traffic | Traffic | AppCustomBar | 高速公路行車資訊 | 共用元件實例 | `(實例)` | 在 Traffic 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L276C20.IconButton.onPressed` | traffic | Traffic | IconButton | 更多選項 | 點擊 | `onPressed` | 開啟 BottomSheet；關閉並回傳結果；更新選取／切換狀態 `closes` | 未測試 |
| `traffic.traffic_page.L298C11.AppTabBar.usage` | traffic | Traffic | AppTabBar | (未命名 AppTabBar) | 共用元件實例 | `(實例)` | 在 Traffic 中使用 AppTabBar；其內部互動元件（見 lib/design_system/components/app_navigation.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L310C20.TabBarView.inherent` | traffic | Traffic | TabBarView | (未命名 TabBarView) | 左右滑動切頁 | `(內建)` | 左右滑動切換頁面 | 未測試 |
| `traffic.traffic_page.L315C23.FreewaySpeedTab.usage` | traffic | Traffic | FreewaySpeedTab | (未命名 FreewaySpeedTab) | 共用元件實例 | `(實例)` | 在 Traffic 中使用 FreewaySpeedTab；其內部互動元件（見 lib/features/traffic/data/widgets/freeway_tabs.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L316C23.FreewayEventMapTab.usage` | traffic | Traffic | FreewayEventMapTab | (未命名 FreewayEventMapTab) | 共用元件實例 | `(實例)` | 在 Traffic 中使用 FreewayEventMapTab；其內部互動元件（見 lib/features/traffic/data/widgets/freeway_tabs.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L317C23.FreewayCmsTab.usage` | traffic | Traffic | FreewayCmsTab | (未命名 FreewayCmsTab) | 共用元件實例 | `(實例)` | 在 Traffic 中使用 FreewayCmsTab；其內部互動元件（見 lib/features/traffic/data/widgets/freeway_tabs.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L328C12.RefreshIndicator.onRefresh` | traffic | Traffic | RefreshIndicator | 目前位置 | 下拉刷新 | `onRefresh` | 呼叫 TrafficProvider.freewayRoadEvents()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `traffic.traffic_page.L330C14.SingleChildScrollView.inherent` | traffic | Traffic | SingleChildScrollView | 目前位置 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `traffic.traffic_page.L372C28.AppErrorView.usage` | traffic | Traffic | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 Traffic 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L416C32.TextButton.onPressed` | traffic | Traffic | TextButton | 查看全部（{count}） | 點擊 | `onPressed` | 導航至 FreeWayInfoPage | 未測試 |
| `traffic.traffic_page.L420C55.FreeWayInfoPage.usage` | traffic | Traffic | FreeWayInfoPage | (未命名 FreeWayInfoPage) | 頁面內嵌（實例） | `(實例)` | 於 Traffic 內嵌 FreeWayInfoPage，其互動元件在此情境下皆可操作 | 未測試 |
| `traffic.traffic_page.L437C24.CupertinoButton.onPressed` | traffic | Traffic | CupertinoButton | 重新整理 | 點擊 | `onPressed` | 呼叫 TrafficProvider.freewayRoadEvents()；更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `traffic.traffic_page.L466C14.InkWell.onTap` | traffic | Traffic | InkWell | Icon(arrow_forward_ios_rounded) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `traffic.traffic_page.L557C31.FreeWayInfoPage.usage` | traffic | Traffic | FreeWayInfoPage | (未命名 FreeWayInfoPage) | 頁面內嵌（實例） | `(實例)` | 於 Traffic 內嵌 FreeWayInfoPage，其互動元件在此情境下皆可操作 | 未測試 |
| `traffic.traffic_page.L563C5.BottomSheet.showModalBottomSheet` | traffic | Traffic | BottomSheet | 高速公路道路事件資訊 | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet「高速公路道路事件資訊」；開啟 BottomSheet；關閉並回傳結果；更新選取／切換狀態 `closes` | 未測試 |
| `traffic.traffic_page.L578C16.SingleChildScrollView.inherent` | traffic | Traffic | SingleChildScrollView | 高速公路道路事件資訊 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `traffic.traffic_page.L596C15.ƒ_buildMenuOption.onTap` | traffic | Traffic | ƒ_buildMenuOption | 高速公路道路事件資訊 | 點擊 | `onTap` | 導航至 FreeWayInfoPage | 未測試 |
| `traffic.traffic_page.L655C15.AppCustomBar.usage` | traffic | FreeWayInfoPage | AppCustomBar | 高速公路道路事件資訊 | 共用元件實例 | `(實例)` | 在 FreeWayInfoPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L666C20.AppErrorView.usage` | traffic | FreeWayInfoPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 FreeWayInfoPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.traffic_page.L672C18.ListView.inherent` | traffic | FreeWayInfoPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `traffic.freeway_tabs.L97C24.DropdownButtonFormField.inherent` | traffic | FreewayRoadFilter | DropdownButtonFormField | 道路 | 開啟選單 | `(內建)` | 點擊開啟選單並可選擇項目 | 未測試 |
| `traffic.freeway_tabs.L97C24.DropdownButtonFormField.onChanged` | traffic | FreewayRoadFilter | DropdownButtonFormField | 道路 | 選擇 | `onChanged` | 待人工確認：{if (r != null) onRoad(r);} ⚠️ | 未測試 |
| `traffic.freeway_tabs.L125C13.AppChoiceChipBar.onSelected` | traffic | FreewayRoadFilter | AppChoiceChipBar | (未命名 AppChoiceChipBar) | 切換 | `onSelected` | 委派：執行使用端傳入的 `onDirection`（行為見各使用位置的「實例」項目） | 未測試 |
| `traffic.freeway_tabs.L199C18.AppErrorView.usage` | traffic | FreewaySpeedTab | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 FreewaySpeedTab 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.freeway_tabs.L215C16.RefreshIndicator.onRefresh` | traffic | FreewaySpeedTab | RefreshIndicator | 依車速分級：70 以上順暢、40–69 車多、未滿 40 壅塞 | 下拉刷新 | `onRefresh` | 呼叫 TrafficProvider.sectionSpeeds()；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `traffic.freeway_tabs.L217C18.ListView.inherent` | traffic | FreewaySpeedTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `traffic.freeway_tabs.L221C15.FreewayRoadFilter.usage` | traffic | FreewaySpeedTab | FreewayRoadFilter | (未命名 FreewayRoadFilter) | 共用元件實例 | `(實例)` | 在 FreewaySpeedTab 中使用 FreewayRoadFilter；其內部互動元件（見 lib/features/traffic/data/widgets/freeway_tabs.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.freeway_tabs.L249C17.AppEmptyState.usage` | traffic | FreewaySpeedTab | AppEmptyState | Icon(add_road_rounded) | 共用元件實例 | `(實例)` | 在 FreewaySpeedTab 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.freeway_tabs.L254C39._SpeedRow.usage` | traffic | FreewaySpeedTab | _SpeedRow | (未命名 _SpeedRow) | 共用元件實例 | `(實例)` | 在 FreewaySpeedTab 中使用 _SpeedRow；其內部互動元件（見 lib/features/traffic/data/widgets/freeway_tabs.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.freeway_tabs.L277C12.AppListTile.usage` | traffic | _SpeedRow | AppListTile | {start} → {end} | 共用元件實例 | `(實例)` | 在 _SpeedRow 中使用 AppListTile；其內部互動元件（見 lib/design_system/components/app_list_tile.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.freeway_tabs.L348C27.SingleChildScrollView.inherent` | traffic | FreewayEventMapTab | SingleChildScrollView | 影響：{impact} | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `traffic.freeway_tabs.L389C18.AppErrorView.usage` | traffic | FreewayEventMapTab | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 FreewayEventMapTab 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.freeway_tabs.L403C13.Marker.onTap` | traffic | FreewayEventMapTab | Marker | (未命名 Marker) | 點擊地圖 Marker | `onTap` | 待人工確認：=> _showEvent(e) ⚠️ | 未測試 |
| `traffic.freeway_tabs.L415C15.AppChoiceChipBar.onSelected` | traffic | FreewayEventMapTab | AppChoiceChipBar | (未命名 AppChoiceChipBar) | 切換 | `onSelected` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `traffic.freeway_tabs.L500C18.AppErrorView.usage` | traffic | FreewayCmsTab | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 FreewayCmsTab 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.freeway_tabs.L521C16.RefreshIndicator.onRefresh` | traffic | FreewayCmsTab | RefreshIndicator | 離我最近 | 下拉刷新 | `onRefresh` | 呼叫 TrafficProvider.cmsMessages()；更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `traffic.freeway_tabs.L523C18.ListView.inherent` | traffic | FreewayCmsTab | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `traffic.freeway_tabs.L528C17.FreewayRoadFilter.usage` | traffic | FreewayCmsTab | FreewayRoadFilter | (未命名 FreewayRoadFilter) | 共用元件實例 | `(實例)` | 在 FreewayCmsTab 中使用 FreewayRoadFilter；其內部互動元件（見 lib/features/traffic/data/widgets/freeway_tabs.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.freeway_tabs.L544C26.FilterChip.onSelected` | traffic | FreewayCmsTab | FilterChip | 離我最近 | 切換 | `onSelected` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `traffic.freeway_tabs.L565C17.AppEmptyState.usage` | traffic | FreewayCmsTab | AppEmptyState | Icon(signpost_outlined) | 共用元件實例 | `(實例)` | 在 FreewayCmsTab 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.freeway_tabs.L570C19._CmsCard.usage` | traffic | FreewayCmsTab | _CmsCard | (未命名 _CmsCard) | 共用元件實例 | `(實例)` | 在 FreewayCmsTab 中使用 _CmsCard；其內部互動元件（見 lib/features/traffic/data/widgets/freeway_tabs.dart）在此頁面情境可正常運作 | 未測試 |
| `traffic.freeway_tabs.L603C14.AppCard.usage` | traffic | _CmsCard | AppCard | (未命名 AppCard) | 共用元件實例 | `(實例)` | 在 _CmsCard 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |

### transit_alerts（16）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `transit_alerts.transit_alert_center.L123C26.InkWell.onTap` | transit_alerts | TransitAlertCenter | InkWell | 重新整理公告 | 點擊 | `onTap` | 呼叫 provider.load()；載入／查詢資料 | 未測試 |
| `transit_alerts.transit_alert_center.L128C28.Tooltip.inherent` | transit_alerts | TransitAlertCenter | Tooltip | Icon(refresh_rounded) | 長按提示 | `(內建)` | 長按顯示提示文字 | 未測試 |
| `transit_alerts.transit_alert_center.L149C26.InkWell.onTap` | transit_alerts | TransitAlertCenter | InkWell | 查看全部 | 點擊 | `onTap` | 開啟 BottomSheet | 未測試 |
| `transit_alerts.transit_alert_center.L182C20.ListView.inherent` | transit_alerts | TransitAlertCenter | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `transit_alerts.transit_alert_center.L203C41._AlertCard.usage` | transit_alerts | TransitAlertCenter | _AlertCard | (未命名 _AlertCard) | 共用元件實例 | `(實例)` | 在 TransitAlertCenter 中使用 _AlertCard；其內部互動元件（見 lib/features/transit_alerts/data/widgets/transit_alert_center.dart）在此頁面情境可正常運作 | 未測試 |
| `transit_alerts.transit_alert_center.L271C16.InkWell.onTap` | transit_alerts | TransitAlertCenter | InkWell | (未命名 InkWell) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `transit_alerts.transit_alert_center.L393C5.BottomSheet.showModalBottomSheet` | transit_alerts | TransitAlertCenter | BottomSheet | (showModalBottomSheet) | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet；開啟 Dialog；開啟 BottomSheet；關閉並回傳結果；開啟外部連結 `external,closes` | 未測試 |
| `transit_alerts.transit_alert_center.L467C24.ListView.inherent` | transit_alerts | TransitAlertCenter | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `transit_alerts.transit_alert_center.L471C23._AlertCard.onTap` | transit_alerts | TransitAlertCenter | _AlertCard | (未命名 _AlertCard) | 點擊 | `onTap` | 開啟 Dialog；關閉並回傳結果；開啟外部連結 `external,closes` | 未測試 |
| `transit_alerts.transit_alert_center.L493C3.Dialog.showDialog` | transit_alerts | (top-level) | Dialog | (showDialog) | 彈出視窗 | `showDialog` | 開啟 Dialog；開啟 Dialog；關閉並回傳結果；開啟外部連結 `external,closes` | 未測試 |
| `transit_alerts.transit_alert_center.L501C16.SingleChildScrollView.inherent` | transit_alerts | (top-level) | SingleChildScrollView | 影響範圍 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `transit_alerts.transit_alert_center.L553C28.InkWell.onTap` | transit_alerts | (top-level) | InkWell | Icon(close_rounded) | 點擊 | `onTap` | 關閉並回傳結果 `closes` | 未測試 |
| `transit_alerts.transit_alert_center.L630C30.OutlinedButton.onPressed` | transit_alerts | (top-level) | OutlinedButton | 查看原始公告 | 點擊 | `onPressed` | 開啟外部連結 `external` | 未測試 |
| `transit_alerts.transit_alert_center.L663C28._PrimaryButton.onPressed` | transit_alerts | (top-level) | _PrimaryButton | 關閉 | 點擊 | `onPressed` | 關閉並回傳結果 `closes` | 未測試 |
| `transit_alerts.transit_alert_center.L762C16.InkWell.onTap` | transit_alerts | _AlertCard | InkWell | 最後更新 | 點擊 | `onTap` | 開啟 Dialog；關閉並回傳結果；開啟外部連結 `external,closes` | 未測試 |
| `transit_alerts.transit_alert_center.L933C16.InkWell.onTap` | transit_alerts | _PrimaryButton | InkWell | {label} | 點擊 | `onTap` | 委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目） | 未測試 |

### weather（5）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `weather.weather_card.L315C16.SingleChildScrollView.inherent` | weather | WeatherAlertCard | SingleChildScrollView | 目前無詳細說明。 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `weather.weather_card.L410C12.AppCard.usage` | weather | WeatherAlertCard | AppCard | 重試 | 共用元件實例 | `(實例)` | 在 WeatherAlertCard 中使用 AppCard；其內部互動元件（見 lib/design_system/components/app_components.dart）在此頁面情境可正常運作 | 未測試 |
| `weather.weather_card.L425C11.TextButton.onPressed` | weather | WeatherAlertCard | TextButton | 重試 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `weather.weather_card.L455C16.InkWell.onTap` | weather | WeatherAlertCard | InkWell | 點擊查看完整警報資訊 | 點擊 | `onTap` | 待人工確認：=> _showAlertDetails(context, alert) ⚠️ | 未測試 |
| `weather.weather_card.L550C16.InkWell.onTap` | weather | WeatherAlertCard | InkWell | 最低溫 | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |

### youbike（40）

| Widget ID | Feature | Page | Widget Type | Widget Name | Interaction | Callback | Expected Behavior | Test Status |
|---|---|---|---|---|---|---|---|---|
| `youbike.cycling_routes_page.L77C15.AppCustomBar.usage` | youbike | CyclingRoutesPage | AppCustomBar | ${l10n.cyclingTitle} · $_cityName | 共用元件實例 | `(實例)` | 在 CyclingRoutesPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.cycling_routes_page.L81C11.IconButton.onPressed` | youbike | CyclingRoutesPage | IconButton | 重新整理 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `youbike.cycling_routes_page.L95C20.AppErrorView.usage` | youbike | CyclingRoutesPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 CyclingRoutesPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.cycling_routes_page.L99C20.AppEmptyState.usage` | youbike | CyclingRoutesPage | AppEmptyState | Icon(directions_bike_rounded) | 共用元件實例 | `(實例)` | 在 CyclingRoutesPage 中使用 AppEmptyState；其內部互動元件（見 lib/core/widgets/app_loading.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.cycling_routes_page.L138C18.ƒmap.onMapCreated` | youbike | CyclingRoutesPage | ƒmap | (未命名 ƒmap) | 地圖載入 | `onMapCreated` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `youbike.cycling_routes_page.L163C17.AppButton.onPressed` | youbike | CyclingRoutesPage | AppButton | 顯示全部 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `youbike.cycling_routes_page.L172C18.ListView.inherent` | youbike | CyclingRoutesPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `youbike.cycling_routes_page.L188C24.AppCard.onTap` | youbike | CyclingRoutesPage | AppCard | (未命名 AppCard) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖 | 未測試 |
| `youbike.youbike_station_page.L101C15.AppCustomBar.usage` | youbike | YouBikeStationPage | AppCustomBar | (未命名 AppCustomBar) | 共用元件實例 | `(實例)` | 在 YouBikeStationPage 中使用 AppCustomBar；其內部互動元件（見 lib/design_system/components/app_custom_bar.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.youbike_station_page.L104C11.ƒappBarActionButton.onPressed` | youbike | YouBikeStationPage | ƒappBarActionButton | 重新整理 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料 | 未測試 |
| `youbike.youbike_station_page.L112C13.ListView.inherent` | youbike | YouBikeStationPage | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `youbike.youbike_station_page.L119C22.AppMapView.inherent` | youbike | YouBikeStationPage | AppMapView | (未命名 AppMapView) | 地圖縮放／拖曳 | `(內建)` | 地圖可縮放、拖曳，Marker 可點擊 | 未測試 |
| `youbike.youbike_station_page.L133C11.AppYouBikeStationCard.usage` | youbike | YouBikeStationPage | AppYouBikeStationCard | (未命名 AppYouBikeStationCard) | 共用元件實例 | `(實例)` | 在 YouBikeStationPage 中使用 AppYouBikeStationCard；其內部互動元件（見 lib/design_system/components/app_transit_cards.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.youbike_station_page.L143C13.AppErrorView.usage` | youbike | YouBikeStationPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 YouBikeStationPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.youbike_station_page.L150C11.AppButton.onPressed` | youbike | YouBikeStationPage | AppButton | 步行導航到這裡 | 點擊 | `onPressed` | 待人工確認：=> unawaited(openExternalLink(context, Uri.https('www.google.com', '/maps/dir/',… ⚠️ | 未測試 |
| `youbike.youbike_station_page.L171C24.AppErrorView.usage` | youbike | YouBikeStationPage | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 YouBikeStationPage 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.youbike_station_page.L190C21._BusStationTile.usage` | youbike | YouBikeStationPage | _BusStationTile | (未命名 _BusStationTile) | 共用元件實例 | `(實例)` | 在 YouBikeStationPage 中使用 _BusStationTile；其內部互動元件（見 lib/features/youbike/data/pages/youbike_station_page.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.youbike_station_page.L224C12.AppListTile.onTap` | youbike | _BusStationTile | AppListTile | {name} | 點擊 | `onTap` | 導航至 BusStopInfo | 未測試 |
| `youbike.youbike_station_page.L240C23.BusStopInfo.usage` | youbike | _BusStationTile | BusStopInfo | {station.stationNameZh} | 頁面內嵌（實例） | `(實例)` | 於 _BusStationTile 內嵌 BusStopInfo，其互動元件在此情境下皆可操作 | 未測試 |
| `youbike.bike_default_content.L93C12.SingleChildScrollView.inherent` | youbike | BikeDefaultContent | SingleChildScrollView | 自行車道地圖 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `youbike.bike_default_content.L128C17.ActionChip.onPressed` | youbike | BikeDefaultContent | ActionChip | 自行車道地圖 | 點擊 | `onPressed` | 導航至 CyclingRoutesPage | 未測試 |
| `youbike.bike_default_content.L136C39.CyclingRoutesPage.usage` | youbike | BikeDefaultContent | CyclingRoutesPage | (未命名 CyclingRoutesPage) | 頁面內嵌（實例） | `(實例)` | 於 BikeDefaultContent 內嵌 CyclingRoutesPage，其互動元件在此情境下皆可操作 | 未測試 |
| `youbike.bike_default_content.L196C14.InkWell.onTap` | youbike | BikeDefaultContent | InkWell | Icon(close_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 | 未測試 |
| `youbike.bike_default_content.L234C15.GestureDetector.onTap` | youbike | BikeDefaultContent | GestureDetector | Icon(close_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 `destructive` | 未測試 |
| `youbike.bike_default_content.L280C26.TextField.onChanged` | youbike | BikeDefaultContent | TextField | 搜尋站點... | 輸入 | `onChanged` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `youbike.bike_default_content.L304C38.InkWell.onTap` | youbike | BikeDefaultContent | InkWell | Icon(clear_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；變更輸入框內容 `destructive` | 未測試 |
| `youbike.bike_default_content.L369C44.SingleChildScrollView.inherent` | youbike | BikeDefaultContent | SingleChildScrollView | 找不到符合「{query}」的站點 | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `youbike.bike_default_content.L407C12.ListView.inherent` | youbike | BikeDefaultContent | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `youbike.bike_default_content.L416C18.InkWell.onTap` | youbike | BikeDefaultContent | InkWell | Icon(electric_bike_rounded) | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態 `destructive` | 未測試 |
| `youbike.bike_prediction_card.L231C14.ListView.inherent` | youbike | BikePredictionCard | ListView | (未命名 ListView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `youbike.bike_prediction_card.L242C18.GestureDetector.onTap` | youbike | BikePredictionCard | GestureDetector | {t} | 點擊 | `onTap` | 更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖；載入／查詢資料 | 未測試 |
| `youbike.bike_prediction_card.L542C13.TextButton.onPressed` | youbike | BikePredictionCard | TextButton | 重試 | 點擊 | `onPressed` | 更新頁面狀態（setState）；更新選取／切換狀態 | 未測試 |
| `youbike.nearby_bike_transfers.L72C22.AppErrorView.usage` | youbike | NearbyBikeTransfers | AppErrorView | (未命名 AppErrorView) | 共用元件實例 | `(實例)` | 在 NearbyBikeTransfers 中使用 AppErrorView；其內部互動元件（見 lib/core/widgets/app_error_view.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.nearby_bike_transfers.L98C19.NearbyBikeCard.usage` | youbike | NearbyBikeTransfers | NearbyBikeCard | (未命名 NearbyBikeCard) | 共用元件實例 | `(實例)` | 在 NearbyBikeTransfers 中使用 NearbyBikeCard；其內部互動元件（見 lib/features/youbike/data/widgets/nearby_bike_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.nearby_bike_transfers.L123C12.AppYouBikeStationCard.onTap` | youbike | NearbyBikeCard | AppYouBikeStationCard | (未命名 AppYouBikeStationCard) | 點擊 | `onTap` | 導航至 YouBikeStationPage | 未測試 |
| `youbike.nearby_bike_transfers.L135C27.YouBikeStationPage.usage` | youbike | NearbyBikeCard | YouBikeStationPage | (未命名 YouBikeStationPage) | 頁面內嵌（實例） | `(實例)` | 於 NearbyBikeCard 內嵌 YouBikeStationPage，其互動元件在此情境下皆可操作 | 未測試 |
| `youbike.nearby_bike_transfers.L184C5.BottomSheet.showModalBottomSheet` | youbike | NearbyBikeTransferBar | BottomSheet | (showModalBottomSheet) | 彈出視窗 | `showModalBottomSheet` | 開啟 BottomSheet；開啟 BottomSheet | 未測試 |
| `youbike.nearby_bike_transfers.L189C16.SingleChildScrollView.inherent` | youbike | NearbyBikeTransferBar | SingleChildScrollView | (未命名 SingleChildScrollView) | 捲動 | `(內建)` | 可上下（或左右）捲動，捲動中不崩潰 | 未測試 |
| `youbike.nearby_bike_transfers.L192C18.NearbyBikeTransfers.usage` | youbike | NearbyBikeTransferBar | NearbyBikeTransfers | (未命名 NearbyBikeTransfers) | 共用元件實例 | `(實例)` | 在 NearbyBikeTransferBar 中使用 NearbyBikeTransfers；其內部互動元件（見 lib/features/youbike/data/widgets/nearby_bike_transfers.dart）在此頁面情境可正常運作 | 未測試 |
| `youbike.nearby_bike_transfers.L232C18.AppCard.onTap` | youbike | NearbyBikeTransferBar | AppCard | 附近轉乘 | 點擊 | `onTap` | 開啟 BottomSheet | 未測試 |

## 圖例

- ⚠️：無法從原始碼確認行為，需人工確認。
- `destructive`／`external`／`exit`／`permission`／`camera`：風險標記；爬蟲把這類操作排在同頁最後，外部動作（網址、分享、相機）以 mock 攔截。
- 「共用元件實例」：專案自訂元件在某頁面中的使用位置；其內部互動元件被操作時，所有外層實例會一併記為已測試。

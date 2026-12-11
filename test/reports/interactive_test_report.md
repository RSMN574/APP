# 台灣通全 App 互動元件自動化測試報告

- 產生時間：2026-12-10T19:20:26.093031
- 測試套件：host
- 執行動作數：670；探索頁面／彈出視窗：44

## 1. 覆蓋率總覽

| 指標 | 數值 |
|---|---|
| 互動元件項目 | 1113 |
| 已被自動化操作 | 472（42.4%） |
| ✅ 通過 | 316 |
| ✅ 通過（間接） | 138 |
| ⚠️ 通過（有警告） | 11 |
| ❌ 失敗 | 7 |
| ⏭️ 略過 | 0 |
| ⬜ 未覆蓋 | 641 |

> 「間接」：此項目本身不是點擊目標，而是其內部元件被操作（共用元件實例、builder 函式呼叫端、地圖 Marker、同檔 SnackBar／Toast）。

### 依 Feature

| Feature | 總數 | 通過 | 間接 | 警告 | 失敗 | 未覆蓋 | 覆蓋率 |
|---|---|---|---|---|---|---|---|
| airport | 20 | 12 | 3 | 0 | 0 | 5 | 75% |
| app | 21 | 6 | 4 | 0 | 4 | 7 | 67% |
| auth | 50 | 11 | 13 | 2 | 0 | 24 | 52% |
| bus | 186 | 44 | 25 | 3 | 1 | 113 | 39% |
| diagnostics | 18 | 4 | 0 | 0 | 0 | 14 | 22% |
| ev_charging | 23 | 6 | 2 | 0 | 0 | 15 | 35% |
| footprint | 35 | 7 | 9 | 0 | 0 | 19 | 46% |
| home | 30 | 8 | 8 | 1 | 0 | 13 | 57% |
| metro | 87 | 16 | 10 | 0 | 0 | 61 | 30% |
| mileage | 41 | 17 | 6 | 0 | 0 | 18 | 56% |
| nearby_stations | 61 | 11 | 8 | 0 | 1 | 41 | 33% |
| notification | 6 | 1 | 0 | 0 | 0 | 5 | 17% |
| parking | 23 | 7 | 1 | 0 | 0 | 15 | 35% |
| profile | 11 | 4 | 6 | 1 | 0 | 0 | 100% |
| railway | 161 | 46 | 14 | 1 | 0 | 100 | 38% |
| settings | 29 | 17 | 6 | 0 | 0 | 6 | 79% |
| shared:core | 30 | 13 | 5 | 0 | 0 | 12 | 60% |
| shared:design_system | 165 | 32 | 4 | 0 | 0 | 129 | 22% |
| startup | 11 | 1 | 0 | 0 | 1 | 9 | 18% |
| taxi | 6 | 3 | 1 | 0 | 0 | 2 | 67% |
| tools | 33 | 30 | 2 | 0 | 0 | 1 | 97% |
| traffic | 16 | 8 | 3 | 1 | 0 | 4 | 75% |
| transit_alerts | 16 | 5 | 0 | 0 | 0 | 11 | 31% |
| weather | 5 | 1 | 1 | 0 | 0 | 3 | 40% |
| youbike | 29 | 6 | 7 | 2 | 0 | 14 | 52% |

## 2. 失敗（崩潰／例外）

- `bus.route_planning_page.L700C28.ListTile.onTap`（RoutePlanner，(未命名 ListTile)）：點擊 → 例外：FormatException: Invalid radix-10 number (at character 1)
- `nearby_stations.nearby_stations_page.L550C26.GestureDetector.onVerticalDragUpdate`（NearbyStationsPage，(未命名 GestureDetector)）：上下捲動 → 例外：ScrollController attached to multiple scroll views.
- `startup.startup_gate.L29C14._StartupContent.usage`（StartupGate，(未命名 _StartupContent)）：內部元件：點擊 → null
- `app.main.L580C20.FootprintUnlockListener.usage`（NavigationBarApp，(未命名 FootprintUnlockListener)）：內部元件：點擊 → null
- `app.main.L638C23.StartupGate.usage`（NavigationBarApp，(未命名 StartupGate)）：內部元件：點擊 → null
- `app.main.L638C41.TaiwanPass.usage`（NavigationBarApp，(未命名 TaiwanPass)）：內部元件：點擊 → null
- `app.main.L722C22.NearbyStationsPage.usage`（TaiwanPass，(未命名 NearbyStationsPage)）：內部元件：點擊 → 操作例外：無法操作：元件被遮住或不在可點擊範圍 #0      Crawler._tap (file:///C:/untitled/test/interaction/support/crawler.dart:1026:20) <asynchronous suspension> #1      Crawler._perform (file:///C:/untitled/test/interaction/support/crawler.dart:1010:5) <asynchronous suspension>

## 3. 警告

- `auth.login_page.L147C13.TextButton.onPressed`（LoginPage）：返回失敗 ✗
- `auth.register_page.L139C11.TextButton.onPressed`（RegisterPage）：返回失敗 ✗
- `bus.bus_time_page.L845C40.PopupMenuButton.inherent`（BusTime）：選項數量=5；選擇第一項「公車資訊」；預期導航至 BusDetailPage/BusSchedulePage，實際：Popup:Column
- `bus.bus_time_page.L845C40.PopupMenuButton.onSelected`（BusTime）：選項數量=5；選擇第一項「公車資訊」；預期導航至 BusDetailPage/BusSchedulePage，實際：Popup:Column
- `bus.bus_time_page.L1580C14.InkWell.onTap`（BusTime）：返回失敗 ✗
- `home.transport_grid.L209C14.InkWell.onTap`（TransportGrid）：預期導航至 Bus/route:route，實際：Page:Plane
- `profile.info_pages.L60C30.InkWell.onTap`（InfoPages）：預期導航至 route:user，實際：Page:LoginPage
- `railway.train_page.L355C34.InkWell.onTap`（TripNumberSearchPage）：預期導航至 TrainSchedulePage，實際：未導航
- `traffic.traffic_page.L367C14.InkWell.onTap`（Traffic）：返回失敗 ✗
- `youbike.youbike_station_page.L224C12.AppListTile.onTap`（_BusStationTile）：預期導航至 BusStopInfo，實際：未導航
- `youbike.bike_default_content.L240C26.TextField.onChanged`（BikeDefaultContent）：超長輸入 例外：A RenderFlex overflowed by 446 pixels on the bottom.；錯誤格式輸入 例外：A RenderFlex overflowed by 446 pixels on the bottom.；正常輸入✓ 空白輸入✓ 中文輸入✓ 英文輸入✓ 數字輸入✓ 特殊字元✓ 超長輸入✗ 錯誤格式輸入✗ 清除輸入✓ 鍵盤送出✓；版面溢位：A RenderFlex overflowed by 446 pixels on the bottom.；例外：A RenderFlex overflowed by 446 pixels on the bottom.

## 4. 其他發現

### 未處理的非同步例外（16）

- [offline_home] BackendException(AppErrorCategory.network, status=null) ⏎ #0      BackendClient._send (package:com.rsmn574.app/core/network/backend_client.dart:140:7) ⏎ <asynchronous suspension>
- [server_error_bus] BackendException(AppErrorCategory.server, status=500) ⏎ #0      BackendClient._decode (package:com.rsmn574.app/core/network/backend_client.dart:153:7) ⏎ #1      BackendClient.getJson (package:com.rsmn574.app/core/network/backend_client.dart:101:18)

### 點擊後無可觀察變化（32）

畫面文字、路由、網路、外部動作、偏好設定都沒有變化。可能是空回呼、只收鍵盤、或需特定資料才生效；建議人工確認。

- `core.tab.L70C14.GestureDetector.onTap`（TabWidget，(未命名 GestureDetector)）預期：更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖
- `design_system.app_buttons.L139C40.IconButton.onPressed`（AppIconButton，{iconWidget}）預期：委派：執行使用端傳入的 `onPressed`（行為見各使用位置的「實例」項目）
- `design_system.app_components.L63C18.InkWell.onTap`（AppCard，{child}）預期：委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目）
- `design_system.app_data_display.L365C16.InkWell.onTap`（AppInfoCard，(未命名 InkWell)）預期：委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目）
- `design_system.app_navigation.L286C13.GestureDetector.onTap`（AppPageIndicator，(未命名 GestureDetector)）預期：待人工確認：=> onSelected!(i)
- `design_system.app_segmented_control.L128C16.InkWell.onTap`（_SegmentTile，(未命名 InkWell)）預期：委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目）
- `design_system.app_transit_cards.L772C12.AppCard.onTap`（AppYouBikeStationCard，可借 {bikes}，可還 {docks}）預期：委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目）
- `airport.airport_page.L483C14.GestureDetector.onTap`（Plane，(未命名 GestureDetector)）預期：更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖
- `airport.airport_page.L1282C26.InkWell.onTap`（Plane，查詢）預期：載入／查詢資料
- `airport.airport_page.L1631C11.IconButton.onPressed`（FlightDashboard，Icon(chevron_left)）預期：更新頁面狀態（setState）；更新選取／切換狀態
- `airport.airport_page.L1652C11.IconButton.onPressed`（FlightDashboard，Icon(chevron_right)）預期：更新頁面狀態（setState）；更新選取／切換狀態
- `auth.forgot_password_page.L103C13.AuthSubmitButton.onPressed`（ForgotPasswordPage，寄送重設連結）預期：呼叫 AuthProvider.sendPasswordResetEmail()；更新選取／切換狀態
- `auth.auth_password_field.L42C21.IconButton.onPressed`（AuthPasswordField，顯示密碼）預期：更新頁面狀態（setState）；更新選取／切換狀態
- `bus.bus_page.L676C13.GestureDetector.onTap`（Bus，(未命名 GestureDetector)）預期：收起鍵盤
- `bus.bus_schedule_page.L84C13.IconButton.onPressed`（_BusScheduleView，重新整理班表）預期：呼叫 provider.load()；載入／查詢資料
- `bus.bus_time_page.L1223C14.InkWell.onTap`（BusTime，(未命名 InkWell)）預期：委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目）
- `diagnostics.diagnostics_page.L99C11.FilledButton.onPressed`（DiagnosticsPage，測試用 Crash（原生閃退））預期：開啟 Dialog；關閉並回傳結果
- `metro.metro_page.L103C13.GestureDetector.onTap`（Metro，(未命名 GestureDetector)）預期：收起鍵盤
- `metro.metro_geo_map.L304C19.IconButton.onPressed`（MetroGeoMap，Icon(add)）預期：捲動／移動畫面或地圖
- `metro.metro_geo_map.L309C19.IconButton.onPressed`（MetroGeoMap，Icon(remove)）預期：捲動／移動畫面或地圖
- `metro.metro_geo_map.L314C19.IconButton.onPressed`（MetroGeoMap，Icon(center_focus_strong)）預期：捲動／移動畫面或地圖
- `metro.metro_tab_bar.L39C26._TabButton.onTap`（MetroTabBar，(未命名 _TabButton)）預期：捲動／移動畫面或地圖
- `metro.metro_tab_bar.L69C16.InkWell.onTap`（_TabButton，(未命名 InkWell)）預期：委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目）
- `mileage.mileage_history_page.L104C11.AppIconButton.onPressed`（MileageHistoryPage，清除查詢結果）預期：呼叫 vm.clearMatching()
- `nearby_stations.nearby_stations_page.L1825C28.GestureDetector.onTap`（BusStopList，{label}）預期：切換分頁；捲動／移動畫面或地圖
- `railway.commute_page.L893C18.AppTabBar.onTap`（Commute，(未命名 AppTabBar)）預期：捲動／移動畫面或地圖
- `tools.speedometer_page.L672C25._ControlButton.onPressed`（Speedometer，記錄）預期：開啟 SnackBar
- `tools.speedometer_page.L1171C15.TextButton.onPressed`（Speedometer，校準）預期：關閉並回傳結果；更新選取／切換狀態
- `transit_alerts.transit_alert_center.L149C26.InkWell.onTap`（TransitAlertCenter，查看全部）預期：開啟 BottomSheet
- `transit_alerts.transit_alert_center.L271C16.InkWell.onTap`（TransitAlertCenter，(未命名 InkWell)）預期：更新頁面狀態（setState）；更新選取／切換狀態
- `weather.weather_card.L425C11.TextButton.onPressed`（WeatherAlertCard，重試）預期：更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料
- `app.main.L946C13.GestureDetector.onTap`（TaiwanPass，(未命名 GestureDetector)）預期：收起鍵盤

## 5. 未覆蓋項目（641）

### 頁面已到達但元件未顯示（條件式渲染、需資料或在未展開的區塊）（453）

- **shared:core / AppErrorView**（1）：`core.app_error_view.L47C11.FilledButton.onPressed`
- **shared:core / AppLoadingError**（1）：`core.app_loading.L284C13.FilledButton.onPressed`
- **shared:core / AppMapView**（1）：`core.app_map_view.L244C22.AppErrorView.usage`
- **shared:core / TabWidget**（1）：`core.tab.L46C18.ListView.inherent`
- **shared:design_system / AppBanner**（2）：`design_system.app_banner.L90C32.TextButton.onPressed`、`design_system.app_banner.L106C15.IconButton.onPressed`
- **shared:design_system / AppButton**（8）：`design_system.app_buttons.L84C13.FilledButton.onPressed`、`design_system.app_buttons.L85C13.FilledButton.onPressed`、`design_system.app_buttons.L88C13.FilledButton.onPressed`、`design_system.app_buttons.L89C13.FilledButton.onPressed`、`design_system.app_buttons.L92C13.OutlinedButton.onPressed`、`design_system.app_buttons.L93C13.OutlinedButton.onPressed`、`design_system.app_buttons.L96C13.TextButton.onPressed`、`design_system.app_buttons.L97C13.TextButton.onPressed`
- **shared:design_system / AppIconButton**（3）：`design_system.app_buttons.L147C38.IconButton.onPressed`、`design_system.app_buttons.L154C37.IconButton.onPressed`、`design_system.app_buttons.L161C40.IconButton.onPressed`
- **shared:design_system / AppIconContainer**（1）：`design_system.app_components.L139C32.Tooltip.inherent`
- **shared:design_system / AppCustomBar**（1）：`design_system.app_custom_bar.L68C17.AppBarBackButton.usage`
- **shared:design_system / AppBarBackButton**（1）：`design_system.app_custom_bar.L205C21.AppBarBackButton.usage`
- **shared:design_system / AppTextField**（4）：`design_system.app_form_controls.L81C20.IconButton.onPressed`、`design_system.app_form_controls.L91C20.IconButton.onPressed`、`design_system.app_form_controls.L102C16.TextField.onChanged`、`design_system.app_form_controls.L102C16.TextField.onSubmitted`
- **shared:design_system / _SegmentTile**（1）：`design_system.app_segmented_control.L98C16.InkWell.onTap`
- **shared:design_system / AppExpansionTile**（2）：`design_system.app_utility_components.L355C12.ExpansionTile.onExpansionChanged`、`design_system.app_utility_components.L385C17.AppIconContainer.usage`
- **shared:design_system / AppGroupedList**（1）：`design_system.app_utility_components.L663C12.ListView.inherent`
- **airport / Plane**（2）：`airport.airport_page.L1100C14.InkWell.onTap`、`airport.airport_page.L1366C20.FlightInfoCard.usage`
- **airport / FlightDashboard**（1）：`airport.airport_page.L1588C18.ListView.inherent`
- **airport / FlightInfoCard**（2）：`airport.airport_page.L2186C12.AppCard.onTap`、`airport.airport_page.L2281C28.SingleChildScrollView.inherent`
- **auth / ForgotPasswordPage**（1）：`auth.forgot_password_page.L62C15.AuthErrorBanner.usage`
- **auth / LoginPage**（1）：`auth.login_page.L70C17.AuthErrorBanner.usage`
- **auth / ProfilePage**（12）：`auth.profile_page.L146C13.TextField.inherent`、`auth.profile_page.L201C17.AppCustomBar.usage`、`auth.profile_page.L239C15.AppCustomBar.usage`、`auth.profile_page.L242C13.ListView.inherent`、`auth.profile_page.L304C13.AuthErrorBanner.usage`、`auth.profile_page.L321C20.TextField.inherent`、`auth.profile_page.L321C20.TextField.onSubmitted`、`auth.profile_page.L335C29.IconButton.onPressed`…
- **auth / _PrimaryButton**（1）：`auth.profile_page.L692C16.InkWell.onTap`
- **auth / RegisterPage**（3）：`auth.register_page.L91C17.AuthErrorBanner.usage`、`auth.register_page.L119C15.AuthSubmitButton.onPressed`、`auth.register_page.L144C47.LoginPage.usage`
- **auth / AuthAccountSection**（3）：`auth.auth_account_section.L76C13.AuthErrorBanner.usage`、`auth.auth_account_section.L88C13.OutlinedButton.onPressed`、`auth.auth_account_section.L95C13.OutlinedButton.onPressed`
- **auth / AuthErrorBanner**（1）：`auth.auth_error_banner.L36C12.AppBanner.usage`
- **auth / AuthFormLayout**（1）：`auth.auth_form_layout.L23C15.AppCustomBar.usage`
- **bus / BusDetailPage**（2）：`bus.bus_history_page.L100C15.AppCustomBar.usage`、`bus.bus_history_page.L142C23.ListView.inherent`
- **bus / Bus**（21）：`bus.bus_page.L354C19.AppCustomBar.usage`、`bus.bus_page.L392C19.AppCustomBar.usage`、`bus.bus_page.L431C20.ListView.inherent`、`bus.bus_page.L445C12.AppCard.usage`、`bus.bus_page.L450C17.AppIconContainer.usage`、`bus.bus_page.L668C11.ƒappBarActionButton.onPressed`、`bus.bus_page.L922C34.GestureDetector.onTap`、`bus.bus_page.L1049C20.RoutePlanner.usage`…
- **bus / _BusScheduleView**（7）：`bus.bus_schedule_page.L108C16._ScheduleContent.usage`、`bus.bus_schedule_page.L115C16.AppEmptyState.usage`、`bus.bus_schedule_page.L121C16.RefreshIndicator.onRefresh`、`bus.bus_schedule_page.L123C18.ListView.inherent`、`bus.bus_schedule_page.L127C15.AppEmptyState.usage`、`bus.bus_schedule_page.L135C16.AppLoadingError.usage`、`bus.bus_schedule_page.L140C16._ScheduleContent.usage`
- **bus / _ScheduleContent**（7）：`bus.bus_schedule_page.L160C14.AppEmptyState.usage`、`bus.bus_schedule_page.L172C12.RefreshIndicator.onRefresh`、`bus.bus_schedule_page.L174C14.CustomScrollView.inherent`、`bus.bus_schedule_page.L209C23.ChoiceChip.onSelected`、`bus.bus_schedule_page.L227C17.DropdownButtonFormField.inherent`、`bus.bus_schedule_page.L227C17.DropdownButtonFormField.onChanged`、`bus.bus_schedule_page.L255C15._SummaryCard.usage`
- **bus / _SummaryCard**（1）：`bus.bus_schedule_page.L354C12.AppCard.usage`
- **bus / BusStopInfo**（4）：`bus.bus_stop_info_page.L452C49.BusTime.usage`、`bus.bus_stop_info_page.L689C19.AppEmptyState.usage`、`bus.bus_stop_info_page.L705C15.ƒappBarActionButton.onPressed`、`bus.bus_stop_info_page.L992C21.SingleChildScrollView.inherent`
- **bus / BusTime**（9）：`bus.bus_time_page.L749C25.BusSchedulePage.usage`、`bus.bus_time_page.L762C66.BusDetailPage.usage`、`bus.bus_time_page.L807C23.AppCustomBar.usage`、`bus.bus_time_page.L1147C13.FilledButton.onPressed`、`bus.bus_time_page.L1701C19.AppCustomBar.usage`、`bus.bus_time_page.L1705C17.ListView.inherent`、`bus.bus_time_page.L1717C28.AppCard.usage`、`bus.bus_time_page.L1720C30.AppListTile.usage`…
- **bus / IntercityBus**（1）：`bus.intercity_bus_page.L56C44._InterCityTab.usage`
- **bus / _TaiwanTripTab**（4）：`bus.intercity_bus_page.L120C24.AppErrorView.usage`、`bus.intercity_bus_page.L151C22.ListView.inherent`、`bus.intercity_bus_page.L158C23.AppListTile.onTap`、`bus.intercity_bus_page.L170C45.TaiwanTripRoutePage.usage`
- **bus / _InterCityTab**（3）：`bus.intercity_bus_page.L253C18.AppSearchField.onChanged`、`bus.intercity_bus_page.L264C24.AppErrorView.usage`、`bus.intercity_bus_page.L275C22.Buslist.usage`
- **bus / RoutePlanner**（15）：`bus.route_planning_page.L131C19.TextField.onChanged`、`bus.route_planning_page.L154C24.ListView.inherent`、`bus.route_planning_page.L157C28.ListTile.onTap`、`bus.route_planning_page.L168C17.TextButton.onPressed`、`bus.route_planning_page.L243C28.ElevatedButton.onPressed`、`bus.route_planning_page.L407C15.ƒ_buildTimelineStep.onTap`、`bus.route_planning_page.L416C17.ƒ_buildTimelineStep.onTap`、`bus.route_planning_page.L500C16.TabBar.inherent`…
- **bus / StationPickerDialog**（6）：`bus.route_planning_page.L947C12.TextField.onChanged`、`bus.route_planning_page.L954C15.IconButton.onPressed`、`bus.route_planning_page.L983C13.ListView.inherent`、`bus.route_planning_page.L993C26.ListTile.onTap`、`bus.route_planning_page.L1037C7.TextButton.onPressed`、`bus.route_planning_page.L1046C7.ElevatedButton.onPressed`
- **bus / TaiwanTripRoutePage**（8）：`bus.taiwan_trip_route_page.L38C45.PeriodicRefresher.onRefresh`、`bus.taiwan_trip_route_page.L92C15.AppErrorView.usage`、`bus.taiwan_trip_route_page.L102C23.AppEmptyState.usage`、`bus.taiwan_trip_route_page.L106C23.TabBarView.inherent`、`bus.taiwan_trip_route_page.L109C29._DirectionView.onRefresh`、`bus.taiwan_trip_route_page.L124C21.AppCustomBar.usage`、`bus.taiwan_trip_route_page.L128C19.ƒappBarActionButton.onPressed`、`bus.taiwan_trip_route_page.L138C21.AppTabBar.usage`
- **bus / _DirectionView**（5）：`bus.taiwan_trip_route_page.L187C12.RefreshIndicator.onRefresh`、`bus.taiwan_trip_route_page.L189C14.ListView.inherent`、`bus.taiwan_trip_route_page.L201C49.AppMapView.onMapCreated`、`bus.taiwan_trip_route_page.L238C22.AppErrorView.usage`、`bus.taiwan_trip_route_page.L268C22.AppListTile.usage`
- **bus / BusFareInfoView**（8）：`bus.bus_fare_info_view.L70C11._Section.usage`、`bus.bus_fare_info_view.L75C17._ETicketSection.usage`、`bus.bus_fare_info_view.L86C20.AppErrorView.usage`、`bus.bus_fare_info_view.L123C9._Section.usage`、`bus.bus_fare_info_view.L138C9._Section.usage`、`bus.bus_fare_info_view.L153C9._Section.usage`、`bus.bus_fare_info_view.L159C9._Section.usage`、`bus.bus_fare_info_view.L164C13._ETicketSection.usage`
- **bus / Buslist**（3）：`bus.bus_list.L31C11.ListView.inherent`、`bus.bus_list.L122C16.InkWell.onTap`、`bus.bus_list.L281C66.BusTime.usage`
- **diagnostics / DiagnosticsPage**（3）：`diagnostics.diagnostics_page.L57C15.AppCustomBar.usage`、`diagnostics.diagnostics_page.L114C27.TextButton.onPressed`、`diagnostics.diagnostics_page.L118C27.FilledButton.onPressed`
- **ev_charging / EVStation**（11）：`ev_charging.ev_station_page.L396C19.ƒmap.onMapCreated`、`ev_charging.ev_station_page.L464C47.IconButton.onPressed`、`ev_charging.ev_station_page.L486C42.FilterChip.onSelected`、`ev_charging.ev_station_page.L528C12.ListView.inherent`、`ev_charging.ev_station_page.L580C14.SingleChildScrollView.inherent`、`ev_charging.ev_station_page.L632C16.InkWell.onTap`、`ev_charging.ev_station_page.L637C37.StationDetailPage.usage`、`ev_charging.ev_station_page.L745C23.ƒ_buildActionChip.onTap`…
- **ev_charging / StationDetailPage**（3）：`ev_charging.ev_station_page.L1011C15.AppCustomBar.usage`、`ev_charging.ev_station_page.L1017C13.CustomScrollView.inherent`、`ev_charging.ev_station_page.L1045C14.AppExpansionTile.usage`
- **footprint / FootprintPage**（3）：`footprint.footprint_page.L65C11._CheckInsTab.usage`、`footprint.footprint_page.L66C11._AchievementsTab.usage`、`footprint.footprint_page.L70C14.AppErrorView.usage`
- **footprint / _CitiesTab**（3）：`footprint.footprint_page.L177C20.AppErrorView.usage`、`footprint.footprint_page.L188C13.AppCard.onTap`、`footprint.footprint_page.L193C33._CityTownsSheet.usage`
- **footprint / _CityTownsSheet**（1）：`footprint.footprint_page.L220C14.ListView.inherent`
- **footprint / _CheckInsTab**（3）：`footprint.footprint_page.L280C40._Empty.usage`、`footprint.footprint_page.L284C12.ListView.inherent`、`footprint.footprint_page.L290C16.AppListTile.usage`
- **footprint / _AchievementsTab**（3）：`footprint.footprint_page.L321C12.ListView.inherent`、`footprint.footprint_page.L332C37.AchievementTile.usage`、`footprint.footprint_page.L339C35.AchievementTile.usage`
- **footprint / FootprintSettingsSheet**（2）：`footprint.footprint_page.L408C13.AppListTile.onTap`、`footprint.footprint_page.L421C22.AppErrorView.usage`
- **footprint / AchievementTile**（2）：`footprint.achievement_tile.L29C12.AppCard.usage`、`footprint.achievement_tile.L35C11.AppIconContainer.usage`
- **home / _HomeContent**（9）：`home.home.L267C28.MapAttribution.usage`、`home.home.L381C13.TextButton.onPressed`、`home.home.L488C12.ListView.inherent`、`home.home.L580C13.ElevatedButton.onPressed`、`home.home.L742C9.BikePredictionCard.usage`、`home.home.L746C9.AppButton.onPressed`、`home.home.L753C31.YouBikeStationPage.usage`、`home.home.L788C20.ListView.inherent`…
- **home / TransportGrid**（2）：`home.transport_grid.L107C14.ListView.inherent`、`home.transport_grid.L264C14.InkWell.onTap`
- **metro / Metro**（6）：`metro.metro_page.L95C11.ƒappBarActionButton.onPressed`、`metro.metro_page.L130C14.SingleChildScrollView.inherent`、`metro.metro_page.L143C11.MetroNoticeBar.usage`、`metro.metro_page.L177C31.MetroPlanTab.usage`、`metro.metro_page.L178C31.MetroLinesTab.usage`、`metro.metro_page.L186C19.MetroSuggestionsOverlay.usage`
- **metro / MetroStationBoardViewModel**（1）：`metro.metro_station_board_view_model.L27C18.PeriodicRefresher.onRefresh`
- **metro / MetroGeoMap**（3）：`metro.metro_geo_map.L209C14.MetroEmptyView.usage`、`metro.metro_geo_map.L327C24._PlanChip.onTap`、`metro.metro_geo_map.L334C24.MetroNoticeBar.usage`
- **metro / _PlanChip**（1）：`metro.metro_geo_map.L411C14.InkWell.onTap`
- **metro / MetroSearchSection**（1）：`metro.metro_header.L192C30.IconButton.onPressed`
- **metro / MetroLinesTab**（3）：`metro.metro_lines_tab.L22C51.MetroEmptyView.usage`、`metro.metro_lines_tab.L27C12.ListView.inherent`、`metro.metro_lines_tab.L32C32._LineCard.usage`
- **metro / _LineCard**（2）：`metro.metro_lines_tab.L125C14.InkWell.onTap`、`metro.metro_lines_tab.L160C15.IconButton.onPressed`
- **metro / MetroNearbyTab**（6）：`metro.metro_nearby_tab.L53C17._LocationProblem.usage`、`metro.metro_nearby_tab.L55C17.AppEmptyState.usage`、`metro.metro_nearby_tab.L58C17.OutlinedButton.onPressed`、`metro.metro_nearby_tab.L66C17.ListView.inherent`、`metro.metro_nearby_tab.L76C46._StationCard.usage`、`metro.metro_nearby_tab.L89C20.TextButton.onPressed`
- **metro / _LocationProblem**（1）：`metro.metro_nearby_tab.L156C12.AppLoadingError.usage`
- **metro / MetroPlanTab**（8）：`metro.metro_plan_tab.L34C12.ListView.inherent`、`metro.metro_plan_tab.L37C9._EndpointCard.onTap`、`metro.metro_plan_tab.L46C18.IconButton.onPressed`、`metro.metro_plan_tab.L53C9._EndpointCard.onTap`、`metro.metro_plan_tab.L63C20.TextButton.onPressed`、`metro.metro_plan_tab.L73C20.MetroEmptyView.usage`、`metro.metro_plan_tab.L77C11._PlanResult.usage`、`metro.metro_plan_tab.L81C20.MetroEmptyView.usage`
- **metro / _EndpointCard**（1）：`metro.metro_plan_tab.L108C14.InkWell.onTap`
- **metro / _PlanResult**（2）：`metro.metro_plan_tab.L191C15.FilledButton.onPressed`、`metro.metro_plan_tab.L201C13._LegCard.usage`
- **metro / _LegCard**（1）：`metro.metro_plan_tab.L277C13.AppExpansionTile.usage`
- **metro / MetroEmptyView**（1）：`metro.metro_state_views.L40C12.AppEmptyState.usage`
- **metro / MetroNoticeBar**（1）：`metro.metro_state_views.L66C56.TextButton.onPressed`
- **metro / MetroStationBoardSection**（1）：`metro.metro_station_board_section.L46C11.TextButton.onPressed`
- **metro / MetroGroupTile**（1）：`metro.metro_suggestions.L34C14.ListTile.onTap`
- **metro / MetroSuggestionsOverlay**（2）：`metro.metro_suggestions.L89C15.ListView.inherent`、`metro.metro_suggestions.L92C46.MetroGroupTile.onTap`
- **mileage / MileageHistoryPage**（4）：`mileage.mileage_history_page.L143C18.AppErrorView.usage`、`mileage.mileage_history_page.L155C20.AppErrorView.usage`、`mileage.mileage_history_page.L196C20.AppCard.usage`、`mileage.mileage_history_page.L203C21.MileageTripTile.onTap`
- **mileage / MileagePage**（8）：`mileage.mileage_page.L123C53.RailQrScannerPage.usage`、`mileage.mileage_page.L409C17.AppErrorView.usage`、`mileage.mileage_page.L417C21.AppErrorView.usage`、`mileage.mileage_page.L631C24.FilledButton.onPressed`、`mileage.mileage_page.L725C20.FilledButton.onPressed`、`mileage.mileage_page.L772C9.AppCard.usage`、`mileage.mileage_page.L777C17.MileageTripTile.onTap`、`mileage.mileage_page.L788C18.AppButton.onPressed`
- **mileage / RailQrScannerPage**（1）：`mileage.mileage_page.L813C15.AppCustomBar.usage`
- **mileage / MileageTripTile**（1）：`mileage.mileage_trip_tile.L61C12.AppListTile.onTap`
- **nearby_stations / NearbyStationsPage**（17）：`nearby_stations.nearby_stations_page.L143C16.NearbyDeparturesViewModel.usage`、`nearby_stations.nearby_stations_page.L514C28.ƒmap.onMapCreated`、`nearby_stations.nearby_stations_page.L619C42.PageView.inherent`、`nearby_stations.nearby_stations_page.L633C50.NearbyFastestSection.onTap`、`nearby_stations.nearby_stations_page.L645C50.SingleChildScrollView.inherent`、`nearby_stations.nearby_stations_page.L697C57.ElevatedButton.onPressed`、`nearby_stations.nearby_stations_page.L842C50.SingleChildScrollView.inherent`、`nearby_stations.nearby_stations_page.L861C50.SingleChildScrollView.inherent`…
- **nearby_stations / BusStopList**（4）：`nearby_stations.nearby_stations_page.L1548C18.AppErrorView.usage`、`nearby_stations.nearby_stations_page.L1606C30.IconButton.onPressed`、`nearby_stations.nearby_stations_page.L1720C34.AppErrorView.usage`、`nearby_stations.nearby_stations_page.L1911C12.RefreshIndicator.onRefresh`
- **nearby_stations / NearbyDeparturesViewModel**（1）：`nearby_stations.nearby_departures_view_model.L23C9.PeriodicRefresher.onRefresh`
- **nearby_stations / NearbyFastestSection**（4）：`nearby_stations.nearby_fastest_section.L53C17.AppErrorView.usage`、`nearby_stations.nearby_fastest_section.L60C18._Results.onTap`、`nearby_stations.nearby_fastest_section.L68C16.RefreshIndicator.onRefresh`、`nearby_stations.nearby_fastest_section.L70C18.ListView.inherent`
- **nearby_stations / _Results**（2）：`nearby_stations.nearby_fastest_section.L148C20.AppErrorView.usage`、`nearby_stations.nearby_fastest_section.L163C13._DepartureCard.onTap`
- **nearby_stations / _DepartureCard**（1）：`nearby_stations.nearby_fastest_section.L216C12.NearbyStationCard.onTap`
- **nearby_stations / NearbyHsrList**（5）：`nearby_stations.nearby_hsr_section.L31C12.SingleChildScrollView.inherent`、`nearby_stations.nearby_hsr_section.L46C22.AppErrorView.usage`、`nearby_stations.nearby_hsr_section.L82C12.NearbyStationCard.onTap`、`nearby_stations.nearby_hsr_section.L91C13.FavoriteStationButton.usage`、`nearby_stations.nearby_hsr_section.L100C33.HsrStationPage.usage`
- **nearby_stations / NearbyMetroList**（2）：`nearby_stations.nearby_metro_section.L86C19.FilledButton.onPressed`、`nearby_stations.nearby_metro_section.L112C17.NearbyMetroStationCard.onTap`
- **nearby_stations / NearbyMetroStationCard**（1）：`nearby_stations.nearby_metro_section.L143C24.MetroStationBoardViewModel.usage`
- **nearby_stations / _CardBody**（1）：`nearby_stations.nearby_metro_section.L175C12.NearbyStationCard.onTap`
- **nearby_stations / NearbyMetroStationDetail**（2）：`nearby_stations.nearby_metro_section.L368C24.MetroStationBoardViewModel.usage`、`nearby_stations.nearby_metro_section.L419C17.MetroStationBoardSection.usage`
- **notification / NotificationPage**（5）：`notification.notification_page.L57C15.AppCustomBar.usage`、`notification.notification_page.L76C14.AppErrorView.usage`、`notification.notification_page.L82C9.AppErrorView.usage`、`notification.notification_page.L169C18.ListView.inherent`、`notification.notification_page.L246C16.InkWell.onTap`
- **parking / Parking**（8）：`parking.parking_page.L535C19.ƒmap.onMapCreated`、`parking.parking_page.L736C23.ListView.inherent`、`parking.parking_page.L765C16.InkWell.onTap`、`parking.parking_page.L770C39.StationDetailPage.usage`、`parking.parking_page.L911C30.ƒ_buildSmallActionButton.onTap`、`parking.parking_page.L920C30.ƒ_buildSmallActionButton.onTap`、`parking.parking_page.L936C30.ƒ_buildSmallActionButton.onTap`、`parking.parking_page.L1052C14.InkWell.onTap`
- **parking / StationDetailPage**（6）：`parking.parking_page.L1149C15.AppCustomBar.usage`、`parking.parking_page.L1153C11.IconButton.onPressed`、`parking.parking_page.L1170C13.SingleChildScrollView.inherent`、`parking.parking_page.L1559C11.IconButton.onPressed`、`parking.parking_page.L1580C20.ElevatedButton.onPressed`、`parking.parking_page.L1596C20.ElevatedButton.onPressed`
- **railway / Commute**（14）：`railway.commute_page.L136C13.ListView.inherent`、`railway.commute_page.L172C13.ElevatedButton.onPressed`、`railway.commute_page.L199C34.SingleChildScrollView.inherent`、`railway.commute_page.L206C13.AppListTile.onTap`、`railway.commute_page.L214C13.AppListTile.onTap`、`railway.commute_page.L298C18.InkWell.onLongPress`、`railway.commute_page.L298C18.InkWell.onTap`、`railway.commute_page.L322C43.BusTime.usage`…
- **railway / HSR**（2）：`railway.hsr_page.L109C11.RouteSearchPage.usage`、`railway.hsr_page.L113C11.StationSearchPage.usage`
- **railway / TripNumberSearchPage**（2）：`railway.hsr_page.L327C61.HSRSchedulePage.usage`、`railway.train_page.L385C61.TrainSchedulePage.usage`
- **railway / RouteSearchPage**（17）：`railway.hsr_page.L521C28.StationDialog.usage`、`railway.hsr_page.L551C16.SingleChildScrollView.inherent`、`railway.hsr_page.L567C21._PickerTile.onTap`、`railway.hsr_page.L579C30.IconButton.onPressed`、`railway.hsr_page.L602C21._PickerTile.onTap`、`railway.hsr_page.L612C21._PickerTile.onTap`、`railway.hsr_page.L637C51.RoutePage.usage`、`railway.train_page.L651C14.InkWell.onTap`…
- **railway / StationSearchPage**（14）：`railway.hsr_page.L762C23.HsrStationPage.usage`、`railway.hsr_page.L772C28.StationDialog.usage`、`railway.hsr_page.L789C16.SingleChildScrollView.inherent`、`railway.hsr_page.L805C21._PickerTile.onTap`、`railway.hsr_page.L826C36.OutlinedButton.onPressed`、`railway.hsr_page.L832C27.FavoriteStationButton.usage`、`railway.train_page.L1144C14.InkWell.onTap`、`railway.train_page.L1219C16.SingleChildScrollView.inherent`…
- **railway / RoutePage**（11）：`railway.hsr_page.L956C15.AppCustomBar.usage`、`railway.hsr_page.L1050C24.ScrollablePositionedList.inherent`、`railway.hsr_page.L1310C16.InkWell.onTap`、`railway.hsr_page.L1320C39.HSRSchedulePage.usage`、`railway.train_page.L2667C12.InkWell.onTap`、`railway.train_page.L2682C39.TrainSchedulePage.usage`、`railway.train_page.L2900C28.InkWell.onTap`、`railway.train_page.L2914C28.InkWell.onTap`…
- **railway / HsrStationPage**（7）：`railway.hsr_station_page.L103C15.AppCustomBar.usage`、`railway.hsr_station_page.L106C11.FavoriteStationButton.usage`、`railway.hsr_station_page.L114C13.RefreshIndicator.onRefresh`、`railway.hsr_station_page.L123C28.AppErrorView.usage`、`railway.hsr_station_page.L134C12.ListView.inherent`、`railway.hsr_station_page.L143C17.AppErrorView.usage`、`railway.hsr_station_page.L158C44.SingleChildScrollView.inherent`
- **railway / Train**（2）：`railway.train_page.L146C11.RouteSearchPage.usage`、`railway.train_page.L150C11.StationSearchPage.usage`
- **railway / StationPage**（6）：`railway.train_page.L2085C26.TabBarView.inherent`、`railway.train_page.L2285C18.TabBar.inherent`、`railway.train_page.L2285C18.TabBar.onTap`、`railway.train_page.L2352C12.ScrollablePositionedList.inherent`、`railway.train_page.L2388C16.InkWell.onTap`、`railway.train_page.L2400C39.TrainSchedulePage.usage`
- **railway / TrainSchedulePage**（4）：`railway.train_schedule_page.L239C54.PeriodicRefresher.onRefresh`、`railway.train_schedule_page.L659C17.AppCustomBar.usage`、`railway.train_schedule_page.L663C15.AppErrorView.usage`、`railway.train_schedule_page.L719C36.StationSelectionDialog.usage`
- **railway / StationDialog**（12）：`railway.hsr_station_dialog.L122C38.InkWell.onTap`、`railway.hsr_station_dialog.L197C40.ListView.inherent`、`railway.hsr_station_dialog.L227C48.InkWell.onTap`、`railway.hsr_station_dialog.L398C42.InkWell.onTap`、`railway.hsr_station_dialog.L458C42.InkWell.onTap`、`railway.train_station_dialog.L117C38.InkWell.onTap`、`railway.train_station_dialog.L189C46.ListView.inherent`、`railway.train_station_dialog.L210C54.InkWell.onTap`…
- **settings / LegalPage**（1）：`settings.legal_page.L45C15.AppCustomBar.usage`
- **settings / SettingsPage**（3）：`settings.settings_page.L129C15.AppCustomBar.usage`、`settings.settings_page.L196C32.OnboardingLauncher.usage`、`settings.settings_page.L219C33.LegalPage.usage`
- **settings / AppUpdateSection**（2）：`settings.app_update_section.L193C24.FilledButton.onPressed`、`settings.app_update_section.L225C24.FilledButton.onPressed`
- **startup / OnboardingPage**（5）：`startup.onboarding_page.L161C22.PageView.onPageChanged`、`startup.onboarding_page.L165C50._OnboardingSlide.usage`、`startup.onboarding_page.L175C19.AppPageIndicator.usage`、`startup.onboarding_page.L185C34.OutlinedButton.onPressed`、`startup.onboarding_page.L197C32.FilledButton.onPressed`
- **startup / _OnboardingSlide**（1）：`startup.onboarding_page.L282C12.SingleChildScrollView.inherent`
- **startup / OnboardingLauncher**（1）：`startup.startup_gate.L93C25.OnboardingPage.usage`
- **taxi / TaxiPage**（2）：`taxi.taxi_page.L82C15.AppCustomBar.usage`、`taxi.taxi_page.L149C19.FilledButton.onPressed`
- **tools / Speedometer**（1）：`tools.speedometer_page.L1021C17.ListView.inherent`
- **traffic / Traffic**（2）：`traffic.traffic_page.L294C30.AppErrorView.usage`、`traffic.traffic_page.L458C31.FreeWayInfoPage.usage`
- **traffic / FreeWayInfoPage**（2）：`traffic.traffic_page.L556C15.AppCustomBar.usage`、`traffic.traffic_page.L567C20.AppErrorView.usage`
- **transit_alerts / TransitAlertCenter**（3）：`transit_alerts.transit_alert_center.L203C41._AlertCard.usage`、`transit_alerts.transit_alert_center.L467C24.ListView.inherent`、`transit_alerts.transit_alert_center.L471C23._AlertCard.onTap`
- **transit_alerts / _AlertCard**（1）：`transit_alerts.transit_alert_center.L762C16.InkWell.onTap`
- **transit_alerts / _PrimaryButton**（1）：`transit_alerts.transit_alert_center.L933C16.InkWell.onTap`
- **weather / WeatherAlertCard**（3）：`weather.weather_card.L315C16.SingleChildScrollView.inherent`、`weather.weather_card.L455C16.InkWell.onTap`、`weather.weather_card.L550C16.InkWell.onTap`
- **youbike / YouBikeStationPage**（3）：`youbike.youbike_station_page.L104C11.ƒappBarActionButton.onPressed`、`youbike.youbike_station_page.L143C13.AppErrorView.usage`、`youbike.youbike_station_page.L171C24.AppErrorView.usage`
- **youbike / _BusStationTile**（1）：`youbike.youbike_station_page.L240C23.BusStopInfo.usage`
- **youbike / BikeDefaultContent**（6）：`youbike.bike_default_content.L68C12.SingleChildScrollView.inherent`、`youbike.bike_default_content.L156C14.InkWell.onTap`、`youbike.bike_default_content.L194C15.GestureDetector.onTap`、`youbike.bike_default_content.L263C38.InkWell.onTap`、`youbike.bike_default_content.L348C12.ListView.inherent`、`youbike.bike_default_content.L357C18.InkWell.onTap`
- **youbike / BikePredictionCard**（3）：`youbike.bike_prediction_card.L231C14.ListView.inherent`、`youbike.bike_prediction_card.L242C18.GestureDetector.onTap`、`youbike.bike_prediction_card.L542C13.TextButton.onPressed`
- **youbike / NearbyBikeTransfers**（1）：`youbike.nearby_bike_transfers.L72C22.AppErrorView.usage`

### 頁面未到達（_ProposalSections/DesignSystemGallery；需資料、登入或特定入口）（50）

- **shared:design_system / _ProposalSections**（50）：`design_system.design_system_gallery.L353C15.AppButton.onPressed`、`design_system.design_system_gallery.L357C15.AppButton.onPressed`、`design_system.design_system_gallery.L361C15.AppButton.onPressed`、`design_system.design_system_gallery.L365C15.AppButton.onPressed`、`design_system.design_system_gallery.L369C15.AppButton.onPressed`、`design_system.design_system_gallery.L374C21.AppButton.usage`、`design_system.design_system_gallery.L375C15.AppIconButton.onPressed`、`design_system.design_system_gallery.L379C15.AppIconButton.onPressed`…

### 頁面未到達（_GalleryBody/DesignSystemGallery；需資料、登入或特定入口）（25）

- **shared:design_system / _GalleryBody**（25）：`design_system.design_system_gallery.L70C12.ListView.inherent`、`design_system.design_system_gallery.L78C15.AppBanner.usage`、`design_system.design_system_gallery.L87C19.AppBanner.usage`、`design_system.design_system_gallery.L90C19.AppBanner.usage`、`design_system.design_system_gallery.L92C19.AppBanner.usage`、`design_system.design_system_gallery.L127C18.AppSegmentedControl.onChanged`、`design_system.design_system_gallery.L149C18.AppSegmentedControl.onChanged`、`design_system.design_system_gallery.L160C9.AppChoiceChipBar.onSelected`…

### 所在頁面已探索，但觸發此彈出視窗的條件未成立（需特定資料／錯誤狀態）（21）

- **bus / RoutePlanner**（9）：`bus.route_planning_page.L114C5.Dialog.showDialog`、`bus.route_planning_page.L597C26.Dialog.showDialog`、`bus.route_planning_page.L755C5.Dialog.showDialog`、`bus.route_planning_page.L788C49.SnackBar.showSnackBar`、`bus.route_planning_page.L792C49.SnackBar.showSnackBar`、`bus.route_planning_page.L796C49.SnackBar.showSnackBar`、`bus.route_planning_page.L829C49.SnackBar.showSnackBar`、`bus.route_planning_page.L833C49.SnackBar.showSnackBar`…
- **diagnostics / DiagnosticsPage**（1）：`diagnostics.diagnostics_page.L107C38.Dialog.showDialog`
- **home / _HomeContent**（1）：`home.home.L169C24.BottomSheet.showBottomSheet`
- **mileage / MileagePage**（1）：`mileage.mileage_page.L604C40.TimePicker.showTimePicker`
- **railway / RouteSearchPage**（4）：`railway.hsr_page.L420C30.DatePicker.showDatePicker`、`railway.hsr_page.L447C30.TimePicker.showTimePicker`、`railway.train_page.L569C30.DatePicker.showDatePicker`、`railway.train_page.L594C30.TimePicker.showTimePicker`
- **railway / StationSearchPage**（2）：`railway.train_page.L1087C30.DatePicker.showDatePicker`、`railway.train_page.L1112C30.TimePicker.showTimePicker`
- **railway / StationDialog**（2）：`railway.hsr_station_dialog.L28C12.Dialog.showDialog`、`railway.train_station_dialog.L28C12.Dialog.showDialog`
- **transit_alerts / TransitAlertCenter**（1）：`transit_alerts.transit_alert_center.L393C5.BottomSheet.showModalBottomSheet`

### 頁面未到達（(top-level)；需資料、登入或特定入口）（14）

- **shared:design_system / (top-level)**（1）：`design_system.app_feedback.L53C13.SnackBarAction.onPressed`
- **diagnostics / (top-level)**（2）：`diagnostics.metro_map_test_page.L445C20.SingleChildScrollView.inherent`、`diagnostics.metro_map_test_page.L456C30.ListTile.onTap`
- **metro / (top-level)**（3）：`metro.metro_plan_tab.L386C14._PickerSheet.usage`、`metro.metro_station_sheet.L48C20.MetroStationBoardViewModel.usage`、`metro.metro_station_sheet.L54C14.MetroGroupSheet.usage`
- **mileage / (top-level)**（2）：`mileage.mileage_trip_tile.L84C14.SingleChildScrollView.inherent`、`mileage.mileage_trip_tile.L117C13.AppButton.onPressed`
- **transit_alerts / (top-level)**（4）：`transit_alerts.transit_alert_center.L501C16.SingleChildScrollView.inherent`、`transit_alerts.transit_alert_center.L553C28.InkWell.onTap`、`transit_alerts.transit_alert_center.L630C30.OutlinedButton.onPressed`、`transit_alerts.transit_alert_center.L663C28._PrimaryButton.onPressed`
- **app / (top-level)**（2）：`app.main.L480C16.ProviderSetup.usage`、`app.main.L485C18.NavigationBarApp.usage`

### 所在頁面未到達（11）

- **shared:core / (top-level)**（3）：`core.code_push_restart_prompt.L92C15.SnackBar.showSnackBar`、`core.code_push_restart_prompt.L94C15.SnackBar.showSnackBar`、`core.external_link.L18C35.SnackBar.showSnackBar`
- **shared:design_system / (top-level)**（1）：`design_system.app_feedback.L25C20.SnackBar.showSnackBar`
- **shared:design_system / AppDateTimeBar**（2）：`design_system.app_utility_components.L454C24.DatePicker.showDatePicker`、`design_system.app_utility_components.L464C26.TimePicker.showTimePicker`
- **diagnostics / MetroMapScreen**（1）：`diagnostics.metro_map_test_page.L266C5.Dialog.showDialog`
- **diagnostics / (top-level)**（2）：`diagnostics.metro_map_test_page.L431C3.BottomSheet.showModalBottomSheet`、`diagnostics.metro_map_test_page.L477C57.SnackBar.showSnackBar`
- **metro / (top-level)**（1）：`metro.metro_plan_tab.L379C10.BottomSheet.showModalBottomSheet`
- **transit_alerts / (top-level)**（1）：`transit_alerts.transit_alert_center.L493C3.Dialog.showDialog`

### 頁面未到達（MetroGroupSheet；需資料、登入或特定入口）（7）

- **metro / MetroGroupSheet**（7）：`metro.metro_station_sheet.L117C14.SingleChildScrollView.inherent`、`metro.metro_station_sheet.L149C17.FavoriteStationButton.usage`、`metro.metro_station_sheet.L210C26.FilledButton.onPressed`、`metro.metro_station_sheet.L221C26.OutlinedButton.onPressed`、`metro.metro_station_sheet.L234C13.MetroStationBoardSection.usage`、`metro.metro_station_sheet.L293C28.MetroErrorView.usage`、`metro.metro_station_sheet.L309C24._DetailBody.usage`

### 頁面未到達（MetroMapScreen；需資料、登入或特定入口）（5）

- **diagnostics / MetroMapScreen**（5）：`diagnostics.metro_map_test_page.L168C15.AppCustomBar.usage`、`diagnostics.metro_map_test_page.L173C11.InteractiveViewer.inherent`、`diagnostics.metro_map_test_page.L182C22.GestureDetector.onTapUp`、`diagnostics.metro_map_test_page.L229C14.GestureDetector.onTap`、`diagnostics.metro_map_test_page.L279C11.TextButton.onPressed`

### 頁面未到達（AppDateTimeBar/DesignSystemGallery；需資料、登入或特定入口）（5）

- **shared:design_system / AppDateTimeBar**（5）：`design_system.app_utility_components.L494C9.IconButton.onPressed`、`design_system.app_utility_components.L504C20.InkWell.onTap`、`design_system.app_utility_components.L538C9.IconButton.onPressed`、`design_system.app_utility_components.L555C22.AppSegmentedControl.onChanged`、`design_system.app_utility_components.L566C13.TextButton.onPressed`

### 頁面未到達（ProviderSetup；需資料、登入或特定入口）（4）

- **app / ProviderSetup**（4）：`app.main.L340C36.BusStopInfo.usage`、`app.main.L343C22.StationPage.usage`、`app.main.L352C39.HsrStationPage.usage`、`app.main.L370C27.FootprintTracker.usage`

### 頁面未到達（AppLoadStateView；需資料、登入或特定入口）（4）

- **shared:core / AppLoadStateView**（4）：`core.app_loading.L333C34.AppEmptyState.usage`、`core.app_loading.L336C16.AppEmptyState.usage`、`core.app_loading.L339C34.AppLoadingError.usage`、`core.app_loading.L341C11._ErrorBanner.usage`

### 頁面未到達（_PickerSheet；需資料、登入或特定入口）（4）

- **metro / _PickerSheet**（4）：`metro.metro_plan_tab.L442C24.TextField.onChanged`、`metro.metro_plan_tab.L469C21.MetroEmptyView.usage`、`metro.metro_plan_tab.L470C21.ListView.inherent`、`metro.metro_plan_tab.L472C52.MetroGroupTile.onTap`

### 地圖物件未建立（需定位／資料）（4）

- **ev_charging / EVStation**（1）：`ev_charging.ev_station_page.L219C22.Marker.onTap`
- **home / _HomeContent**（1）：`home.home.L147C23.Marker.onTap`
- **nearby_stations / NearbyStationsPage**（1）：`nearby_stations.nearby_stations_page.L348C22.Marker.onTap`
- **parking / Parking**（1）：`parking.parking_page.L418C14.Marker.onTap`

### 頁面未到達（_DetailBody；需資料、登入或特定入口）（3）

- **metro / _DetailBody**（3）：`metro.metro_station_sheet.L510C15._MapLinks.usage`、`metro.metro_station_sheet.L513C11._MapLinks.usage`、`metro.metro_station_sheet.L521C13.AppExpansionTile.usage`

### 頁面未到達（DesignSystemGallery；需資料、登入或特定入口）（3）

- **shared:design_system / DesignSystemGallery**（3）：`design_system.design_system_gallery.L28C19.AppCustomBar.usage`、`design_system.design_system_gallery.L31C15.IconButton.onPressed`、`design_system.design_system_gallery.L39C23._GalleryBody.usage`

### 頁面未到達（AppCheckboxTile/DesignSystemGallery；需資料、登入或特定入口）（2）

- **shared:design_system / AppCheckboxTile**（2）：`design_system.app_form_controls.L279C12._ControlTile.onTap`、`design_system.app_form_controls.L286C16.Checkbox.onChanged`

### 頁面未到達（AppQuantityStepper/DesignSystemGallery；需資料、登入或特定入口）（2）

- **shared:design_system / AppQuantityStepper**（2）：`design_system.app_form_controls.L398C11.IconButton.onPressed`、`design_system.app_form_controls.L417C11.IconButton.onPressed`

### 頁面未到達（_StartupContent；需資料、登入或特定入口）（2）

- **startup / _StartupContent**（2）：`startup.startup_gate.L62C17.FilledButton.onPressed`、`startup.startup_gate.L79C14.OnboardingPage.usage`

### 頁面未到達（_TransportCell/DesignSystemGallery；需資料、登入或特定入口）（2）

- **shared:design_system / _TransportCell**（2）：`design_system.app_navigation.L207C11.AppIconContainer.usage`、`design_system.app_navigation.L224C14.InkWell.onTap`

### 需實機相機（主機端無法模擬）（2）

- **auth / ProfilePage**（1）：`auth.profile_page.L287C28.IconButton.onPressed`
- **mileage / RailQrScannerPage**（1）：`mileage.mileage_page.L816C13.MobileScanner.inherent`

### 頁面未到達（AppMapToast/DesignSystemGallery；需資料、登入或特定入口）（2）

- **shared:design_system / AppMapToast**（2）：`design_system.app_transit_controls.L260C19.TextButton.onPressed`、`design_system.app_transit_controls.L267C19.IconButton.onPressed`

### 頁面未到達（_ErrorBanner；需資料、登入或特定入口）（1）

- **shared:core / _ErrorBanner**（1）：`core.app_loading.L365C13.TextButton.onPressed`

### 頁面未到達（AppCustomSliverBar；需資料、登入或特定入口）（1）

- **shared:design_system / AppCustomSliverBar**（1）：`design_system.app_custom_bar.L139C17.AppBarBackButton.usage`

### 頁面未到達（AppStationMarker/DesignSystemGallery；需資料、登入或特定入口）（1）

- **shared:design_system / AppStationMarker**（1）：`design_system.app_transit_controls.L75C14.GestureDetector.onTap`

### 頁面未到達（NavigationBarApp；需資料、登入或特定入口）（1）

- **app / NavigationBarApp**（1）：`app.main.L557C12.GestureDetector.onTap`

### 頁面未到達（AppTicketCard/DesignSystemGallery；需資料、登入或特定入口）（1）

- **shared:design_system / AppTicketCard**（1）：`design_system.app_transit_cards.L647C12.AppCard.onTap`

### 頁面未到達（AppDepartureRow/DesignSystemGallery；需資料、登入或特定入口）（1）

- **shared:design_system / AppDepartureRow**（1）：`design_system.app_transit_cards.L501C16.InkWell.onTap`

### 頁面未到達（FootprintTracker；需資料、登入或特定入口）（1）

- **footprint / FootprintTracker**（1）：`footprint.footprint_tracker.L42C18.PeriodicRefresher.onRefresh`

### 頁面未到達（FootprintUnlockListener；需資料、登入或特定入口）（1）

- **footprint / FootprintUnlockListener**（1）：`footprint.footprint_unlock_listener.L65C49.FootprintPage.usage`

### 頁面未到達（AppTripSummary/DesignSystemGallery；需資料、登入或特定入口）（1）

- **shared:design_system / AppTripSummary**（1）：`design_system.app_transit_cards.L377C12.AppCard.onTap`

### 頁面未到達（AppRouteCard/DesignSystemGallery；需資料、登入或特定入口）（1）

- **shared:design_system / AppRouteCard**（1）：`design_system.app_transit_cards.L258C12.AppCard.onTap`

### 頁面未到達（AppStopCard/DesignSystemGallery；需資料、登入或特定入口）（1）

- **shared:design_system / AppStopCard**（1）：`design_system.app_transit_cards.L160C12.AppCard.onTap`

### 頁面未到達（_MapLinks；需資料、登入或特定入口）（1）

- **metro / _MapLinks**（1）：`metro.metro_station_sheet.L607C13.TextButton.onPressed`

### 頁面未到達（_PickerTile；需資料、登入或特定入口）（1）

- **railway / _PickerTile**（1）：`railway.hsr_page.L1601C14.InkWell.onTap`

### 頁面未到達（AppTransportGrid/DesignSystemGallery；需資料、登入或特定入口）（1）

- **shared:design_system / AppTransportGrid**（1）：`design_system.app_navigation.L184C23._TransportCell.usage`

### 頁面未到達（AppTimelineTile/DesignSystemGallery；需資料、登入或特定入口）（1）

- **shared:design_system / AppTimelineTile**（1）：`design_system.app_data_display.L267C14.InkWell.onTap`

### 頁面未到達（AppTooltip/DesignSystemGallery；需資料、登入或特定入口）（1）

- **shared:design_system / AppTooltip**（1）：`design_system.app_utility_components.L27C12.Tooltip.inherent`

## 6. 資料與 API 隔離

- HTTP：全部由 `test/interaction/support/fixtures.dart` 回應；正式 API 從未被呼叫。
- dart:io HttpClient：換成假 HttpClient，同樣由 fixtures 回應（實機也一樣）。
- 原始 Socket（MySQL 等）：一律阻擋（0 個目的地被擋下）。
- 平台外掛：由總攔截器回應；外部動作（網址、分享、Toast、通知）只記錄不執行。

### 以預設值回應的平台通道

- `flutter.baseflow.com/geolocator_updates`
- `home_widget/updates`

### 外部動作紀錄（前 30）

- `flutter.baseflow.com/geolocator#checkPermission` × 157
- `flutter.baseflow.com/geolocator#isLocationServiceEnabled` × 155
- `flutter.baseflow.com/geolocator#getLastKnownPosition` × 136
- `home_widget#getInstalledWidgets` × 126
- `taiwantong_maps#setMarkers` × 106
- `taiwantong_maps#load` × 83
- `taiwantong_maps#init` × 83
- `taiwantong_maps#setPolylines` × 83
- `taiwantong_maps#setPolygons` × 83
- `taiwantong_maps#setCircles` × 83
- `taiwantong_maps#setMyLocation` × 83
- `home_widget#registerBackgroundCallback` × 40
- `home_widget/updates#listen` × 40
- `home_widget#initiallyLaunchedFromHomeWidget` × 40
- `home_widget/updates#cancel` × 40
- `taiwantong_maps#animateCamera` × 38
- `flutter.baseflow.com/geolocator#getCurrentPosition` × 9
- `taiwantong_maps#getZoomLevel` × 7
- `flutter.baseflow.com/geolocator_updates#listen` × 5
- `flutter.baseflow.com/geolocator_updates#cancel` × 5
- `plugins.flutter.io/url_launcher#launch` × 5
- `taiwantong_maps#getVisibleRegion` × 2
- `home_widget#canScheduleExactWidgetUpdates` × 1
- `dexterous.com/flutter/local_notifications#show` × 1
- `plugins.flutter.io/path_provider#getApplicationSupportDirectory` × 1

## 7. 已探索頁面／彈出視窗（44）

`Page:AppEmptyState`、`Page:AppErrorView`、`Page:Bus`、`Page:BusDetailPage`、`Page:BusSchedulePage`、`Page:BusStopInfo`、`Page:BusTime`、`Page:Column`、`Page:DiagnosticsPage`、`Page:EVStation`、`Page:FootprintPage`、`Page:ForgotPasswordPage`、`Page:FreeWayInfoPage`、`Page:HSR`、`Page:HSRSchedulePage`、`Page:IntercityBus`、`Page:LegalPage`、`Page:LoginPage`、`Page:Metro`、`Page:MileageHistoryPage`、`Page:MileagePage`、`Page:NotificationPage`、`Page:OnboardingPage`、`Page:Parking`、`Page:Plane`、`Page:ProfilePage`、`Page:RegisterPage`、`Page:RoutePage`、`Page:RoutePlanner`、`Page:SettingsPage`、`Page:Speedometer`、`Page:StationDetailPage`、`Page:StationPage`、`Page:TaiwanPass`、`Page:TaxiPage`、`Page:Traffic`、`Page:Train`、`Page:TrainSchedulePage`、`Page:YouBikeStationPage`、`Page:test`、`Popup:Column`、`Popup:FootprintSettingsSheet`、`Popup:NearbyBikeTransfers`、`Popup:StationSelectionDialog`

## 8. 重新產生

```powershell
dart run tool/interactive_scanner/bin/scan.dart
flutter test test/interaction/app_crawl_test.dart
dart run tool/interactive_scanner/bin/merge_results.dart
```

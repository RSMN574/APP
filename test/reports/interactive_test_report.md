# 台灣通全 App 互動元件自動化測試報告

- 產生時間：2026-11-24T08:54:56.419227
- 測試套件：host
- 執行動作數：462；探索頁面／彈出視窗：40

## 1. 覆蓋率總覽

| 指標 | 數值 |
|---|---|
| 互動元件項目 | 899 |
| 已被自動化操作 | 365（40.6%） |
| ✅ 通過 | 250 |
| ✅ 通過（間接） | 108 |
| ⚠️ 通過（有警告） | 6 |
| ❌ 失敗 | 0 |
| ⏭️ 略過 | 1 |
| ⬜ 未覆蓋 | 534 |

> 「間接」：此項目本身不是點擊目標，而是其內部元件被操作（共用元件實例、builder 函式呼叫端、地圖 Marker、同檔 SnackBar／Toast）。

### 依 Feature

| Feature | 總數 | 通過 | 間接 | 警告 | 失敗 | 未覆蓋 | 覆蓋率 |
|---|---|---|---|---|---|---|---|
| airport | 21 | 12 | 3 | 0 | 0 | 6 | 71% |
| app | 15 | 6 | 7 | 0 | 0 | 2 | 87% |
| auth | 48 | 11 | 11 | 2 | 0 | 24 | 50% |
| bus | 190 | 26 | 10 | 0 | 0 | 153 | 19% |
| diagnostics | 18 | 4 | 0 | 0 | 0 | 14 | 22% |
| ev_charging | 20 | 7 | 1 | 0 | 0 | 12 | 40% |
| home | 27 | 8 | 6 | 1 | 0 | 12 | 56% |
| metro | 85 | 16 | 10 | 0 | 0 | 59 | 31% |
| mileage | 20 | 10 | 1 | 0 | 0 | 9 | 55% |
| nearby_stations | 42 | 4 | 1 | 0 | 0 | 37 | 12% |
| notification | 4 | 1 | 0 | 0 | 0 | 3 | 25% |
| parking | 23 | 6 | 1 | 0 | 0 | 16 | 30% |
| profile | 17 | 6 | 7 | 1 | 0 | 3 | 82% |
| railway | 186 | 46 | 30 | 1 | 0 | 109 | 41% |
| settings | 37 | 26 | 6 | 0 | 0 | 5 | 86% |
| shared:core | 41 | 10 | 5 | 0 | 0 | 26 | 37% |
| startup | 10 | 1 | 1 | 0 | 0 | 8 | 20% |
| taxi | 7 | 3 | 0 | 0 | 0 | 4 | 43% |
| tools | 39 | 33 | 5 | 0 | 0 | 1 | 97% |
| traffic | 16 | 8 | 3 | 1 | 0 | 4 | 75% |
| transit_alerts | 17 | 5 | 0 | 0 | 0 | 12 | 29% |
| weather | 6 | 1 | 0 | 0 | 0 | 5 | 17% |
| youbike | 10 | 0 | 0 | 0 | 0 | 10 | 0% |

## 2. 失敗（崩潰／例外）

無。

## 3. 警告

- `auth.login_page.L147C13.TextButton.onPressed`（LoginPage）：返回失敗 ✗
- `auth.register_page.L146C11.TextButton.onPressed`（RegisterPage）：返回失敗 ✗
- `home.transport_grid.L208C14.InkWell.onTap`（TransportGrid）：預期導航至 Bus/route:route，實際：Page:Plane
- `profile.info_pages.L59C30.InkWell.onTap`（InfoPages）：預期導航至 route:user，實際：Page:LoginPage
- `railway.train_page.L364C34.InkWell.onTap`（TripNumberSearchPage）：預期導航至 TrainSchedulePage，實際：未導航
- `traffic.traffic_page.L367C14.InkWell.onTap`（Traffic）：返回失敗 ✗

## 4. 其他發現

### 未處理的非同步例外（1）

- [tab2_nearby] Bad state: DATABASE_HOST is not configured. Pass it with --dart-define=DATABASE_HOST=... ⏎ #0      AppConfig._require (package:com.rsmn574.app/core/config/app_config.dart:32:7) ⏎ #1      AppConfig.requireDatabaseConfig (package:com.rsmn574.app/core/config/app_config.dart:20:5)

### 點擊後無可觀察變化（27）

畫面文字、路由、網路、外部動作、偏好設定都沒有變化。可能是空回呼、只收鍵盤、或需特定資料才生效；建議人工確認。

- `core.tab.L70C14.GestureDetector.onTap`（TabWidget，(未命名 GestureDetector)）預期：更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖
- `airport.airport_page.L490C14.GestureDetector.onTap`（Plane，(未命名 GestureDetector)）預期：更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖
- `airport.airport_page.L1289C26.InkWell.onTap`（Plane，查詢）預期：載入／查詢資料
- `airport.airport_page.L1646C11.IconButton.onPressed`（FlightDashboard，Icon(chevron_left)）預期：更新頁面狀態（setState）；更新選取／切換狀態
- `airport.airport_page.L1667C11.IconButton.onPressed`（FlightDashboard，Icon(chevron_right)）預期：更新頁面狀態（setState）；更新選取／切換狀態
- `auth.forgot_password_page.L103C13.AuthSubmitButton.onPressed`（ForgotPasswordPage，寄送重設連結）預期：呼叫 AuthProvider.sendPasswordResetEmail()；更新選取／切換狀態
- `auth.auth_password_field.L42C21.IconButton.onPressed`（AuthPasswordField，顯示密碼）預期：更新頁面狀態（setState）；更新選取／切換狀態
- `bus.bus_page.L842C13.GestureDetector.onTap`（Bus，(未命名 GestureDetector)）預期：收起鍵盤
- `bus.bus_schedule_page.L83C13.IconButton.onPressed`（_BusScheduleView，重新整理班表）預期：呼叫 provider.load()；載入／查詢資料
- `bus.intercity_bus_page.L509C13.GestureDetector.onTap`（IntercityBus，(未命名 GestureDetector)）預期：收起鍵盤
- `diagnostics.diagnostics_page.L99C11.FilledButton.onPressed`（DiagnosticsPage，測試用 Crash（原生閃退））預期：開啟 Dialog；關閉並回傳結果
- `home.home.L381C16.TextButton.onPressed`（_HomeContent，無法載入站點，點此重試）預期：呼叫 BikeProvider.loadStations()；呼叫 provider.setMarkers()；呼叫 provider.setItems()；更新選取／切換狀態；載入／查詢資料
- `metro.metro_page.L103C13.GestureDetector.onTap`（Metro，(未命名 GestureDetector)）預期：收起鍵盤
- `metro.metro_geo_map.L283C19.IconButton.onPressed`（MetroGeoMap，Icon(add)）預期：捲動／移動畫面或地圖
- `metro.metro_geo_map.L285C19.IconButton.onPressed`（MetroGeoMap，Icon(remove)）預期：捲動／移動畫面或地圖
- `metro.metro_geo_map.L287C19.IconButton.onPressed`（MetroGeoMap，Icon(center_focus_strong)）預期：捲動／移動畫面或地圖
- `metro.metro_tab_bar.L39C26._TabButton.onTap`（MetroTabBar，(未命名 _TabButton)）預期：捲動／移動畫面或地圖
- `metro.metro_tab_bar.L69C16.InkWell.onTap`（_TabButton，(未命名 InkWell)）預期：委派：執行使用端傳入的 `onTap`（行為見各使用位置的「實例」項目）
- `nearby_stations.nearby_stations_page.L1036C24.InkWell.onTap`（NearbyStationsPage，Icon(refresh_rounded)）預期：更新選取／切換狀態；載入／查詢資料
- `railway.commute_page.L1275C9.CustomBottomNavigationBar.onTap`（Commute，(未命名 CustomBottomNavigationBar)）預期：更新頁面狀態（setState）；更新選取／切換狀態；捲動／移動畫面或地圖
- `railway.commute_page.L1346C12.GestureDetector.onTap`（CustomBottomNavigationBar，(未命名 GestureDetector)）預期：待人工確認：=> onTap(index)
- `tools.speedometer_page.L664C25._ControlButton.onPressed`（Speedometer，記錄）預期：開啟 SnackBar
- `tools.speedometer_page.L1180C15.TextButton.onPressed`（Speedometer，校準）預期：開啟 SnackBar；關閉並回傳結果；更新選取／切換狀態
- `transit_alerts.transit_alert_center.L148C26.InkWell.onTap`（TransitAlertCenter，查看全部）預期：開啟 BottomSheet
- `transit_alerts.transit_alert_center.L270C16.InkWell.onTap`（TransitAlertCenter，(未命名 InkWell)）預期：更新頁面狀態（setState）；更新選取／切換狀態
- `weather.weather_card.L497C13.TextButton.onPressed`（WeatherAlertCard，重試）預期：更新頁面狀態（setState）；更新選取／切換狀態；載入／查詢資料
- `app.main.L818C13.GestureDetector.onTap`（TaiwanPass，(未命名 GestureDetector)）預期：收起鍵盤

## 5. 未覆蓋項目（534）

### 頁面已到達但元件未顯示（條件式渲染、需資料或在未展開的區塊）（407）

- **shared:core / AppCustomBar**（1）：`core.app_custom_bar.L67C17.AppBarBackButton.usage`
- **shared:core / AppBarBackButton**（1）：`core.app_custom_bar.L209C21.AppBarBackButton.usage`
- **shared:core / AppErrorView**（1）：`core.app_error_view.L47C11.FilledButton.onPressed`
- **shared:core / AppEmptyState**（1）：`core.app_loading.L248C12._StateLayout.usage`
- **shared:core / AppLoadingError**（1）：`core.app_loading.L284C13.FilledButton.onPressed`
- **shared:core / MapLocateButton**（3）：`core.map_locate_button.L96C11.TextButton.onPressed`、`core.map_locate_button.L100C11.FilledButton.onPressed`、`core.map_locate_button.L116C13.SnackBarAction.onPressed`
- **airport / Plane**（2）：`airport.airport_page.L1107C14.InkWell.onTap`、`airport.airport_page.L1381C20.FlightInfoCard.usage`
- **airport / FlightDashboard**（1）：`airport.airport_page.L1603C18.ListView.inherent`
- **airport / FlightInfoCard**（2）：`airport.airport_page.L2206C14.InkWell.onTap`、`airport.airport_page.L2296C30.SingleChildScrollView.inherent`
- **auth / ProfilePage**（13）：`auth.profile_page.L153C15.TextField.inherent`、`auth.profile_page.L164C11.TextButton.onPressed`、`auth.profile_page.L168C11.TextButton.onPressed`、`auth.profile_page.L234C17.AppCustomBar.usage`、`auth.profile_page.L272C15.AppCustomBar.usage`、`auth.profile_page.L275C13.ListView.inherent`、`auth.profile_page.L354C20.TextField.inherent`、`auth.profile_page.L354C20.TextField.onSubmitted`…
- **auth / _PrimaryButton**（1）：`auth.profile_page.L725C16.InkWell.onTap`
- **auth / RegisterPage**（2）：`auth.register_page.L126C15.AuthSubmitButton.onPressed`、`auth.register_page.L151C39.LoginPage.usage`
- **auth / AuthAccountSection**（2）：`auth.auth_account_section.L91C15.OutlinedButton.onPressed`、`auth.auth_account_section.L98C15.OutlinedButton.onPressed`
- **auth / AuthFormLayout**（1）：`auth.auth_form_layout.L22C15.AppCustomBar.usage`
- **bus / BusDetailPage**（2）：`bus.bus_history_page.L100C15.AppCustomBar.usage`、`bus.bus_history_page.L142C23.ListView.inherent`
- **bus / Bus**（20）：`bus.bus_page.L451C19.AppCustomBar.usage`、`bus.bus_page.L535C19.AppCustomBar.usage`、`bus.bus_page.L574C20.ListView.inherent`、`bus.bus_page.L834C11.ƒappBarActionButton.onPressed`、`bus.bus_page.L1088C34.GestureDetector.onTap`、`bus.bus_page.L1202C20.RoutePlanner.usage`、`bus.bus_page.L1235C16.ListView.inherent`、`bus.bus_page.L1251C12.ƒ_buildInfoCard.onTap`…
- **bus / _BusScheduleView**（7）：`bus.bus_schedule_page.L107C16._ScheduleContent.usage`、`bus.bus_schedule_page.L114C16.AppEmptyState.usage`、`bus.bus_schedule_page.L120C16.RefreshIndicator.onRefresh`、`bus.bus_schedule_page.L122C18.ListView.inherent`、`bus.bus_schedule_page.L126C15.AppEmptyState.usage`、`bus.bus_schedule_page.L134C16.AppLoadingError.usage`、`bus.bus_schedule_page.L139C16._ScheduleContent.usage`
- **bus / _ScheduleContent**（6）：`bus.bus_schedule_page.L159C14.AppEmptyState.usage`、`bus.bus_schedule_page.L171C12.RefreshIndicator.onRefresh`、`bus.bus_schedule_page.L173C14.CustomScrollView.inherent`、`bus.bus_schedule_page.L208C23.ChoiceChip.onSelected`、`bus.bus_schedule_page.L226C17.DropdownButtonFormField.inherent`、`bus.bus_schedule_page.L226C17.DropdownButtonFormField.onChanged`
- **bus / BusStopInfo**（15）：`bus.bus_stop_info_page.L314C16.InkWell.onTap`、`bus.bus_stop_info_page.L505C12.RefreshIndicator.onRefresh`、`bus.bus_stop_info_page.L525C26.ListTile.onTap`、`bus.bus_stop_info_page.L552C49.BusTime.usage`、`bus.bus_stop_info_page.L774C11.TextButton.onPressed`、`bus.bus_stop_info_page.L825C19.AppEmptyState.usage`、`bus.bus_stop_info_page.L836C19.AppCustomBar.usage`、`bus.bus_stop_info_page.L841C15.ƒappBarActionButton.onPressed`…
- **bus / BusTime**（25）：`bus.bus_time_page.L746C28.InkWell.onTap`、`bus.bus_time_page.L894C28.InkWell.onTap`、`bus.bus_time_page.L935C25.BusSchedulePage.usage`、`bus.bus_time_page.L948C66.BusDetailPage.usage`、`bus.bus_time_page.L993C23.AppCustomBar.usage`、`bus.bus_time_page.L1007C15.DraggableScrollableSheet.inherent`、`bus.bus_time_page.L1013C26.SingleChildScrollView.inherent`、`bus.bus_time_page.L1020C35.AppCustomBar.usage`…
- **bus / IntercityBus**（17）：`bus.intercity_bus_page.L310C19.AppCustomBar.usage`、`bus.intercity_bus_page.L320C12.SingleChildScrollView.inherent`、`bus.intercity_bus_page.L390C19.AppCustomBar.usage`、`bus.intercity_bus_page.L404C28.AppErrorView.usage`、`bus.intercity_bus_page.L429C20.ListView.inherent`、`bus.intercity_bus_page.L857C12.ƒ_buildInfoCard.onTap`、`bus.intercity_bus_page.L868C12.ƒ_buildInfoCard.onTap`、`bus.intercity_bus_page.L894C14.ListTile.onTap`…
- **bus / RoutePlanner**（25）：`bus.route_planning_page.L131C19.TextField.onChanged`、`bus.route_planning_page.L154C24.ListView.inherent`、`bus.route_planning_page.L157C28.ListTile.onTap`、`bus.route_planning_page.L168C17.TextButton.onPressed`、`bus.route_planning_page.L210C18.SingleChildScrollView.inherent`、`bus.route_planning_page.L224C17.ƒ_buildPickerButton.onPressed`、`bus.route_planning_page.L243C28.ElevatedButton.onPressed`、`bus.route_planning_page.L310C14.DropdownButtonFormField.inherent`…
- **bus / StationPickerDialog**（6）：`bus.route_planning_page.L947C12.TextField.onChanged`、`bus.route_planning_page.L954C15.IconButton.onPressed`、`bus.route_planning_page.L983C13.ListView.inherent`、`bus.route_planning_page.L993C26.ListTile.onTap`、`bus.route_planning_page.L1037C7.TextButton.onPressed`、`bus.route_planning_page.L1046C7.ElevatedButton.onPressed`
- **bus / Buslist**（4）：`bus.bus_list.L32C11.ListView.inherent`、`bus.bus_list.L123C16.InkWell.onTap`、`bus.bus_list.L282C66.BusTime.usage`、`bus.bus_list.L313C12.IconButton.onPressed`
- **diagnostics / DiagnosticsPage**（3）：`diagnostics.diagnostics_page.L57C15.AppCustomBar.usage`、`diagnostics.diagnostics_page.L114C27.TextButton.onPressed`、`diagnostics.diagnostics_page.L118C27.FilledButton.onPressed`
- **ev_charging / EVStation**（8）：`ev_charging.ev_station_page.L294C13.ƒmap.onMapCreated`、`ev_charging.ev_station_page.L391C12.ListView.inherent`、`ev_charging.ev_station_page.L461C16.InkWell.onTap`、`ev_charging.ev_station_page.L466C37.StationDetailPage.usage`、`ev_charging.ev_station_page.L570C23.ƒ_buildActionChip.onTap`、`ev_charging.ev_station_page.L577C21.ƒ_buildActionChip.onTap`、`ev_charging.ev_station_page.L594C21.ƒ_buildActionChip.onTap`、`ev_charging.ev_station_page.L661C14.InkWell.onTap`
- **ev_charging / StationDetailPage**（3）：`ev_charging.ev_station_page.L831C15.AppCustomBar.usage`、`ev_charging.ev_station_page.L837C13.CustomScrollView.inherent`、`ev_charging.ev_station_page.L865C16.ExpansionTile.inherent`
- **home / _HomeContent**（7）：`home.home.L314C27.BikeDefaultContent.usage`、`home.home.L364C13.TextButton.onPressed`、`home.home.L471C12.ListView.inherent`、`home.home.L563C13.ElevatedButton.onPressed`、`home.home.L720C9.BikePredictionCard.usage`、`home.home.L749C20.ListView.inherent`、`home.home.L758C24.GestureDetector.onTap`
- **home / HomeBottomSheet**（1）：`home.home_bottom_sheet.L114C30.WeatherAlertCard.usage`
- **home / TransportGrid**（2）：`home.transport_grid.L106C14.ListView.inherent`、`home.transport_grid.L263C14.InkWell.onTap`
- **metro / Metro**（5）：`metro.metro_page.L95C11.ƒappBarActionButton.onPressed`、`metro.metro_page.L125C11.MetroNoticeBar.usage`、`metro.metro_page.L151C29.MetroPlanTab.usage`、`metro.metro_page.L152C29.MetroLinesTab.usage`、`metro.metro_page.L160C17.MetroSuggestionsOverlay.usage`
- **metro / MetroStationBoardViewModel**（1）：`metro.metro_station_board_view_model.L27C18.PeriodicRefresher.onRefresh`
- **metro / MetroGeoMap**（3）：`metro.metro_geo_map.L199C28.MetroEmptyView.usage`、`metro.metro_geo_map.L297C24._PlanChip.onTap`、`metro.metro_geo_map.L304C24.MetroNoticeBar.usage`
- **metro / _PlanChip**（1）：`metro.metro_geo_map.L370C14.InkWell.onTap`
- **metro / MetroSearchSection**（1）：`metro.metro_header.L192C30.IconButton.onPressed`
- **metro / MetroLinesTab**（3）：`metro.metro_lines_tab.L22C51.MetroEmptyView.usage`、`metro.metro_lines_tab.L27C12.ListView.inherent`、`metro.metro_lines_tab.L32C32._LineCard.usage`
- **metro / _LineCard**（2）：`metro.metro_lines_tab.L125C14.InkWell.onTap`、`metro.metro_lines_tab.L160C15.IconButton.onPressed`
- **metro / MetroNearbyTab**（6）：`metro.metro_nearby_tab.L53C17._LocationProblem.usage`、`metro.metro_nearby_tab.L55C17.AppEmptyState.usage`、`metro.metro_nearby_tab.L58C17.OutlinedButton.onPressed`、`metro.metro_nearby_tab.L66C17.ListView.inherent`、`metro.metro_nearby_tab.L76C46._StationCard.usage`、`metro.metro_nearby_tab.L89C20.TextButton.onPressed`
- **metro / _LocationProblem**（1）：`metro.metro_nearby_tab.L156C12.AppLoadingError.usage`
- **metro / MetroPlanTab**（8）：`metro.metro_plan_tab.L29C12.ListView.inherent`、`metro.metro_plan_tab.L32C9._EndpointCard.onTap`、`metro.metro_plan_tab.L41C18.IconButton.onPressed`、`metro.metro_plan_tab.L47C9._EndpointCard.onTap`、`metro.metro_plan_tab.L57C20.TextButton.onPressed`、`metro.metro_plan_tab.L67C20.MetroEmptyView.usage`、`metro.metro_plan_tab.L70C11._PlanResult.usage`、`metro.metro_plan_tab.L74C20.MetroEmptyView.usage`
- **metro / _EndpointCard**（1）：`metro.metro_plan_tab.L95C14.InkWell.onTap`
- **metro / _PlanResult**（2）：`metro.metro_plan_tab.L169C15.FilledButton.onPressed`、`metro.metro_plan_tab.L175C32._LegCard.usage`
- **metro / _LegCard**（1）：`metro.metro_plan_tab.L230C22.ExpansionTile.inherent`
- **metro / MetroEmptyView**（1）：`metro.metro_state_views.L40C12.AppEmptyState.usage`
- **metro / MetroNoticeBar**（1）：`metro.metro_state_views.L66C56.TextButton.onPressed`
- **metro / MetroStationBoardSection**（1）：`metro.metro_station_board_section.L46C11.TextButton.onPressed`
- **metro / MetroGroupTile**（1）：`metro.metro_suggestions.L34C14.ListTile.onTap`
- **metro / MetroSuggestionsOverlay**（2）：`metro.metro_suggestions.L89C15.ListView.inherent`、`metro.metro_suggestions.L92C46.MetroGroupTile.onTap`
- **mileage / MileagePage**（6）：`mileage.mileage_page.L220C53.RailQrScannerPage.usage`、`mileage.mileage_page.L530C15.AppCustomBar.usage`、`mileage.mileage_page.L752C24.FilledButton.onPressed`、`mileage.mileage_page.L846C20.FilledButton.onPressed`、`mileage.mileage_page.L918C12.Dismissible.onDismissed`、`mileage.mileage_page.L955C12.Dismissible.onDismissed`
- **mileage / RailQrScannerPage**（1）：`mileage.mileage_page.L1003C15.AppCustomBar.usage`
- **nearby_stations / NearbyStationsPage**（14）：`nearby_stations.nearby_stations_page.L469C28.ƒmap.onMapCreated`、`nearby_stations.nearby_stations_page.L565C50.SingleChildScrollView.inherent`、`nearby_stations.nearby_stations_page.L615C57.ElevatedButton.onPressed`、`nearby_stations.nearby_stations_page.L759C50.SingleChildScrollView.inherent`、`nearby_stations.nearby_stations_page.L761C52.NearbyMetroList.usage`、`nearby_stations.nearby_stations_page.L776C50.SingleChildScrollView.inherent`、`nearby_stations.nearby_stations_page.L819C57.ElevatedButton.onPressed`、`nearby_stations.nearby_stations_page.L859C66.GestureDetector.onTap`…
- **nearby_stations / BusStopList**（13）：`nearby_stations.nearby_stations_page.L1513C18.AppErrorView.usage`、`nearby_stations.nearby_stations_page.L1536C24.AppCustomBar.usage`、`nearby_stations.nearby_stations_page.L1541C28.IconButton.onPressed`、`nearby_stations.nearby_stations_page.L1558C30.IconButton.onPressed`、`nearby_stations.nearby_stations_page.L1578C30.PopupMenuButton.inherent`、`nearby_stations.nearby_stations_page.L1578C30.PopupMenuButton.onSelected`、`nearby_stations.nearby_stations_page.L1660C22.TabBarView.inherent`、`nearby_stations.nearby_stations_page.L1686C34.AppErrorView.usage`…
- **nearby_stations / NearbyMetroList**（2）：`nearby_stations.nearby_metro_section.L55C19.FilledButton.onPressed`、`nearby_stations.nearby_metro_section.L76C17.NearbyMetroStationCard.onTap`
- **nearby_stations / NearbyMetroStationCard**（2）：`nearby_stations.nearby_metro_section.L103C24.MetroStationBoardViewModel.usage`、`nearby_stations.nearby_metro_section.L109C14._CardBody.onTap`
- **nearby_stations / _CardBody**（1）：`nearby_stations.nearby_metro_section.L135C16.InkWell.onTap`
- **nearby_stations / NearbyMetroStationDetail**（3）：`nearby_stations.nearby_metro_section.L309C24.MetroStationBoardViewModel.usage`、`nearby_stations.nearby_metro_section.L314C14.ListView.inherent`、`nearby_stations.nearby_metro_section.L323C11.MetroStationBoardSection.usage`
- **notification / NotificationPage**（3）：`notification.notification_page.L35C15.AppCustomBar.usage`、`notification.notification_page.L131C18.ListView.inherent`、`notification.notification_page.L208C16.InkWell.onTap`
- **parking / Parking**（9）：`parking.parking_page.L509C19.ƒmap.onMapCreated`、`parking.parking_page.L705C23.ListView.inherent`、`parking.parking_page.L734C16.InkWell.onTap`、`parking.parking_page.L739C39.StationDetailPage.usage`、`parking.parking_page.L880C30.ƒ_buildSmallActionButton.onTap`、`parking.parking_page.L889C30.ƒ_buildSmallActionButton.onTap`、`parking.parking_page.L905C30.ƒ_buildSmallActionButton.onTap`、`parking.parking_page.L1021C14.InkWell.onTap`…
- **parking / StationDetailPage**（6）：`parking.parking_page.L1118C15.AppCustomBar.usage`、`parking.parking_page.L1122C11.IconButton.onPressed`、`parking.parking_page.L1139C13.SingleChildScrollView.inherent`、`parking.parking_page.L1525C11.IconButton.onPressed`、`parking.parking_page.L1546C20.ElevatedButton.onPressed`、`parking.parking_page.L1562C20.ElevatedButton.onPressed`
- **profile / InfoPages**（1）：`profile.info_pages.L201C19.QuickAlert.onConfirmBtnTap`
- **profile / TaiwanCitiesPage**（1）：`profile.taiwan_cities_page.L73C15.AppCustomBar.usage`
- **railway / Commute**（16）：`railway.commute_page.L129C13.ListView.inherent`、`railway.commute_page.L165C13.ElevatedButton.onPressed`、`railway.commute_page.L304C30.ElevatedButton.onPressed`、`railway.commute_page.L339C12.InkWell.onTap`、`railway.commute_page.L476C36.ElevatedButton.onPressed`、`railway.commute_page.L574C18.InkWell.onLongPress`、`railway.commute_page.L574C18.InkWell.onTap`、`railway.commute_page.L595C43.BusTime.usage`…
- **railway / HSR**（2）：`railway.hsr_page.L103C11.RouteSearchPage.usage`、`railway.hsr_page.L107C11.StationSearchPage.usage`
- **railway / TripNumberSearchPage**（2）：`railway.hsr_page.L321C61.HSRSchedulePage.usage`、`railway.train_page.L416C61.TrainSchedulePage.usage`
- **railway / RouteSearchPage**（17）：`railway.hsr_page.L515C28.StationDialog.usage`、`railway.hsr_page.L545C16.SingleChildScrollView.inherent`、`railway.hsr_page.L561C21._PickerTile.onTap`、`railway.hsr_page.L573C30.IconButton.onPressed`、`railway.hsr_page.L596C21._PickerTile.onTap`、`railway.hsr_page.L606C21._PickerTile.onTap`、`railway.hsr_page.L631C51.RoutePage.usage`、`railway.train_page.L698C14.InkWell.onTap`…
- **railway / StationSearchPage**（11）：`railway.hsr_page.L742C28.StationDialog.usage`、`railway.hsr_page.L759C16.SingleChildScrollView.inherent`、`railway.hsr_page.L775C21._PickerTile.onTap`、`railway.train_page.L1214C14.InkWell.onTap`、`railway.train_page.L1289C16.SingleChildScrollView.inherent`、`railway.train_page.L1330C23.ƒ_buildPickerTile.onTap`、`railway.train_page.L1341C37.StationDialog.usage`、`railway.train_page.L1355C23.ƒ_buildPickerTile.onTap`…
- **railway / RoutePage**（11）：`railway.hsr_page.L901C15.AppCustomBar.usage`、`railway.hsr_page.L995C24.ScrollablePositionedList.inherent`、`railway.hsr_page.L1256C16.InkWell.onTap`、`railway.hsr_page.L1266C39.HSRSchedulePage.usage`、`railway.train_page.L2742C12.InkWell.onTap`、`railway.train_page.L2761C39.TrainSchedulePage.usage`、`railway.train_page.L2983C28.InkWell.onTap`、`railway.train_page.L2997C28.InkWell.onTap`…
- **railway / Train**（2）：`railway.train_page.L155C11.RouteSearchPage.usage`、`railway.train_page.L159C11.StationSearchPage.usage`
- **railway / StationPage**（7）：`railway.train_page.L1791C18.SingleChildScrollView.inherent`、`railway.train_page.L2155C26.TabBarView.inherent`、`railway.train_page.L2355C18.TabBar.inherent`、`railway.train_page.L2355C18.TabBar.onTap`、`railway.train_page.L2422C12.ScrollablePositionedList.inherent`、`railway.train_page.L2458C16.InkWell.onTap`、`railway.train_page.L2475C39.TrainSchedulePage.usage`
- **railway / TrainSchedulePage**（4）：`railway.train_schedule_page.L236C54.PeriodicRefresher.onRefresh`、`railway.train_schedule_page.L668C17.AppCustomBar.usage`、`railway.train_schedule_page.L671C15.AppErrorView.usage`、`railway.train_schedule_page.L724C36.StationSelectionDialog.usage`
- **railway / StationDialog**（12）：`railway.hsr_station_dialog.L122C38.InkWell.onTap`、`railway.hsr_station_dialog.L197C40.ListView.inherent`、`railway.hsr_station_dialog.L227C48.InkWell.onTap`、`railway.hsr_station_dialog.L398C42.InkWell.onTap`、`railway.hsr_station_dialog.L458C42.InkWell.onTap`、`railway.train_station_dialog.L117C38.InkWell.onTap`、`railway.train_station_dialog.L189C46.ListView.inherent`、`railway.train_station_dialog.L210C54.InkWell.onTap`…
- **settings / LegalPage**（1）：`settings.legal_page.L37C15.AppCustomBar.usage`
- **settings / SettingsPage**（3）：`settings.settings_page.L128C15.AppCustomBar.usage`、`settings.settings_page.L211C28.OnboardingLauncher.usage`、`settings.settings_page.L240C41.LegalPage.usage`
- **settings / AppUpdateSection**（1）：`settings.app_update_section.L185C24.FilledButton.onPressed`
- **startup / OnboardingPage**（4）：`startup.onboarding_page.L154C22.PageView.onPageChanged`、`startup.onboarding_page.L158C50._OnboardingSlide.usage`、`startup.onboarding_page.L195C34.OutlinedButton.onPressed`、`startup.onboarding_page.L207C32.FilledButton.onPressed`
- **startup / _OnboardingSlide**（1）：`startup.onboarding_page.L292C12.SingleChildScrollView.inherent`
- **startup / OnboardingLauncher**（1）：`startup.startup_gate.L93C25.OnboardingPage.usage`
- **taxi / TaxiPage**（2）：`taxi.taxi_page.L77C15.AppCustomBar.usage`、`taxi.taxi_page.L145C21.FilledButton.onPressed`
- **tools / Speedometer**（1）：`tools.speedometer_page.L1011C17.ListView.inherent`
- **traffic / Traffic**（2）：`traffic.traffic_page.L294C30.AppErrorView.usage`、`traffic.traffic_page.L458C31.FreeWayInfoPage.usage`
- **traffic / FreeWayInfoPage**（2）：`traffic.traffic_page.L556C15.AppCustomBar.usage`、`traffic.traffic_page.L567C20.AppErrorView.usage`
- **transit_alerts / TransitAlertCenter**（3）：`transit_alerts.transit_alert_center.L202C41._AlertCard.usage`、`transit_alerts.transit_alert_center.L466C24.ListView.inherent`、`transit_alerts.transit_alert_center.L470C23._AlertCard.onTap`
- **transit_alerts / _AlertCard**（1）：`transit_alerts.transit_alert_center.L761C16.InkWell.onTap`
- **transit_alerts / _PrimaryButton**（1）：`transit_alerts.transit_alert_center.L932C16.InkWell.onTap`
- **weather / WeatherAlertCard**（4）：`weather.weather_card.L349C24.SingleChildScrollView.inherent`、`weather.weather_card.L369C26.InkWell.onTap`、`weather.weather_card.L528C16.InkWell.onTap`、`weather.weather_card.L623C16.InkWell.onTap`
- **youbike / BikeDefaultContent**（7）：`youbike.bike_default_content.L68C12.SingleChildScrollView.inherent`、`youbike.bike_default_content.L156C14.InkWell.onTap`、`youbike.bike_default_content.L194C15.GestureDetector.onTap`、`youbike.bike_default_content.L240C26.TextField.onChanged`、`youbike.bike_default_content.L263C38.InkWell.onTap`、`youbike.bike_default_content.L348C12.ListView.inherent`、`youbike.bike_default_content.L357C18.InkWell.onTap`
- **youbike / BikePredictionCard**（3）：`youbike.bike_prediction_card.L231C14.ListView.inherent`、`youbike.bike_prediction_card.L242C18.GestureDetector.onTap`、`youbike.bike_prediction_card.L542C13.TextButton.onPressed`

### 所在頁面已探索，但觸發此彈出視窗的條件未成立（需特定資料／錯誤狀態）（62）

- **shared:core / MapLocateButton**（1）：`core.map_locate_button.L89C12.Dialog.showDialog`
- **airport / Plane**（1）：`airport.airport_page.L1353C43.SnackBar.showSnackBar`
- **auth / ProfilePage**（2）：`auth.profile_page.L142C29.Dialog.showDialog`、`auth.profile_page.L198C15.SnackBar.showSnackBar`
- **auth / RegisterPage**（1）：`auth.register_page.L63C35.SnackBar.showSnackBar`
- **auth / AuthAccountSection**（1）：`auth.auth_account_section.L16C35.SnackBar.showSnackBar`
- **bus / Bus**（1）：`bus.bus_page.L1523C12.SnackBar.showSnackBar`
- **bus / BusStopInfo**（3）：`bus.bus_stop_info_page.L235C5.Dialog.showDialog`、`bus.bus_stop_info_page.L541C55.SnackBar.showSnackBar`、`bus.bus_stop_info_page.L713C5.Dialog.showDialog`
- **bus / BusTime**（8）：`bus.bus_time_page.L278C39.SnackBar.showSnackBar`、`bus.bus_time_page.L512C39.SnackBar.showSnackBar`、`bus.bus_time_page.L686C5.Dialog.showDialog`、`bus.bus_time_page.L818C5.Dialog.showDialog`、`bus.bus_time_page.L1606C12.Dialog.showDialog`、`bus.bus_time_page.L1968C17.SnackBar.showSnackBar`、`bus.bus_time_page.L1992C17.SnackBar.showSnackBar`、`bus.bus_time_page.L2002C17.SnackBar.showSnackBar`
- **bus / RoutePlanner**（11）：`bus.route_planning_page.L114C5.Dialog.showDialog`、`bus.route_planning_page.L540C26.Dialog.showDialog`、`bus.route_planning_page.L597C26.Dialog.showDialog`、`bus.route_planning_page.L652C30.Dialog.showDialog`、`bus.route_planning_page.L755C5.Dialog.showDialog`、`bus.route_planning_page.L788C49.SnackBar.showSnackBar`、`bus.route_planning_page.L792C49.SnackBar.showSnackBar`、`bus.route_planning_page.L796C49.SnackBar.showSnackBar`…
- **diagnostics / DiagnosticsPage**（1）：`diagnostics.diagnostics_page.L107C38.Dialog.showDialog`
- **home / _HomeContent**（1）：`home.home.L167C24.BottomSheet.showBottomSheet`
- **mileage / MileagePage**（1）：`mileage.mileage_page.L725C40.TimePicker.showTimePicker`
- **nearby_stations / BusStopList**（1）：`nearby_stations.nearby_stations_page.L2034C5.Dialog.showDialog`
- **profile / InfoPages**（1）：`profile.info_pages.L219C55.SnackBar.showSnackBar`
- **railway / Commute**（10）：`railway.commute_page.L187C12.Dialog.showDialog`、`railway.commute_page.L352C43.SnackBar.showSnackBar`、`railway.commute_page.L356C43.SnackBar.showSnackBar`、`railway.commute_page.L359C43.SnackBar.showSnackBar`、`railway.commute_page.L366C11.Dialog.showDialog`、`railway.commute_page.L587C49.SnackBar.showSnackBar`、`railway.commute_page.L740C5.Dialog.showDialog`、`railway.commute_page.L841C61.SnackBar.showSnackBar`…
- **railway / RouteSearchPage**（4）：`railway.hsr_page.L414C30.DatePicker.showDatePicker`、`railway.hsr_page.L441C30.TimePicker.showTimePicker`、`railway.train_page.L606C30.DatePicker.showDatePicker`、`railway.train_page.L631C30.TimePicker.showTimePicker`
- **railway / HSRSchedulePage**（3）：`railway.hsr_schedule_page.L102C51.SnackBar.showSnackBar`、`railway.hsr_schedule_page.L113C51.SnackBar.showSnackBar`、`railway.hsr_schedule_page.L124C51.SnackBar.showSnackBar`
- **railway / StationSearchPage**（2）：`railway.train_page.L1153C30.DatePicker.showDatePicker`、`railway.train_page.L1178C30.TimePicker.showTimePicker`
- **railway / TrainSchedulePage**（3）：`railway.train_schedule_page.L774C59.SnackBar.showSnackBar`、`railway.train_schedule_page.L786C59.SnackBar.showSnackBar`、`railway.train_schedule_page.L798C59.SnackBar.showSnackBar`
- **railway / StationDialog**（2）：`railway.hsr_station_dialog.L28C12.Dialog.showDialog`、`railway.train_station_dialog.L28C12.Dialog.showDialog`
- **taxi / TaxiPage**（2）：`taxi.taxi_page.L48C39.SnackBar.showSnackBar`、`taxi.taxi_page.L65C35.SnackBar.showSnackBar`
- **transit_alerts / TransitAlertCenter**（1）：`transit_alerts.transit_alert_center.L392C5.BottomSheet.showModalBottomSheet`
- **weather / WeatherAlertCard**（1）：`weather.weather_card.L306C5.Dialog.showDialog`

### 頁面未到達（(top-level)；需資料、登入或特定入口）（12）

- **shared:core / (top-level)**（2）：`core.app_components.L253C11.TextButton.onPressed`、`core.app_components.L257C9.FilledButton.onPressed`
- **diagnostics / (top-level)**（2）：`diagnostics.metro_map_test_page.L460C20.SingleChildScrollView.inherent`、`diagnostics.metro_map_test_page.L471C30.ListTile.onTap`
- **metro / (top-level)**（3）：`metro.metro_plan_tab.L316C14._PickerSheet.usage`、`metro.metro_station_sheet.L43C20.MetroStationBoardViewModel.usage`、`metro.metro_station_sheet.L47C14.MetroGroupSheet.usage`
- **transit_alerts / (top-level)**（4）：`transit_alerts.transit_alert_center.L500C16.SingleChildScrollView.inherent`、`transit_alerts.transit_alert_center.L552C28.InkWell.onTap`、`transit_alerts.transit_alert_center.L629C30.OutlinedButton.onPressed`、`transit_alerts.transit_alert_center.L662C28._PrimaryButton.onPressed`
- **app / (top-level)**（1）：`app.main.L342C18.NavigationBarApp.usage`

### 所在頁面未到達（10）

- **shared:core / (top-level)**（3）：`core.external_link.L18C35.SnackBar.showSnackBar`、`core.app_components.L246C10.Dialog.showDialog`、`core.app_components.L278C10.BottomSheet.showModalBottomSheet`
- **bus / bubble**（1）：`bus.bubble.L22C9.Dialog.showDialog`
- **diagnostics / MetroMapScreen**（1）：`diagnostics.metro_map_test_page.L267C5.Dialog.showDialog`
- **diagnostics / (top-level)**（2）：`diagnostics.metro_map_test_page.L446C3.BottomSheet.showModalBottomSheet`、`diagnostics.metro_map_test_page.L492C57.SnackBar.showSnackBar`
- **metro / (top-level)**（1）：`metro.metro_plan_tab.L309C10.BottomSheet.showModalBottomSheet`
- **transit_alerts / (top-level)**（2）：`transit_alerts.transit_alert_center.L492C3.Dialog.showDialog`、`transit_alerts.transit_alert_center.L636C65.SnackBar.showSnackBar`

### 頁面未到達（MetroGroupSheet；需資料、登入或特定入口）（6）

- **metro / MetroGroupSheet**（6）：`metro.metro_station_sheet.L103C14.SingleChildScrollView.inherent`、`metro.metro_station_sheet.L177C26.FilledButton.onPressed`、`metro.metro_station_sheet.L188C26.OutlinedButton.onPressed`、`metro.metro_station_sheet.L201C13.MetroStationBoardSection.usage`、`metro.metro_station_sheet.L240C28.MetroErrorView.usage`、`metro.metro_station_sheet.L256C24._DetailBody.usage`

### 頁面未到達（MetroMapScreen；需資料、登入或特定入口）（5）

- **diagnostics / MetroMapScreen**（5）：`diagnostics.metro_map_test_page.L169C15.AppCustomBar.usage`、`diagnostics.metro_map_test_page.L174C11.InteractiveViewer.inherent`、`diagnostics.metro_map_test_page.L183C22.GestureDetector.onTapUp`、`diagnostics.metro_map_test_page.L230C14.GestureDetector.onTap`、`diagnostics.metro_map_test_page.L280C11.TextButton.onPressed`

### 頁面未到達（AppLoadStateView；需資料、登入或特定入口）（4）

- **shared:core / AppLoadStateView**（4）：`core.app_loading.L333C34.AppEmptyState.usage`、`core.app_loading.L336C16.AppEmptyState.usage`、`core.app_loading.L339C34.AppLoadingError.usage`、`core.app_loading.L341C11._ErrorBanner.usage`

### 地圖物件未建立（需定位／資料）（4）

- **ev_charging / EVStation**（1）：`ev_charging.ev_station_page.L131C22.Marker.onTap`
- **home / _HomeContent**（1）：`home.home.L144C23.Marker.onTap`
- **nearby_stations / NearbyStationsPage**（1）：`nearby_stations.nearby_stations_page.L303C22.Marker.onTap`
- **parking / Parking**（1）：`parking.parking_page.L390C14.Marker.onTap`

### 頁面未到達（_PickerSheet；需資料、登入或特定入口）（4）

- **metro / _PickerSheet**（4）：`metro.metro_plan_tab.L367C24.TextField.onChanged`、`metro.metro_plan_tab.L390C21.MetroEmptyView.usage`、`metro.metro_plan_tab.L391C21.ListView.inherent`、`metro.metro_plan_tab.L393C52.MetroGroupTile.onTap`

### 頁面未到達（AppSearchField；需資料、登入或特定入口）（3）

- **shared:core / AppSearchField**（3）：`core.app_components.L208C39.TextField.onChanged`、`core.app_components.L208C39.TextField.onSubmitted`、`core.app_components.L219C17.IconButton.onPressed`

### 頁面未到達（_DetailBody；需資料、登入或特定入口）（3）

- **metro / _DetailBody**（3）：`metro.metro_station_sheet.L420C44._MapLinks.usage`、`metro.metro_station_sheet.L422C38._MapLinks.usage`、`metro.metro_station_sheet.L431C22.ExpansionTile.inherent`

### 頁面未到達（AppIconContainer；需資料、登入或特定入口）（2）

- **shared:core / AppIconContainer**（2）：`core.app_components.L122C14.InkWell.onTap`、`core.app_components.L139C32.Tooltip.inherent`

### 需實機相機（主機端無法模擬）（2）

- **auth / ProfilePage**（1）：`auth.profile_page.L320C28.IconButton.onPressed`
- **mileage / RailQrScannerPage**（1）：`mileage.mileage_page.L1006C13.MobileScanner.inherent`

### 頁面未到達（bubble；需資料、登入或特定入口）（2）

- **bus / bubble**（2）：`bus.bubble.L19C12.InkWell.onTap`、`bus.bubble.L28C15.TextButton.onPressed`

### 頁面未到達（_StartupContent；需資料、登入或特定入口）（2）

- **startup / _StartupContent**（2）：`startup.startup_gate.L62C17.FilledButton.onPressed`、`startup.startup_gate.L79C14.OnboardingPage.usage`

### 頁面未到達（AppCard；需資料、登入或特定入口）（1）

- **shared:core / AppCard**（1）：`core.app_components.L63C18.InkWell.onTap`

### 頁面未到達（AppCustomSliverBar；需資料、登入或特定入口）（1）

- **shared:core / AppCustomSliverBar**（1）：`core.app_custom_bar.L138C17.AppBarBackButton.usage`

### 頁面未到達（_ErrorBanner；需資料、登入或特定入口）（1）

- **shared:core / _ErrorBanner**（1）：`core.app_loading.L365C13.TextButton.onPressed`

### 頁面未到達（_MapLinks；需資料、登入或特定入口）（1）

- **metro / _MapLinks**（1）：`metro.metro_station_sheet.L510C13.TextButton.onPressed`

### 頁面未到達（_PickerTile；需資料、登入或特定入口）（1）

- **railway / _PickerTile**（1）：`railway.hsr_page.L1547C14.InkWell.onTap`

### 頁面未到達（NavigationBarApp；需資料、登入或特定入口）（1）

- **app / NavigationBarApp**（1）：`app.main.L443C12.GestureDetector.onTap`

## 6. 資料與 API 隔離

- HTTP：全部由 `test/interaction/support/fixtures.dart` 回應；正式 API 從未被呼叫。
- dart:io HttpClient：換成假 HttpClient，同樣由 fixtures 回應（實機也一樣）。
- 原始 Socket（MySQL 等）：一律阻擋（0 個目的地被擋下）。
- 平台外掛：由總攔截器回應；外部動作（網址、分享、Toast、通知）只記錄不執行。

### 以預設值回應的平台通道

- `flutter.baseflow.com/geolocator_updates`

### 外部動作紀錄（前 30）

- `flutter.baseflow.com/geolocator#checkPermission` × 128
- `flutter.baseflow.com/geolocator#isLocationServiceEnabled` × 126
- `flutter.baseflow.com/geolocator#getLastKnownPosition` × 110
- `PonnamKarthik/fluttertoast#showToast` × 70
- `flutter.baseflow.com/geolocator#getCurrentPosition` × 8
- `plugins.it_nomads.com/flutter_secure_storage#read` × 6
- `flutter.baseflow.com/geolocator_updates#listen` × 4
- `flutter.baseflow.com/geolocator_updates#cancel` × 4
- `plugins.flutter.io/url_launcher#launch` × 2
- `dexterous.com/flutter/local_notifications#show` × 1
- `plugins.flutter.io/path_provider#getApplicationSupportDirectory` × 1

## 7. 已探索頁面／彈出視窗（40）

`Page:AppErrorView`、`Page:Bus`、`Page:BusDetailPage`、`Page:BusSchedulePage`、`Page:BusStopInfo`、`Page:BusTime`、`Page:Column`、`Page:DiagnosticsPage`、`Page:EVStation`、`Page:ForgotPasswordPage`、`Page:FreeWayInfoPage`、`Page:HSR`、`Page:HSRSchedulePage`、`Page:IntercityBus`、`Page:LegalPage`、`Page:LoginPage`、`Page:Metro`、`Page:MileagePage`、`Page:NotificationPage`、`Page:OnboardingPage`、`Page:Parking`、`Page:Plane`、`Page:ProfilePage`、`Page:RegisterPage`、`Page:RoutePage`、`Page:RoutePlanner`、`Page:SettingsPage`、`Page:Speedometer`、`Page:StationDetailPage`、`Page:StationPage`、`Page:TaiwanCitiesPage`、`Page:TaiwanPass`、`Page:TaxiPage`、`Page:Traffic`、`Page:Train`、`Page:TrainSchedulePage`、`Page:test`、`Popup:Column`、`Popup:RawDialogRoute<Object?>`、`Popup:StationSelectionDialog`

## 8. 重新產生

```powershell
dart run tool/interactive_scanner/bin/scan.dart
flutter test test/interaction/app_crawl_test.dart
dart run tool/interactive_scanner/bin/merge_results.dart
```

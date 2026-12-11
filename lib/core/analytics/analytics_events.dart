/// Analytics 事件名稱：全 App 只能使用這裡的常數（snake_case、≤ 40 字元、
/// 不使用 Firebase 保留字首 `firebase_`／`google_`／`ga_`）。
///
/// 事件與參數的用途、觸發點見 `docs/FIREBASE_ANALYTICS_INTEGRATION.md`。
library;

class AnalyticsEvents {
  AnalyticsEvents._();

  // ── App 生命週期（app_open、screen_view 為 Firebase 內建事件） ──
  static const appOpen = 'app_open';
  static const screenView = 'screen_view';
  static const appUpdate = 'app_update';
  static const appError = 'app_error';

  // ── 功能使用 ──
  static const featureUsed = 'feature_used';
  static const busSearch = 'bus_search';
  static const busRouteView = 'bus_route_view';
  static const busStopView = 'bus_stop_view';
  static const youbikeSearch = 'youbike_search';
  static const youbikeStationView = 'youbike_station_view';
  static const mrtSearch = 'mrt_search';
  static const routeSearch = 'route_search';
  static const timetableView = 'timetable_view';
  static const mapInteraction = 'map_interaction';
  static const locationRequest = 'location_request';
  static const citySelected = 'city_selected';
  static const favoriteAction = 'favorite_action';
  static const navigationStart = 'navigation_start';
  static const themeChanged = 'theme_changed';

  // ── 搜尋（只記錄搜尋類型與結果區間，不記錄搜尋文字） ──
  static const search = 'search';
  static const searchResult = 'search_result';
  static const searchEmpty = 'search_empty';

  // ── 錯誤（經節流，見 AnalyticsService） ──
  static const apiError = 'api_error';
  static const networkError = 'network_error';
  static const dataLoadFailed = 'data_load_failed';

  // ── 權限 ──
  static const permissionResult = 'permission_result';

  /// 錯誤類事件：短時間大量發生時會被節流。
  static const errorEvents = {appError, apiError, networkError, dataLoadFailed};

  /// 所有自訂事件（`app_open`、`screen_view` 走 Firebase 專用 API）。
  static const all = <String>{
    appUpdate,
    appError,
    featureUsed,
    busSearch,
    busRouteView,
    busStopView,
    youbikeSearch,
    youbikeStationView,
    mrtSearch,
    routeSearch,
    timetableView,
    mapInteraction,
    locationRequest,
    citySelected,
    favoriteAction,
    navigationStart,
    themeChanged,
    search,
    searchResult,
    searchEmpty,
    apiError,
    networkError,
    dataLoadFailed,
    permissionResult,
  };
}

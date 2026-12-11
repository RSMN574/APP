class AppConfig {
  const AppConfig._();

  static const weatherApiKey = String.fromEnvironment('WEATHER_API_KEY');
  static const placesApiKey = String.fromEnvironment('PLACES_API_KEY');

  /// 自家後端。App 不直連資料庫、不持有 TDX Token：資料庫查詢與 TDX 請求
  /// 都經由這裡的唯讀端點（TDX 走 `/api/tdx/*` 代理）。
  static const serviceUrl = String.fromEnvironment('SERVICE_URL');

  /// 台灣通地圖 SDK（`taiwantong_maps`）的伺服器：bus-planner 掛在後端的 `/bus-planner`，
  /// 地圖頁為 `{mapServerUrl}/sdk/v1/embed.html`。可用 `MAP_SERVER_URL` 另外指定。
  static const _mapServerOverride = String.fromEnvironment('MAP_SERVER_URL');

  ///
  /// WebView 需要絕對網址：未設定 `SERVICE_URL`（主機測試、設定錯誤的建置）時改用保留的
  /// `.invalid` 網域，地圖頁載入失敗後顯示錯誤畫面，而不是在 build 時拋出例外。
  static String get mapServerUrl {
    if (_mapServerOverride.isNotEmpty) return _mapServerOverride;
    final base = serviceUrl.replaceAll(RegExp(r'/+$'), '');
    final absolute = Uri.tryParse(base)?.hasScheme ?? false;
    return '${absolute ? base : 'https://service-url-not-configured.invalid'}/bus-planner';
  }
}

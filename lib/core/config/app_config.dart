class AppConfig {
  const AppConfig._();

  static const weatherApiKey = String.fromEnvironment('WEATHER_API_KEY');
  static const placesApiKey = String.fromEnvironment('PLACES_API_KEY');

  /// 自家後端。App 不直連資料庫、不持有 TDX Token：資料庫查詢與 TDX 請求
  /// 都經由這裡的唯讀端點（TDX 走 `/api/tdx/*` 代理）。
  static const serviceUrl = String.fromEnvironment('SERVICE_URL');
}

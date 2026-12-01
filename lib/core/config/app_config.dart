class AppConfig {
  const AppConfig._();

  static const tokenServiceUrl = String.fromEnvironment('TOKEN_SERVICE_URL');
  static const tokenServiceApiKey = String.fromEnvironment(
    'TOKEN_SERVICE_API_KEY',
  );
  static const weatherApiKey = String.fromEnvironment('WEATHER_API_KEY');
  static const placesApiKey = String.fromEnvironment('PLACES_API_KEY');

  /// 自家後端。App 不直連資料庫，所有資料庫查詢都經由這裡的唯讀端點。
  static const serviceUrl = String.fromEnvironment('SERVICE_URL');

  static void requireTokenServiceConfig() {
    _require('TOKEN_SERVICE_URL', tokenServiceUrl);
    _require('TOKEN_SERVICE_API_KEY', tokenServiceApiKey);
  }

  static void _require(String name, String value) {
    if (value.isEmpty) {
      throw StateError(
        '$name is not configured. Pass it with --dart-define=$name=...',
      );
    }
  }
}

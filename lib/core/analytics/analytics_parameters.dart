import 'package:com.rsmn574.app/core/city/taiwan_city.dart';

/// Analytics 參數名稱與送出前的清理規則。
///
/// 原則：只送固定代碼（功能代碼、城市代碼、結果區間、HTTP 狀態碼），
/// 不送搜尋文字、站名、座標、帳號、Email、電話、網址、Token 或 Authorization。
class AnalyticsParams {
  AnalyticsParams._();

  static const featureName = 'feature_name';
  static const cityCode = 'city_code';
  static const source = 'source';
  static const resultBucket = 'result_bucket';
  static const searchType = 'search_type';
  static const transportType = 'transport_type';
  static const interactionType = 'interaction_type';
  static const result = 'result';
  static const apiName = 'api_name';
  static const statusCode = 'status_code';
  static const errorType = 'error_type';
  static const permissionType = 'permission_type';
  static const previousVersion = 'previous_version';
  static const appVersion = 'app_version';
  static const supported = 'supported';
  static const action = 'action';
  static const mode = 'mode';

  /// 不可送出的參數名稱（個人資料、精確位置、憑證、完整網址、搜尋文字）。
  static const blockedKeys = {
    'lat',
    'lng',
    'lon',
    'latitude',
    'longitude',
    'location',
    'coordinates',
    'email',
    'phone',
    'name',
    'user_name',
    'display_name',
    'address',
    'uid',
    'user_id',
    'token',
    'fcm_token',
    'id_token',
    'authorization',
    'url',
    'query',
    'search_term',
    'keyword',
    'station_name',
    'stop_name',
  };

  /// 字串值只接受代碼字元；中文、空白、`@`、`/`、`:`（網址）一律拒絕。
  static final _codeLike = RegExp(r'^[A-Za-z0-9_.\-]{1,100}$');
  static final _coordinateLike = RegExp(r'-?\d{1,3}\.\d{4,}');

  /// 送出前的最後防線：移除敏感參數、非代碼字串與小數（可能是座標）。
  static Map<String, Object> sanitize(Map<String, Object?> parameters) => {
        for (final entry in parameters.entries)
          if (_allowed(entry.key, entry.value)) entry.key: entry.value!,
      };

  static bool _allowed(String key, Object? value) {
    if (value == null) return false;
    if (blockedKeys.contains(key.toLowerCase())) return false;
    if (value is int) return true;
    if (value is String) {
      return _codeLike.hasMatch(value) && !_coordinateLike.hasMatch(value);
    }
    // double（可能是座標）、bool、其他型別都不送；布林請轉成 0／1。
    return false;
  }

  /// 功能／API 代碼：小寫、只留英數與底線，最長 40 字元；無效時回傳 `other`。
  static String code(String? value) {
    final normalized = (value ?? '')
        .trim()
        // camelCase（enum 名稱，例如 permissionDenied）→ permission_denied。
        .replaceAllMapped(
            RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]}_${m[2]}')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    if (normalized.isEmpty) return 'other';
    return normalized.length > 40 ? normalized.substring(0, 40) : normalized;
  }

  /// 城市代碼一律來自 [TaiwanCity.cityCode]（例如 `TXG`）；接受中文名、TDX 城市名
  /// 或代碼。無法辨識（例如 `all`）時回傳 `unknown`，不送原字串。
  static String cityCodeOf(String? city) =>
      TaiwanCity.tryParse(city)?.cityCode ?? 'unknown';

  /// 結果數以區間記錄，避免高基數維度。
  static String bucket(int count) {
    if (count <= 0) return '0';
    if (count <= 5) return '1-5';
    if (count <= 20) return '6-20';
    return '20+';
  }
}

/// 定位結果狀態：涵蓋規格要求的定位中以外的所有終止狀態。
/// （「定位中」由各 ViewModel 的 loading 狀態表示，不屬於單次結果。）
enum LocationStatus {
  /// 取得座標，精度符合要求。
  success,

  /// 系統定位服務（GPS）關閉。
  serviceDisabled,

  /// 使用者拒絕權限（之後仍可再次請求）。
  permissionDenied,

  /// 使用者永久拒絕權限，只能引導到系統設定。
  permissionDeniedForever,

  /// 逾時未取得座標。
  timeout,

  /// 取得座標但精度不足（仍附上座標，呼叫端可決定是否使用）。
  lowAccuracy,

  /// 其他原因無法定位（外掛錯誤、裝置不支援）。
  unavailable,
}

/// 權限狀態（與平台套件解耦，供 UI 與城市狀態顯示）。
enum LocationPermissionStatus {
  unknown,
  granted,
  denied,
  deniedForever,
  serviceDisabled,
}

/// 一次定位座標。
class LocationFix {
  const LocationFix({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.timestamp,
    this.isLastKnown = false,
  });

  final double latitude;
  final double longitude;

  /// 水平精度（公尺）；平台未提供時為 [double.infinity]。
  final double accuracyMeters;
  final DateTime timestamp;

  /// 是否為系統快取的「最後已知位置」（可能過期）。
  final bool isLastKnown;

  Duration ageAt(DateTime now) => now.difference(timestamp);

  @override
  String toString() =>
      'LocationFix($latitude, $longitude, ±${accuracyMeters.toStringAsFixed(0)}m'
      '${isLastKnown ? ', lastKnown' : ''})';
}

/// 定位結果：狀態 + （可能有的）座標。
class LocationResult {
  const LocationResult(this.status, {this.fix, this.error});

  const LocationResult.success(LocationFix this.fix)
      : status = LocationStatus.success,
        error = null;

  final LocationStatus status;
  final LocationFix? fix;
  final Object? error;

  bool get isSuccess => status == LocationStatus.success;

  /// 有座標可用（成功或精度不足）。
  bool get hasFix => fix != null;

  LocationPermissionStatus get permission => switch (status) {
        LocationStatus.permissionDenied => LocationPermissionStatus.denied,
        LocationStatus.permissionDeniedForever =>
          LocationPermissionStatus.deniedForever,
        LocationStatus.serviceDisabled =>
          LocationPermissionStatus.serviceDisabled,
        LocationStatus.success ||
        LocationStatus.lowAccuracy ||
        LocationStatus.timeout =>
          LocationPermissionStatus.granted,
        LocationStatus.unavailable => LocationPermissionStatus.unknown,
      };
}

/// 由 GPS 座標反查的行政區。
class DistrictInfo {
  const DistrictInfo({
    required this.cityCode,
    required this.district,
    this.townCode = '',
    this.cityName = '',
  });

  /// TDX 城市代碼（例如 `Taichung`、`HsinchuCounty`）或中文名稱。
  final String cityCode;

  /// 鄉鎮市區中文名稱（TDX `TownName`，例如「西屯區」）；查不到時為空字串。
  final String district;

  /// 內政部鄉鎮市區代碼（TDX `TownCode`，例如 `66000060`）；查不到時為空字串。
  final String townCode;

  /// 縣市中文名稱（TDX `CityName`，例如「臺中市」）。
  final String cityName;
}

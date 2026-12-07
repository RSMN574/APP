import 'package:shared_preferences/shared_preferences.dart';

/// App 在前景時取得的最後位置，供「附近最快」小工具在背景使用。
///
/// 小工具在背景無法取得目前位置（不申請背景定位權限），所以以 App 最近一次的位置計算，
/// 並在小工具上標示位置時間。
class LastLocation {
  const LastLocation({
    required this.latitude,
    required this.longitude,
    required this.at,
  });

  final double latitude;
  final double longitude;
  final DateTime at;
}

class LastLocationStore {
  const LastLocationStore();

  static const _latKey = 'homeWidget.lastLocation.lat';
  static const _lonKey = 'homeWidget.lastLocation.lon';
  static const _atKey = 'homeWidget.lastLocation.at';

  Future<LastLocation?> load() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final lat = prefs.getDouble(_latKey);
    final lon = prefs.getDouble(_lonKey);
    final at = prefs.getInt(_atKey);
    if (lat == null || lon == null || at == null) return null;
    return LastLocation(
      latitude: lat,
      longitude: lon,
      at: DateTime.fromMillisecondsSinceEpoch(at),
    );
  }

  Future<void> save(LastLocation location) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_latKey, location.latitude);
    await prefs.setDouble(_lonKey, location.longitude);
    await prefs.setInt(_atKey, location.at.millisecondsSinceEpoch);
  }
}

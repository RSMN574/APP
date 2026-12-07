import 'next_departure.dart';

/// 收藏車站（favorites.db `FavoritesStation.mode`）的交通工具代碼。
///
/// - `metro`：stationId 是捷運實體站群組 ID；
/// - `tra`：臺鐵 StationID；
/// - `thsr`：高鐵 StationID。
abstract final class FavoriteStationMode {
  static const metro = 'metro';
  static const tra = 'tra';
  static const thsr = 'thsr';

  /// 不支援的代碼回傳 null。
  static TransitMode? parse(Object? value) => switch (value) {
        metro => TransitMode.metro,
        tra => TransitMode.tra,
        thsr => TransitMode.thsr,
        _ => null,
      };
}

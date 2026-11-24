import 'package:flutter/material.dart';

/// Google Maps 樣式（JSON）。所有地圖統一使用 [AppMapStyles.of]，
/// 深色主題下地圖也會變暗，避免整頁深色只剩地圖刺眼。
///
/// 規則：
/// - 兩種主題都隱藏商家 POI、地段標籤、大眾運輸圖層與小路標籤，
///   讓公車/YouBike/站點 Marker 更醒目（沿用原 `widget/map.dart` 的設定）。
/// - 深色底色 #1D2330 / 道路 #2C3446，與 AppColors.dark 的 Surface 層級接近，
///   文字 #9AA4B5 對底色約 6:1。
class AppMapStyles {
  const AppMapStyles._();

  static const String _declutter = '''
  {"featureType": "administrative.land_parcel", "elementType": "labels", "stylers": [{"visibility": "off"}]},
  {"featureType": "poi", "elementType": "labels.text", "stylers": [{"visibility": "off"}]},
  {"featureType": "poi.business", "stylers": [{"visibility": "off"}]},
  {"featureType": "poi.park", "elementType": "labels.text", "stylers": [{"visibility": "off"}]},
  {"featureType": "road.local", "elementType": "labels", "stylers": [{"visibility": "off"}]},
  {"featureType": "transit", "stylers": [{"visibility": "off"}]}''';

  static const String light = '[$_declutter\n]';

  static const String dark = '''[
  {"elementType": "geometry", "stylers": [{"color": "#1d2330"}]},
  {"elementType": "labels.icon", "stylers": [{"visibility": "off"}]},
  {"elementType": "labels.text.fill", "stylers": [{"color": "#9aa4b5"}]},
  {"elementType": "labels.text.stroke", "stylers": [{"color": "#1d2330"}]},
  {"featureType": "administrative", "elementType": "geometry", "stylers": [{"color": "#3a4354"}]},
  {"featureType": "landscape.man_made", "elementType": "geometry", "stylers": [{"color": "#202736"}]},
  {"featureType": "poi", "elementType": "geometry", "stylers": [{"color": "#232b3a"}]},
  {"featureType": "poi.park", "elementType": "geometry", "stylers": [{"color": "#1b2b26"}]},
  {"featureType": "road", "elementType": "geometry", "stylers": [{"color": "#2c3446"}]},
  {"featureType": "road", "elementType": "geometry.stroke", "stylers": [{"color": "#212838"}]},
  {"featureType": "road.highway", "elementType": "geometry", "stylers": [{"color": "#3c4760"}]},
  {"featureType": "road.highway", "elementType": "labels.text.fill", "stylers": [{"color": "#c3cad6"}]},
  {"featureType": "water", "elementType": "geometry", "stylers": [{"color": "#0e1a2b"}]},
  {"featureType": "water", "elementType": "labels.text.fill", "stylers": [{"color": "#5d6b82"}]},
  $_declutter
]''';

  /// 依目前主題取得地圖樣式。
  static String of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

import 'dart:math' as math;

import 'package:taiwantong_maps/taiwantong_maps.dart';

/// 一個聚合群組：[members] 只有一個時就是原本的 Marker。
class MarkerCluster {
  MarkerCluster(this.members, this.center);
  final List<Marker> members;
  final LatLng center;
  bool get isSingle => members.length == 1;

  /// 依成員組成的穩定 id（同一組站點在相機移動後仍是同一個聚合點，地圖端只做差異更新）。
  String get id {
    final ids = members.map((m) => m.markerId.value).toList()..sort();
    return 'cluster:${ids.length}:${ids.first}:${ids.last}';
  }
}

/// 以螢幕格網把 Marker 聚合（取代 google_maps_flutter 的 ClusterManager）。
///
/// - [zoom] ≥ [maxClusterZoom] 時不聚合，只保留可見範圍（含 [padding] 比例的外擴）內的點，
///   避免一次把整個縣市上千個站點送進地圖頁。
/// - 格網大小為 [cellPixels] 個螢幕像素（256 px 圖磚座標）。
/// - 純函式，無平台依賴，方便單元測試。
List<MarkerCluster> clusterMarkers(
  Iterable<Marker> markers, {
  required double zoom,
  LatLngBounds? visible,
  double cellPixels = 64,
  double maxClusterZoom = 16,
  double padding = 0.5,
}) {
  final area = visible == null ? null : _expand(visible, padding);
  final inView = [
    for (final m in markers)
      if (m.visible && (area == null || area.contains(m.position))) m,
  ];
  if (zoom >= maxClusterZoom) {
    return [
      for (final m in inView) MarkerCluster([m], m.position)
    ];
  }
  final scale = 256 * math.pow(2, zoom).toDouble();
  final cells = <(int, int), List<Marker>>{};
  for (final m in inView) {
    final p = _project(m.position, scale);
    final key = ((p.$1 / cellPixels).floor(), (p.$2 / cellPixels).floor());
    (cells[key] ??= <Marker>[]).add(m);
  }
  return [
    for (final group in cells.values)
      MarkerCluster(
          group, group.length == 1 ? group.first.position : _centroid(group)),
  ];
}

/// 聚合點的顯示文字：2～9 直接顯示，之後以級距顯示（10+、50+、100+、500+、1000+）。
String clusterLabel(int count) {
  if (count < 10) return '$count';
  for (final step in const [1000, 500, 100, 50, 10]) {
    if (count >= step) return '$step+';
  }
  return '$count';
}

(double, double) _project(LatLng p, double scale) {
  final x = (p.longitude + 180) / 360 * scale;
  final s = math.sin(p.latitude.clamp(-85.0, 85.0) * math.pi / 180);
  final y = (0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi)) * scale;
  return (x, y);
}

LatLng _centroid(List<Marker> group) {
  var lat = 0.0, lng = 0.0;
  for (final m in group) {
    lat += m.position.latitude;
    lng += m.position.longitude;
  }
  return LatLng(lat / group.length, lng / group.length);
}

LatLngBounds _expand(LatLngBounds b, double ratio) {
  final dLat = (b.northeast.latitude - b.southwest.latitude) * ratio;
  final dLng = (b.northeast.longitude - b.southwest.longitude) * ratio;
  return LatLngBounds(
    southwest:
        LatLng(b.southwest.latitude - dLat, b.southwest.longitude - dLng),
    northeast:
        LatLng(b.northeast.latitude + dLat, b.northeast.longitude + dLng),
  );
}

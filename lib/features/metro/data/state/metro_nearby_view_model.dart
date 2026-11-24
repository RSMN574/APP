import 'package:flutter/foundation.dart';

import '../../../../core/location/geo_distance.dart';
import '../../../../core/location/location_models.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/state/load_state.dart';
import '../model/metro_models.dart';

/// 附近的捷運實體站。
class NearbyMetroStation {
  const NearbyMetroStation({required this.group, required this.distanceMeters});
  final MetroStationGroup group;
  final double distanceMeters;
}

/// 最近捷運站 ViewModel：GPS 座標 + 捷運目錄 → 依大圓距離排序。
///
/// 不在 build 時定位：只在 [locate]（進入分頁、按「重新定位」）時取得座標。
class MetroNearbyViewModel extends ChangeNotifier {
  MetroNearbyViewModel({
    required LocationService location,
    this.limit = 10,
    this.maxDistanceMeters = 20000,
  }) : _location = location;

  final LocationService _location;
  final int limit;

  /// 超過此距離的站不列入（例如人在花蓮時，不把臺北捷運當成「附近」）。
  final double maxDistanceMeters;

  LoadState<List<NearbyMetroStation>> _state = const LoadState.initial();
  LocationStatus? _locationStatus;
  LocationFix? _fix;
  bool _disposed = false;

  LoadState<List<NearbyMetroStation>> get state => _state;
  LocationStatus? get locationStatus => _locationStatus;
  LocationFix? get userFix => _fix;

  NearbyMetroStation? get nearest {
    final list = _state.data;
    return list == null || list.isEmpty ? null : list.first;
  }

  /// 使用者到某實體站的距離（公尺）；沒有座標時為 null。
  double? distanceTo(MetroStationGroup g) {
    final f = _fix;
    if (f == null || g.lat == null || g.lon == null) return null;
    return GeoDistance.meters(f.latitude, f.longitude, g.lat!, g.lon!);
  }

  Future<void> locate(MetroCatalog? catalog, {bool requestPermission = true}) async {
    if (_disposed) return;
    _set(_state.toLoading());
    final result = await _location.current(
      requestPermission: requestPermission,
      allowLastKnown: const Duration(minutes: 2),
    );
    if (_disposed) return;
    _locationStatus = result.status;
    final fix = result.fix;
    if (fix == null) {
      _set(LoadState.error(result.status, previous: _state.data));
      return;
    }
    _fix = fix;
    if (catalog == null) {
      _set(const LoadState.empty());
      return;
    }
    _set(_rank(catalog, fix));
  }

  /// 使用呼叫端已取得的座標排序（例如附近站點頁已定位），不再呼叫定位服務。
  void useFix(LocationFix fix, MetroCatalog catalog) {
    if (_disposed) return;
    _fix = fix;
    _locationStatus = LocationStatus.success;
    _set(_rank(catalog, fix));
  }

  /// 目錄更新（例如重新整理）時以既有座標重算，不重新定位。
  void recompute(MetroCatalog catalog) {
    final f = _fix;
    if (f != null) _set(_rank(catalog, f));
  }

  LoadState<List<NearbyMetroStation>> _rank(MetroCatalog catalog, LocationFix fix) {
    final list = <NearbyMetroStation>[];
    for (final g in catalog.groupById.values) {
      final lat = g.lat, lon = g.lon;
      if (lat == null || lon == null) continue;
      final d = GeoDistance.meters(fix.latitude, fix.longitude, lat, lon);
      if (d <= maxDistanceMeters) list.add(NearbyMetroStation(group: g, distanceMeters: d));
    }
    list.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    final top = list.take(limit).toList(growable: false);
    return top.isEmpty ? LoadState.empty(updatedAt: DateTime.now()) : LoadState.success(top, updatedAt: DateTime.now());
  }

  void _set(LoadState<List<NearbyMetroStation>> s) {
    _state = s;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

import 'package:flutter/foundation.dart';

import '../../../../core/location/location_models.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/state/load_state.dart';
import '../../../metro/data/model/metro_models.dart';
import '../../../metro/data/repositories/metro_data_repository.dart';
import '../../../metro/data/services/metro_api_v2.dart' show MetroApiException;
import '../../../metro/data/state/metro_nearby_view_model.dart';
import '../model/nearby_station_result.dart';
import '../repositories/nearby_stations_repository.dart';

/// 附近站點（NearStation）的捷運分頁 ViewModel。
///
/// 不自行請求或解析捷運資料，而是組合捷運功能的共用資料層：
/// - 車站目錄：App 層級的 [MetroDataRepository]（與捷運頁共用記憶體快取與請求合併）；
/// - 距離排序：[MetroNearbyViewModel]（大圓距離、20 公里上限，與捷運頁「附近」分頁同一套規則）；
/// - 到站資訊：卡片各自以 `MetroStationBoardViewModel` + `MetroSystemAdapter` 取得（見 widgets）。
///
/// 座標由附近站點頁提供（頁面已定位），這裡不再呼叫定位服務。
class NearbyMetroViewModel extends ChangeNotifier {
  NearbyMetroViewModel({
    required MetroDataRepository repository,
    required LocationService location,
    int limit = 5,
    DateTime Function()? clock,
  })  : _repo = repository,
        _clock = clock ?? DateTime.now,
        _ranker = MetroNearbyViewModel(location: location, limit: limit) {
    _ranker.addListener(_relay);
  }

  final MetroDataRepository _repo;
  final MetroNearbyViewModel _ranker;
  final DateTime Function() _clock;

  MetroCatalog? _catalog;
  Object? _catalogError;
  bool _loading = false;
  bool _invalidLocation = false;
  bool _disposed = false;
  int _seq = 0;

  MetroCatalog? get catalog => _catalog;

  /// 尚未取得有效座標（例如 (0, 0)）。
  bool get hasInvalidLocation => _invalidLocation;

  /// 目錄載入失敗且沒有任何可用目錄。
  Object? get catalogError => _catalog == null ? _catalogError : null;

  /// 附近車站（依距離排序）。目錄載入中或失敗時回報對應狀態。
  LoadState<List<NearbyMetroStation>> get state {
    if (_catalog == null) {
      if (_catalogError != null) return LoadState.error(_catalogError!);
      return _loading ? const LoadState.loading() : const LoadState.initial();
    }
    return _ranker.state;
  }

  /// 使用者到某站的距離（公尺）。
  double? distanceTo(MetroStationGroup group) => _ranker.distanceTo(group);

  /// 地圖 Marker 用結果。
  List<NearbyStationResult> get markerResults => [
        for (final s in _ranker.state.data ?? const <NearbyMetroStation>[])
          if (s.group.lat != null && s.group.lon != null)
            NearbyStationResult(
              id: s.group.id,
              type: NearbyStationType.metro,
              nameZh: s.group.name.zh ?? s.group.name.en ?? '',
              nameEn: s.group.name.en ?? s.group.name.zh ?? '',
              latitude: s.group.lat!,
              longitude: s.group.lon!,
            ),
      ];

  /// 以頁面目前座標更新附近車站。[refresh] 為 true 時略過目錄的記憶體快取。
  Future<void> update(double latitude, double longitude, {bool refresh = false}) async {
    if (_disposed) return;
    final seq = ++_seq;
    _invalidLocation = !NearbyStationsRepository.isValidLocation(latitude, longitude);
    if (_invalidLocation) {
      _notify();
      return;
    }
    if (_catalog == null || refresh) {
      _loading = true;
      _notify();
      try {
        final r = await _repo.loadCatalog(refresh: refresh);
        if (_disposed || seq != _seq) return;
        _catalog = r.catalog;
        _catalogError = null;
      } on MetroApiException catch (e) {
        if (_disposed || seq != _seq) return;
        _catalogError = e;
      } finally {
        if (seq == _seq) _loading = false;
      }
    }
    final catalog = _catalog;
    if (catalog == null) {
      _notify();
      return;
    }
    _ranker.useFix(
      LocationFix(
        latitude: latitude,
        longitude: longitude,
        accuracyMeters: double.infinity,
        timestamp: _clock(),
      ),
      catalog,
    );
  }

  void _relay() => _notify();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ranker
      ..removeListener(_relay)
      ..dispose();
    super.dispose();
  }
}

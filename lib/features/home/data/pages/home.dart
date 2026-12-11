import 'package:com.rsmn574.app/design_system/design_system.dart'
    show AppButton, AppButtonVariant;
import 'package:com.rsmn574.app/features/youbike/data/pages/youbike_station_page.dart';
import 'package:com.rsmn574.app/features/youbike/data/services/nearby_bike_service.dart';
import 'package:com.rsmn574.app/core/widgets/map/app_map_view.dart';
import 'package:com.rsmn574.app/core/utils/external_link.dart';
import 'dart:async';
import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:provider/provider.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

// 請替換為你專案的實際路徑
import '../../../../const/app_colors.dart';
import '../../../../const/regular_class.dart';
import '../../../../const/app_design_tokens.dart';
import '../../../../models/bike.dart';
import '../../../youbike/data/state/bike_provider.dart';
import '../../../youbike/data/widgets/bike_default_content.dart';
import '../../../../core/city/city_provider.dart';
import '../../../transit_alerts/data/repositories/transit_alert_repository.dart';
import '../../../transit_alerts/data/services/transit_alert_service.dart';
import '../../../transit_alerts/data/state/transit_alert_provider.dart';

import '../../../youbike/data/widgets/bike_prediction_card.dart';
import '../widgets/home_bottom_sheet.dart';
import '../widgets/home_map.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';
import 'package:com.rsmn574.app/core/location/geo_distance.dart';
import 'package:com.rsmn574.app/core/location/location_models.dart';
import 'package:com.rsmn574.app/core/location/location_service.dart';
import 'package:com.rsmn574.app/core/widgets/map_locate_button.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BikeProvider()),
        ChangeNotifierProvider(create: (_) => MarkerProvider()), // ← Home 專屬
        ChangeNotifierProvider(
          // 公車最新消息跟著首頁選取的城市。
          create: (context) => TransitAlertProvider(
            repository: TransitAlertRepository(
              service: TransitAlertService(
                cityName: () => context.read<CityProvider>().tdxCode,
              ),
            ),
          ),
        ),
      ],
      child: const _HomeContent(),
    );
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent();
  @override
  State<_HomeContent> createState() => _HomeState();
}

class _HomeState extends State<_HomeContent>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  TaiwantongMapController? _mapController;
  PersistentBottomSheetController? _bikeBottomSheetController;

  final ValueNotifier<double> _sheetExtent = ValueNotifier(0.43);
  LatLng _currentPosition = const LatLng(25.0330, 121.5654);
  BitmapDescriptor? _bikeMarkerIcon;

  bool _showMainContent = true;

  /// 首頁地圖是否已移到使用者位置（只自動移動一次，之後交給使用者操作）。
  bool _centeredOnUser = false;
  LatLng? _userPosition;
  LocationProvider? _locationProvider;

  @override
  void initState() {
    super.initState();
    // 啟動時的城市偵測（CityAutoDetector）取得定位後會寫入 LocationProvider；
    // 首次安裝時權限對話框還沒回應，下方的 _getCurrentLocation 會拿不到定位，
    // 要靠這裡在之後補上。
    _locationProvider = context.read<LocationProvider>()
      ..addListener(_onLocationProviderChanged);
    _onLocationProviderChanged();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _locationProvider?.removeListener(_onLocationProviderChanged);
    _sheetExtent.dispose();
    super.dispose();
  }

  void _onLocationProviderChanged() {
    final p = _locationProvider;
    if (p == null || _centeredOnUser) return;
    if (p.latitude == 0 && p.longitude == 0) return; // 尚未定位
    _setUserPosition(LatLng(p.latitude, p.longitude));
  }

  /// 首頁地圖初始位置：不主動請求權限（權限在啟動時由城市偵測請求過一次）。
  Future<void> _getCurrentLocation() async {
    final result = await context.read<LocationService>().current(
          requestPermission: false,
          allowLastKnown: const Duration(minutes: 5),
        );
    final fix = result.fix;
    if (!mounted || fix == null) return;
    // 寫回共用定位：地圖藍點（AppMapView）讀的是 LocationProvider。城市沿用
    // 上次的設定（未重新偵測）時，LocationProvider 原本沒有座標，藍點不會出現。
    final provider = _locationProvider;
    if (provider != null && provider.latitude == 0 && provider.longitude == 0) {
      provider.setLocation(fix.latitude, fix.longitude);
    }
    _setUserPosition(LatLng(fix.latitude, fix.longitude));
  }

  void _setUserPosition(LatLng position) {
    _userPosition = position;
    // 同步到 HomeMap 的 initialPosition：地圖頁重新載入時會以它重新 init。
    if (mounted && _currentPosition != position) {
      setState(() => _currentPosition = position);
    } else {
      _currentPosition = position;
    }
    _centerOnUserIfReady();
  }

  /// AUD-14：定位與地圖建立的先後不固定。定位先完成時地圖控制器還不存在，
  /// 原本會直接略過、地圖停在預設的臺北；改為兩邊都到齊時才移動一次。
  void _centerOnUserIfReady() {
    final controller = _mapController;
    final target = _userPosition;
    if (_centeredOnUser || controller == null || target == null) return;
    _centeredOnUser = true;
    unawaited(
      controller.tryAnimateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: target, zoom: 15.0),
        ),
      ),
    );
  }

  void _onMapCreated(TaiwantongMapController controller) {
    _mapController = controller;
    // 地圖頁（WebView）重新載入時會再呼叫一次，且相機已被重設為初始位置
    // （Release 實機：啟動中地圖頁重新載入，首頁停在臺北）。每次建立都重新置中。
    _centeredOnUser = false;
    _centerOnUserIfReady();
  }

  /// 定位按鈕：移動相機、同步座標，YouBike 開啟中則依新位置重載站點。
  Future<void> _onLocated(LocationFix fix) async {
    _currentPosition = LatLng(fix.latitude, fix.longitude);
    context.read<LocationProvider>().setLocation(fix.latitude, fix.longitude);
    final controller = _mapController;
    if (controller != null) {
      final zoom = await controller.tryGetZoomLevel();
      await controller.tryAnimateCamera(
        CameraUpdate.newLatLngZoom(_currentPosition, zoom < 15 ? 16 : zoom),
      );
    }
    if (mounted && _bikeBottomSheetController != null) await _fetchBikeData();
  }

  Future<void> _handleTransportClick(String type) async {
    if (type == 'taxi') {
      await Navigator.of(context).pushNamed(type);
      return;
    }
    if (type != 'bike') return;
    if (_bikeBottomSheetController != null) return;

    setState(() => _showMainContent = false);
    _openBikeBottomSheet();
    await _fetchBikeData();
  }

  Future<void> _fetchBikeData() async {
    await context.read<BikeProvider>().loadStations(context);
    if (mounted && _bikeBottomSheetController != null) {
      await _loadBikeMarkers();
    }
  }

  Future<void> _loadBikeMarkers() async {
    final provider = Provider.of<MarkerProvider>(context, listen: false);
    final customIcon = _bikeMarkerIcon ??= BitmapDescriptor.bytes(
      (await rootBundle.load('assets/img/ubike_icon.png')).buffer.asUint8List(),
      width: 22,
      height: 22,
    );

    if (!mounted || _bikeBottomSheetController == null) return;

    final markerCache = <Marker>{};
    final clusterItems = <youbike>[];

    for (final station in context.read<BikeProvider>().stations) {
      final lat = station.stationPosition.positionLat;
      final lon = station.stationPosition.positionLon;
      if (lat == 0 || lon == 0 || lat.abs() > 90 || lon.abs() > 180) continue;

      markerCache.add(Marker(
        markerId: MarkerId(station.stationUID),
        icon: customIcon,
        position: LatLng(lat, lon),
        infoWindow: InfoWindow(
          title: pickLocalized(context,
              zh: station.stationName.zhTw, en: station.stationName.en),
          // 這裡只有總車柱數（即時可借數量在點選後才載入）。
          snippet: context.l10n.youbikeMarkerCapacity(station.bikesCapacity),
        ),
        onTap: () => _updateSelectedStation(station),
      ));
      clusterItems.add(youbike(station.stationUID, LatLng(lat, lon)));
    }

    provider.setMarkers(markerCache);
    provider.setItems(clusterItems);
  }

  // 修改這裡：改用 DraggableScrollableSheet 包裝
  void _openBikeBottomSheet() {
    final bikeProvider = context.read<BikeProvider>();
    final controller = showBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: bikeProvider,
        child: Builder(builder: (context) {
          return DraggableScrollableSheet(
            initialChildSize: 0.45,
            minChildSize: 0.25,
            maxChildSize: 0.95,
            expand: false,
            builder: (context, scrollController) {
              return _buildBikeContent(context, scrollController);
            },
          );
        }),
      ),
    );
    _bikeBottomSheetController = controller;

    controller.closed.whenComplete(() {
      if (!mounted || !identical(_bikeBottomSheetController, controller)) {
        return;
      }
      _bikeBottomSheetController = null;
      Provider.of<MarkerProvider>(context, listen: false).setMarkers({});
      Provider.of<MarkerProvider>(context, listen: false).setItems([]);
      context.read<BikeProvider>().clearSelection();

      setState(() {
        _showMainContent = true;
      });
    });
  }

  void _updateSelectedStation(YouBikeStation? station) {
    final bike = context.read<BikeProvider>();
    if (station != null) {
      unawaited(AnalyticsService.instance.logYouBikeStationView(
          city: context.read<CityProvider>().currentCity.cityCode));
      _mapController?.tryAnimateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
              station.stationPosition.positionLat,
              station.stationPosition.positionLon,
            ),
            zoom: 23.0,
          ),
        ),
      );
      bike.selectStation(station);
    } else {
      bike.clearSelection();
    }

    final refreshBottomSheet = _bikeBottomSheetController?.setState;
    if (refreshBottomSheet != null) {
      refreshBottomSheet(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return PopScope(
      canPop: true,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: HomeMap(
                sheetExtent: _sheetExtent,
                onMapCreated: _onMapCreated,
                initialPosition: _currentPosition,
              ),
            ),
            // 定位按鈕跟著底部面板高度移動，不被面板蓋住。
            ValueListenableBuilder<double>(
              valueListenable: _sheetExtent,
              builder: (context, extent, child) {
                final h = MediaQuery.sizeOf(context).height;
                final bottom = (h * extent - kBottomNavigationBarHeight).clamp(
                      0.0,
                      h * 0.8,
                    ) +
                    16;
                return Positioned(right: 16, bottom: bottom, child: child!);
              },
              child: MapLocateButton(
                heroTag: 'home_locate',
                onLocated: _onLocated,
              ),
            ),
            // OSM 授權標示跟著面板高度移動，維持可見（ODbL 要求）。
            ValueListenableBuilder<double>(
              valueListenable: _sheetExtent,
              builder: (context, extent, child) {
                final h = MediaQuery.sizeOf(context).height;
                final bottom = (h * extent - kBottomNavigationBarHeight).clamp(
                  0.0,
                  h * 0.8,
                );
                return Positioned(left: 0, bottom: bottom, child: child!);
              },
              child: const MapAttribution(),
            ),
            if (_showMainContent)
              Positioned.fill(
                // QA B4：城市變更只重建 BottomSheet，不重建 Google Map。
                child: Selector<CityProvider, String>(
                  selector: (_, p) => p.city,
                  builder: (context, cityName, _) => HomeBottomSheet(
                    sheetExtent: _sheetExtent,
                    cityName: cityName,
                    onTransportClick: _handleTransportClick,
                    onExtentChanged: (newExtent) {
                      _sheetExtent.value = newExtent;
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // Ubike UI 邏輯 (支援拖曳)
  // ==========================================
  Widget _buildBikeContent(
      BuildContext context, ScrollController scrollController) {
    final bike = context.watch<BikeProvider>();
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Column(
        children: [
          // 頂部拖曳把手
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),

          // 內容區塊
          Expanded(
            child: bike.selectedStation == null
                ? bike.isLoadingStations
                    ? _buildLoadingState(context)
                    : bike.stationError != null
                        ? _buildStationLoadError()
                        : BikeDefaultContent(
                            stations: bike.stations,
                            onStationSelected: _updateSelectedStation,
                          )
                : FutureBuilder<BikeAvailability?>(
                    future: bike.availabilityFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return _buildLoadingState(context);
                      }

                      if (snapshot.hasError || !snapshot.hasData) {
                        return _buildAvailabilityError(
                          snapshot.hasError
                              ? AppLocalizations.of(context)!.text_131
                              : AppLocalizations.of(context)!.text_132,
                          snapshot.hasError
                              ? Icons.error_outline
                              : Icons.info_outline,
                        );
                      }

                      final station = bike.selectedStation!;
                      final data = snapshot.data!;

                      return _buildContentSection(
                          context, scrollController, station, data);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityError(String text, IconData icon) {
    final colors = context.appColors;
    return SizedBox(
      height: 300,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: colors.textHint),
            const SizedBox(height: AppSpacing.lg),
            Text(
              text,
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: AppTypography.bodyMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: () {
                final station = context.read<BikeProvider>().selectedStation;
                if (station != null) _updateSelectedStation(station);
              },
              child: Text(context.l10n.commonRetry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStationLoadError() {
    return SizedBox(
      height: 300,
      child: Center(
        child: TextButton(
          onPressed: () async {
            await context
                .read<BikeProvider>()
                .loadStations(context, force: true);
            if (mounted && _bikeBottomSheetController != null) {
              await _loadBikeMarkers();
            }
          },
          child: Text(context.l10n.youbikeLoadStationsFailed),
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppLoadingIndicator(
            color: colors.info,
            size: 40,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            AppLocalizations.of(context)!.text_133,
            style: TextStyle(
                color: colors.textSecondary,
                fontSize: AppTypography.bodyMedium),
          ),
        ],
      ),
    );
  }

  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    return GeoDistance.meters(lat1, lon1, lat2, lon2);
  }

  String _formatDistance(double distance) =>
      TransitFormat.distance(context, distance);

  int _estimateWalkingMinutes(double distanceMeters) {
    return (distanceMeters / 80).ceil();
  }

  // --- 修改這裡：接收 scrollController，並使用 CustomScrollView 或 Sliver 以支援 DraggableScrollableSheet
  Widget _buildContentSection(
    BuildContext context,
    ScrollController scrollController,
    YouBikeStation station,
    BikeAvailability data,
  ) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final bike = context.watch<BikeProvider>();

    final double distance = _calculateDistance(
      _currentPosition.latitude,
      _currentPosition.longitude,
      station.stationPosition.positionLat,
      station.stationPosition.positionLon,
    );
    final String distanceText = _formatDistance(distance);
    final int walkMinutes = _estimateWalkingMinutes(distance);

    final int totalDocks = station.bikesCapacity;
    final int availableSpots =
        int.tryParse(data.availableReturnBikes.toString()) ?? 0;
    final double occupancyRate =
        totalDocks > 0 ? (availableSpots / totalDocks).clamp(0.0, 1.0) : 0.0;

    final otherStations = bike.stations
        .where((s) => s.stationUID != station.stationUID)
        .map((s) {
      final dist = _calculateDistance(
        _currentPosition.latitude,
        _currentPosition.longitude,
        s.stationPosition.positionLat,
        s.stationPosition.positionLon,
      );
      return {'station': s, 'distance': dist};
    }).toList()
      ..sort((a, b) =>
          (a['distance'] as double).compareTo(b['distance'] as double));
    final nearbyStations = otherStations.take(3).toList();

    return ListView(
      controller: scrollController, // 綁定控制項
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      children: [
        // 頂部標題列
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: colors.mutedBackground,
                          borderRadius: AppRadius.roundedSm,
                        ),
                        child: Text(
                          'YouBike 2.0',
                          style: TextStyle(
                            fontSize: AppTypography.bodySmall,
                            fontWeight: FontWeight.bold,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        context.l10n.youbikeStationId(station.stationUID),
                        style: TextStyle(
                          fontSize: AppTypography.bodySmall,
                          color: colors.textHint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    pickLocalized(context,
                        zh: station.stationName.zhTw,
                        en: station.stationName.en),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                      fontSize: AppTypography.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.directions_walk,
                          size: 16, color: colors.textSecondary),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          context.l10n.walkMinutes(walkMinutes),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppTypography.bodySmall,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.textHint,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          context.l10n.distanceLabel(distanceText),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppTypography.bodySmall,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final url =
                    'https://www.google.com/maps/dir/?api=1&destination=${station.stationPosition.positionLat},${station.stationPosition.positionLon}';
                // 先前 canLaunchUrl 為 false 時沒有任何回饋；改為統一開啟並在失敗時提示。
                final opened = await openExternalLink(context, Uri.parse(url));
                if (opened) {
                  unawaited(AnalyticsService.instance
                      .logNavigationStart(mode: 'google_maps'));
                }
              },
              icon: const Icon(Icons.navigation_rounded, size: 16),
              label: Text(context.l10n.youbikeNavigate),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.infoContainer,
                foregroundColor: colors.info,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.roundedLg,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl20),

        // 主要數據卡片 (可借 / 可還)
        Row(
          children: [
            _buildMetricTile(
              context,
              icon: Icons.pedal_bike,
              color: colors.success,
              title: context.l10n.youbikeAvailableBikes,
              value: data.availableRentBikes.toString(),
              unit: context.l10n.youbikeUnitBikes,
            ),
            const SizedBox(width: AppSpacing.md),
            _buildMetricTile(
              context,
              icon: Icons.local_parking,
              color: colors.info,
              title: context.l10n.youbikeAvailableDocks,
              value: data.availableReturnBikes.toString(),
              unit: context.l10n.youbikeUnitDocks,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // 總車柱與進度條區塊
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: colors.mutedBackground,
            borderRadius: AppRadius.roundedLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.youbikeTotalDocks(totalDocks),
                    style: TextStyle(
                      fontSize: AppTypography.labelMedium,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.pedal_bike,
                          size: 14, color: colors.textPrimary),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${data.generalBikes}',
                        style: TextStyle(
                          fontSize: AppTypography.bodySmall,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Icon(Icons.electric_bike, size: 14, color: colors.info),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${data.electricBikes}',
                        style: TextStyle(
                          fontSize: AppTypography.bodySmall,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: occupancyRate,
                  minHeight: 8,
                  backgroundColor: colors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.info),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // 地址與更新時間
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: colors.cardBackground,
            borderRadius: AppRadius.roundedLg,
            border: Border.all(color: colors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 18, color: colors.textHint),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      pickLocalized(context,
                          zh: station.stationAddress.zhTw,
                          en: station.stationAddress.en),
                      style: TextStyle(
                        fontSize: AppTypography.bodySmall,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 18, color: colors.success),
                  const SizedBox(width: AppSpacing.sm),
                  // 原「詳情 >」沒有任何動作，看起來像連結卻點不到，已移除。
                  Expanded(
                    child: Text(
                      context.l10n.youbikeServiceNormal,
                      style: TextStyle(
                        fontSize: AppTypography.bodySmall,
                        color: colors.success,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // ─── 到站預測（新增）───
        BikePredictionCard(stationUID: station.stationUID),
        const SizedBox(height: AppSpacing.md),

        // 跨交通轉乘：站點頁列出附近公車站，可直接跳到公車站牌頁。
        AppButton(
          label: context.l10n.transferNearbyBusTitle,
          icon: Icons.directions_bus_rounded,
          variant: AppButtonVariant.tonal,
          expand: true,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => YouBikeStationPage(
                bike: NearbyBike(
                  station: station,
                  availability: data,
                  distanceMeters: 0,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.xl),

        // 周邊其他站點
        if (nearbyStations.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.youbikeNearbyStations,
                style: TextStyle(
                  fontSize: AppTypography.bodyLarge,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                context.l10n.youbikeLiveStatus,
                style: TextStyle(
                  fontSize: AppTypography.bodySmall,
                  color: colors.textHint,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: nearbyStations.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) {
                final item = nearbyStations[index];
                final s = item['station'] as YouBikeStation;
                final dist = item['distance'] as double;
                return GestureDetector(
                  onTap: () => _updateSelectedStation(s),
                  child: Container(
                    width: 160,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.mutedBackground,
                      borderRadius: AppRadius.roundedLg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                pickLocalized(context,
                                    zh: s.stationName.zhTw,
                                    en: s.stationName.en),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: colors.textPrimary,
                                  fontSize: AppTypography.bodyMedium,
                                ),
                              ),
                            ),
                            Text(
                              _formatDistance(dist),
                              style: TextStyle(
                                  fontSize: 11, color: colors.textHint),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        // 原本把總車柱數顯示成「可借 N 台」，並寫死「24 位」可還；
                        // 周邊站點沒有即時資料，改為只顯示總車柱數。
                        Row(
                          children: [
                            Icon(Icons.local_parking,
                                size: 14, color: colors.info),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                context.l10n
                                    .youbikeCapacityShort(s.bikesCapacity),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: AppTypography.bodySmall,
                                    color: colors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String value,
    required String unit,
  }) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: AppRadius.roundedLg,
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: AppTypography.labelMedium,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: AppTypography.headlineLarge,
                    fontWeight: FontWeight.w800,
                    color: color,
                    height: 1.0,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    unit,
                    style: TextStyle(
                      fontSize: AppTypography.labelMedium,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

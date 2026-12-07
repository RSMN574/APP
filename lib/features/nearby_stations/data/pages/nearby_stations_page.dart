import 'package:com.rsmn574.app/core/widgets/favorite_station_button.dart';
import 'package:com.rsmn574.app/core/transit/favorite_station_mode.dart';
import '../widgets/nearby_hsr_section.dart';
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/core/widgets/app_custom_bar.dart';
import 'package:com.rsmn574.app/firebase/analytics_service.dart';
import 'package:com.rsmn574.app/firebase/remote_config_service.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_stop_time_formatter.dart';
import 'package:com.rsmn574.app/core/widgets/arrival_chip.dart';
import 'dart:async';
import 'dart:convert';
import 'package:animated_list_plus/animated_list_plus.dart';
import 'package:animated_list_plus/transitions.dart';
import 'package:flutter/material.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';

import '../../../../const/regular_class.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/lifecycle/app_lifecycle_diagnostics.dart';
import '../../../metro/data/model/metro_models.dart';
import '../../../metro/data/repositories/metro_data_repository.dart';
import '../../../metro/data/state/metro_nearby_view_model.dart';
import '../state/nearby_metro_view_model.dart';
import '../widgets/nearby_metro_section.dart';
import '../../../metro/data/repositories/metro_station_board_repository.dart';
import '../services/nearby_departure_service.dart';
import '../state/nearby_departures_view_model.dart';
import '../widgets/nearby_fastest_section.dart';
import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import '../../../../core/utils/convert.dart';
import '../../../../core/widgets/map.dart';
import '../../../../core/location/district_lookup_service.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/widgets/tab.dart';
import 'package:com.rsmn574.app/models/bus_route.dart';
import '../../../bus/data/model/bus_station_model.dart';
import '../../../bus/data/pages/bus_stop_info_page.dart';
import '../../../bus/data/pages/bus_time_page.dart';
import '../../../bus/data/widgets/bubble.dart';
import '../../../railway/data/pages/train_page.dart';
import '../model/nearby_station_result.dart';
import '../state/nearby_stations_provider.dart';
import 'package:com.rsmn574.app/const/app_colors.dart';
import 'package:com.rsmn574.app/const/app_design_tokens.dart';
import 'package:com.rsmn574.app/const/transit_brand_colors.dart';
import 'package:com.rsmn574.app/core/location/distance_format.dart';
import '../widgets/nearby_station_card.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';
import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';

// Top-level / State shared Notifiers
final ValueNotifier<List<String>> _stationIDs = ValueNotifier<List<String>>([]);
final ValueNotifier<String> _selectStationID = ValueNotifier<String>('');
final ValueNotifier<String> _selectStationGroupID = ValueNotifier<String>('');
final ValueNotifier<Set<Marker>> _markers = ValueNotifier<Set<Marker>>({});
final ValueNotifier<String> _stopName = ValueNotifier<String>('');
String _stopNameEn = '';
final ValueNotifier<String> _tabSelect = ValueNotifier<String>('bus');
final ValueNotifier<int> _indexNotifier = ValueNotifier<int>(0);
final ValueNotifier<SortType> _sortNotifier =
    ValueNotifier<SortType>(SortType.timeAsc);

final GlobalKey<_NearbyStationsPageState> mapKey = GlobalKey();

String _localizedName(BuildContext context, dynamic names,
    {String fallback = ''}) {
  if (names is! Map) return fallback;
  final isEnglish = Localizations.localeOf(context).languageCode == 'en';
  final preferred = names[isEnglish ? 'En' : 'Zh_tw']?.toString() ?? '';
  if (preferred.trim().isNotEmpty) return preferred;
  final other = names[isEnglish ? 'Zh_tw' : 'En']?.toString() ?? '';
  return other.trim().isNotEmpty ? other : fallback;
}

class NearbyStationsPage extends StatefulWidget {
  const NearbyStationsPage({Key? key}) : super(key: key);

  @override
  _NearbyStationsPageState createState() => _NearbyStationsPageState();
}

class _NearbyStationsPageState extends State<NearbyStationsPage>
    implements LifecycleAware {
  /// QA B22：先前固定查詢臺中市，其他縣市的附近站牌無法顯示到站資訊。
  String get _currentTdxCity => context.read<CityProvider>().tdxCode;

  GoogleMapController? _mapController;
  Future<List<BusStationInfo>>? _futureNearStations;
  final DraggableScrollableController _scrollController =
      DraggableScrollableController();
  MarkerProvider? _markerProvider;

  /// 附近站點資料入口（Page → Provider → Repository → Services）。
  final NearbyStationsProvider _nearby = NearbyStationsProvider();

  /// 捷運分頁：與捷運頁共用 App 層級的捷運資料層（目錄、距離排序、到站看板）。
  late final NearbyMetroViewModel _metro;

  /// 「最快」分頁：跨交通工具、扣除步行時間後最快能搭上的班次。
  late final NearbyDeparturesViewModel _fastest;

  /// 捷運分頁點選的車站（第二頁顯示完整看板）。
  (MetroCatalog, NearbyMetroStation)? _selectedMetro;

  GoogleMapController? get mapController => _mapController;

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
  }

  Future<void> _updateFutureNearStations({bool force = false}) async {
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);
    setState(() {
      _futureNearStations = _nearby.busStations(
        locationProvider.latitude,
        locationProvider.longitude,
        force: force,
      );
    });
  }

  bool _isRefreshingAfterResume = false;
  int _lifecycleRefreshSeq = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = context.read<LifecycleCoordinator>()..register(this);
    _metro = NearbyMetroViewModel(
      repository: context.read<MetroDataRepository>(),
      location: context.read<LocationService>(),
      limit: AppRemoteConfig.nearbyMetroLimit,
    );
    _fastest = NearbyDeparturesViewModel(
      service: NearbyDepartureService(DefaultNearbyDepartureSources(
        metroData: context.read<MetroDataRepository>(),
        metroBoards: context.read<MetroStationBoardRepository>(),
      )),
      lifecycle: _lifecycle,
    );
    _busInit();
    _tabSelect.addListener(_handleTabSelectChange);
    _selectStationID.addListener(_updateMarkerStyle);
  }

  void _busInit() async {
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);
    // 1. 先反查 GPS 所在城市（若尚未有）
    if (!locationProvider.hasCity) {
      // 定位與行政區查詢統一由 core/location 服務處理。
      final location = context.read<LocationService>();
      final districts = context.read<DistrictLookupService>();
      final result =
          await location.current(allowLastKnown: const Duration(minutes: 10));
      final fix = result.fix;
      if (fix != null) {
        locationProvider.setLocation(fix.latitude, fix.longitude);
        try {
          final info = await districts.lookup(
              latitude: fix.latitude, longitude: fix.longitude);
          if (info != null) {
            locationProvider.setDistrict(
                city: info.cityCode, district: info.district);
          }
        } catch (e) {
          debugPrint('[Nearby] district lookup failed: $e');
        }
      }
      if (!mounted) return;
    }

    final city = locationProvider.city;
    if (city.isEmpty) {
      debugPrint('無法取得 GPS 所在城市，附近站牌暫不載入');
      return;
    }

    _futureNearStations = _nearby.busStations(
      locationProvider.latitude,
      locationProvider.longitude,
    );
    // 「最快」分頁可能在定位完成前就已顯示（當時座標無效），定位後補載入。
    if (_tabSelect.value == 'fastest') {
      unawaited(_fastest.update(
          locationProvider.latitude, locationProvider.longitude));
    }
    final stations = await _nearby.loadBusMarkerStations(
      locationProvider.latitude,
      locationProvider.longitude,
    );
    if (mounted && stations != null) {
      _loadBusMarkers(stations);
    }
  }

  Future<void> _handleTabSelectChange({bool force = false}) async {
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);
    final lat = locationProvider.latitude;
    final lon = locationProvider.longitude;
    // 只有「最快」分頁顯示時才定時刷新。
    _fastest.setActive(_tabSelect.value == 'fastest');
    // 此函式掛在分頁 listener 上（非同步、沒有人 await）：地圖 Marker 載入失敗時必須在此攔截，
    // 否則成為未處理例外。清單區塊由各自的 FutureBuilder 顯示錯誤與重試。
    try {
      await _loadTabMarkers(lat, lon, force: force);
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'nearby', reason: 'tab_markers'));
    }
  }

  Future<void> _loadTabMarkers(double lat, double lon,
      {required bool force}) async {
    if (_tabSelect.value == 'fastest') {
      if (!force) unawaited(AppAnalytics.logFeatureOpened('nearby_fastest'));
      unawaited(_fastest.update(lat, lon));
      // 地圖仍顯示附近公車站牌。
      final stations =
          await _nearby.loadBusMarkerStations(lat, lon, force: force);
      if (mounted && stations != null && _tabSelect.value == 'fastest') {
        _loadBusMarkers(stations);
      }
    } else if (_tabSelect.value == "bus") {
      await _updateFutureNearStations(force: force);
      final stations =
          await _nearby.loadBusMarkerStations(lat, lon, force: force);
      if (mounted && stations != null) {
        _loadBusMarkers(stations);
      }
    } else if (_tabSelect.value == "metro") {
      // 只記錄功能代碼；不記錄座標或站名。
      if (!force) unawaited(AppAnalytics.logFeatureOpened('nearby_metro'));
      await _metro.update(lat, lon, refresh: force);
      if (mounted && _tabSelect.value == "metro") {
        _loadMarkers(_metro.markerResults);
      }
    } else if (_tabSelect.value == "train" || _tabSelect.value == "HSR") {
      final type = _tabSelect.value == "train"
          ? NearbyStationType.train
          : NearbyStationType.hsr;
      final stations =
          await _nearby.loadMarkerStations(type, lat, lon, force: force);
      if (mounted && stations != null) {
        _loadMarkers(stations);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _markerProvider = Provider.of<MarkerProvider>(context, listen: false);
  }

  // 生命週期由 LifecycleCoordinator 派發；背景超過 60 秒才重新定位與刷新附近站牌。
  LifecycleCoordinator? _lifecycle;

  @override
  void onAppBackground() {}

  @override
  void onAppForeground(Duration backgroundFor) {
    if (!mounted || backgroundFor < const Duration(seconds: 60)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_refreshAfterResume());
    });
  }

  Future<void> _refreshAfterResume() async {
    if (_isRefreshingAfterResume) return;
    _isRefreshingAfterResume = true;
    final seq = ++_lifecycleRefreshSeq;
    final diagnostics = AppLifecycleDiagnostics.instance;
    final resumeId = diagnostics.currentResumeId;
    final sw = Stopwatch()..start();
    diagnostics.logResumeStage(resumeId, 'data refresh started');
    try {
      final result = await context.read<LocationService>().current(
          requestPermission: false, allowLastKnown: const Duration(minutes: 2));
      if (!mounted || seq != _lifecycleRefreshSeq) return;
      final position = result.fix;

      if (position != null) {
        Provider.of<LocationProvider>(context, listen: false)
            .setLocation(position.latitude, position.longitude);
      }

      await _handleTabSelectChange(force: true);
      diagnostics.setGpsState(position == null ? 'unchanged' : 'ready');
      diagnostics.logResumeStage(
        resumeId,
        'data refresh completed',
        elapsedMs: sw.elapsedMilliseconds,
      );
    } catch (error, stackTrace) {
      debugPrint('Nearby stations resume refresh failed: $error');
      diagnostics.logResumeStage(
        AppLifecycleDiagnostics.instance.currentResumeId,
        'data refresh failed',
        elapsedMs: sw.elapsedMilliseconds,
        error: error,
        stackTrace: stackTrace,
      );
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      if (seq == _lifecycleRefreshSeq) {
        _isRefreshingAfterResume = false;
      }
    }
  }

  @override
  void dispose() {
    ++_lifecycleRefreshSeq;
    _lifecycle?.unregister(this);
    _tabSelect.removeListener(_handleTabSelectChange);
    _selectStationID.removeListener(_updateMarkerStyle);
    _scrollController.dispose();
    _markerProvider?.setMarkers({});
    _nearby.dispose();
    _metro.dispose();
    _fastest.dispose();
    super.dispose();
  }

  int _markerTapSeq = 0;

  Future<void> _loadBusMarkers(List<BusStationInfo>? stations) async {
    if (stations == null || stations.isEmpty) {
      debugPrint('Stations data is empty.');
      return;
    }

    final Set<Marker> markers = {};

    for (var station in stations) {
      final marker = Marker(
        markerId: MarkerId(station.stationID),
        position: LatLng(station.positionLat, station.positionLon),
        infoWindow: InfoWindow(
          title: _localizedName(context, {
            "Zh_tw": station.stationNameZh,
            "En": station.stationNameEn,
          }),
          snippet: station.stationID,
        ),
        onTap: () async {
          final stopName = station.stationNameZh;
          final stopID = station.stationID;
          final stationGroupID = station.stationGroupID;
          final tapSeq = ++_markerTapSeq;

          try {
            final data = await _nearby.busStopGroup(stopName, _currentTdxCity);
            if (tapSeq != _markerTapSeq) return;
            final stationIDs = data
                .map((item) => item['StationID']?.toString())
                .whereType<String>()
                .where((id) => id.isNotEmpty)
                .toList();

            if (stationIDs.isEmpty) return;

            if (!mounted) return;

            if (_isSameStationGroup(_stationIDs.value, stationIDs)) {
              _selectStationID.value = stopID;
            } else {
              if (_indexNotifier.value > 0) {
                _indexNotifier.value--;
                _NearbyStationsPageState._clearMarkerStyle();
                _stationIDs.value = [];
                _stopName.value = "";
                _selectStationID.value = "";
                _selectStationGroupID.value = "";
              }
              _stopName.value = stopName;
              _stopNameEn = station.stationNameZh;
              _selectStationGroupID.value = stationGroupID;
              _stationIDs.value = stationIDs;
              _selectStationID.value = stopID;
            }

            _indexNotifier.value = 1;

            _mapController?.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(
                  target: LatLng(station.positionLat, station.positionLon),
                  zoom: 19.0,
                ),
              ),
            );
          } catch (e) {
            debugPrint('Error loading bus station info: $e');
          }
        },
      );
      markers.add(marker);
    }
    _markers.value = markers;
    _updateMarkerStyle();
  }

  bool _isSameStationGroup(List<String>? oldList, List<String>? newList) {
    if ((oldList == null || oldList.isEmpty) &&
        (newList == null || newList.isEmpty)) {
      return false;
    }
    if (oldList == null ||
        oldList.isEmpty ||
        newList == null ||
        newList.isEmpty) {
      return false;
    }
    if (oldList.length != newList.length) return false;

    final sortedOld = List.of(oldList)..sort();
    final sortedNew = List.of(newList)..sort();

    for (int i = 0; i < sortedOld.length; i++) {
      if (sortedOld[i] != sortedNew[i]) return false;
    }
    return true;
  }

  Future<void> _loadMarkers(List<NearbyStationResult>? stations) async {
    if (stations == null || stations.isEmpty) {
      debugPrint('Stations data is empty.');
      return;
    }

    final Set<Marker> markers = {};

    for (final station in stations) {
      markers.add(Marker(
        markerId: MarkerId(station.id),
        position: LatLng(station.latitude, station.longitude),
        infoWindow: InfoWindow(
          title: _localizedName(context, station.names),
          snippet: station.id,
        ),
      ));
    }

    _markers.value = markers;
  }

  static void _updateMarkerStyle() {
    _markers.value = _markers.value.map((marker) {
      if (marker.markerId.value == _selectStationID.value) {
        return marker.copyWith(
          iconParam: BitmapDescriptor.defaultMarkerWithHue(190.0),
        );
      } else {
        return marker.copyWith(
          iconParam: BitmapDescriptor.defaultMarker,
        );
      }
    }).toSet();
  }

  static void _clearMarkerStyle() {
    _markers.value = _markers.value.map((marker) {
      return marker.copyWith(
        iconParam: BitmapDescriptor.defaultMarker,
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NearbyStationsProvider>.value(
      value: _nearby,
      child: Builder(builder: _buildPage),
    );
  }

  Widget _buildPage(BuildContext context) {
    final locationProvider = Provider.of<LocationProvider>(context);
    final screenHeight = MediaQuery.of(context).size.height;
    const appBarHeight = kToolbarHeight;
    const bottomNavBarHeight = kBottomNavigationBarHeight;
    final mapHeight =
        screenHeight - (screenHeight * 0.2) - appBarHeight - bottomNavBarHeight;

    return PopScope(
      canPop: _indexNotifier.value == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _indexNotifier.value > 0) {
          _indexNotifier.value--;
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: SizedBox(
                height: mapHeight,
                child: ValueListenableBuilder<Set<Marker>>(
                  valueListenable: _markers,
                  builder: (context, markers, child) {
                    return map(
                      markers: markers,
                      onMapCreated: (GoogleMapController controller) {
                        _mapController = controller;
                      },
                      // 定位按鈕成功後以新位置重新載入附近站牌。
                      onLocated: (_) async {
                        if (_tabSelect.value == 'fastest') {
                          final loc = Provider.of<LocationProvider>(context,
                              listen: false);
                          unawaited(
                              _fastest.update(loc.latitude, loc.longitude));
                        }
                        await _updateFutureNearStations(force: true);
                      },
                    );
                  },
                ),
              ),
            ),

            DraggableScrollableSheet(
              controller: _scrollController,
              initialChildSize: 0.43,
              minChildSize: 0.3,
              maxChildSize: 0.96,
              builder:
                  (BuildContext context, ScrollController scrollController) {
                // 拖曳把手放在面板內最上方、整條寬度可拖：原本位於面板外（top: -10），
                // Stack 不會對自身範圍外的子元件做點擊判定，把手看得到卻拖不動；
                // 橫向時清單區被底部導覽列蓋住，面板因此完全無法拉高。
                final handle = Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 24,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragUpdate: (details) {
                      double delta = details.primaryDelta! /
                          MediaQuery.of(context).size.height;
                      final currentSize = _scrollController.isAttached
                          ? _scrollController.size
                          : 0.43;
                      // 與 minChildSize／maxChildSize 一致；拖曳時直接跟手（jumpTo），
                      // 每個事件都 animateTo 會互相取消，實機上面板幾乎不動。
                      double newSize = (currentSize - delta).clamp(0.3, 0.96);
                      if (_scrollController.isAttached) {
                        _scrollController.jumpTo(newSize);
                      }
                    },
                    child: Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .outline
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(2.5),
                        ),
                      ),
                    ),
                  ),
                );
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 800,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: ValueListenableBuilder<int>(
                        valueListenable: _indexNotifier,
                        builder: (context, index, child) {
                          return IndexedStack(
                            index: index,
                            children: <Widget>[
                              TabWidget(
                                items: [
                                  context.l10n.nearbyFastestTab,
                                  AppLocalizations.of(context)!.text_415,
                                  AppLocalizations.of(context)!.text_416,
                                  AppLocalizations.of(context)!.text_417,
                                  AppLocalizations.of(context)!.text_418
                                ],
                                icons: const [
                                  Icons.bolt_rounded,
                                  Icons.directions_bus,
                                  Icons.subway,
                                  Icons.train,
                                  Icons.directions_railway
                                ],
                                id: const [
                                  "fastest",
                                  "bus",
                                  "metro",
                                  "train",
                                  "HSR"
                                ],
                                buildPageView: (context, controller) {
                                  return PageView.builder(
                                    itemCount: 5,
                                    controller: controller,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemBuilder: (context, pageIndex) {
                                      switch (pageIndex - 1) {
                                        case -1:
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            if (_tabSelect.value != 'fastest') {
                                              _tabSelect.value = 'fastest';
                                            }
                                          });
                                          return NearbyFastestSection(
                                            viewModel: _fastest,
                                            scrollController: scrollController,
                                            onTap: _openFastestDeparture,
                                          );
                                        case 0:
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            if (_tabSelect.value != "bus") {
                                              _tabSelect.value = "bus";
                                            }
                                          });
                                          return SingleChildScrollView(
                                            controller: scrollController,
                                            padding: const EdgeInsets.only(
                                                bottom: kNearbyFabClearance),
                                            child: FutureBuilder<
                                                List<BusStationInfo>>(
                                              future: _futureNearStations,
                                              builder: (context, snapshot) {
                                                if (snapshot.connectionState ==
                                                    ConnectionState.waiting) {
                                                  return Center(
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 40),
                                                      child:
                                                          LoadingAnimationWidget
                                                              .stretchedDots(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurface,
                                                        size: 40,
                                                      ),
                                                    ),
                                                  );
                                                }

                                                if (snapshot.hasError) {
                                                  return Center(
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        const SizedBox(
                                                            height: 40),
                                                        Text(
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .text_419,
                                                          style: TextStyle(
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .onSurfaceVariant,
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 16),
                                                        ElevatedButton.icon(
                                                          onPressed: () {
                                                            _updateFutureNearStations(
                                                                force: true);
                                                          },
                                                          icon: Icon(
                                                              Icons.refresh,
                                                              color: Theme.of(
                                                                      context)
                                                                  .colorScheme
                                                                  .onSurface),
                                                          label: Text(
                                                            AppLocalizations.of(
                                                                    context)!
                                                                .text_420,
                                                            style: TextStyle(
                                                                color: Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .onSurface,
                                                                fontSize: 14),
                                                          ),
                                                          style: ElevatedButton
                                                              .styleFrom(
                                                            backgroundColor:
                                                                Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .surface,
                                                            foregroundColor:
                                                                Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .onSurface,
                                                            elevation: 3,
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        20,
                                                                    vertical:
                                                                        12),
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12),
                                                            ),
                                                            shadowColor:
                                                                Colors.black12,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }

                                                if (snapshot.hasData &&
                                                    snapshot.data != null &&
                                                    snapshot.data!.isNotEmpty) {
                                                  final Map<
                                                          String,
                                                          List<
                                                              Map<String,
                                                                  dynamic>>>
                                                      groupedStations = {};
                                                  final Map<String, String>
                                                      stationNamesEn = {};
                                                  for (var station
                                                      in snapshot.data!) {
                                                    String stationName =
                                                        station.stationNameZh;

                                                    if (!groupedStations
                                                        .containsKey(
                                                            stationName)) {
                                                      groupedStations[
                                                          stationName] = [];
                                                    }
                                                    groupedStations[
                                                            stationName]!
                                                        .add(station.toJson());
                                                  }

                                                  final List<
                                                          Map<String, dynamic>>
                                                      result = groupedStations
                                                          .entries
                                                          .map((entry) {
                                                    return {
                                                      "StationGroup": {
                                                        "StationGroupName": {
                                                          "Zh_tw": entry.key,
                                                          "En": stationNamesEn[
                                                              entry.key]
                                                        },
                                                        "Stations": entry.value
                                                      }
                                                    };
                                                  }).toList();

                                                  return Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical:
                                                            AppSpacing.sm),
                                                    child: Column(
                                                      children: result
                                                          .map((station) =>
                                                              _stationCard(
                                                                  station:
                                                                      station))
                                                          .toList(),
                                                    ),
                                                  );
                                                }

                                                return Container(
                                                  margin: const EdgeInsets.only(
                                                      top: 20),
                                                  child: Center(
                                                    child: Text(
                                                      AppLocalizations.of(
                                                              context)!
                                                          .text_419,
                                                      style: TextStyle(
                                                          color: Theme.of(
                                                                  context)
                                                              .colorScheme
                                                              .onSurfaceVariant,
                                                          fontSize: 16),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          );
                                        case 1:
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            if (_tabSelect.value != "metro") {
                                              _tabSelect.value = "metro";
                                            }
                                          });
                                          return SingleChildScrollView(
                                            controller: scrollController,
                                            padding: const EdgeInsets.only(
                                                bottom: kNearbyFabClearance),
                                            child: NearbyMetroList(
                                              viewModel: _metro,
                                              onStationTap: _openMetroStation,
                                              onRetry: () =>
                                                  _handleTabSelectChange(
                                                      force: true),
                                            ),
                                          );
                                        case 2:
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            if (_tabSelect.value != "train") {
                                              _tabSelect.value = "train";
                                            }
                                          });
                                          return SingleChildScrollView(
                                            controller: scrollController,
                                            padding: const EdgeInsets.only(
                                                bottom: kNearbyFabClearance),
                                            child: FutureBuilder<List<dynamic>>(
                                              future: _nearby.trainStations(
                                                locationProvider.latitude,
                                                locationProvider.longitude,
                                              ),
                                              builder: (context, snapshot) {
                                                if (snapshot.connectionState ==
                                                    ConnectionState.waiting) {
                                                  return Center(
                                                    child:
                                                        LoadingAnimationWidget
                                                            .stretchedDots(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurface,
                                                      size: 40,
                                                    ),
                                                  );
                                                } else if (snapshot.hasError) {
                                                  return Center(
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .text_419,
                                                          style: TextStyle(
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .onSurfaceVariant,
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 16),
                                                        ElevatedButton.icon(
                                                          onPressed: () {
                                                            setState(() {});
                                                          },
                                                          icon: Icon(
                                                              Icons.refresh,
                                                              color: Theme.of(
                                                                      context)
                                                                  .colorScheme
                                                                  .onSurface),
                                                          label: Text(
                                                            AppLocalizations.of(
                                                                    context)!
                                                                .text_420,
                                                            style: TextStyle(
                                                                color: Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .onSurface,
                                                                fontSize: 14),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                } else if (snapshot.hasData) {
                                                  return Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical:
                                                            AppSpacing.sm),
                                                    child: Column(
                                                      children: List.generate(
                                                        snapshot.data!.length,
                                                        (idx) {
                                                          final station =
                                                              snapshot
                                                                  .data![idx];
                                                          final nameMap = json
                                                              .decode(station[
                                                                  "StationName"]);
                                                          final distanceKm =
                                                              station[
                                                                  "distance"];
                                                          final town = station[
                                                                  "LocationTown"]
                                                              ?.toString();
                                                          return NearbyStationCard(
                                                            accent:
                                                                TransitBrandColors
                                                                    .readableOn(
                                                              TransitBrandColors
                                                                  .tra,
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .surfaceContainerLow,
                                                            ),
                                                            icon: Icons
                                                                .train_rounded,
                                                            title:
                                                                _localizedName(
                                                                    context,
                                                                    nameMap),
                                                            subtitle: [
                                                              station["StationID"]
                                                                  ?.toString(),
                                                              if (town !=
                                                                      null &&
                                                                  town.isNotEmpty)
                                                                town,
                                                            ]
                                                                .whereType<
                                                                    String>()
                                                                .join(' · '),
                                                            distance: distanceKm
                                                                    is num
                                                                ? formatDistance(
                                                                    context,
                                                                    distanceKm *
                                                                        1000)
                                                                : null,
                                                            trailing:
                                                                FavoriteStationButton(
                                                              mode:
                                                                  FavoriteStationMode
                                                                      .tra,
                                                              stationId: station[
                                                                      "StationID"]
                                                                  .toString(),
                                                              nameZh: nameMap
                                                                      is Map
                                                                  ? (nameMap['Zh_tw'] ??
                                                                          '')
                                                                      .toString()
                                                                  : _localizedName(
                                                                      context,
                                                                      nameMap),
                                                              nameEn: nameMap
                                                                      is Map
                                                                  ? nameMap[
                                                                          'En']
                                                                      ?.toString()
                                                                  : null,
                                                            ),
                                                            onTap: () {
                                                              DateTime today =
                                                                  DateTime
                                                                      .now();
                                                              DateTime
                                                                  todayDate =
                                                                  DateTime(
                                                                today.year,
                                                                today.month,
                                                                today.day,
                                                              );

                                                              Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder:
                                                                      (context) =>
                                                                          StationPage(
                                                                    stationName:
                                                                        nameMap[
                                                                            "Zh_tw"],
                                                                    stationNameEn:
                                                                        nameMap["En"]?.toString() ??
                                                                            '',
                                                                    stationID:
                                                                        station[
                                                                            "StationID"],
                                                                    datetime:
                                                                        todayDate,
                                                                  ),
                                                                ),
                                                              );
                                                            },
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  );
                                                } else {
                                                  return Container(
                                                    margin:
                                                        const EdgeInsets.only(
                                                            top: 20),
                                                    child: Center(
                                                      child: Text(
                                                        AppLocalizations.of(
                                                                context)!
                                                            .text_419,
                                                        style: TextStyle(
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .onSurfaceVariant,
                                                            fontSize: 16),
                                                      ),
                                                    ),
                                                  );
                                                }
                                              },
                                            ),
                                          );
                                        case 3:
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            if (_tabSelect.value != "HSR") {
                                              _tabSelect.value = "HSR";
                                            }
                                          });
                                          return NearbyHsrList(
                                            controller: scrollController,
                                            stations: _nearby.hsrStations(
                                              locationProvider.latitude,
                                              locationProvider.longitude,
                                            ),
                                            onRetry: () => setState(() {}),
                                          );
                                        default:
                                          return Center(
                                            child: Text(
                                                AppLocalizations.of(context)!
                                                    .text_422),
                                          );
                                      }
                                    },
                                  );
                                },
                              ),
                              _buildDraggableScrollableSheetPageTwo(
                                  scrollController),
                            ],
                          );
                        },
                      ),
                    ),
                    handle,
                  ],
                );
              },
            ),

            // 重載按鈕：只在第一頁（站點清單）顯示；站牌詳情的標頭已有自己的重新整理，
            // 浮動鈕在那裡只會蓋住路線列右側（車牌與箭頭）。
            Positioned(
              bottom: 20,
              right: 20,
              child: ValueListenableBuilder<int>(
                valueListenable: _indexNotifier,
                builder: (context, pageIndex, fab) =>
                    pageIndex == 0 ? fab! : const SizedBox.shrink(),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      _handleTabSelectChange(force: true);
                    },
                    borderRadius: BorderRadius.circular(50),
                    splashColor:
                        Theme.of(context).colorScheme.primary.withOpacity(0.2),
                    highlightColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    child: Container(
                      width: 56,
                      height: 56,
                      padding: const EdgeInsets.all(14.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: context.appColors.shadow,
                            blurRadius: 12.0,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.refresh_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stationCard({required Map<String, dynamic> station}) {
    final List<String> stationIDs =
        (station["StationGroup"]["Stations"] as List<dynamic>?)
                ?.map((s) => s["stationID"].toString())
                .toList() ??
            [];

    final firstStation = station["StationGroup"]["Stations"][0];

    void onCardTap() {
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
                firstStation["positionLat"], firstStation["positionLon"]),
            zoom: 19.0,
          ),
        ),
      );

      _stopName.value = station["StationGroup"]["StationGroupName"]["Zh_tw"];
      _stopNameEn =
          station["StationGroup"]["StationGroupName"]["En"]?.toString() ?? '';
      _stationIDs.value = stationIDs;
      _selectStationID.value = stationIDs.isEmpty ? '' : stationIDs.first;
      _indexNotifier.value = 1;
    }

    return GestureDetector(
      onTap: onCardTap,
      onHorizontalDragEnd: (details) {
        if (details.velocity.pixelsPerSecond.dx < -200) {
          if (_indexNotifier.value > 0) {
            _indexNotifier.value = 1;
          }
        }
      },
      child: NearbyStationCard(
        accent: Theme.of(context).colorScheme.primary,
        icon: Icons.directions_bus_rounded,
        title: _localizedName(
            context, station["StationGroup"]["StationGroupName"]),
        subtitle: stationIDs.join(' · '),
        onTap: onCardTap,
      ),
    );
  }

  /// 「最快」分頁點選公車班次：開啟該站牌的到站詳情（與公車分頁點選站牌相同的第二頁）。
  void _openFastestDeparture(CatchableDeparture item) {
    final d = item.departure;
    if (d.mode != TransitMode.bus) return;
    _stopName.value = d.stationNameZh;
    _stopNameEn = d.stationNameEn;
    _stationIDs.value = [d.stationId];
    _selectStationID.value = d.stationId;
    _indexNotifier.value = 1;
  }

  void _openMetroStation(MetroCatalog catalog, NearbyMetroStation station) {
    final group = station.group;
    if (group.lat != null && group.lon != null) {
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(group.lat!, group.lon!), zoom: 17.0),
        ),
      );
    }
    setState(() => _selectedMetro = (catalog, station));
    _stopName.value = group.name.zh ?? group.name.en ?? '';
    _stopNameEn = group.name.en ?? '';
    _stationIDs.value = [group.id];
    _indexNotifier.value = 1;
  }

  /// 捷運車站詳情的 X：與公車站牌詳情的 X 相同，回到第一頁並清除選取狀態。
  void _closeMetroStation() {
    if (_indexNotifier.value > 0) {
      _indexNotifier.value--;
      _NearbyStationsPageState._clearMarkerStyle();
      _stationIDs.value = [];
      _stopName.value = "";
      _selectStationID.value = "";
      _selectStationGroupID.value = "";
    }
  }

  Widget _buildDraggableScrollableSheetPageTwo(
      ScrollController scrollController) {
    // 「最快」分頁點公車班次也開站牌到站詳情（_openFastestDeparture）。
    if (_tabSelect.value == "bus" || _tabSelect.value == "fastest") {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: PrimaryScrollController(
          controller: scrollController,
          child: BusStopList(
            _stopName.value,
            key: ValueKey(_stopName.value),
          ),
        ),
      );
    } else if (_tabSelect.value == "metro") {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: PrimaryScrollController(
          controller: scrollController,
          child: _selectedMetro == null
              ? Center(child: Text(AppLocalizations.of(context)!.text_422))
              : NearbyMetroStationDetail(
                  catalog: _selectedMetro!.$1,
                  station: _selectedMetro!.$2,
                  onClose: _closeMetroStation,
                ),
        ),
      );
    } else {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: PrimaryScrollController(
          controller: scrollController,
          child: Center(child: Text(AppLocalizations.of(context)!.text_422)),
        ),
      );
    }
  }
}

class BusStopList extends StatefulWidget {
  final String stop;

  const BusStopList(this.stop, {super.key});

  @override
  State<StatefulWidget> createState() => _BusStopListState();
}

class _BusStopListState extends State<BusStopList>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin<BusStopList> {
  /// QA B22：先前固定查詢臺中市，其他縣市的附近站牌無法顯示到站資訊。
  /// 附近站牌的城市 = GPS 實際所在城市（TDX City），不是使用者手動選的 CityProvider
  String get _currentTdxCity {
    final city = context.read<LocationProvider>().city;
    return city; // 可能是空字串，呼叫端要處理
  }

  final StreamController<List<Map<String, dynamic>>> _streamController =
      StreamController.broadcast();
  late final TabController _tabController;

  // 緩存整體的 Future
  Future<List<Map<String, dynamic>>>? _dataFuture;
  // 記錄上一次的站點群組 ID，用於判斷是否需要重新載入
  String? _lastGroupID;
  late final NearbyStationsProvider _nearby;
  // 緩存每個 Tab 處理後的資料，避免滑動時閃爍 Loading
  final Map<String, Future<List<Map<String, dynamic>>>> _tabDataCache = {};

  @override
  void initState() {
    super.initState();

    _nearby = context.read<NearbyStationsProvider>();
    _lastGroupID = _selectStationGroupID.value;
    _dataFuture = _loadData();

    int initialIndex = _stationIDs.value.indexOf(_selectStationID.value);
    if (initialIndex == -1) initialIndex = 0;

    _tabController = TabController(
      length: _stationIDs.value.length,
      vsync: this,
      initialIndex: initialIndex,
    );

    _selectStationID.addListener(_onSelectStationChanged);
    _selectStationGroupID.addListener(_onGroupChanged);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _stationIDs.value.isEmpty) return;
      final ids = _stationIDs.value;
      if (!ids.contains(_selectStationID.value)) {
        _selectStationID.value = ids[_tabController.index];
      }
    });
  }

  void _onGroupChanged() {
    final currentGroupID = _selectStationGroupID.value;
    // 只有當「站點群組 ID」改變時，才重新載入資料並清空 Tab 快取
    if (_lastGroupID != currentGroupID) {
      _lastGroupID = currentGroupID;
      setState(() {
        _tabDataCache.clear();
        _dataFuture = _loadData();
      });
    }
  }

  void _onTabChanged() {
    final ids = _stationIDs.value;
    final index = _tabController.index;
    if (!mounted ||
        ids.length != _tabController.length ||
        index >= ids.length) {
      return;
    }
    if (_selectStationID.value != ids[index]) {
      _selectStationID.value = ids[index];
    }
  }

  void _onSelectStationChanged() {
    if (!mounted || _stationIDs.value.isEmpty) return;

    final index = _stationIDs.value.indexOf(_selectStationID.value);
    if (index != -1 &&
        index < _tabController.length &&
        index != _tabController.index) {
      _tabController.animateTo(index);
    }
  }

  @override
  void dispose() {
    _selectStationID.removeListener(_onSelectStationChanged);
    _selectStationGroupID.removeListener(_onGroupChanged);
    _tabController.removeListener(_onTabChanged);
    _streamController.close();
    _tabController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _loadData() async {
    return await fetchBusStopInfo();
  }

  Future<List<Map<String, dynamic>>> _processData(
    String stationID,
    List<Map<String, dynamic>> stopEstimatedTime,
  ) async {
    try {
      final routeMap = <String, Map<String, dynamic>>{};

      for (final item in stopEstimatedTime) {
        if (item["StationID"] != stationID) continue;

        final routeNameObj = item["RouteName"];
        String? routeName;

        if (routeNameObj is Map<String, dynamic>) {
          routeName = routeNameObj["Zh_tw"] as String?;
        } else if (routeNameObj is String) {
          routeName = routeNameObj;
        }

        final direction = item["Direction"];
        if (routeName == null || routeName.isEmpty) continue;

        final routeKey = "${routeName}_$direction";
        final currentTime = _parseTimeToMinutes(item["time"]);

        final existing = routeMap[routeKey];
        if (existing == null ||
            (currentTime != -1 &&
                currentTime < _parseTimeToMinutes(existing["time"]))) {
          routeMap[routeKey] = item;
        }
      }

      final stationData = routeMap.values.toList();
      if (stationData.isEmpty) return [];

      final routeNames = <String>{};
      for (final item in stationData) {
        final routeNameObj = item["RouteName"];
        String? routeName;
        if (routeNameObj is Map<String, dynamic>) {
          routeName = routeNameObj["Zh_tw"] as String?;
        } else if (routeNameObj is String) {
          routeName = routeNameObj;
        }

        if (routeName != null && routeName.isNotEmpty) {
          routeNames.add(routeName);
        }
      }

      final Map<String, Map<String, dynamic>> routeInfoCache =
          await _nearby.routeInfoByNames(routeNames, _currentTdxCity);

      final List<Map<String, dynamic>> processedData = [];

      for (final item in stationData) {
        final routeNameObj = item["RouteName"];
        String? routeName;

        if (routeNameObj is Map<String, dynamic>) {
          routeName = routeNameObj["Zh_tw"] as String?;
        } else if (routeNameObj is String) {
          routeName = routeNameObj;
        }

        final direction = item["Direction"];
        if (routeName == null) continue;

        final resultItem = Map<String, dynamic>.from(item);
        final routeInfo = routeInfoCache[routeName];
        final hasValidInfo = routeInfo != null && routeInfo.isNotEmpty;

        if (!mounted) return [];
        final localizations = AppLocalizations.of(context)!;

        resultItem["RouteID"] = hasValidInfo
            ? (routeInfo["RouteID"]?.toString() ?? localizations.text_321)
            : localizations.text_321;

        String? departureName;
        String? destinationName;
        String? departureNameEn;
        String? destinationNameEn;

        if (hasValidInfo) {
          departureName = routeInfo["DepartureStopNameZh"]?.toString() ??
              routeInfo["DepartureStopName"]?.toString();
          destinationName = routeInfo["DestinationStopNameZh"]?.toString() ??
              routeInfo["DestinationStopName"]?.toString();
          departureNameEn = routeInfo["DepartureStopNameEn"]?.toString();
          destinationNameEn = routeInfo["DestinationStopNameEn"]?.toString();
        }

        resultItem["DepartureStopName"] =
            departureName ?? localizations.text_325;
        resultItem["DestinationStopName"] =
            destinationName ?? localizations.text_326;

        final isDirection1 = direction == 1;
        resultItem["from"] = isDirection1
            ? (destinationName ?? localizations.text_428)
            : (departureName ?? localizations.text_429);
        resultItem["to"] = isDirection1
            ? (departureName ?? localizations.text_429)
            : (destinationName ?? localizations.text_428);
        final toEn = isDirection1 ? departureNameEn : destinationNameEn;
        resultItem["toEn"] =
            (toEn != null && toEn.trim().isNotEmpty) ? toEn : null;

        processedData.add(resultItem);
      }

      return processedData;
    } catch (e) {
      debugPrint('Error processing data: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: AppLoadingIndicator(
              color: Theme.of(context).colorScheme.onSurface,
              size: 40,
            ),
          );
        }

        if (snapshot.hasError) {
          return AppErrorView(error: snapshot.error!);
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return Center(child: Text(AppLocalizations.of(context)!.text_430));
        }

        if (_stationIDs.value.isEmpty) {
          return const SizedBox();
        }

        final tabBarHeight = _stopTabBarHeight(context);
        final headerHeight = kToolbarHeight + tabBarHeight;

        final page = Column(
          children: [
            PreferredSize(
              preferredSize: Size.fromHeight(headerHeight),
              child: Container(
                // 高度 = 工具列 + 站位分頁列（分頁列高度隨系統字級增加）。
                height: headerHeight,
                decoration: BoxDecoration(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  color: Theme.of(context).colorScheme.surface,
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context)
                          .colorScheme
                          .outlineVariant
                          .withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: AppCustomBar(
                  automaticallyImplyLeading: false,
                  backgroundColor: Colors.transparent,
                  title: _localizedName(
                      context, {'Zh_tw': _stopName.value, 'En': _stopNameEn}),
                  leading: IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    icon: Icon(Icons.close_rounded,
                        color: Theme.of(context).colorScheme.onSurface),
                    onPressed: () {
                      if (_indexNotifier.value > 0) {
                        _indexNotifier.value--;
                        _NearbyStationsPageState._clearMarkerStyle();
                        _stationIDs.value = [];
                        _stopName.value = "";
                        _selectStationID.value = "";
                        _selectStationGroupID.value = "";
                      }
                    },
                  ),
                  actions: [
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.refresh_rounded, size: 20),
                        ),
                        onPressed: () {
                          setState(() {
                            _tabDataCache.clear();
                            _dataFuture = _loadData();
                          });
                        },
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: PopupMenuButton<String>(
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.more_vert_rounded, size: 20),
                        ),
                        color: Theme.of(context).colorScheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.outlineVariant,
                            width: 1,
                          ),
                        ),
                        itemBuilder: (BuildContext context) =>
                            <PopupMenuEntry<String>>[
                          _buildPopupMenuItem(
                            icon: Icons.info_outline_rounded,
                            title: AppLocalizations.of(context)!.text_333,
                            value: 'info',
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          _buildPopupMenuItem(
                            icon: Icons.favorite_border_rounded,
                            title: AppLocalizations.of(context)!.text_334,
                            value: 'favorite',
                            color: Theme.of(context).colorScheme.error,
                          ),
                          _buildPopupMenuItem(
                            icon: Icons.sort_rounded,
                            title: AppLocalizations.of(context)!.text_335,
                            value: 'sort',
                            color: context.appColors.success,
                          ),
                        ],
                        onSelected: (String action) async {
                          if (action == 'favorite') {
                            final output = await _nearby.addFavoriteStop(
                              stopName: widget.stop,
                              city: _currentTdxCity,
                            );

                            if (!mounted) return;

                            if (output == 100) {
                              QuickAlert.show(
                                context: context,
                                type: QuickAlertType.success,
                                text: AppLocalizations.of(context)!
                                    .nearStopSaved(widget.stop),
                              );
                            } else if (output == -1) {
                              QuickAlert.show(
                                context: context,
                                type: QuickAlertType.warning,
                                text: AppLocalizations.of(context)!
                                    .nearStopAlreadySaved(widget.stop),
                              );
                            } else if (output == 200) {
                              QuickAlert.show(
                                context: context,
                                type: QuickAlertType.error,
                                title: 'Oops...',
                                text: AppLocalizations.of(context)!.text_336,
                              );
                            }
                          } else if (action == 'sort') {
                            _showSortDialog(context);
                          }
                        },
                      ),
                    ),
                  ],
                  bottom: _buildTabBar(snapshot.data!, _tabController),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: List.generate(
                  _stationIDs.value.length,
                  (index) {
                    final stationID = _stationIDs.value[index];

                    _tabDataCache.putIfAbsent(
                      stationID,
                      () => _processData(stationID, snapshot.data!),
                    );

                    return FutureBuilder<List<Map<String, dynamic>>>(
                      future: _tabDataCache[stationID],
                      builder: (context, contentSnapshot) {
                        if (contentSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(
                            child: AppLoadingIndicator(
                              color: Theme.of(context).colorScheme.onSurface,
                              size: 40,
                            ),
                          );
                        }

                        if (contentSnapshot.hasError) {
                          return AppErrorView(
                              error: contentSnapshot.error!, compact: true);
                        }

                        final finalList = contentSnapshot.data ?? [];

                        return ValueListenableBuilder<SortType>(
                          valueListenable: _sortNotifier,
                          builder: (context, sortType, _) {
                            final sortedList = [...finalList];

                            switch (sortType) {
                              case SortType.nameAsc:
                                sortedList.sort(
                                  (a, b) =>
                                      getChineseName(a['RouteName']["Zh_tw"])
                                          .compareTo(getChineseName(
                                              b['RouteName']["Zh_tw"])),
                                );
                                break;
                              case SortType.nameDesc:
                                sortedList.sort(
                                  (a, b) =>
                                      getChineseName(b['RouteName']["Zh_tw"])
                                          .compareTo(getChineseName(
                                              a['RouteName']["Zh_tw"])),
                                );
                                break;
                              case SortType.timeAsc:
                                sortedList.sort(_timeAscComparator);
                                break;
                              case SortType.timeDesc:
                                sortedList.sort(_timeDescComparator);
                                break;
                            }

                            return _buildTabContentUI(sortedList);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        );

        // 橫向或面板拉得很低時，可用高度可能比標頭還矮：保留完整版面、超出部分裁切，
        // 使用者把面板往上拉就會看到（不會出現溢出錯誤）。
        return LayoutBuilder(
          builder: (context, constraints) {
            final minHeight = headerHeight + AppSizes.listItemHeight;
            if (!constraints.hasBoundedHeight ||
                constraints.maxHeight >= minHeight) {
              return page;
            }
            return ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: minHeight,
                maxHeight: minHeight,
                child: page,
              ),
            );
          },
        );
      },
    );
  }

  /// 站位分頁列（A／B…）高度：基準 60，系統字級放大時跟著增加，避免兩行文字被擠出。
  double _stopTabBarHeight(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(12);
    return 60 + (scaled - 12).clamp(0, 40) * 2.4;
  }

  PreferredSize _buildTabBar(
      List<Map<String, dynamic>> station, TabController tabController) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final barHeight = _stopTabBarHeight(context);
    return PreferredSize(
      preferredSize: Size.fromHeight(barHeight),
      child: Container(
        height: barHeight,
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.sm),
        color: cs.surface,
        child: AnimatedBuilder(
          animation: tabController,
          builder: (context, child) {
            final currentIndex = tabController.index;
            return Row(
              children: List.generate(_stationIDs.value.length, (index) {
                final label = String.fromCharCode(65 + index);
                final isSelected = currentIndex == index;
                final fg =
                    isSelected ? cs.onPrimaryContainer : cs.onSurfaceVariant;

                return Expanded(
                  child: Padding(
                    padding: index < _stationIDs.value.length - 1
                        ? const EdgeInsets.only(right: AppSpacing.sm)
                        : EdgeInsets.zero,
                    child: GestureDetector(
                      onTap: () => tabController.animateTo(index),
                      child: AnimatedContainer(
                        duration: AppMotion.of(context, AppMotion.normal),
                        curve: AppMotion.standard,
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? cs.primaryContainer
                              : cs.surfaceContainerHigh,
                          borderRadius: AppRadius.roundedMd,
                          border: Border.all(
                            color: isSelected
                                ? cs.primary.withValues(alpha: 0.5)
                                : Colors.transparent,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.directions_bus_rounded,
                                    size: 14, color: fg),
                                const SizedBox(width: AppSpacing.xs),
                                Flexible(
                                  child: Text(
                                    AppLocalizations.of(context)!
                                        .nearStopLabel(label),
                                    style: textTheme.labelMedium?.copyWith(
                                      color: fg,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              _stationIDs.value[index],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: fg.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }

  int _timeAscComparator(Map<String, dynamic> a, Map<String, dynamic> b) {
    final localizations = AppLocalizations.of(context)!;
    if (a["time"] == localizations.text_316) return -1;
    if (b["time"] == localizations.text_316) return 1;
    if (a["time"] == localizations.text_317) return 1;
    if (b["time"] == localizations.text_317) return -1;
    return _parseTimeToMinutes(a['time'])
        .compareTo(_parseTimeToMinutes(b['time']));
  }

  int _timeDescComparator(Map<String, dynamic> a, Map<String, dynamic> b) {
    final localizations = AppLocalizations.of(context)!;
    if (a["time"] == localizations.text_316) return 1;
    if (b["time"] == localizations.text_316) return -1;
    if (a["time"] == localizations.text_317) return -1;
    if (b["time"] == localizations.text_317) return 1;
    return _parseTimeToMinutes(b['time'])
        .compareTo(_parseTimeToMinutes(a['time']));
  }

  Widget _buildTabContentUI(List<Map<String, dynamic>> finalList) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _tabDataCache.clear();
          _dataFuture = _loadData();
        });
        await _dataFuture;
      },
      child: ImplicitlyAnimatedList<Map<String, dynamic>>(
        key: ValueKey(_sortNotifier.value),
        items: finalList,
        areItemsTheSame: (a, b) =>
            a["RouteID"] == b["RouteID"] && a["Direction"] == b["Direction"],
        itemBuilder: (context, animation, stop, index) {
          final plateNumb = stop["PlateNumb"];
          final cs = Theme.of(context).colorScheme;
          // 系統字級 ≥ 1.5 時，時間膠囊與車牌都變寬：車牌移到文字欄下方。
          final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
          final localizations = AppLocalizations.of(context)!;

          final ArrivalStatus status =
              stop['arrivalStatus'] as ArrivalStatus? ?? ArrivalStatus.ended;

          return SizeFadeTransition(
            animation: animation,
            curve: Curves.easeInOut,
            sizeFraction: 0.9,
            child: Column(
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      final int? tappedDirection = stop["Direction"] is int
                          ? stop["Direction"] as int
                          : int.tryParse("${stop["Direction"]}");
                      final BusRoute route = await _nearby.routeById(
                        city: _currentTdxCity,
                        routeId: stop["RouteID"],
                      );
                      if (!context.mounted) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BusTime(
                            routeName: route.routeZh,
                            departureStopName: route.departureStopNameZh,
                            destinationStopName: route.destinationStopNameZh,
                            operators: route.operatorName,
                            routeMapImageUrl: route.routeMapUrl,
                            city: route.routeCity ?? 'InterCity',
                            routeID: route.routeId,
                            hasSubRoutes: route.hasSubRoute,
                            data: route,
                            mark: tappedDirection == null
                                ? null
                                : Mark(direction: tappedDirection),
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md - 2),
                      child: Row(
                        children: [
                          ArrivalChip(
                            status: status,
                            label: stop["time"] ?? localizations.text_321,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _localizedName(context, stop["RouteName"],
                                      fallback: localizations.text_322),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: status == ArrivalStatus.arriving
                                        ? 'MiSans-Semibold'
                                        : 'MiSans-normal',
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: status.isInactive
                                        ? cs.onSurfaceVariant
                                        : cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                // 用 Text.rich 而非 Row：欄位再窄也只會省略文字，不會溢出。
                                Text.rich(
                                  TextSpan(children: [
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(right: 2),
                                        child: Icon(Icons.arrow_forward_rounded,
                                            size: 13,
                                            color: cs.onSurfaceVariant),
                                      ),
                                    ),
                                    TextSpan(
                                      text: localizations.nearStopTo(
                                          Localizations.localeOf(context)
                                                          .languageCode ==
                                                      'en' &&
                                                  stop["toEn"] != null
                                              ? stop["toEn"]
                                              : (stop["to"] ??
                                                  localizations.text_323)),
                                    ),
                                  ]),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'MiSans-normal',
                                    fontSize: 13,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                if (plateNumb != null && largeText) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  bubble(plateNum: plateNumb),
                                ],
                              ],
                            ),
                          ),
                          if (plateNumb != null && !largeText) ...[
                            const SizedBox(width: AppSpacing.sm),
                            bubble(plateNum: plateNumb),
                          ],
                          const SizedBox(width: AppSpacing.xs),
                          Icon(Icons.chevron_right_rounded,
                              size: AppSizes.iconMd,
                              color: cs.onSurfaceVariant),
                        ],
                      ),
                    ),
                  ),
                ),
                Divider(
                  color: cs.outlineVariant.withValues(alpha: 0.5),
                  height: 1,
                  thickness: 1,
                  indent: AppSpacing.lg,
                  endIndent: AppSpacing.lg,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  int _parseTimeToMinutes(String? time) {
    if (time == null || time.isEmpty) return -1;
    final localizations = AppLocalizations.of(context)!;

    if (time.contains(localizations.text_332)) {
      return int.tryParse(time.split(" ").first) ?? -1;
    }

    if (time.contains(":")) {
      final parts = time.split(":");
      if (parts.length == 2) {
        int hour = int.tryParse(parts[0]) ?? 0;
        int minute = int.tryParse(parts[1]) ?? 0;

        DateTime now = DateTime.now();
        DateTime parsedTime =
            DateTime(now.year, now.month, now.day, hour, minute);

        if (parsedTime.isBefore(now)) {
          parsedTime = parsedTime.add(const Duration(days: 1));
        }

        return parsedTime.difference(now).inMinutes;
      }
    }

    return -1;
  }

  Future<List<Map<String, dynamic>>> fetchBusStopInfo() async {
    final info = await _nearby.busStopGroup(widget.stop, _currentTdxCity);
    if (info.isEmpty) return [];

    // 原本對每個站位各抓一次相同的到站資料（結果相同，後續依路線去重），改為只抓一次。
    final stationInfo =
        await _nearby.stationArrivals(_stationIDs.value, _currentTdxCity);
    // QA B2：與公車頁共用 BusStopTimeFormatter，不再各自維護一份到站文字/顏色邏輯。
    if (!mounted) return stationInfo;
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    for (final stop in stationInfo) {
      final arrival =
          BusStopTimeFormatter.format(stopTime: stop, l10n: l10n, now: now);
      stop["time"] = arrival.displayTime;
      stop["arrivalStatus"] = arrival.status;
    }

    return stationInfo;
  }

  void _showSortDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.sort_rounded,
                        size: 24,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                        child: Text(
                      AppLocalizations.of(context)!.text_318,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSortOption(
                  AppLocalizations.of(context)!.nearStopSortAsc,
                  SortType.nameAsc,
                  Icons.numbers_rounded,
                  Theme.of(context).colorScheme.primary,
                ),
                _buildSortOption(
                  AppLocalizations.of(context)!.nearStopSortDesc,
                  SortType.nameDesc,
                  Icons.numbers_rounded,
                  Theme.of(context).colorScheme.primary,
                ),
                _buildSortOption(
                  AppLocalizations.of(context)!.text_319,
                  SortType.timeAsc,
                  Icons.access_time_rounded,
                  context.appColors.success,
                ),
                _buildSortOption(
                  AppLocalizations.of(context)!.text_320,
                  SortType.timeDesc,
                  Icons.access_time_rounded,
                  context.appColors.warning,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSortOption(
      String title, SortType type, IconData icon, Color color) {
    final isSelected = _sortNotifier.value == type;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _sortNotifier.value = type;
            Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(12),
          splashColor: color.withOpacity(0.1),
          highlightColor: color.withOpacity(0.05),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: color.withOpacity(0.3), width: 1.5)
                  : Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      width: 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isSelected ? color : color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: isSelected ? AppColors.onColor(color) : color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? color
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Flexible(
              child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

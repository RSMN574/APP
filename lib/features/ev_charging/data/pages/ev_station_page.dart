import 'package:com.rsmn574.app/core/widgets/app_custom_bar.dart';
import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import 'package:com.rsmn574.app/const/regular_class.dart';

import 'package:com.rsmn574.app/features/ev_charging/data/state/ev_station_provider.dart';
import 'package:com.rsmn574.app/features/ev_charging/data/repositories/ev_station_repository.dart';
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';
import 'package:com.rsmn574.app/core/utils/convert.dart';

import 'package:com.rsmn574.app/core/widgets/map.dart';

import '../../../../const/app_colors.dart';
import '../../../../const/surface_decoration.dart';
import '../../../../core/utils/share.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';

class EVStation extends StatefulWidget {
  const EVStation({super.key});

  @override
  State<EVStation> createState() => _EVStationState();
}

class _EVStationState extends State<EVStation> {
  // 充電站資料提供的縣市來自 TaiwanCity（TDX 有資料的 21 縣市）；名稱依語系產生（QA C4）。
  late final List<TaiwanCity> _cities =
      TaiwanCity.supporting(CityTransportType.evCharging).toList();
  late final List<String> regions = [
    for (final city in _cities)
      city.displayName(Localizations.localeOf(context).languageCode),
  ];

  /// 預設為全 App 目前城市；不支援時用臺中市（原本唯一的縣市）。
  late TaiwanCity _city = () {
    final current = TaiwanCity.tryParse(context.read<CityProvider>().city);
    return _cities.contains(current) ? current! : TaiwanCity.taichung;
  }();
  String get selectedCity => regions[_cities.indexOf(_city)];
  Object? _loadError;
  GoogleMapController? _mapController;

  /// 載入後最近的充電站；地圖在載入完成後才建立，以此作為初始鏡頭位置
  /// （先前在地圖建立前呼叫 animateCamera，切換縣市時鏡頭停在原城市）。
  LatLng? _cameraTarget;
  TextEditingController _searchController = TextEditingController();
  List<dynamic> _filteredStations = [];
  List<dynamic>? allEV = [];
  bool _isLoading = true;
  final FocusNode _searchFocusNode = FocusNode();

  /// 各站目前空槍數（整個縣市一次取得）；取不到時為空，畫面只是不顯示空槍資訊。
  Map<String, EvAvailability> _availability = const {};
  bool _onlyAvailable = false;

  // App 層級的 MarkerProvider：在 initState 取得一次，dispose 時不再經由 context 查找
  // （先前在 dispose 查找已移除的祖先，會拋 "Looking up a deactivated widget's ancestor"）。
  late final MarkerProvider _markerProvider;

  @override
  void initState() {
    super.initState();
    _markerProvider = context.read<MarkerProvider>();
    // 清除其他頁留下的標記；延到第一幀之後，避免在 build 期間通知監聽者
    // （先前在 didChangeDependencies 同步呼叫，會拋 "setState() called during build"）。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _markerProvider.setMarkers({});
    });
    _searchController.addListener(_handleSearch);
    _fetchData();
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearch);
    // 離開頁面時清除標記；同樣延到這一幀結束，不在 widget 樹鎖定時通知。
    final markers = _markerProvider;
    WidgetsBinding.instance.addPostFrameCallback((_) => markers.setMarkers({}));
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);
    try {
      if (!_isLoading) {
        setState(() {
          _isLoading = true;
          // 載入中地圖會被移除；舊控制器已失效。
          _mapController = null;
          _cameraTarget = null;
        });
      }
      final city = _city;
      List<Map<String, dynamic>> data =
          await context.read<EvStationProvider>().stations(city.tdxCityName);
      if (!mounted || city != _city) return;

      List<Map<String, dynamic>> findNearestStations(
        List<dynamic> stations,
        double userLat,
        double userLon, {
        int count = 5,
      }) {
        List<Map<String, dynamic>> sortedStations = List.from(stations)
          ..sort((a, b) {
            double distanceA = calculateApproxDistance(
              userLat,
              userLon,
              double.parse(a["PositionLat"]),
              double.parse(a["PositionLon"]),
            );
            double distanceB = calculateApproxDistance(
              userLat,
              userLon,
              double.parse(b["PositionLat"]),
              double.parse(b["PositionLon"]),
            );
            return distanceA.compareTo(distanceB);
          });

        return sortedStations.toList();
      }

      List<dynamic> nearestStations = findNearestStations(
        data,
        locationProvider.latitude,
        locationProvider.longitude,
        count: 5,
      );

      setState(() {
        allEV = nearestStations;
        _filteredStations = List.from(nearestStations);
        _isLoading = false;
        _loadError = null;
      });
      _loadMarkers();
      _fetchAvailability(city);
      if (nearestStations.isNotEmpty) {
        final first = nearestStations.first;
        final target = LatLng(double.parse(first['PositionLat']),
            double.parse(first['PositionLon']));
        _cameraTarget = target;
        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(target, 14));
      }
    } on Exception catch (e) {
      if (!mounted) return;
      // 失敗時顯示錯誤與重試，不偽裝成「沒有充電站」。
      setState(() {
        allEV = [];
        _filteredStations = [];
        _isLoading = false;
        _loadError = e;
      });
      _loadMarkers();
    }
  }

  /// 即時空槍：失敗不影響站點列表，記錄非致命錯誤並提示（不偽裝成「全部沒空槍」）。
  Future<void> _fetchAvailability(TaiwanCity city, {bool force = false}) async {
    try {
      final availability = await context
          .read<EvStationProvider>()
          .cityAvailability(city.tdxCityName, force: force);
      if (!mounted || city != _city) return;
      setState(() => _availability = availability);
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'ev_charging', reason: 'city_availability'));
      if (!mounted || city != _city) return;
      setState(() {
        _availability = const {};
        _onlyAvailable = false;
      });
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
          content:
              Text(AppLocalizations.of(context)!.evAvailabilityUnavailable)));
    }
    _filterStations(_searchController.text);
  }

  /// 標記顏色：有空槍綠、全部使用中橘、全部故障紅、無即時資料藍。
  double _markerHue(String stationId) {
    final a = _availability[stationId];
    if (a == null) return BitmapDescriptor.hueAzure;
    if (a.available > 0) return BitmapDescriptor.hueGreen;
    if (a.allOffline) return BitmapDescriptor.hueRed;
    return BitmapDescriptor.hueOrange;
  }

  Future<void> _loadMarkers() async {
    Set<Marker> markerCache = {};

    for (var i in _filteredStations) {
      final marker = Marker(
        markerId: MarkerId(i["StationID"]),
        position: LatLng(
          double.parse(i["PositionLat"]),
          double.parse(i["PositionLon"]),
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(_markerHue(i["StationID"])),
        infoWindow: InfoWindow(
          title: i["StationNameZh_tw"],
          snippet: _availabilityLabel(i["StationID"]),
        ),
        onTap: () {
          setState(() {
            _searchController.text = i["StationNameZh_tw"];
            _filterStations(_searchController.text);
          });
        },
      );
      markerCache.add(marker);
    }
    Provider.of<MarkerProvider>(context, listen: false).setMarkers(markerCache);
  }

  void _handleSearch() {
    setState(() {});
  }

  void _filterStations(String query) {
    query = query.trim().toLowerCase();

    final filtered = allEV?.where((station) {
      final name = station['StationNameZh_tw']?.toString().toLowerCase() ?? '';
      final address =
          station['LocationCityRoadRoad']?.toString().toLowerCase() ?? '';
      if (_onlyAvailable &&
          (_availability[station['StationID']]?.available ?? 0) == 0) {
        return false;
      }
      return name.contains(query) || address.contains(query);
    }).toList();

    setState(() => _filteredStations = filtered!);
    _loadMarkers();

    if (filtered?.length == 1) {
      final station = filtered?.first;
      final lat = double.parse(station["PositionLat"]);
      final lon = double.parse(station["PositionLon"]);

      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(lat, lon),
            zoom: 17.0,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return WillPopScope(
      onWillPop: () async {
        Provider.of<MarkerProvider>(context, listen: false).setMarkers({});
        return true;
      },
      child: Scaffold(
        backgroundColor: colors.cardBackground,
        appBar: AppCustomBar(
          title: l10n.text_369,
          centerTitle: true,
          actions: [
            Container(
              width: 150,
              margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: SurfaceDecoration.outlined(context, radius: 12),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  dropdownColor: colors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  isExpanded: true,
                  value: selectedCity,
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: colors.info,
                  ),
                  selectedItemBuilder: (BuildContext context) {
                    return regions.map<Widget>((city) {
                      return Container(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: colors.info,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                city,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList();
                  },
                  items: regions.map((city) {
                    final isSelected = selectedCity == city;
                    return DropdownMenuItem<String>(
                      value: city,
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colors.info
                                  : colors.textHint.withOpacity(0.4),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              city,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? colors.info
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    final index = regions.indexOf(value);
                    if (index < 0 || _cities[index] == _city) return;
                    setState(() {
                      _city = _cities[index];
                      _searchController.clear();
                      _availability = const {};
                      _onlyAvailable = false;
                    });
                    _fetchData();
                  },
                ),
              ),
            ),
          ],
        ),
        body: _isLoading
            ? const AppLoadingIndicator()
            : Stack(
                children: [
                  map(
                    key: ValueKey(_city),
                    initialCameraPosition: _cameraTarget == null
                        ? null
                        : CameraPosition(target: _cameraTarget!, zoom: 14),
                    followUserOnStart: _cameraTarget == null,
                    onMapCreated: (GoogleMapController controller) {
                      _mapController = controller;
                    },
                  ),
                  // 面板最小高度至少容納拖曳條＋搜尋框（約 150 邏輯像素）；
                  // 橫向時 30% 螢幕高度不夠，改依實際高度計算。
                  DraggableScrollableSheet(
                    initialChildSize: (150 / MediaQuery.sizeOf(context).height)
                        .clamp(0.3, 0.6),
                    minChildSize: (150 / MediaQuery.sizeOf(context).height)
                        .clamp(0.3, 0.6),
                    maxChildSize: 0.8,
                    builder: (BuildContext context,
                        ScrollController scrollController) {
                      return Container(
                        decoration: SurfaceDecoration.dialog(context),
                        child: Column(
                          children: [
                            // 拖曳指示器
                            Center(
                              child: Container(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 12),
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: colors.textHint,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            // 搜尋輸入框
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 8),
                              child: Container(
                                decoration: SurfaceDecoration.outlined(
                                  context,
                                  radius: 16,
                                ),
                                child: TextField(
                                  controller: _searchController,
                                  focusNode: _searchFocusNode,
                                  style: TextStyle(color: colors.textPrimary),
                                  decoration: InputDecoration(
                                    hintText: l10n.text_139,
                                    hintStyle: TextStyle(
                                      color: colors.textHint,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 14),
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Icon(
                                        Icons.search_rounded,
                                        color: colors.info,
                                        size: 20,
                                      ),
                                    ),
                                    suffixIcon:
                                        _searchController.text.isNotEmpty
                                            ? IconButton(
                                                icon: Icon(
                                                  Icons.clear_rounded,
                                                  color: colors.textHint,
                                                ),
                                                onPressed: () {
                                                  _searchController.clear();
                                                  _filterStations('');
                                                },
                                              )
                                            : null,
                                  ),
                                  onChanged: _filterStations,
                                ),
                              ),
                            ),
                            if (_availability.isNotEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: FilterChip(
                                    avatar: Icon(Icons.bolt_rounded,
                                        size: 18, color: colors.success),
                                    label: Text(l10n.evOnlyAvailable),
                                    selected: _onlyAvailable,
                                    onSelected: (v) {
                                      setState(() => _onlyAvailable = v);
                                      _filterStations(_searchController.text);
                                    },
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            // 站點列表
                            Expanded(
                              child: _buildStationList(
                                  _filteredStations, scrollController),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildStationList(List<dynamic> nearestStations, scrollController) {
    final error = _loadError;
    if (error != null && (allEV?.isEmpty ?? true)) {
      return SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.all(20),
        child: AppErrorView(error: error, onRetry: _fetchData),
      );
    }
    if (nearestStations.isEmpty) {
      return _buildEmptySearchState();
    }

    return ListView.builder(
      controller: scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: nearestStations.length,
      itemBuilder: (context, index) {
        final station = nearestStations[index];
        return _buildModernStationCard(station);
      },
    );
  }

  String _availabilityLabel(String stationId) {
    final l10n = AppLocalizations.of(context)!;
    final a = _availability[stationId];
    if (a == null) return l10n.evNoLive;
    if (a.available > 0) return l10n.evAvailableCount(a.available, a.total);
    return a.allOffline ? l10n.evAllOffline : l10n.evAllBusy;
  }

  Widget _buildAvailabilityBadge(String stationId) {
    final colors = context.appColors;
    final a = _availability[stationId];
    final color = a == null
        ? colors.textHint
        : a.available > 0
            ? colors.success
            : a.allOffline
                ? colors.danger
                : colors.warning;
    return Row(
      children: [
        Icon(Icons.circle, size: 8, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            _availabilityLabel(stationId),
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySearchState() {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    // 高度不足時可捲動（例如面板只展開一部分、橫向）。
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: colors.infoContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.ev_station_rounded,
                size: 50,
                color: colors.info,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.text_371,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colors.info,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.text_372,
              style: TextStyle(
                fontSize: 14,
                color: colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernStationCard(Map<String, dynamic> station) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.only(bottom: 16, left: 4, right: 4),
      decoration: SurfaceDecoration.cardShadow(context, radius: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StationDetailPage(station: station),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 標題列
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.successContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.ev_station_rounded,
                        size: 22,
                        color: colors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            station['StationNameZh_tw'] ?? l10n.text_373,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${station['LocationCityRoadCity'] ?? ''}${station['LocationCityRoadTown'] ?? ''}',
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (_availability.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            _buildAvailabilityBadge(station['StationID']),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: colors.textHint,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 資訊網格
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  decoration: SurfaceDecoration.muted(context, radius: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildInfoItem(
                          icon: Icons.bolt_rounded,
                          title: l10n.text_374,
                          value: station['ChargingRate'] ?? l10n.text_375,
                          color: colors.info,
                        ),
                      ),
                      Container(
                        height: 24,
                        width: 1,
                        color: colors.divider,
                      ),
                      Expanded(
                        child: _buildInfoItem(
                          icon: Icons.local_parking_rounded,
                          title: l10n.text_376,
                          value: station['ParkingRate'] ?? l10n.text_377,
                          color: colors.success,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 按鈕列
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.start,
                  children: [
                    if (station['Telephone'] != null &&
                        station['Telephone'] != "")
                      _buildActionChip(
                        icon: Icons.phone_rounded,
                        label: l10n.text_378,
                        color: colors.info,
                        onTap: () =>
                            StationActions.makeCall(station['Telephone']),
                      ),
                    _buildActionChip(
                      icon: Icons.directions_rounded,
                      label: l10n.text_379,
                      color: colors.success,
                      onTap: () {
                        double lat = double.tryParse(
                                station['PositionLat'].toString()) ??
                            0.0;
                        double lng = double.tryParse(
                                station['PositionLon'].toString()) ??
                            0.0;
                        StationActions.openNavigation(lat, lng,
                            station['StationNameZh_tw'] ?? l10n.text_380);
                      },
                    ),
                    _buildActionChip(
                      icon: Icons.share_rounded,
                      label: l10n.text_381,
                      color: colors.info,
                      onTap: () => StationActions.shareStation(station),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    final colors = context.appColors;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  color: colors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: color.withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StationDetailPage extends StatefulWidget {
  final Map<String, dynamic> station;

  const StationDetailPage({Key? key, required this.station}) : super(key: key);

  @override
  _StationDetailPageState createState() => _StationDetailPageState();
}

class _StationDetailPageState extends State<StationDetailPage> {
  List<MergedConnector> _mergedConnectors = [];

  /// 充電站所屬縣市（列表資料帶入；舊資料沒有時視為臺中市）。
  String get _tdxCity =>
      widget.station[EvStationRepository.cityKey]?.toString() ??
      TaiwanCity.taichung.tdxCityName;

  @override
  void initState() {
    super.initState();
    _fetchChargingPoints().then((points) {
      _mergeConnectors(points);
    });
  }

  Future<void> _mergeConnectors(List<Map<String, dynamic>> points) async {
    var connectorMap = <String, MergedConnector>{};

    for (final point in points) {
      final rawConnectors = point['Connectors'];
      List<dynamic> connectors;

      if (rawConnectors is List) {
        connectors = rawConnectors;
      } else if (rawConnectors is String && rawConnectors.isNotEmpty) {
        try {
          connectors = List<dynamic>.from(jsonDecode(rawConnectors));
        } catch (e) {
          connectors = [];
        }
      } else {
        connectors = [];
      }

      for (final c in connectors) {
        final type = c['Type']?.toString() ?? "";
        final quantity = c['Quantity'] ?? 0;

        final key =
            [type, point['ChargingRate'] ?? "", point['Floor'] ?? ""].join('|');

        final connector = MergedConnector(
          type: type,
          power: type,
          rate: point['ChargingRate'] ?? "",
          floor: point['Floor'] ?? "",
          quantity: quantity,
          points: [point['ChargingPointID']],
        );

        if (connectorMap.containsKey(key)) {
          connectorMap[key] = connectorMap[key]!.mergeWith(connector);
        } else {
          connectorMap[key] = connector;
        }
      }
    }

    // 即時狀態取得失敗或缺少站點代碼時，退回只顯示靜態充電槍資料（既有設計），
    // 不可讓例外未處理（先前 initState 未 await，失敗時整頁停在空白）。
    List<dynamic> connectorLiveStatus = const [];
    final stationId = widget.station["StationID"]?.toString();
    if (stationId != null && stationId.isNotEmpty) {
      try {
        connectorLiveStatus = await context
            .read<EvStationProvider>()
            .connectorLiveStatus(_tdxCity, stationId);
      } on Exception catch (e) {
        debugPrint('EV connector live status unavailable: $e');
      }
    }
    if (!mounted) return;

    final mergedConnectors = connectorLiveStatus.map((status) {
      final connectorType = status["ConnectorType"]?.toString() ?? "";
      final matchedItem = connectorMap.entries
          .firstWhere(
            (entry) => entry.key.startsWith("$connectorType|"),
            orElse: () => MapEntry(
              "",
              MergedConnector(
                type: connectorType,
                power: connectorType,
                rate: "",
                floor: "",
                quantity: 0,
                points: [],
                ConnectorStatus: (status["ConnectorStatus"] ?? 0).toString(),
              ),
            ),
          )
          .value;

      return MergedConnector(
        type: matchedItem.type,
        power: matchedItem.power,
        rate: matchedItem.rate,
        floor: matchedItem.floor,
        quantity: matchedItem.quantity,
        points: matchedItem.points,
        ConnectorStatus: (status["ConnectorStatus"] ?? 0).toString(),
      );
    }).toList();

    setState(() {
      _mergedConnectors = mergedConnectors.isNotEmpty
          ? mergedConnectors
          : connectorMap.values.toList();
    });
  }

  Future<List<Map<String, dynamic>>> _fetchChargingPoints() async {
    try {
      return await context
          .read<EvStationProvider>()
          .chargingPoints(_tdxCity, widget.station["StationID"].toString());
    } catch (e) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colors.cardBackground,
      appBar: AppCustomBar(
        title: widget.station['StationNameZh_tw'] ?? l10n.text_382,
        centerTitle: true,
      ),
      body: _mergedConnectors.isEmpty
          ? _buildEmptyState()
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _buildModernConnectorCard(_mergedConnectors[index]),
                      childCount: _mergedConnectors.length,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildModernConnectorCard(MergedConnector connector) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final status = _getConnectorStatus(
        int.tryParse(connector.ConnectorStatus ?? '0') ?? 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: SurfaceDecoration.cardShadow(context, radius: 20),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.all(20),
          iconColor: colors.info,
          collapsedIconColor: colors.info,
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getColor(connector.type).withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _getIcon(connector.type),
              size: 24,
              color: _getColor(connector.type),
            ),
          ),
          title: Row(
            children: [
              Flexible(
                child: Text(
                  _getTypeName(connector.type),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: status['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: status['color'].withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      status['icon'],
                      size: 14,
                      color: status['color'],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      status['text'],
                      style: TextStyle(
                        fontSize: 12,
                        color: status['color'],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.infoContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.layers_rounded,
                        size: 14,
                        color: colors.info,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        connector.floor,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.info,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.successContainer,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: colors.success.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.electrical_services_rounded,
                        size: 14,
                        color: colors.success,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.evConnectorCount(connector.quantity),
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          trailing: Container(
            padding: const EdgeInsets.all(8),
            decoration: SurfaceDecoration.muted(context, radius: 10),
            child: Icon(
              Icons.expand_more_rounded,
              size: 20,
              color: colors.info,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: SurfaceDecoration.muted(context, radius: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildDetailItem(
                          l10n.text_383,
                          '${connector.power}kW',
                          Icons.bolt_rounded,
                        ),
                        Container(
                          height: 30,
                          width: 1,
                          color: colors.divider,
                        ),
                        _buildDetailItem(
                          l10n.text_374,
                          connector.rate,
                          Icons.attach_money_rounded,
                        ),
                        Container(
                          height: 30,
                          width: 1,
                          color: colors.divider,
                        ),
                        _buildDetailItem(
                          l10n.text_384,
                          '${connector.quantity}',
                          Icons.power_rounded,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: SurfaceDecoration.muted(context, radius: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.text_385,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colors.info,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...connector.points.map((point) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: colors.infoContainer,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Icon(
                                      Icons.location_on_rounded,
                                      size: 14,
                                      color: colors.info,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      l10n.evChargingPointId(point),
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: colors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String title, String value, IconData icon) {
    final colors = context.appColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: colors.info),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: colors.info,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: colors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Map<String, dynamic> _getConnectorStatus(int status) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    switch (status) {
      case 1:
        return {
          'text': l10n.text_386,
          'color': colors.success,
          'icon': Icons.check_circle_rounded,
        };
      case 2:
        return {
          'text': l10n.text_387,
          'color': colors.warning,
          'icon': Icons.ev_station_rounded,
        };
      case 3:
        return {
          'text': l10n.text_388,
          'color': colors.danger,
          'icon': Icons.build_rounded,
        };
      default:
        return {
          'text': l10n.text_321,
          'color': colors.textHint,
          'icon': Icons.help_outline_rounded,
        };
    }
  }

  String _getTypeName(String type) {
    final l10n = AppLocalizations.of(context)!;
    final typeNames = {
      '1': 'Type 1',
      '2': 'Type 2',
      '3': 'CHAdeMO',
      '4': 'CCS1',
      '5': 'CCS2',
      '6': l10n.text_389,
    };
    return typeNames[type] ?? l10n.text_390;
  }

  IconData _getIcon(String type) {
    const icons = {
      '1': Icons.ev_station_rounded,
      '2': Icons.bolt_rounded,
      '3': Icons.flash_on_rounded,
      '4': Icons.electric_car_rounded,
      '5': Icons.electric_car_rounded,
      '6': Icons.battery_charging_full_rounded,
    };
    return icons[type] ?? Icons.power_rounded;
  }

  Color _getColor(String type) {
    final colors = context.appColors;
    // 使用 AppColors 的語意色，避免深色模式下硬編碼色過暗/過亮。
    final map = {
      '1': colors.info,
      '2': colors.success,
      '3': colors.warning,
      '4': colors.info,
      '5': colors.info,
      '6': colors.danger,
    };
    return map[type] ?? colors.textHint;
  }

  Widget _buildEmptyState() {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: colors.infoContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.ev_station_rounded,
                size: 50,
                color: colors.info,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.text_391,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colors.info,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.text_392,
              style: TextStyle(
                fontSize: 14,
                color: colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MergedConnector {
  final String type;
  final String power;
  final String rate;
  final String floor;
  final int quantity;
  final List<String> points;
  final String? ConnectorStatus;

  MergedConnector({
    required this.type,
    required this.power,
    required this.rate,
    required this.floor,
    required this.quantity,
    required this.points,
    this.ConnectorStatus,
  });

  MergedConnector mergeWith(MergedConnector other) {
    return MergedConnector(
      type: type,
      power: power,
      rate: rate,
      floor: floor,
      quantity: quantity + other.quantity,
      points: [...points, ...other.points],
      ConnectorStatus: ConnectorStatus,
    );
  }
}

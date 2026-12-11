import 'package:com.rsmn574.app/features/notification/data/state/alighting_reminder_controller.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/features/notification/data/services/alighting_tracker.dart';
import 'package:com.rsmn574.app/core/utils/external_link.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_history_page.dart';
import 'package:com.rsmn574.app/features/bus/data/state/bus_route_view_model.dart';
import 'package:com.rsmn574.app/const/arrival_status_colors.dart';
import 'package:com.rsmn574.app/core/widgets/arrival_chip.dart';
import 'dart:async';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_schedule_page.dart';
import 'dart:ui';

import 'package:com.rsmn574.app/features/bus/data/widgets/bubble.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';
import 'package:provider/provider.dart';

import 'package:com.rsmn574.app/const/regular_class.dart';
import 'package:com.rsmn574.app/const/regular_const.dart';
import 'package:com.rsmn574.app/database/sql/favorite_feature.dart';
import 'package:com.rsmn574.app/features/bus/data/state/bus_provider.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_position_estimator.dart';
import 'package:com.rsmn574.app/models/bus_route.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_estimates_parser.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_stop_time_formatter.dart';
import 'package:com.rsmn574.app/features/notification/data/services/arrival_reminder_task.dart';
import 'package:com.rsmn574.app/core/utils/convert.dart';
import 'package:com.rsmn574.app/core/widgets/map.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_stop_info_page.dart';

import '../../../../const/app_colors.dart';
import '../../../../const/surface_decoration.dart';
import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';
import '../../../../core/widgets/app_custom_bar.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/const/app_design_tokens.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/core/widgets/favorite_feedback.dart';
import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';

class Mark {
  final List<dynamic>? highlight;

  /// TDX 的實際 Direction（0 / 1），不是 Tab 索引。
  final int? direction;

  Mark({this.highlight, this.direction});

  factory Mark.fromMap(Map<String, dynamic> map) {
    return Mark(
      highlight: map['highlight'] ?? [],
      direction: map['direction'] ?? 0,
    );
  }
}

bool _isEnglishLocale(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'en';

String _localizedBusRouteName(BusRoute route, {required bool isEnglish}) {
  if (isEnglish && route.routeEn.isNotEmpty) return route.routeEn;
  return route.routeZh;
}

String _localizedDepartureName(BusRoute route, {required bool isEnglish}) {
  if (isEnglish && route.departureStopNameEn.isNotEmpty) {
    return route.departureStopNameEn;
  }
  return route.departureStopNameZh;
}

String _localizedDestinationName(BusRoute route, {required bool isEnglish}) {
  if (isEnglish && route.destinationStopNameEn.isNotEmpty) {
    return route.destinationStopNameEn;
  }
  return route.destinationStopNameZh;
}

String _tdxRouteName(BusRoute route, dynamic fallback) {
  return route.routeZh.isNotEmpty ? route.routeZh : fallback?.toString() ?? '';
}

class BusTime extends StatefulWidget {
  final routeName;
  final departureStopName;
  final destinationStopName;
  final operators;
  final routeMapImageUrl;
  final city;
  final bool hasSubRoutes;
  final String routeID;
  final Mark? mark;
  final BusRoute data;

  const BusTime({
    Key? key,
    required this.routeName,
    required this.routeID,
    this.departureStopName,
    this.destinationStopName,
    this.operators,
    this.routeMapImageUrl,
    required this.city,
    this.mark,
    required this.hasSubRoutes,
    required this.data,
  }) : super(key: key);

  @override
  State<BusTime> createState() => _BusTimeState();
}

class _BusTimeState extends State<BusTime>
    with SingleTickerProviderStateMixin
    implements LifecycleAware {
  // ✅ P0：抽出站牌列表高度常數，供滾動與 UI 共用，避免硬編碼耦合。
  static const double _stopItemHeight = 54.5;
  static const double _stopSeparatorHeight = 9.0;

  // QA B1：載入、方向判定、站序組合與自動更新倒數交給 ViewModel。
  late final BusRouteViewModel _vm;
  ValueNotifier<int> get remainingSecondsNotifier => _vm.remainingSeconds;
  ValueNotifier<bool> get isTimerOn => _vm.autoReloadOn;
  final ScrollController _scrollController = ScrollController();
  List<dynamic> stopNamesWithTime1 = [];
  List<dynamic> stopNamesWithTime2 = [];
  late final TabController _tabController;
  final Set<Marker> _stopMarkers = {};
  final Set<Marker> _busMarkers = {};
  Timer? _busPositionTimer;
  final BusPositionEstimator _busPositionEstimator =
      const BusPositionEstimator();
  final Map<int, List<LatLng>> _routePointsByDirection = {};
  int _busPositionRequestId = 0;
  final ValueNotifier<String> _directionNotifier = ValueNotifier("");
  final ValueNotifier<Map<String, dynamic>?> _dataNotifier =
      ValueNotifier(null);

  // ✅ P0：原本 top-level 可變變數改為 State 成員，避免跨頁共用。
  String? _nearestStop;

  // 儲存 Tab 索引與實際 TDX Direction 的對應關係
  List<int> _tabDirections = [0];

  // 避免 Async Race Condition 的請求世代計數器（資料載入由 ViewModel 處理）
  int _shapeRequestId = 0;

  // 供 _scrollToHighlightOrNearest 使用的最近站點索引
  int? _nearestIndexForScroll;

  @override
  void initState() {
    super.initState();
    _lifecycle = context.read<LifecycleCoordinator>()..register(this);
    unawaited(AnalyticsService.instance.logFeatureUsage('bus_time'));
    unawaited(
        AnalyticsService.instance.logBusRouteView(city: "${widget.city}"));

    if (widget.hasSubRoutes == false) {
      _tabController = TabController(length: 1, vsync: this);
      _tabDirections = [widget.mark?.direction ?? 1];
    } else {
      _tabController = TabController(length: 2, vsync: this);
      _tabDirections = [1, 0];
    }

    _tabController.addListener(_handleTabChange);

    _vm = BusRouteViewModel(
      dataSource: context.read<BusProvider>(),
      city: widget.city?.toString() ?? '',
      routeId: widget.routeID,
      tdxRouteName: _tdxRouteName(widget.data, widget.routeName),
      hasSubRoutes: widget.hasSubRoutes,
      tabCount: _tabController.length,
      preferredDirection: widget.mark?.direction,
      highlightStops: widget.mark?.highlight,
    )..onAutoReload = _loadData;

    // 初次載入：_loadData 需要讀取 Localizations（InheritedWidget），
    // 不能在 initState 內同步呼叫，改到第一個 frame 之後。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadData();
    });

    // 車輛位置獨立更新
    _startBusPositionTimer();
  }

  int get _currentDirection {
    if (_tabDirections.isEmpty) return widget.mark?.direction ?? 1;
    final index = _tabController.index.clamp(0, _tabDirections.length - 1);
    return _tabDirections[index];
  }

  void _publishMarkers() {
    if (!mounted) return;
    final combined = <Marker>{..._stopMarkers, ..._busMarkers};
    Provider.of<MarkerProvider>(context, listen: false).setMarkers(combined);
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) return;

    final tabIndex = _tabController.index.clamp(0, _tabDirections.length - 1);
    final direction = _tabDirections[tabIndex];
    final currentStops =
        tabIndex == 0 ? stopNamesWithTime1 : stopNamesWithTime2;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadShape(direction);
      _loadMarkers(currentStops);
      _loadBusPositions(direction);
    });
  }

  void _scrollToIndex(int index) {
    // ✅ P0：改用類別常數，與 _buildTabContent 的高度保持一致。
    final scrollPosition = (_stopItemHeight + _stopSeparatorHeight) * index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          scrollPosition,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<Set<Polyline>> _loadShape(int direction) async {
    if (!mounted) return {};
    final requestId = ++_shapeRequestId;
    final provider = context.read<BusProvider>();
    try {
      final data = await provider.fetchRouteShape(
        city: widget.city,
        routeName: _tdxRouteName(widget.data, widget.routeName),
        routeID: widget.routeID,
      );

      if (!mounted || requestId != _shapeRequestId) return {};

      final Set<Polyline> polylines = {};

      for (final item in data) {
        final d = item['Direction'];
        final itemDir = (d is int) ? d : int.tryParse(d?.toString() ?? '');
        if (itemDir != direction) continue;

        final encoded = item['EncodedPolyline'];
        if (encoded is! String || encoded.isEmpty) continue;

        final decodedPoints = decodePolyline(encoded);
        if (decodedPoints.length < 2) continue;

        // ✅ P0：改為覆寫，Shape 更新時能反映到位置推估用座標。
        _routePointsByDirection[direction] = decodedPoints;

        polylines.add(
          Polyline(
            polylineId: PolylineId(
              '${widget.routeName}_${item['ShapeID'] ?? polylines.length}',
            ),
            points: decodedPoints,
            width: 4,
            // 主題主色：淺色 #1A73E8、深色 #64B5F6，兩種地圖底色上都清楚。
            color: Theme.of(context).colorScheme.primary,
          ),
        );
      }

      if (!mounted || requestId != _shapeRequestId) return {};
      context.read<PolylineProvider>().setPolylines(polylines);
      return polylines;
    } catch (e, stack) {
      debugPrint('Load Shape Error: $e');
      debugPrintStack(stackTrace: stack);

      if (mounted && requestId == _shapeRequestId) {
        showAppSnackBar(
          context,
          message: AppLocalizations.of(context)!.text_338,
          tone: AppTone.danger,
        );
      }

      return {};
    }
  }

  Future<void> _loadMarkers(List<dynamic> stops) async {
    _stopMarkers.clear();

    for (final stop in stops) {
      final pos = stop['StopPosition'];
      if (pos is! Map ||
          pos['PositionLat'] is! num ||
          pos['PositionLon'] is! num) {
        continue;
      }

      final stopId = stop['StopID']?.toString() ?? 'Unknown';
      _stopMarkers.add(
        Marker(
          markerId: MarkerId('stop_$stopId'),
          position: LatLng(
            (pos['PositionLat'] as num).toDouble(),
            (pos['PositionLon'] as num).toDouble(),
          ),
          infoWindow: InfoWindow(
            title: stop['displayStopName'] ?? stop['stopName'] ?? 'Unknown',
            snippet: stopId,
          ),
        ),
      );
    }

    _publishMarkers();
  }

  /// 解析可確認的座標／速度／時間欄位；欄位缺失時只顯示原始 GPS。
  double? _numberFrom(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  DateTime? _dateTimeFrom(dynamic value) {
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim())?.toLocal();
    }
    return null;
  }

  Future<void> _loadBusPositions(int direction) async {
    if (!mounted) return;

    final requestId = ++_busPositionRequestId;
    try {
      final response = await context.read<BusProvider>().fetchRealtimePositions(
            routeName: _tdxRouteName(widget.data, widget.routeName),
            city: widget.city,
            routeID: widget.routeID,
          );

      if (!mounted || requestId != _busPositionRequestId) return;
      if (direction != _currentDirection) return;

      final now = DateTime.now();
      final routePoints =
          _routePointsByDirection[direction] ?? const <LatLng>[];
      final nextMarkers = <Marker>{};

      for (final bus in response) {
        final rawDirection = bus['Direction'];
        final busDirection = rawDirection is int
            ? rawDirection
            : int.tryParse(rawDirection?.toString() ?? '');
        if (busDirection != null && busDirection != direction) continue;

        final dynamic rawPosition =
            bus['BusPosition'] ?? bus['Position'] ?? bus['GPSPosition'];
        final Map position = rawPosition is Map ? rawPosition : bus;

        final lat = _numberFrom(position['PositionLat'] ??
            position['Latitude'] ??
            position['latitude']);
        final lon = _numberFrom(position['PositionLon'] ??
            position['Longitude'] ??
            position['longitude']);
        if (lat == null ||
            lon == null ||
            !lat.isFinite ||
            !lon.isFinite ||
            lat < -90 ||
            lat > 90 ||
            lon < -180 ||
            lon > 180) {
          if (kDebugMode) {
            debugPrint('略過缺少有效 GPS 座標的公車資料，欄位：${bus.keys.toList()}');
          }
          continue;
        }

        final gpsPosition = LatLng(lat, lon);
        final speedKmh = _numberFrom(
          bus['Speed'] ?? bus['VehicleSpeed'] ?? position['Speed'],
        );
        final heading = _numberFrom(
          bus['Azimuth'] ?? bus['Bearing'] ?? bus['Heading'],
        );
        final gpsTime = _dateTimeFrom(
          bus['GPSTime'] ??
              bus['GpsTime'] ??
              bus['UpdateTime'] ??
              bus['SrcRecTime'] ??
              bus['SrcTransTime'],
        );

        BusPositionEstimate? estimate;
        if (speedKmh != null && gpsTime != null && routePoints.length >= 2) {
          estimate = _busPositionEstimator.estimate(
            sample: BusGpsSample(
              position: gpsPosition,
              speedKmh: speedKmh,
              recordedAt: gpsTime,
              headingDegrees: heading,
            ),
            now: now,
            routePoints: routePoints,
          );
        }

        final displayedPosition = estimate?.position ?? gpsPosition;
        final plate = bus['PlateNumb']?.toString();
        final vehicleId = bus['VehicleID']?.toString() ??
            bus['BusID']?.toString() ??
            plate ??
            '${lat}_$lon';
        final isEstimated = estimate?.isEstimated ?? false;
        final l10n = context.l10n;
        final statusText = gpsTime == null
            ? l10n.busGpsTimeMissing
            : (isEstimated ? l10n.busPositionEstimated : l10n.busPositionGps);

        nextMarkers.add(
          Marker(
            markerId: MarkerId('bus_$vehicleId'),
            position: displayedPosition,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueAzure,
            ),
            rotation: heading ?? 0,
            infoWindow: InfoWindow(
              title: plate != null && plate.isNotEmpty
                  ? l10n.busPlateTitle(plate)
                  : l10n.busLiveBusTitle,
              snippet: l10n.busLiveRouteStatus(
                  _tdxRouteName(widget.data, widget.routeName), statusText),
            ),
            zIndex: 2,
          ),
        );
      }

      if (!mounted || requestId != _busPositionRequestId) return;
      _busMarkers
        ..clear()
        ..addAll(nextMarkers);
      _publishMarkers();
      debugPrint('🚌 公車 Marker 更新完成：${nextMarkers.length} 台；方向 $direction');
    } catch (e, stackTrace) {
      debugPrint('載入即時公車位置失敗：$e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  // 生命週期由 LifecycleCoordinator 派發：只在真正進入背景（hidden／paused）時暫停，
  // inactive（下拉通知列、權限對話框）不再觸發暫停與整頁重新載入。
  LifecycleCoordinator? _lifecycle;

  @override
  void onAppBackground() {
    _vm.pauseAutoReload();
    _busPositionTimer?.cancel();
    _busPositionTimer = null;
  }

  @override
  void onAppForeground(Duration backgroundFor) {
    if (!mounted) return;
    _vm.resumeAutoReload();
    _startBusPositionTimer();
    // 背景太短時資料仍新鮮，不重抓（避免重複 API 請求）。
    if (backgroundFor >= const Duration(seconds: 15)) {
      unawaited(_loadData());
      _loadBusPositions(_currentDirection);
    }
  }

  void _startBusPositionTimer() {
    _busPositionTimer?.cancel();
    _busPositionTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _loadBusPositions(_currentDirection),
    );
  }

  @override
  void dispose() {
    _lifecycle?.unregister(this);
    _vm.dispose();
    _busPositionTimer?.cancel();
    _busPositionRequestId++;
    _shapeRequestId++;
    _tabController.removeListener(_handleTabChange);
    _scrollController.dispose();
    _directionNotifier.dispose();
    _dataNotifier.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = _isEnglishLocale(context);
    try {
      await _vm.load(l10n: l10n, isEnglish: isEnglish);
    } catch (_) {
      // 已有資料時保留舊資料，只提示更新失敗（錯誤已由 ViewModel 上報）。
      if (mounted) {
        showAppSnackBar(context, message: l10n.text_338, tone: AppTone.danger);
      }
      return;
    }
    if (!mounted) return;

    if (_vm.status == BusRouteLoadStatus.error) {
      _dataNotifier.value ??= {
        'routeInfo': [
          widget.routeName?.toString() ?? '',
          widget.departureStopName?.toString() ?? '',
          widget.destinationStopName?.toString() ?? '',
        ],
        'stopNamesWithTime1': const [],
        'stopNamesWithTime2': const [],
        'error': _vm.error.toString(),
      };
      return;
    }

    _tabDirections = _vm.directions;
    final initialTab = _vm.takeInitialTabIndex();
    if (initialTab != null) _tabController.animateTo(initialTab);
    stopNamesWithTime1 = _vm.stopsForTab(0);
    stopNamesWithTime2 = _vm.stopsForTab(1);

    final tabIndex = _tabController.index.clamp(0, _tabDirections.length - 1);
    final currentDirection = _tabDirections[tabIndex];
    final currentStops =
        tabIndex == 0 ? stopNamesWithTime1 : stopNamesWithTime2;

    _updateNearestStop(currentStops);
    _scrollToHighlightOrNearest(currentStops);
    _loadMarkers(currentStops);
    _loadShape(currentDirection);
    _loadBusPositions(currentDirection);

    final displayRouteName =
        _localizedBusRouteName(widget.data, isEnglish: isEnglish);
    final displayDeparture =
        _localizedDepartureName(widget.data, isEnglish: isEnglish);
    final displayDestination =
        _localizedDestinationName(widget.data, isEnglish: isEnglish);

    _dataNotifier.value = {
      'routeInfo': [
        displayRouteName.isNotEmpty ? displayRouteName : widget.routeName,
        displayDeparture.isNotEmpty
            ? displayDeparture
            : widget.departureStopName,
        displayDestination.isNotEmpty
            ? displayDestination
            : widget.destinationStopName,
      ],
      'stopNamesWithTime1': stopNamesWithTime1,
      'stopNamesWithTime2': stopNamesWithTime2,
      'error': null,
    };
  }

  void _updateNearestStop(List<dynamic> stops) {
    int? nearestIndex;
    // ✅ P0：改用 State 成員 _nearestStop，不再寫入 top-level 變數。
    _nearestStop = null;
    try {
      final loc = Provider.of<LocationProvider>(context, listen: false);
      double minDist = double.infinity;

      for (int i = 0; i < stops.length; i++) {
        final pos = stops[i]['StopPosition'];
        if (pos?['PositionLat'] != null && pos?['PositionLon'] != null) {
          final dist = calculateApproxDistance(
            loc.latitude,
            loc.longitude,
            pos['PositionLat'],
            pos['PositionLon'],
          );
          if (dist < minDist) {
            minDist = dist;
            nearestIndex = i;
          }
        }
      }

      if (nearestIndex != null && minDist <= 7000) {
        _nearestStop = stops[nearestIndex]['stopName'];
      } else {
        _nearestStop = null;
        nearestIndex = null;
      }
    } catch (e) {
      debugPrint("⚠️ 定位獲取失敗: $e");
    }
    _nearestIndexForScroll = nearestIndex;
  }

  void _scrollToHighlightOrNearest(List<dynamic> stops) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final highlight = widget.mark?.highlight;
      if (highlight != null && highlight.isNotEmpty) {
        final idx = stops.indexWhere((e) => e['stopName'] == highlight.first);
        if (idx != -1) {
          // ✅ P0：移除只寫不讀的 globalHighlightedIndex。
          _scrollToIndex(idx);
          return;
        }
      }
      if (_nearestIndexForScroll != null) {
        _scrollToIndex(_nearestIndexForScroll!);
      }
    });
  }

  PopupMenuItem<String> _buildPopupMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
  }) {
    final colors = context.appColors;

    return PopupMenuItem<String>(
      value: value,
      height: 70,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.mutedBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: AppTypography.bodyLarge,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addRouteToFavorites(List routeInfo) async {
    favorite_feature dbHelper = favorite_feature();

    final result = await dbHelper.addFavoriteRoute(widget.data);

    if (!mounted) return;
    _showFavoriteResult(result, routeInfo[0].toString());
  }

  /// 收藏結果統一用提示列（原本是 QuickAlert 全螢幕動畫彈窗）。
  void _showFavoriteResult(int result, String name) {
    final l10n = context.l10n;
    showFavoriteResultSnackBar(
      context,
      result: result,
      saved: l10n.commonSavedToFavorites(name),
      already: l10n.commonAlreadyInFavorites(name),
      failed: l10n.text_343,
    );
  }

  void _showRouteMapDialog() {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    showAppDialog(
      context,
      icon: Icons.map_rounded,
      title: l10n.text_227,
      confirmLabel: l10n.text_44,
      showCancel: false,
      content: Linkify(
        // 先前開啟失敗時直接 throw（未處理例外）；改為提示。
        onOpen: (link) => openExternalLink(context, Uri.parse(link.url)),
        text: widget.routeMapImageUrl,
        style: Theme.of(context).textTheme.bodyMedium,
        linkStyle: TextStyle(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  /// 每日預定班表（TDX DailyStopTimeTable）。與本頁的預估到站時間分開顯示。
  void _navigateToSchedule() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BusSchedulePage(
          city: widget.city?.toString() ?? '',
          routeName: widget.routeName?.toString() ?? '',
          routeId: widget.routeID,
        ),
      ),
    );
  }

  void _navigateToBusDetail() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => BusDetailPage(
          routeId: widget.routeID.toString(),
          city: widget.city,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          var tween =
              Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(
            position: offsetAnimation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (didPop) {
          Provider.of<MarkerProvider>(context, listen: false).setMarkers({});
          Provider.of<PolylineProvider>(context, listen: false)
              .clearPolylines();
        } else {
          Navigator.of(context).pop();
        }
      },
      child: ValueListenableBuilder<Map<String, dynamic>?>(
        valueListenable: _dataNotifier,
        builder: (context, data, child) {
          if (data == null) {
            return Scaffold(body: const AppLoadingIndicator());
          }

          final error = data['error'];
          if (error != null) {
            return Scaffold(
              appBar: AppCustomBar(
                title: widget.routeName?.toString() ?? '',
              ),
              body: _buildErrorState(error.toString()),
            );
          }

          final routeInfo = data['routeInfo'] as List;
          final stops1 = data['stopNamesWithTime1'] as List;
          final stops2 = data['stopNamesWithTime2'] as List;

          return Stack(
            children: [
              const Positioned.fill(child: map()),
              DraggableScrollableSheet(
                initialChildSize: 1,
                minChildSize: 0.2,
                maxChildSize: 1.0,
                builder:
                    (BuildContext context, ScrollController scrollController) {
                  return SingleChildScrollView(
                    controller: scrollController,
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height,
                      child: DefaultTabController(
                        length: _tabController.length,
                        child: Scaffold(
                          appBar: AppCustomBar(
                            title: routeInfo[0],
                            bottom: _buildTabBar(routeInfo),
                            actions: [
                              Container(
                                margin: const EdgeInsets.all(AppSpacing.xs),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceContainerHighest,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                ),
                                child: PopupMenuButton<String>(
                                  icon: const Icon(
                                    Icons.more_vert_rounded,
                                    size: 20,
                                  ),
                                  iconColor: colorScheme.primary,
                                  color: colorScheme.surfaceContainer,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.lg),
                                    side: BorderSide(
                                      color: colorScheme.outlineVariant,
                                      width: 1,
                                    ),
                                  ),
                                  elevation: 8,
                                  itemBuilder: (BuildContext context) =>
                                      <PopupMenuEntry<String>>[
                                    // 「公車資訊」尚未實作，上架前不顯示（AUD-02）。
                                    _buildPopupMenuItem(
                                      icon: Icons.favorite_outline_rounded,
                                      title: AppLocalizations.of(context)!
                                          .text_334,
                                      subtitle: AppLocalizations.of(context)!
                                          .text_345,
                                      value: 'B',
                                    ),
                                    _buildPopupMenuItem(
                                      icon: Icons.map_rounded,
                                      title: AppLocalizations.of(context)!
                                          .text_227,
                                      subtitle: AppLocalizations.of(context)!
                                          .text_346,
                                      value: 'C',
                                    ),
                                    _buildPopupMenuItem(
                                      icon: Icons.history_rounded,
                                      title: AppLocalizations.of(context)!
                                          .text_347,
                                      subtitle: AppLocalizations.of(context)!
                                          .text_348,
                                      value: 'D',
                                    ),
                                    _buildPopupMenuItem(
                                      icon: Icons.schedule_rounded,
                                      title: AppLocalizations.of(context)!
                                          .busScheduleMenuTitle,
                                      subtitle: AppLocalizations.of(context)!
                                          .busScheduleMenuSubtitle,
                                      value: 'E',
                                    ),
                                  ],
                                  onSelected: (String action) async {
                                    switch (action) {
                                      case 'B':
                                        await _addRouteToFavorites(routeInfo);
                                        break;
                                      case 'C':
                                        _showRouteMapDialog();
                                        break;
                                      case 'D':
                                        _navigateToBusDetail();
                                        break;
                                      case 'E':
                                        _navigateToSchedule();
                                        break;
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          body: Stack(
                            children: [
                              Container(
                                color: colorScheme.surface,
                                child: TabBarView(
                                  controller: _tabController,
                                  children: widget.hasSubRoutes
                                      ? [
                                          _buildTabContent(stops1),
                                          _buildTabContent(stops2),
                                        ]
                                      : [
                                          _buildTabContent(stops1),
                                        ],
                                ),
                              ),
                              if (isTimerOn.value == false)
                                Positioned(
                                  bottom: 12,
                                  left: 16,
                                  right: 16,
                                  child: Center(
                                    child: ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.md),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(
                                          sigmaX: 8,
                                          sigmaY: 8,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .inverseSurface
                                                .withValues(alpha: 0.85),
                                            borderRadius: AppRadius.roundedMd,
                                            border: Border.all(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onInverseSurface
                                                  .withValues(alpha: 0.1),
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons
                                                    .pause_circle_filled_rounded,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onInverseSurface,
                                                size: 16,
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  AppLocalizations.of(context)!
                                                      .text_349,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onInverseSurface,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              else if (isTimerOn.value == true)
                                Positioned(
                                  bottom: 12,
                                  left: 16,
                                  right: 16,
                                  child: Center(
                                    child: ValueListenableBuilder<int>(
                                      valueListenable: remainingSecondsNotifier,
                                      builder: (context, remainingTime, child) {
                                        final isWarning = remainingTime <= 10;
                                        final chipColor = isWarning
                                            ? context.appColors.warning
                                            : Theme.of(context)
                                                .colorScheme
                                                .primary;
                                        final onChip =
                                            AppColors.onColor(chipColor);

                                        return GestureDetector(
                                          onTap: () {
                                            _loadData();
                                          },
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                                AppRadius.md),
                                            child: BackdropFilter(
                                              filter: ImageFilter.blur(
                                                sigmaX: 8,
                                                sigmaY: 8,
                                              ),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 10,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: chipColor.withValues(
                                                      alpha: 0.9),
                                                  borderRadius:
                                                      AppRadius.roundedMd,
                                                  border: Border.all(
                                                    color: onChip.withValues(
                                                        alpha: 0.1),
                                                    width: 1,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      isWarning
                                                          ? Icons
                                                              .warning_amber_rounded
                                                          : Icons
                                                              .autorenew_rounded,
                                                      color: onChip,
                                                      size: 16,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      context.l10n.unitSeconds(
                                                          remainingTime),
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: onChip,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline,
                size: 64, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppLocalizations.of(context)!.text_338,
              style: TextStyle(
                fontSize: AppTypography.bodyLarge,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            // 原始例外（含 API URL）只在 Debug 顯示，不給一般使用者看。
            if (kDebugMode) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                style: TextStyle(
                  fontSize: AppTypography.bodySmall,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.xl20),
            FilledButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              // 原本誤用 text_44（「關閉」），按鈕實際動作是重新載入。
              label: Text(AppLocalizations.of(context)!.text_420),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSize _buildTabBar(List routeInfo) {
    final tab0Dir = _tabDirections.isNotEmpty ? _tabDirections[0] : 1;
    final tab0Text = (tab0Dir == 0) ? routeInfo[2] : routeInfo[1];

    final tab1Dir = _tabDirections.length > 1 ? _tabDirections[1] : 0;
    final tab1Text = (tab1Dir == 1) ? routeInfo[1] : routeInfo[2];

    return PreferredSize(
      preferredSize: const Size.fromHeight(80),
      child: SizedBox(
        height: 80, // 強制內部高度 = 80
        child: AnimatedBuilder(
          animation: _tabController,
          builder: (context, _) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 16), // 移除 vertical
            decoration: BoxDecoration(
              color: AppThemes.getSurface(context),
              boxShadow: [
                BoxShadow(
                  color: context.appColors.shadow,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                if (stopNamesWithTime1.isNotEmpty)
                  Expanded(
                    child: _buildTabButton(
                      icon: Icons.directions_bus,
                      text: tab0Text,
                      isSelected: _tabController.index == 0,
                      onTap: () => _tabController.animateTo(0),
                    ),
                  ),
                const SizedBox(width: AppSpacing.md),
                if (widget.hasSubRoutes && stopNamesWithTime2.isNotEmpty)
                  Expanded(
                    child: _buildTabButton(
                      icon: Icons.swap_horiz,
                      text: tab1Text,
                      isSelected: _tabController.index == 1,
                      onTap: () => _tabController.animateTo(1),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required IconData icon,
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 64, // 固定高度，避免溢出
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color:
                isSelected ? colorScheme.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary.withValues(alpha: 0.3)
                  : colorScheme.outlineVariant,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          // 高度固定 64（對齊 TabBar）；大字級時整體縮小，不溢出。
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min, // 關鍵：避免撐開
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    icon,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurface,
                  ),
                ),
                SizedBox(
                  width: 70,
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurfaceVariant,
                      height: 1.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(List stopNamesWithTime) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return RefreshIndicator(
      onRefresh: () async {
        await _loadData();
        _vm.restartCountdownIfLive();
      },
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 40),
        controller: _scrollController,
        itemCount: stopNamesWithTime.length,
        itemBuilder: (context, index) {
          final stop = stopNamesWithTime[index];
          final PlateNumb = stop["PlateNumb"];

          final ArrivalStatus status =
              stop['arrivalStatus'] as ArrivalStatus? ?? ArrivalStatus.ended;

          final arrivalColors = context.arrivalColors;

          return Container(
            key: ValueKey(stop['StopUID'] ?? index.toString()),
            margin: const EdgeInsets.symmetric(horizontal: 4.0),
            decoration: BoxDecoration(
              border: Border.all(
                width: 2,
                color: Colors.transparent,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            height: _stopItemHeight,
            child: ListTile(
              onTap: () {
                _dialogBuilder(context, PlateNumb, stop["stopName"],
                    stop["Estimates"], stop);
              },
              leading: ArrivalChip(
                status: status,
                label: stop["nextBusTime"] ?? '',
              ),
              title: Row(
                children: [
                  Flexible(
                    child: Text(
                      stop["displayStopName"] ?? stop["stopName"]!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: stop["isHighlighted"] == true ? 18 : 17,
                        fontWeight: stop["isHighlighted"] == true
                            ? FontWeight.w900
                            : (status == ArrivalStatus.arriving
                                ? FontWeight.w600
                                : FontWeight.normal),
                        // 高亮站使用 Token（深色模式 #1565C0 對近黑底只有 3.42:1）
                        color: stop["isHighlighted"] == true
                            ? arrivalColors.highlight
                            : (status.isInactive
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.onSurface),
                        letterSpacing:
                            stop["isHighlighted"] == true ? 1.0 : 0.5,
                        shadows: stop["isHighlighted"] == true
                            ? [
                                Shadow(
                                  offset: const Offset(1, 1),
                                  blurRadius: 2.0,
                                  color: arrivalColors.highlight
                                      .withValues(alpha: 0.4),
                                )
                              ]
                            : [],
                      ),
                    ),
                  ),
                  // ✅ P0：改用 State 成員 _nearestStop。
                  if (_nearestStop != null)
                    if (stop["stopName"] == _nearestStop) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        // 「最近站牌」標籤：原本固定青色 #0DA8FF 在白底只有 2.6:1，
                        // 改用主題 info 色系（淺色 ≥ 4.5:1、深色自動提亮）。
                        decoration: BoxDecoration(
                          color: context.appColors.infoContainer,
                          borderRadius: BorderRadius.circular(AppRadius.sm - 2),
                          border: Border.all(
                              color: context.appColors.info
                                  .withValues(alpha: 0.6)),
                        ),
                        child: Text(
                          l10n.text_350,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: AppTypography.bodySmall,
                            fontWeight: FontWeight.bold,
                            color: context.appColors.primaryText,
                          ),
                        ),
                      ),
                    ],
                ],
              ),
              trailing: PlateNumb != null ? bubble(plateNum: PlateNumb) : null,
            ),
          );
        },
        separatorBuilder: (BuildContext context, int index) {
          return Divider(
            color: colorScheme.outlineVariant,
            height: _stopSeparatorHeight,
            thickness: 1,
            indent: 20,
            endIndent: 20,
          );
        },
      ),
    );
  }

  Future<void> _dialogBuilder(
      BuildContext context, plateNumb, stopName, estimates, stop) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: SurfaceDecoration.dialog(context),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDialogHeader(
                      stop["displayStopName"] ?? stopName.toString(),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _buildDialogOptions(context, estimates, stopName, stop),
                    const SizedBox(height: AppSpacing.xl),
                    _buildCloseButton(context),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogHeader(String stopName) {
    final colors = context.appColors;
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: SurfaceDecoration.muted(context, radius: 15),
          child: Icon(
            Icons.directions_bus,
            size: 30,
            color: colors.info,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          stopName,
          style: TextStyle(
            fontSize: AppTypography.titleLarge,
            fontWeight: FontWeight.w600,
            color: colors.info,
            letterSpacing: -0.3,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          AppLocalizations.of(context)!.text_351,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppTypography.bodyMedium,
            color: colors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDialogOptions(BuildContext context, estimates, stopName, stop) {
    return Column(
      children: [
        _buildDialogOption(
          context: context,
          icon: Icons.schedule_outlined,
          title: AppLocalizations.of(context)!.text_352,
          subtitle: AppLocalizations.of(context)!.text_353,
          type: "info",
          data: {'estimates': estimates},
        ),
        const SizedBox(height: AppSpacing.md),
        _buildDialogOption(
          context: context,
          icon: Icons.place_outlined,
          title: AppLocalizations.of(context)!.text_354,
          subtitle: AppLocalizations.of(context)!.text_355,
          type: "stop",
          data: {"stop": stopName},
        ),
        const SizedBox(height: AppSpacing.md),
        _buildDialogOption(
          context: context,
          icon: Icons.notifications_outlined,
          title: AppLocalizations.of(context)!.text_356,
          subtitle: AppLocalizations.of(context)!.text_357,
          type: "notification",
          data: stop,
        ),
        const SizedBox(height: AppSpacing.md),
        // 下車提醒：已有進行中的提醒時改為「取消」。
        Consumer<AlightingReminderController>(
          builder: (context, alighting, _) => _buildDialogOption(
            context: context,
            icon: alighting.isActive
                ? Icons.notifications_off_outlined
                : Icons.directions_walk_rounded,
            title: alighting.isActive
                ? context.l10n.alightingCancelOptionTitle
                : context.l10n.alightingOptionTitle,
            subtitle: alighting.isActive
                ? context.l10n
                    .alightingCancelOptionSubtitle(alighting.active!.stopName)
                : context.l10n.alightingOptionSubtitle,
            type: "alighting",
            data: Map<String, dynamic>.from(stop as Map),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _buildDialogOption(
          context: context,
          icon: Icons.favorite_outline,
          title: AppLocalizations.of(context)!.text_334,
          subtitle: AppLocalizations.of(context)!.text_358,
          type: "favorite",
          data: {"id": stopName},
        ),
        const SizedBox(height: AppSpacing.md),
        _buildDialogOption(
          context: context,
          icon: Icons.route_outlined,
          title: AppLocalizations.of(context)!.text_359,
          subtitle: AppLocalizations.of(context)!.text_360,
          type: "route",
          data: {},
        ),
      ],
    );
  }

  Widget _buildDialogOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String type,
    required Map<String, dynamic> data,
  }) {
    final colors = context.appColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _handleOptionTap(context, type, data),
        borderRadius: BorderRadius.circular(AppRadius.md),
        splashColor: colors.info.withOpacity(0.1),
        highlightColor: colors.mutedBackground,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: SurfaceDecoration.outlined(context),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: SurfaceDecoration.muted(context),
                child: Icon(
                  icon,
                  size: 20,
                  color: colors.info,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: AppTypography.bodyLarge,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: colors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: colorScheme.primary.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.text_44,
              style: TextStyle(
                fontSize: AppTypography.bodyLarge,
                fontWeight: FontWeight.w600,
                color: colorScheme.onPrimaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  void _handleOptionTap(
      BuildContext context, String type, Map<String, dynamic> data) {
    switch (type) {
      case "info":
        _showNextBusInfo(context, data['estimates']);
        break;
      case "stop":
        _navigateToStopInfo(context, data['stop']);
        break;
      case "notification":
        _setupArrivalNotification(context, data);
        break;
      case "alighting":
        _toggleAlightingReminder(context, data);
        break;
      case "favorite":
        _addToFavorites(context, data['id']);
        break;
      case "route":
        _navigateToRoutePlanning(context);
        break;
    }
  }

  void _showNextBusInfo(BuildContext context, dynamic estimates) {
    final estimatesList = BusEstimatesParser.parse(estimates?.toString());

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppCustomBar(
            title: AppLocalizations.of(context)!.text_352,
          ),
          body: estimatesList.isNotEmpty
              ? ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                    vertical: AppSpacing.sm,
                  ),
                  itemCount: estimatesList.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final bus = estimatesList[index];
                    final l10n = context.l10n;
                    final isLastBus = bus["IsLastBus"] == true;
                    return AppCard(
                      padding: EdgeInsets.zero,
                      radius: AppRadius.md,
                      child: AppListTile(
                        leadingIcon: Icons.directions_bus,
                        title: l10n.busPlateTitle(
                            '${bus["PlateNumb"] ?? l10n.text_321}'),
                        subtitle: l10n.busEstimateText(TransitFormat.minutes(
                            l10n, ((bus["EstimateTime"] ?? 0) / 60).round())),
                        // 末班車：警示圖示（原本與「非末班」箭頭混用，點了也不會導頁）。
                        trailing: isLastBus
                            ? Icon(Icons.warning_rounded,
                                color: context.appColors.danger)
                            : null,
                      ),
                    );
                  },
                )
              : AppEmptyState(
                  icon: Icons.directions_bus_outlined,
                  message: AppLocalizations.of(context)!.text_361,
                ),
        ),
      ),
    );
  }

  void _navigateToStopInfo(BuildContext context, String stopName) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => BusStopInfo(
                  stopName,
                  city: widget.city,
                )));
  }

  /// 下車提醒：沒有進行中的提醒時以這個站牌為目的地開始追蹤；有則取消。
  Future<void> _toggleAlightingReminder(
    BuildContext sheetContext,
    Map<String, dynamic> stop,
  ) async {
    // 選單對話框關閉後它的 context 就失效：其餘一律使用頁面本身的 context。
    final controller = context.read<AlightingReminderController>();
    final l10n = context.l10n;
    Navigator.of(sheetContext).pop();

    if (controller.isActive) {
      await controller.cancel();
      if (!mounted) return;
      showAppSnackBar(context, message: l10n.alightingCancelled);
      return;
    }

    final position = stop['StopPosition'];
    final lat = position is Map ? _numberFrom(position['PositionLat']) : null;
    final lon = position is Map ? _numberFrom(position['PositionLon']) : null;
    final stopName =
        (stop['displayStopName'] ?? stop['stopName'] ?? '').toString();
    if (lat == null || lon == null || stopName.isEmpty) {
      showAppSnackBar(
        context,
        message: l10n.alightingNoPosition,
        tone: AppTone.warning,
      );
      return;
    }

    final result = await controller.start(
      AlightingTarget(
        stopName: stopName,
        latitude: lat,
        longitude: lon,
        routeName: widget.routeName.toString(),
      ),
      serviceTitle: l10n.alightingServiceTitle,
      serviceText: l10n.alightingServiceText(stopName),
      channelName: l10n.alightingChannelName,
    );
    if (!mounted) return;
    switch (result) {
      case AlightingStartResult.started:
        showAppSnackBar(
          context,
          message: l10n.alightingStarted(stopName),
          tone: AppTone.success,
          actionLabel: l10n.alightingCancel,
          onAction: () => unawaited(controller.cancel()),
        );
      case AlightingStartResult.permissionDenied:
        showAppSnackBar(
          context,
          message: l10n.alightingPermissionDenied,
          tone: AppTone.warning,
        );
      case AlightingStartResult.failed:
        showAppSnackBar(
          context,
          message: l10n.alightingFailed,
          tone: AppTone.danger,
        );
    }
  }

  Future<void> _setupArrivalNotification(
    BuildContext context,
    dynamic stop,
  ) async {
    final stopId =
        (stop['StopID'] ?? stop['StopId'] ?? stop['stopID'])?.toString();

    final stopName =
        (stop['stopName'] ?? stop['StopName'] ?? stop['name'])?.toString();

    if (stopId == null ||
        stopId.isEmpty ||
        stopName == null ||
        stopName.isEmpty) {
      final message = context.l10n.busReminderStopIncomplete;
      Navigator.of(context).pop();
      showAppSnackBar(this.context, message: message, tone: AppTone.warning);
      return;
    }

    Navigator.of(context).pop();
    // await 之後不再讀取 context：先取得目前語言的字串。
    final l10n = context.l10n;

    // 選單對話框已關閉，它的 context 不能再用來開新對話框：改用頁面本身的 context。
    if (!mounted) return;
    final leadMinutes = await showAppChoiceDialog<int>(
      this.context,
      title: l10n.busReminderLeadTitle,
      options: [
        for (final minutes in BoardingReminder.leadChoices)
          AppRadioOption(
            value: minutes,
            label: l10n.busReminderLeadOption(minutes),
          ),
      ],
    );
    if (leadMinutes == null) return;

    try {
      await startReminder(
        transportType: 'bus',
        routeName: _tdxRouteName(
          widget.data,
          widget.routeName,
        ),
        routeID: widget.routeID.toString(),
        city: widget.city,
        stopID: stopId,
        UserStartingStopName: '',
        UserDestinationStopName: stopName,
        leadMinutes: leadMinutes,
      );

      if (!mounted) return;
      showAppSnackBar(
        this.context,
        message: l10n.busReminderSetLead(stopName, leadMinutes),
        tone: AppTone.success,
      );
    } catch (e, stackTrace) {
      debugPrint('建立公車到站提醒失敗：$e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;
      showAppSnackBar(
        this.context,
        message: l10n.busReminderFailed,
        tone: AppTone.danger,
      );
    }
  }

  Future<void> _addToFavorites(
    BuildContext sheetContext,
    String stopName,
  ) async {
    // 先關閉站牌選單，提示列才不會被對話框的遮罩蓋住；之後一律用頁面本身的 context。
    Navigator.of(sheetContext).pop();
    final dbHelper = favorite_feature();
    int result;
    try {
      result = await dbHelper.addFavoriteStop(
        stopName: stopName,
        city: widget.city,
      );
    } catch (e, st) {
      debugPrint('add favorite stop failed: $e\n$st');
      result = 200;
    }
    if (!mounted) return;
    _showFavoriteResult(result, stopName);
  }

  void _navigateToRoutePlanning(BuildContext context) {
    Navigator.of(context).pop();
  }
}

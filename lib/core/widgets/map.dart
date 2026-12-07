import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../const/regular_class.dart';
import 'package:com.rsmn574.app/const/map_styles.dart';
import '../lifecycle/app_lifecycle_diagnostics.dart';
import '../lifecycle/lifecycle_coordinator.dart';
import '../location/location_models.dart';
import '../location/location_service.dart';
import 'map_locate_button.dart';

class map extends StatefulWidget {
  final Set<Marker>? markers;
  final Set<Polyline>? polylines;
  final Set<ClusterManager>? clusterManagers;
  final CameraPosition? initialCameraPosition;
  final Function(GoogleMapController)? onMapCreated;
  final Function(CameraPosition)? onCameraMove;
  final Function()? onCameraIdle;
  final bool myLocationEnabled;
  final bool buildingsEnabled; // 新增：控制 3D 建築
  final bool zoomControlsEnabled; // 新增：控制縮放按鈕
  final bool compassEnabled; // 新增：控制指南針
  final bool trafficEnabled; // 新增：控制交通流量
  final bool indoorViewEnabled; // 新增：控制室內地圖

  /// 使用者按定位按鈕成功後通知頁面（例如重新載入附近站牌）。
  final Future<void> Function(LocationFix fix)? onLocated;

  /// 是否顯示右上角的定位按鈕。
  final bool showLocateButton;

  /// 地圖建立後是否自動把鏡頭移到使用者位置。頁面自己決定初始位置時
  /// （例如充電站頁切換到其他縣市）設為 false，避免定位完成後被拉回原地；
  /// 定位按鈕不受影響。
  final bool followUserOnStart;

  const map({
    Key? key,
    this.markers,
    this.polylines,
    this.clusterManagers,
    this.initialCameraPosition,
    this.onMapCreated,
    this.myLocationEnabled = true,
    this.buildingsEnabled = false, // 預設關閉，減少渲染負擔
    this.zoomControlsEnabled = false,
    this.compassEnabled = false,
    this.trafficEnabled = false,
    this.indoorViewEnabled = false,
    this.onCameraMove,
    this.onCameraIdle,
    this.onLocated,
    this.showLocateButton = true,
    this.followUserOnStart = true,
  }) : super(key: key);

  @override
  State<map> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<map>
    with AutomaticKeepAliveClientMixin
    implements LifecycleAware {
  @override
  bool get wantKeepAlive => true;

  GoogleMapController? _mapController;
  bool _isMapReady = false;
  bool _locationPermissionGranted = false;

  static const LatLng _defaultPosition = LatLng(25.0330, 121.5654);
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: _defaultPosition,
    zoom: 15,
  );

  LatLng _currentPosition = _defaultPosition;
  late bool _hasAnimatedToCurrent = !widget.followUserOnStart;

  // 防抖用的 Timer
  Timer? _cameraMoveTimer;

  // 地圖樣式統一由 AppMapStyles 提供，並隨淺色/深色主題切換。

  LifecycleCoordinator? _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = context.read<LifecycleCoordinator>()..register(this);
    _getCurrentLocation(requestPermission: true);
  }

  // 生命週期由 LifecycleCoordinator 統一派發。舊版在每次 resumed（包含下拉通知列）
  // 都重新定位且會「請求權限」，拒絕權限的使用者每次回到 App 都會再被詢問。
  @override
  void onAppBackground() {}

  @override
  void onAppForeground(Duration backgroundFor) {
    if (!mounted || backgroundFor < const Duration(seconds: 60)) return;
    _getCurrentLocation(requestPermission: false);
  }

  @override
  void didUpdateWidget(map oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 只在必要時更新地圖元素
    if (oldWidget.markers != widget.markers && _isMapReady) {
      _updateMarkersSafely();
    }

    if (oldWidget.polylines != widget.polylines && _isMapReady) {
      _updatePolylinesSafely();
    }
  }

  /// 安全更新標記（使用防抖）
  void _updateMarkersSafely() {
    if (!_isMapReady || !mounted) return;

    // 取消之前的更新
    _cameraMoveTimer?.cancel();

    _cameraMoveTimer = Timer(const Duration(milliseconds: 50), () {
      if (mounted && _isMapReady) {
        setState(() {
          // 觸發重建
        });
      }
    });
  }

  /// 安全更新 Polyline
  void _updatePolylinesSafely() {
    if (!_isMapReady || !mounted) return;

    _cameraMoveTimer?.cancel();
    _cameraMoveTimer = Timer(const Duration(milliseconds: 50), () {
      if (mounted && _isMapReady) {
        setState(() {});
      }
    });
  }

  Future<void> _getCurrentLocation({bool requestPermission = false}) async {
    if (!widget.myLocationEnabled) return;
    final diagnostics = AppLifecycleDiagnostics.instance;
    diagnostics.setGpsState('refresh_started');
    final result = await context.read<LocationService>().current(
          requestPermission: requestPermission,
          allowLastKnown: const Duration(minutes: 2),
          timeout: const Duration(seconds: 5),
        );
    if (!mounted) return;
    diagnostics.setGpsState(result.status.name);
    final granted = result.permission == LocationPermissionStatus.granted;
    if (granted != _locationPermissionGranted) {
      setState(() => _locationPermissionGranted = granted);
    }
    final fix = result.fix;
    if (fix == null) return;
    _currentPosition = LatLng(fix.latitude, fix.longitude);
    context.read<LocationProvider>().setLocation(fix.latitude, fix.longitude);
    if (_mapController != null && !_hasAnimatedToCurrent && _isMapReady) {
      await _mapController!
          .animateCamera(CameraUpdate.newLatLngZoom(_currentPosition, 15));
      _hasAnimatedToCurrent = true;
    }
  }

  /// 定位按鈕：移動相機（保留使用者已放大的倍率）並通知頁面。
  Future<void> _onLocated(LocationFix fix) async {
    _currentPosition = LatLng(fix.latitude, fix.longitude);
    if (!_locationPermissionGranted)
      setState(() => _locationPermissionGranted = true);
    context.read<LocationProvider>().setLocation(fix.latitude, fix.longitude);
    final controller = _mapController;
    if (controller != null && _isMapReady) {
      final zoom = await controller.getZoomLevel();
      await controller.animateCamera(
          CameraUpdate.newLatLngZoom(_currentPosition, zoom < 15 ? 16 : zoom));
    }
    await widget.onLocated?.call(fix);
  }

  /// 處理相機移動（加入防抖）
  void _onCameraMove(CameraPosition position) {
    // 防抖：避免頻繁觸發
    if (_cameraMoveTimer?.isActive ?? false) {
      _cameraMoveTimer?.cancel();
    }

    _cameraMoveTimer = Timer(const Duration(milliseconds: 16), () {
      if (mounted && widget.onCameraMove != null) {
        widget.onCameraMove!(position);
      }
    });
  }

  /// 處理相機閒置
  void _onCameraIdle() {
    _cameraMoveTimer?.cancel();
    if (mounted && widget.onCameraIdle != null) {
      widget.onCameraIdle!();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // 獲取 markers 和 polylines（使用 select 避免不必要的重建）
    final markers = widget.markers ?? (context.watch<MarkerProvider>().markers);

    final polylines =
        widget.polylines ?? (context.watch<PolylineProvider>().polylines);

    final googleMap = RepaintBoundary(
      child: GoogleMap(
        // 基本配置
        initialCameraPosition:
            widget.initialCameraPosition ?? _initialCameraPosition,

        // 效能優化配置
        buildingsEnabled: widget.buildingsEnabled, // 關閉 3D 建築
        zoomControlsEnabled: widget.zoomControlsEnabled,
        compassEnabled: widget.compassEnabled,
        trafficEnabled: widget.trafficEnabled,
        indoorViewEnabled: widget.indoorViewEnabled,
        style: AppMapStyles.of(context),

        // 地圖元素
        markers: markers,
        polylines: polylines,
        clusterManagers: widget.clusterManagers ?? const {},
        // 定位功能
        myLocationEnabled:
            widget.myLocationEnabled && _locationPermissionGranted,
        // 原生按鈕只在已授權時出現且沒有失敗提示，改用 MapLocateButton。
        myLocationButtonEnabled: false,

        // 手勢識別
        gestureRecognizers: {
          Factory<OneSequenceGestureRecognizer>(
            () => EagerGestureRecognizer(),
          ),
        },

        // 回調函數
        onMapCreated: (controller) {
          if (!_isMapReady) {
            _mapController = controller;
            _isMapReady = true;
            widget.onMapCreated?.call(controller);

            // 如果還沒定位到目前位置，再次嘗試
            if (!_hasAnimatedToCurrent) {
              _getCurrentLocation();
            }
          }
        },

        onCameraMove: _onCameraMove,
        onCameraIdle: _onCameraIdle,
      ),
    );
    if (!widget.showLocateButton || !widget.myLocationEnabled) return googleMap;
    return Stack(
      children: [
        Positioned.fill(child: googleMap),
        Positioned(
          top: 12,
          right: 12,
          child: SafeArea(
              child: MapLocateButton(heroTag: this, onLocated: _onLocated)),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _lifecycle?.unregister(this);
    _cameraMoveTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }
}

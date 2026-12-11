import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/core/widgets/app_custom_bar.dart';
import 'package:provider/provider.dart';
import 'package:com.rsmn574.app/features/traffic/data/state/traffic_provider.dart';
import 'dart:async';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';
import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/core/utils/convert.dart'
    show calculateApproxDistance;
import 'package:com.rsmn574.app/design_system/components/app_navigation.dart';
import 'package:com.rsmn574.app/features/traffic/data/model/freeway_models.dart';
import 'package:com.rsmn574.app/features/traffic/data/widgets/freeway_tabs.dart';

class Traffic extends StatefulWidget {
  const Traffic({super.key});

  @override
  State<Traffic> createState() => _TrafficState();
}

// 請確定檔案最上方有 import：

// 如果你已經在同一檔案有 FreeWayInfoPage、tdxService 等，請保持其他程式碼不變。

/// 行車資訊頁。
///
/// 2026-11-24 稽核：原本整頁使用寫死與隨機產生的示範資料（固定的「國道1號 23.6k 施工」、
/// 「圓山交流道 1.2 km」、CMS 文字，並每 5 秒在時速 < 75 時跳出紅色事故警示），
/// 會誤導駕駛。現在只顯示真實資料：GPS（位置、精度、方向、速度）與 TDX 國道即時事件；
/// 沒有資料來源的「最近交流道」「CMS」已移除，也不推算「前方 3 公里」事件。
class _TrafficState extends State<Traffic>
    with SingleTickerProviderStateMixin
    implements LifecycleAware {
  /// 總覽／路段車速／事件地圖／資訊看板。地圖可拖曳，分頁不用左右滑動切換。
  late final TabController _tabs = TabController(length: 4, vsync: this);

  late String gps = AppLocalizations.of(context)!.text_621;
  String direction = "—";
  double? vdSpeed; // km/h；尚未取得 GPS 速度時為 null（顯示「—」，不模擬）
  double gpsAccuracy = 0.0; // GPS 精度 (公尺)
  bool _locationGranted = false;

  /// TDX 國道即時事件（與「高速公路道路事件資訊」頁共用 TrafficProvider 快取）。
  late Future<List<dynamic>> _events =
      context.read<TrafficProvider>().freewayRoadEvents();
  LifecycleCoordinator? _lifecycle;

  // -------- GPS stream & smoothing ----------
  StreamSubscription<Position>? _positionStreamSub;
  Position? _lastPosition;
  final List<double> _speedBuffer = []; // 存放最近幾筆速度 (km/h) 做平滑
  final int _speedBufferSize = 5; // 移動平均的樣本數，可調整

  @override
  void initState() {
    super.initState();
    _lifecycle = context.read<LifecycleCoordinator>()..register(this);
    _initLocation();
  }

  @override
  void dispose() {
    _lifecycle?.unregister(this);
    _positionStreamSub?.cancel();
    _tabs.dispose();
    super.dispose();
  }

  // 背景時停止高頻 GPS（distanceFilter 1 公尺），回前景再開始；離開超過 1 分鐘才重抓事件。
  @override
  void onAppBackground() {
    _positionStreamSub?.cancel();
    _positionStreamSub = null;
  }

  @override
  void onAppForeground(Duration backgroundFor) {
    if (!mounted) return;
    if (_locationGranted && _positionStreamSub == null) _startPositionStream();
    if (backgroundFor > const Duration(minutes: 1)) _reloadEvents(force: true);
  }

  Future<void> _reloadEvents({bool force = false}) async {
    final future =
        context.read<TrafficProvider>().freewayRoadEvents(force: force);
    setState(() {
      _events = future;
    });
    try {
      await future;
    } catch (_) {
      // 錯誤由 FutureBuilder 顯示（AppErrorView）。
    }
  }

  // -----------------------------
  // 初始化定位權限並開始監聽位置
  // -----------------------------
  Future<void> _initLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      _locationGranted = true;
      if (!mounted) return;
      _startPositionStream();
    } else {
      if (!mounted) return;
      setState(() {
        gps = AppLocalizations.of(context)!.text_625;
      });
    }
  }

  void _startPositionStream() {
    // 你可以根據需求調整 accuracy / distanceFilter / intervalDuration
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 1, // 當移動超過 1 公尺才更新（減少頻率）
      // Android/iOS 可使用時間間隔設定 (較新 geolocator 版本支援)
      // timeLimit: Duration(seconds:1) // 若使用舊版可用 getPositionStream(...).listen(...)
    );

    _positionStreamSub =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
      (Position pos) {
        if (mounted) _onNewPosition(pos);
      },
      onError: (e) {
        // 錯誤處理（可擴充）
        debugPrint('position stream error: $e');
      },
    );
  }

  // -----------------------------
  // 當收到新位置時處理
  // -----------------------------
  void _onNewPosition(Position pos) {
    // 更新 GPS 字串
    final latStr = pos.latitude.toStringAsFixed(6);
    final lonStr = pos.longitude.toStringAsFixed(6);
    gps = "$latStr, $lonStr";

    // GPS 精度
    gpsAccuracy = pos.accuracy; // 公尺

    // 取得方向：優先使用 pos.heading，否則用前一位置算 bearing
    double bearing = 0.0;
    if (pos.heading != null && pos.heading.isFinite && pos.heading >= 0) {
      bearing = pos.heading;
    } else if (_lastPosition != null) {
      bearing = _calcBearing(_lastPosition!.latitude, _lastPosition!.longitude,
          pos.latitude, pos.longitude);
    }
    direction = _bearingToDirection(bearing);

    // 取得速度
    double speedKmh = 0.0;
    if (pos.speed != null && pos.speed.isFinite && pos.speed >= 0) {
      speedKmh = pos.speed * 3.6; // m/s -> km/h
    } else if (_lastPosition != null &&
        pos.timestamp != null &&
        _lastPosition!.timestamp != null) {
      final distance = Geolocator.distanceBetween(_lastPosition!.latitude,
          _lastPosition!.longitude, pos.latitude, pos.longitude); // 公尺
      final dt =
          pos.timestamp!.difference(_lastPosition!.timestamp!).inMilliseconds /
              1000.0;
      if (dt > 0) {
        speedKmh = (distance / dt) * 3.6;
      }
    }

    // 僅保留精度 < 10 公尺的速度 (可調整)
    if (gpsAccuracy <= 10) {
      _speedBuffer.add(speedKmh);
    }

    // 平滑速度 (移動平均)
    if (_speedBuffer.length > _speedBufferSize) _speedBuffer.removeAt(0);
    vdSpeed = _speedBuffer.isNotEmpty
        ? (_speedBuffer.reduce((a, b) => a + b) / _speedBuffer.length)
        : null;

    // 儲存為 last position
    _lastPosition = pos;

    // 更新 UI
    setState(() {});
  }

  // -----------------------------
  // Bearing / Direction 工具
  // -----------------------------
  double _calcBearing(double lat1, double lon1, double lat2, double lon2) {
    final toRad = (double d) => d * pi / 180.0;
    final dLon = toRad(lon2 - lon1);
    final y = sin(dLon) * cos(toRad(lat2));
    final x = cos(toRad(lat1)) * sin(toRad(lat2)) -
        sin(toRad(lat1)) * cos(toRad(lat2)) * cos(dLon);
    final brng = atan2(y, x);
    return (brng * 180 / pi + 360) % 360;
  }

  String _bearingToDirection(double bearing) {
    if (bearing < 22.5 || bearing >= 337.5) {
      return AppLocalizations.of(context)!.text_628;
    }
    if (bearing < 67.5) return AppLocalizations.of(context)!.text_629;
    if (bearing < 112.5) return AppLocalizations.of(context)!.text_630;
    if (bearing < 157.5) return AppLocalizations.of(context)!.text_631;
    if (bearing < 202.5) return AppLocalizations.of(context)!.text_632;
    if (bearing < 247.5) return AppLocalizations.of(context)!.text_633;
    if (bearing < 292.5) return AppLocalizations.of(context)!.text_634;
    return AppLocalizations.of(context)!.text_635;
  }

  /// 目前位置：本頁 GPS 串流優先，其次為 App 的 LocationProvider。
  ({double lat, double lng})? _here(BuildContext context) {
    final p = _lastPosition;
    if (p != null) return (lat: p.latitude, lng: p.longitude);
    return currentUserPosition(context);
  }

  /// 事件依距離排序（有位置時）；沒有座標的事件排在最後、距離為 null。
  List<(FreewayEvent, double?)> _nearestEvents(
      List<dynamic> raw, ({double lat, double lng})? here) {
    final events = [
      for (final e in raw)
        if (e is Map) FreewayEvent.fromJson(Map<String, dynamic>.from(e)),
    ];
    final rows = [
      for (final e in events)
        (
          e,
          here != null && e.hasPosition
              ? calculateApproxDistance(here.lat, here.lng, e.lat!, e.lng!)
              : null,
        ),
    ];
    if (here != null) {
      rows.sort((a, b) =>
          (a.$2 ?? double.infinity).compareTo(b.$2 ?? double.infinity));
    }
    return rows;
  }

  // -----------------------------
  // UI 主體（保持你原本 UI）
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppCustomBar(
        centerTitle: true,
        title: context.l10n.trafficPageTitle,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: context.l10n.commonMoreOptions,
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.more_vert_rounded,
                  size: 20,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              onPressed: _showInfoMenu, // 改為調用底部彈出菜單
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTabBar(
            controller: _tabs,
            // 四個分頁要一眼看全（內容頁不能左右滑）；「圖示＋四字」在約 393 dp 寬的
            // 實機會被截成「路段…」，所以只放文字。
            tabs: [
              AppTabItem(label: context.l10n.trafficTabOverview),
              AppTabItem(label: context.l10n.trafficTabSpeed),
              AppTabItem(label: context.l10n.trafficTabEventMap),
              AppTabItem(label: context.l10n.trafficTabCms),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildOverview(context),
                const FreewaySpeedTab(),
                const FreewayEventMapTab(),
                const FreewayCmsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: () => _reloadEvents(force: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildCard(
              AppLocalizations.of(context)!.text_637,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("GPS：$gps", style: const TextStyle(fontSize: 16)),
                  Text(
                      context.l10n
                          .trafficGpsAccuracy(gpsAccuracy.toStringAsFixed(1)),
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onSurfaceVariant,
                      )),
                  Text(context.l10n.trafficHeading(direction),
                      style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context.l10n.trafficLiveSpeed,
              Text(
                vdSpeed?.toStringAsFixed(1) ?? '—',
                style:
                    const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context.l10n.trafficFreewayLiveEvents,
              FutureBuilder<List<dynamic>>(
                future: _events,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: AppLoadingIndicator());
                  }
                  if (snapshot.hasError) {
                    return AppErrorView(
                      error: snapshot.error!,
                      compact: true,
                      onRetry: () => _reloadEvents(force: true),
                    );
                  }
                  final events = snapshot.data ?? const [];
                  if (events.isEmpty) {
                    return Text(AppLocalizations.of(context)!.text_645,
                        style: const TextStyle(fontSize: 16));
                  }
                  final fallback = AppLocalizations.of(context)!.text_646;
                  final here = _here(context);
                  final nearby = _nearestEvents(events, here);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          here != null
                              ? context.l10n.trafficNearbyEvents
                              : context.l10n.trafficNearbyNeedsLocation,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ),
                      for (final (event, meters) in nearby.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            [
                              '• ${event.title.isEmpty ? fallback : event.title}',
                              if (meters != null)
                                context.l10n.trafficEventDistance(
                                    TransitFormat.distance(context, meters)),
                            ].join(' · '),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                                builder: (_) => const FreeWayInfoPage()),
                          ),
                          child: Text(
                              context.l10n.commonViewAllCount(events.length)),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 30),
            FutureBuilder<List<dynamic>>(
              future: _events,
              builder: (context, snapshot) {
                final busy =
                    snapshot.connectionState == ConnectionState.waiting;
                return CupertinoButton.filled(
                  // 載入中停用，避免重複送出。
                  onPressed: busy ? null : () => _reloadEvents(force: true),
                  child: busy
                      ? CupertinoActivityIndicator(color: colorScheme.onPrimary)
                      : Text(context.l10n.commonRefresh),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------
  // 以下保持你原本的 menu 與 card 函式（請放回原本實作或保留）
  // -----------------------------
  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.pop(context); // 關閉底部菜單
          onTap(); // 執行對應的操作
        },
        borderRadius: BorderRadius.circular(16),
        splashColor: color.withValues(alpha: 0.1),
        highlightColor: color.withValues(alpha: 0.05),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // 圖標
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: colorScheme.onPrimary,
                ),
              ),
              const SizedBox(width: 16),
              // 文字資訊
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // 導航箭頭
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToFreeWayInfo() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FreeWayInfoPage(),
      ),
    );
  }

  void _showInfoMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8, // 限制最大高度
        ),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainer,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          // 添加滾動支持
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 拖拽指示器
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _buildMenuOption(
                icon: Icons.info_outline_rounded,
                title: AppLocalizations.of(context)!.text_643,
                subtitle: AppLocalizations.of(context)!.text_644,
                color: Theme.of(context).colorScheme.primary,
                onTap: _navigateToFreeWayInfo,
              ),

              const SizedBox(height: 20),
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }

  // -----------------------------
  // 統一的卡片 UI
  // -----------------------------
  Widget _buildCard(String title, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class FreeWayInfoPage extends StatelessWidget {
  const FreeWayInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppCustomBar(
        title: AppLocalizations.of(context)!.text_643,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: context.read<TrafficProvider>().freewayRoadEvents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppPageLoading();
          }
          if (snapshot.hasError) {
            // 不把原始例外顯示給使用者（Debug 也一樣；細節看日誌）。
            return AppErrorView(error: snapshot.error!);
          }
          final events = snapshot.data ?? [];
          if (events.isEmpty) {
            return Center(child: Text(AppLocalizations.of(context)!.text_645));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              final location = event['Location']?['FreeExpressHighway'] ?? {};
              final impact = event['Impact'] ?? {};

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event['EventTitle'] ??
                            AppLocalizations.of(context)!.text_646,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(location.isNotEmpty
                          ? '${location['Road'] ?? ''} ${location['Direction'] ?? ''} ${location['StartKM'] ?? ''}～${location['EndKM'] ?? ''} (${location['SectionStart'] ?? ''} → ${location['SectionEnd'] ?? ''})'
                          : AppLocalizations.of(context)!.text_647),
                      const SizedBox(height: 4),
                      Text(context.l10n.trafficImpact(
                          '${impact['Description'] ?? AppLocalizations.of(context)!.text_648}')),
                      Text(context.l10n.trafficBlockedLanes(
                          '${impact['BlockedLanes'] ?? AppLocalizations.of(context)!.text_648}')),
                      const SizedBox(height: 4),
                      Text(context.l10n.trafficSource(
                          '${event['Source'] ?? AppLocalizations.of(context)!.text_321}')),
                      Text(context.l10n.trafficPublishedUpdated(
                          '${event['PublishTime'] ?? AppLocalizations.of(context)!.text_321}',
                          '${event['LastUpdateTime'] ?? AppLocalizations.of(context)!.text_321}')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

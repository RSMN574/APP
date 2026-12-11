import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/core/utils/external_link.dart';
import 'package:com.rsmn574.app/core/widgets/map/app_map_view.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/features/railway/data/services/tra/tra_station_service.dart';

import '../model/taiwan_trip_route.dart';
import '../services/bus_stop_time_formatter.dart';
import '../state/bus_provider.dart';

/// 台灣好行路線頁：路線圖（線型＋站點）與各方向站序、預估到站。
///
/// 預估到站每 30 秒更新（[PeriodicRefresher]，背景暫停、回前景過期立即更新）；
/// 站序與線型是靜態資料。即時資料失敗時保留站序並在頂端顯示錯誤（可重試）。
class TaiwanTripRoutePage extends StatefulWidget {
  const TaiwanTripRoutePage({super.key, required this.route});

  final TaiwanTripRoute route;

  @override
  State<TaiwanTripRoutePage> createState() => _TaiwanTripRoutePageState();
}

class _TaiwanTripRoutePageState extends State<TaiwanTripRoutePage> {
  late Future<TaiwanTripRouteStops> _stops;
  Future<List<String>>? _shapes;
  Map<(String, int), Map<String, dynamic>> _eta = const {};
  Object? _etaError;
  DateTime? _etaAt;
  late final PeriodicRefresher _refresher = PeriodicRefresher(
    interval: const Duration(seconds: 30),
    onRefresh: _loadEta,
  );
  LifecycleCoordinator? _lifecycle;

  String get _uid => widget.route.routeUid;

  @override
  void initState() {
    super.initState();
    final bus = context.read<BusProvider>();
    _stops = bus.fetchTaiwanTripStops(_uid);
    // 線型只是加分：失敗時地圖只畫站點，不影響站序。
    _shapes =
        bus.fetchTaiwanTripShapes(_uid).catchError((Object _) => <String>[]);
    unawaited(_loadEta());
    _lifecycle = context.read<LifecycleCoordinator>()..register(_refresher);
    _refresher.start();
  }

  @override
  void dispose() {
    _refresher.stop();
    _lifecycle?.unregister(_refresher);
    super.dispose();
  }

  Future<void> _loadEta() async {
    try {
      final eta = await context.read<BusProvider>().fetchTaiwanTripEta(_uid);
      if (!mounted) return;
      setState(() {
        _eta = eta;
        _etaError = null;
        _etaAt = DateTime.now();
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _etaError = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final english = context.isEnglishUi;
    final route = widget.route;
    return FutureBuilder<TaiwanTripRouteStops>(
      future: _stops,
      builder: (context, snapshot) {
        final stops = snapshot.data;
        final directions = stops?.byDirection.keys.toList() ?? const <int>[];
        final body = snapshot.hasError
            ? AppErrorView(
                error: snapshot.error!,
                onRetry: () => setState(() {
                  _stops =
                      context.read<BusProvider>().fetchTaiwanTripStops(_uid);
                }),
              )
            : stops == null
                ? const AppPageLoading()
                : directions.isEmpty
                    ? AppEmptyState(
                        icon: Icons.signpost_outlined,
                        message: l10n.taiwanTripNoStops,
                      )
                    : TabBarView(
                        children: [
                          for (final d in directions)
                            _DirectionView(
                              route: route,
                              direction: d,
                              stops: stops.byDirection[d]!,
                              eta: _eta,
                              etaError: _etaError,
                              etaAt: _etaAt,
                              shapes: _shapes,
                              onRefresh: _loadEta,
                            ),
                        ],
                      );
        return DefaultTabController(
          length: directions.isEmpty ? 1 : directions.length,
          child: Scaffold(
            appBar: AppCustomBar(
              title: route.name(english),
              actions: [
                if (route.routeMapImageUrl != null)
                  appBarActionButton(
                    context: context,
                    icon: Icons.map_outlined,
                    tooltip: l10n.taiwanTripRouteMap,
                    onPressed: () => unawaited(openExternalLink(
                        context, Uri.parse(route.routeMapImageUrl!))),
                  ),
              ],
              bottom: directions.length < 2
                  ? null
                  : AppTabBar(
                      isScrollable: directions.length > 2,
                      tabs: [
                        for (final d in directions)
                          AppTabItem(
                            label: l10n.taiwanTripToward(
                                stops!.byDirection[d]!.last.name(english)),
                          ),
                      ],
                    ),
            ),
            body: body,
          ),
        );
      },
    );
  }
}

class _DirectionView extends StatelessWidget {
  const _DirectionView({
    required this.route,
    required this.direction,
    required this.stops,
    required this.eta,
    required this.etaError,
    required this.etaAt,
    required this.shapes,
    required this.onRefresh,
  });

  final TaiwanTripRoute route;
  final int direction;
  final List<TaiwanTripStop> stops;
  final Map<(String, int), Map<String, dynamic>> eta;
  final Object? etaError;
  final DateTime? etaAt;
  final Future<List<String>>? shapes;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final english = context.isEnglishUi;
    final now = DateTime.now();
    final located = [
      for (final s in stops)
        if (s.lat != 0 || s.lng != 0) s
    ];
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          if (located.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: ClipRRect(
                borderRadius: AppRadius.roundedLg,
                child: SizedBox(
                  height: 220,
                  child: FutureBuilder<List<String>>(
                    future: shapes,
                    builder: (context, snap) => AppMapView(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(located.first.lat, located.first.lng),
                        zoom: 12,
                      ),
                      markers: {
                        for (final s in located)
                          Marker(
                            markerId: MarkerId('tt:$direction:${s.stopUid}'),
                            position: LatLng(s.lat, s.lng),
                            infoWindow: InfoWindow(title: s.name(english)),
                          ),
                      },
                      polylines: {
                        for (final (i, line) in [
                          for (final wkt in snap.data ?? const <String>[])
                            ...TraStationService.parseWKTGeometry(wkt),
                        ].indexed)
                          Polyline(
                            polylineId: PolylineId('tt:$i'),
                            points: line,
                            color: Theme.of(context).colorScheme.primary,
                            width: 4,
                          ),
                      },
                      onMapCreated: (c) => unawaited(c.tryAnimateCamera(
                        CameraUpdate.newLatLngBounds(_bounds(located), 32),
                      )),
                    ),
                  ),
                ),
              ),
            ),
          if (etaError != null)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
              child: AppErrorView(
                error: etaError!,
                compact: true,
                onRetry: () => unawaited(onRefresh()),
              ),
            ),
          if (route.operators(english).isNotEmpty || etaAt != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.pageMargin,
                  AppSpacing.sm, AppSpacing.pageMargin, AppSpacing.sm),
              child: Text(
                [
                  if (route.operators(english).isNotEmpty)
                    route.operators(english),
                  if (etaAt != null)
                    l10n.taiwanTripUpdatedAt(TransitFormat.time(etaAt!)),
                ].join(' · '),
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: context.appColors.textSecondary),
              ),
            ),
          for (final s in stops)
            () {
              final arrival = BusStopTimeFormatter.format(
                stopTime: eta[(s.stopUid, direction)],
                l10n: l10n,
                now: now,
              );
              return AppListTile(
                title: s.name(english),
                leading: CircleAvatar(
                  radius: 14,
                  child: Text('${s.sequence}',
                      style: Theme.of(context).textTheme.labelMedium),
                ),
                trailing: ArrivalChip(
                  status: arrival.status,
                  label: arrival.displayTime,
                ),
              );
            }(),
        ],
      ),
    );
  }

  static LatLngBounds _bounds(List<TaiwanTripStop> stops) {
    var minLat = stops.first.lat, maxLat = stops.first.lat;
    var minLng = stops.first.lng, maxLng = stops.first.lng;
    for (final s in stops) {
      if (s.lat < minLat) minLat = s.lat;
      if (s.lat > maxLat) maxLat = s.lat;
      if (s.lng < minLng) minLng = s.lng;
      if (s.lng > maxLng) maxLng = s.lng;
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }
}

// 行車資訊頁的國道分頁：路段車速、事件地圖、資訊看板（CMS）。
// 資料皆來自 TDX（經後端代理）；失敗一律以 AppErrorView 顯示並可重試。
import 'dart:math' as math;

import 'package:com.rsmn574.app/const/regular_class.dart' show LocationProvider;
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/core/utils/convert.dart'
    show calculateApproxDistance;
import 'package:com.rsmn574.app/core/widgets/map.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

import '../model/freeway_models.dart';
import '../state/traffic_provider.dart';

// ---------------------------------------------------------------------------
// 共用
// ---------------------------------------------------------------------------

String freewayDirectionLabel(AppLocalizations l10n, FreewayDirection? d) =>
    switch (d) {
      FreewayDirection.north => l10n.trafficDirectionNorth,
      FreewayDirection.south => l10n.trafficDirectionSouth,
      FreewayDirection.east => l10n.trafficDirectionEast,
      FreewayDirection.west => l10n.trafficDirectionWest,
      null => '—',
    };

String freewayCongestionLabel(AppLocalizations l10n, FreewayCongestion c) =>
    switch (c) {
      FreewayCongestion.smooth => l10n.trafficCongestionSmooth,
      FreewayCongestion.heavy => l10n.trafficCongestionHeavy,
      FreewayCongestion.congested => l10n.trafficCongestionCongested,
      FreewayCongestion.unknown => l10n.trafficCongestionUnknown,
    };

AppTone freewayCongestionTone(FreewayCongestion c) => switch (c) {
      FreewayCongestion.smooth => AppTone.success,
      FreewayCongestion.heavy => AppTone.warning,
      FreewayCongestion.congested => AppTone.danger,
      FreewayCongestion.unknown => AppTone.neutral,
    };

/// 使用者目前位置（LocationProvider 尚未定位時為 null）。
({double lat, double lng})? currentUserPosition(BuildContext context) {
  final p = context.watch<LocationProvider>();
  if (p.latitude == 0 && p.longitude == 0) return null;
  return (lat: p.latitude, lng: p.longitude);
}

/// 行駛時間：不到 1 分鐘也顯示 1 分（避免出現「0 分」）。
String _travelTime(BuildContext context, Duration d) => TransitFormat.duration(
    context, Duration(minutes: math.max(1, (d.inSeconds / 60).ceil())));

/// 依行車順序排序：北向、西向里程遞減。
int _byTravelOrder(FreewayDirection? dir, double? a, double? b) {
  final x = a ?? double.infinity, y = b ?? double.infinity;
  return dir != null && dir.kmDecreasing ? y.compareTo(x) : x.compareTo(y);
}

/// 道路選單＋方向選擇。
class FreewayRoadFilter extends StatelessWidget {
  const FreewayRoadFilter({
    super.key,
    required this.roads,
    required this.road,
    required this.directions,
    required this.direction,
    required this.onRoad,
    required this.onDirection,
    this.trailing,
  });

  final List<FreewayRoad> roads;
  final FreewayRoad? road;
  final List<FreewayDirection> directions;
  final FreewayDirection? direction;
  final ValueChanged<FreewayRoad> onRoad;
  final ValueChanged<FreewayDirection> onDirection;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<FreewayRoad>(
                  initialValue: road,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.trafficSelectRoad,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final r in roads)
                      DropdownMenuItem(
                        value: r,
                        child: Text(r.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (r) {
                    if (r != null) onRoad(r);
                  },
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                trailing!,
              ],
            ],
          ),
          if (directions.length > 1 && direction != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppChoiceChipBar<FreewayDirection>(
              padding: EdgeInsets.zero,
              options: [
                for (final d in directions)
                  AppSegment(value: d, label: freewayDirectionLabel(l10n, d)),
              ],
              selected: direction!,
              onSelected: onDirection,
            ),
          ],
        ],
      ),
    );
  }
}

/// 依道路代碼排序（國道 1、3… 在前；沒有代碼的聯絡道在後）。
List<FreewayRoad> _sortedRoads(Iterable<FreewayRoad> roads) {
  final list = roads.toSet().toList()
    ..sort((a, b) {
      if (a.id.isEmpty != b.id.isEmpty) return a.id.isEmpty ? 1 : -1;
      final c = a.id.compareTo(b.id);
      return c != 0 ? c : a.name.compareTo(b.name);
    });
  return list;
}

List<FreewayDirection> _directionsOf(Iterable<FreewayDirection?> dirs) =>
    FreewayDirection.values.where(dirs.contains).toList();

// ---------------------------------------------------------------------------
// 路段車速
// ---------------------------------------------------------------------------

class FreewaySpeedTab extends StatefulWidget {
  const FreewaySpeedTab({super.key});

  @override
  State<FreewaySpeedTab> createState() => _FreewaySpeedTabState();
}

class _FreewaySpeedTabState extends State<FreewaySpeedTab>
    with AutomaticKeepAliveClientMixin {
  late Future<List<FreewaySectionSpeed>> _future =
      context.read<TrafficProvider>().sectionSpeeds();
  FreewayRoad? _road;
  FreewayDirection? _direction;

  @override
  bool get wantKeepAlive => true;

  Future<void> _reload() async {
    final f = context.read<TrafficProvider>().sectionSpeeds(force: true);
    setState(() {
      _future = f;
    });
    try {
      await f;
    } on Exception {
      // 由 FutureBuilder 顯示錯誤。
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    return FutureBuilder<List<FreewaySectionSpeed>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const AppLoadingIndicator();
        }
        if (snap.hasError) {
          return AppErrorView(error: snap.error!, onRetry: _reload);
        }
        final all = snap.data ?? const <FreewaySectionSpeed>[];
        final roads = _sortedRoads(all.map((s) => s.section.road));
        final road = roads.contains(_road) ? _road : roads.firstOrNull;
        final onRoad = all.where((s) => s.section.road == road).toList();
        final dirs = _directionsOf(onRoad.map((s) => s.section.direction));
        final dir = dirs.contains(_direction) ? _direction : dirs.firstOrNull;
        final rows = onRoad.where((s) => s.section.direction == dir).toList()
          ..sort((a, b) =>
              _byTravelOrder(dir, a.section.startKm, b.section.startKm));
        final latest = rows
            .map((r) => r.collectedAt)
            .whereType<DateTime>()
            .fold<DateTime?>(null, (m, t) => m == null || t.isAfter(m) ? t : m);

        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              FreewayRoadFilter(
                roads: roads,
                road: road,
                directions: dirs,
                direction: dir,
                onRoad: (r) => setState(() {
                  _road = r;
                  _direction = null;
                }),
                onDirection: (d) => setState(() => _direction = d),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
                child: Text(
                  [
                    l10n.trafficCongestionLegend,
                    if (latest != null)
                      l10n.trafficDataTime(
                          TransitFormat.time(TaiwanTime.from(latest))),
                  ].join('\n'),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: context.appColors.textSecondary),
                ),
              ),
              if (rows.isEmpty)
                AppEmptyState(
                  icon: Icons.add_road_rounded,
                  message: l10n.trafficNoSections,
                )
              else
                for (final r in rows) _SpeedRow(row: r),
            ],
          ),
        );
      },
    );
  }
}

class _SpeedRow extends StatelessWidget {
  const _SpeedRow({required this.row});
  final FreewaySectionSpeed row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = row.section;
    final tone = freewayCongestionTone(row.congestion);
    final details = [
      if (row.travelTime != null)
        l10n.trafficTravelTime(_travelTime(context, row.travelTime!)),
      if (s.speedLimit != null) l10n.trafficSpeedLimit(s.speedLimit!),
    ].join(' · ');
    return AppListTile(
      leading: Container(
        width: 6,
        height: 40,
        decoration: BoxDecoration(
          color: tone.resolve(context).accent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
      title: l10n.trafficSectionRange(s.start, s.end),
      subtitle: details.isEmpty ? null : details,
      showChevron: false,
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            row.speedKmh == null ? '—' : l10n.trafficSpeedKmh(row.speedKmh!),
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppBadge(
            label: freewayCongestionLabel(l10n, row.congestion),
            tone: tone,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 事件地圖
// ---------------------------------------------------------------------------

class FreewayEventMapTab extends StatefulWidget {
  const FreewayEventMapTab({super.key});

  @override
  State<FreewayEventMapTab> createState() => _FreewayEventMapTabState();
}

class _FreewayEventMapTabState extends State<FreewayEventMapTab>
    with AutomaticKeepAliveClientMixin {
  late Future<List<FreewayEvent>> _future =
      context.read<TrafficProvider>().freewayEvents();

  /// null＝全部類型。
  int? _type;

  static const _taiwan = CameraPosition(target: LatLng(23.7, 120.95), zoom: 7);

  @override
  bool get wantKeepAlive => true;

  void _reload() {
    setState(() {
      _future = context.read<TrafficProvider>().freewayEvents(force: true);
    });
  }

  void _showEvent(FreewayEvent e) {
    final l10n = context.l10n;
    final impact = e.raw['Impact'];
    final impactText = impact is Map ? '${impact['Description'] ?? ''}' : '';
    final published = DateTime.tryParse('${e.raw['PublishTime'] ?? ''}');
    showAppBottomSheet<void>(
      context,
      builder: (sheet) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSectionHeader(title: e.title),
            Text(e.description, style: Theme.of(sheet).textTheme.bodyLarge),
            if (impactText.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.trafficImpact(impactText)),
            ],
            if (published != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.trafficPublishedAt(
                    TransitFormat.dateTime(sheet, TaiwanTime.from(published))),
                style: Theme.of(sheet)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: sheet.appColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    return FutureBuilder<List<FreewayEvent>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const AppLoadingIndicator();
        }
        if (snap.hasError) {
          return AppErrorView(error: snap.error!, onRetry: _reload);
        }
        final events = snap.data ?? const <FreewayEvent>[];
        // 類型選項：依正式資料的 EventTitle 命名（同類型取第一個標題）。
        final types = <int, String>{
          for (final e in events)
            if (e.type != null) e.type!: e.title,
        };
        final type = types.containsKey(_type) ? _type : null;
        final shown = events.where((e) => type == null || e.type == type);
        final located = shown.where((e) => e.hasPosition).toList();
        final missing = shown.length - located.length;
        final markers = <Marker>{
          for (final e in located)
            Marker(
              markerId: MarkerId(e.id),
              position: LatLng(e.lat!, e.lng!),
              infoWindow: InfoWindow(title: e.title, snippet: e.description),
              onTap: () => _showEvent(e),
            ),
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (types.length > 1)
              AppChoiceChipBar<int?>(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
                options: [
                  AppSegment<int?>(value: null, label: l10n.commonAll),
                  for (final t in types.entries)
                    AppSegment<int?>(value: t.key, label: t.value),
                ],
                selected: type,
                onSelected: (t) => setState(() => _type = t),
              ),
            if (located.isEmpty || missing > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
                child: Text(
                  located.isEmpty
                      ? l10n.trafficNoEventsWithLocation
                      : l10n.trafficEventsWithoutLocation(missing),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: context.appColors.textSecondary),
                ),
              ),
            Expanded(
              child: map(
                initialCameraPosition: _taiwan,
                followUserOnStart: false,
                markers: markers,
              ),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 資訊看板（CMS）
// ---------------------------------------------------------------------------

class FreewayCmsTab extends StatefulWidget {
  const FreewayCmsTab({super.key});

  @override
  State<FreewayCmsTab> createState() => _FreewayCmsTabState();
}

class _FreewayCmsTabState extends State<FreewayCmsTab>
    with AutomaticKeepAliveClientMixin {
  late Future<List<FreewayCmsMessage>> _future =
      context.read<TrafficProvider>().cmsMessages();
  FreewayRoad? _road;
  FreewayDirection? _direction;
  bool _nearestFirst = false;

  @override
  bool get wantKeepAlive => true;

  Future<void> _reload() async {
    final f = context.read<TrafficProvider>().cmsMessages(force: true);
    setState(() {
      _future = f;
    });
    try {
      await f;
    } on Exception {
      // 由 FutureBuilder 顯示錯誤。
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final here = currentUserPosition(context);
    return FutureBuilder<List<FreewayCmsMessage>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const AppLoadingIndicator();
        }
        if (snap.hasError) {
          return AppErrorView(error: snap.error!, onRetry: _reload);
        }
        final all = snap.data ?? const <FreewayCmsMessage>[];
        final roads = _sortedRoads(all.map((m) => m.cms.road));
        final road = roads.contains(_road) ? _road : roads.firstOrNull;
        final onRoad = all.where((m) => m.cms.road == road).toList();
        final dirs = _directionsOf(onRoad.map((m) => m.cms.direction));
        final dir = dirs.contains(_direction) ? _direction : dirs.firstOrNull;
        final nearest = _nearestFirst && here != null;

        double distance(FreewayCmsMessage m) =>
            calculateApproxDistance(here!.lat, here.lng, m.cms.lat, m.cms.lng);

        final List<FreewayCmsMessage> rows;
        if (nearest) {
          rows = [...all]..sort((a, b) => distance(a).compareTo(distance(b)));
        } else {
          rows = onRoad.where((m) => m.cms.direction == dir).toList()
            ..sort((a, b) => _byTravelOrder(dir, a.cms.mileKm, b.cms.mileKm));
        }

        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              if (!nearest)
                FreewayRoadFilter(
                  roads: roads,
                  road: road,
                  directions: dirs,
                  direction: dir,
                  onRoad: (r) => setState(() {
                    _road = r;
                    _direction = null;
                  }),
                  onDirection: (d) => setState(() => _direction = d),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilterChip(
                    label: Text(l10n.trafficCmsNearestFirst),
                    avatar: const Icon(Icons.near_me_rounded, size: 18),
                    selected: _nearestFirst,
                    onSelected: here == null
                        ? null
                        : (v) => setState(() => _nearestFirst = v),
                  ),
                ),
              ),
              if (here == null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
                  child: Text(l10n.trafficNearbyNeedsLocation,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: context.appColors.textSecondary)),
                ),
              if (rows.isEmpty)
                AppEmptyState(
                    icon: Icons.signpost_outlined,
                    message: l10n.trafficCmsEmpty)
              else
                for (final m in rows.take(nearest ? 30 : rows.length))
                  _CmsCard(
                    message: m,
                    distanceMeters: nearest ? distance(m) : null,
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _CmsCard extends StatelessWidget {
  const _CmsCard({required this.message, this.distanceMeters});
  final FreewayCmsMessage message;
  final double? distanceMeters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cms = message.cms;
    final where = [
      cms.road.name,
      freewayDirectionLabel(l10n, cms.direction),
      if (cms.mileKm != null)
        l10n.trafficCmsMile(cms.mileKm!.toStringAsFixed(1)),
      if (distanceMeters != null)
        l10n.trafficEventDistance(
            TransitFormat.distance(context, distanceMeters!)),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(where,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: context.appColors.textSecondary)),
            const SizedBox(height: AppSpacing.xs),
            for (final line in message.lines)
              Text(line,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

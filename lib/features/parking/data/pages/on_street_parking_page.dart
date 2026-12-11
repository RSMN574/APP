import 'package:com.rsmn574.app/const/regular_class.dart' show LocationProvider;
import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/core/utils/convert.dart'
    show calculateApproxDistance;
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';
import 'package:com.rsmn574.app/core/widgets/map.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

import '../model/on_street_parking.dart';
import '../state/parking_provider.dart';

/// 路邊停車：路段、費率與即時空位（地圖＋依距離排序的清單）。
///
/// 路段失敗 → 整頁錯誤；只有即時空位失敗 → 仍顯示路段，上方顯示可重試的錯誤。
class OnStreetParkingPage extends StatefulWidget {
  const OnStreetParkingPage({super.key, required this.tdxCity});

  /// TDX 城市代碼，例如 `Taichung`。
  final String tdxCity;

  @override
  State<OnStreetParkingPage> createState() => _OnStreetParkingPageState();
}

class _OnStreetParkingPageState extends State<OnStreetParkingPage> {
  late Future<List<OnStreetSegment>> _segments;
  late Future<List<OnStreetAvailability>> _live;
  TaiwantongMapController? _map;
  bool _vacantOnly = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load({bool force = false}) {
    final parking = context.read<ParkingProvider>();
    _segments = parking.onStreetSegments(widget.tdxCity, force: force);
    _live = parking.onStreetAvailability(widget.tdxCity, force: force);
  }

  void _reload() {
    setState(() {
      _load(force: true);
    });
  }

  void _retryLive() {
    setState(() {
      _live = context
          .read<ParkingProvider>()
          .onStreetAvailability(widget.tdxCity, force: true);
    });
  }

  String get _cityName {
    final lang = Localizations.localeOf(context).languageCode;
    return TaiwanCity.tryParse(widget.tdxCity)?.displayName(lang) ??
        widget.tdxCity;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppCustomBar(
        centerTitle: true,
        title: '${l10n.parkingOnStreetTitle} · $_cityName',
        actions: [
          IconButton(
            tooltip: l10n.commonRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reload,
          ),
        ],
      ),
      body: FutureBuilder<List<OnStreetSegment>>(
        future: _segments,
        builder: (context, segSnap) {
          if (segSnap.connectionState != ConnectionState.done) {
            return const AppLoadingIndicator();
          }
          if (segSnap.hasError) {
            return AppErrorView(error: segSnap.error!, onRetry: _reload);
          }
          final segments = segSnap.data!;
          if (segments.isEmpty) {
            return AppEmptyState(
              icon: Icons.local_parking_rounded,
              message: l10n.parkingOnStreetUnsupported(_cityName),
            );
          }
          return FutureBuilder<List<OnStreetAvailability>>(
            future: _live,
            builder: (context, liveSnap) {
              final liveDone = liveSnap.connectionState == ConnectionState.done;
              final live = liveSnap.data ?? const <OnStreetAvailability>[];
              return _body(
                context,
                spots: joinOnStreet(segments, live),
                liveLoading: !liveDone,
                liveError: liveDone ? liveSnap.error : null,
                hasLive: live.isNotEmpty,
                liveTime: _latest(live),
              );
            },
          );
        },
      ),
    );
  }

  static DateTime? _latest(List<OnStreetAvailability> live) {
    DateTime? latest;
    for (final a in live) {
      final t = a.collectedAt;
      if (t != null && (latest == null || t.isAfter(latest))) latest = t;
    }
    return latest;
  }

  Widget _body(
    BuildContext context, {
    required List<OnStreetSpot> spots,
    required bool liveLoading,
    required Object? liveError,
    required bool hasLive,
    required DateTime? liveTime,
  }) {
    final l10n = context.l10n;
    final location = context.watch<LocationProvider>();
    final hasHere = !(location.latitude == 0 && location.longitude == 0);
    double? distanceOf(OnStreetSpot s) => hasHere && s.segment.hasPosition
        ? calculateApproxDistance(location.latitude, location.longitude,
            s.segment.lat!, s.segment.lon!)
        : null;

    final shown = [
      for (final s in spots)
        if (!_vacantOnly || s.hasVacancy) (spot: s, distance: distanceOf(s)),
    ]..sort((a, b) {
        final x = a.distance ?? double.infinity;
        final y = b.distance ?? double.infinity;
        final byDistance = x.compareTo(y);
        return byDistance != 0
            ? byDistance
            : a.spot.segment.name.compareTo(b.spot.segment.name);
      });

    final markers = <Marker>{
      for (final e in shown)
        if (e.spot.segment.hasPosition)
          Marker(
            markerId: MarkerId('onstreet:${e.spot.segment.id}'),
            position: LatLng(e.spot.segment.lat!, e.spot.segment.lon!),
            infoWindow: InfoWindow(
              title: e.spot.segment.name,
              snippet: _vacancyText(context, e.spot),
            ),
          ),
    };
    final first = shown.where((e) => e.spot.segment.hasPosition).firstOrNull;
    final secondary = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: context.appColors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.32,
          child: map(
            initialCameraPosition: first == null
                ? null
                : CameraPosition(
                    target: LatLng(
                        first.spot.segment.lat!, first.spot.segment.lon!),
                    zoom: 15),
            followUserOnStart: first == null,
            markers: const <Marker>{},
            clusteredMarkers: markers,
            onMapCreated: (c) => _map = c,
          ),
        ),
        if (liveError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: AppErrorView(
                error: liveError, onRetry: _retryLive, compact: true),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (hasLive)
                FilterChip(
                  label: Text(l10n.parkingOnStreetVacancyOnly),
                  selected: _vacantOnly,
                  onSelected: (v) => setState(() => _vacantOnly = v),
                ),
              if (liveLoading)
                const SizedBox(
                  width: AppSizes.iconSm,
                  height: AppSizes.iconSm,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (liveError == null && !hasLive)
                Text(l10n.parkingOnStreetNoLiveCity, style: secondary)
              else if (liveTime != null)
                Text(
                    l10n.parkingOnStreetUpdated(
                        TransitFormat.time(TaiwanTime.from(liveTime))),
                    style: secondary),
              if (hasHere) Text(l10n.parkingOnStreetNearest, style: secondary),
            ],
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? AppEmptyState(
                  icon: Icons.local_parking_rounded,
                  message: l10n.parkingOnStreetNoVacancy)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  itemCount: shown.length,
                  itemBuilder: (context, i) => _SpotTile(
                    spot: shown[i].spot,
                    distance: shown[i].distance,
                    vacancy: _vacancyText(context, shown[i].spot),
                    onTap: shown[i].spot.segment.hasPosition
                        ? () => _map?.animateCamera(CameraUpdate.newLatLngZoom(
                            LatLng(shown[i].spot.segment.lat!,
                                shown[i].spot.segment.lon!),
                            17))
                        : null,
                  ),
                ),
        ),
      ],
    );
  }

  static String _vacancyText(BuildContext context, OnStreetSpot spot) {
    final l10n = context.l10n;
    final a = spot.availability;
    if (a == null) return l10n.parkingOnStreetNoLive;
    if (a.available == 0) return l10n.parkingOnStreetFull;
    return l10n.parkingOnStreetVacancy(a.available, a.total);
  }
}

class _SpotTile extends StatelessWidget {
  const _SpotTile({
    required this.spot,
    required this.distance,
    required this.vacancy,
    this.onTap,
  });

  final OnStreetSpot spot;
  final double? distance;
  final String vacancy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seg = spot.segment;
    final a = spot.availability;
    final tone = a == null
        ? AppTone.neutral
        : a.available == 0
            ? AppTone.danger
            : AppTone.success;
    final details = [
      if (seg.description != null && seg.description != seg.name)
        seg.description!,
      if (seg.fare != null) seg.fare!,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(seg.name,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  for (final line in details)
                    Text(line,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: context.appColors.textSecondary)),
                  if (distance != null)
                    Text(TransitFormat.distance(context, distance!),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: context.appColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppBadge(label: vacancy, tone: tone),
          ],
        ),
      ),
    );
  }
}

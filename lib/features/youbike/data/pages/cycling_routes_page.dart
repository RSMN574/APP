import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/widgets/map.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

import '../model/cycling_route.dart';
import '../services/cycling_route_service.dart';

/// 自行車道地圖：該縣市所有自行車道畫在地圖上，點清單項目會放大並標出該條。
class CyclingRoutesPage extends StatefulWidget {
  const CyclingRoutesPage({super.key, required this.tdxCity, this.service});

  /// TDX 城市代碼，例如 `Taichung`。
  final String tdxCity;
  final CyclingRouteService? service;

  @override
  State<CyclingRoutesPage> createState() => _CyclingRoutesPageState();
}

class _CyclingRoutesPageState extends State<CyclingRoutesPage> {
  late final CyclingRouteService _service =
      widget.service ?? CyclingRouteService();
  late Future<List<CyclingRoute>> _future = _service.routes(widget.tdxCity);
  TaiwantongMapController? _map;
  int? _selected;

  void _reload() {
    setState(() {
      _selected = null;
      _future = _service.routes(widget.tdxCity, force: true);
    });
  }

  String get _cityName {
    final lang = Localizations.localeOf(context).languageCode;
    return TaiwanCity.tryParse(widget.tdxCity)?.displayName(lang) ??
        widget.tdxCity;
  }

  void _focus(List<CyclingRoute> routes, int? index) {
    setState(() => _selected = index);
    final b = index == null ? _boundsOf(routes) : routes[index].bounds;
    if (b == null) return;
    _map?.animateCamera(CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(b.south, b.west),
          northeast: LatLng(b.north, b.east),
        ),
        AppSpacing.xxl));
  }

  static ({double south, double west, double north, double east})? _boundsOf(
      List<CyclingRoute> routes) {
    ({double south, double west, double north, double east})? all;
    for (final r in routes) {
      final b = r.bounds;
      if (b == null) continue;
      all = all == null
          ? b
          : (
              south: b.south < all.south ? b.south : all.south,
              west: b.west < all.west ? b.west : all.west,
              north: b.north > all.north ? b.north : all.north,
              east: b.east > all.east ? b.east : all.east,
            );
    }
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppCustomBar(
        centerTitle: true,
        title: '${l10n.cyclingTitle} · $_cityName',
        actions: [
          IconButton(
            tooltip: l10n.commonRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reload,
          ),
        ],
      ),
      body: FutureBuilder<List<CyclingRoute>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const AppLoadingIndicator();
          }
          if (snap.hasError) {
            return AppErrorView(error: snap.error!, onRetry: _reload);
          }
          final routes = snap.data!;
          if (routes.isEmpty) {
            return AppEmptyState(
              icon: Icons.directions_bike_rounded,
              message: l10n.cyclingUnsupported(_cityName),
            );
          }
          return _body(context, routes);
        },
      ),
    );
  }

  Widget _body(BuildContext context, List<CyclingRoute> routes) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    const base = TransitBrandColors.accentTeal;
    final polylines = <Polyline>{
      for (var i = 0; i < routes.length; i++)
        for (var j = 0; j < routes[i].lines.length; j++)
          Polyline(
            polylineId: PolylineId('cycling:$i:$j'),
            points: [
              for (final (lat, lon) in routes[i].lines[j]) LatLng(lat, lon)
            ],
            color: _selected == i ? scheme.primary : base,
            width: _selected == i ? 6 : 3,
            zIndex: _selected == i ? 1 : 0,
          ),
    };
    final all = _boundsOf(routes);
    final secondary = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: context.appColors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.4,
          child: map(
            initialCameraPosition: all == null
                ? null
                : CameraPosition(
                    target: LatLng(
                        (all.south + all.north) / 2, (all.west + all.east) / 2),
                    zoom: 11),
            followUserOnStart: false,
            markers: const <Marker>{},
            polylines: polylines,
            onMapCreated: (c) {
              _map = c;
              _focus(routes, _selected);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, 0),
          child: Row(
            children: [
              Expanded(
                  child: Text(l10n.cyclingRouteCount(routes.length),
                      style: secondary)),
              if (_selected != null)
                AppButton(
                  label: l10n.cyclingShowAll,
                  variant: AppButtonVariant.text,
                  onPressed: () => _focus(routes, null),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            itemCount: routes.length,
            itemBuilder: (context, i) {
              final r = routes[i];
              final detail = [
                if (r.lengthMeters != null)
                  l10n.cyclingLength(
                      (r.lengthMeters! / 1000).toStringAsFixed(1)),
                if (r.town != null) r.town!,
                if (r.start != null || r.end != null)
                  [r.start, r.end].whereType<String>().join(' → '),
              ].join(' · ');
              return Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  outlined: _selected == i,
                  onTap: () => _focus(routes, i),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      if (detail.isNotEmpty) Text(detail, style: secondary),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

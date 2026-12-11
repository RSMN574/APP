import 'dart:async';

import 'package:flutter/material.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

import '../../../../core/city/taiwan_city.dart';
import '../../../../core/location/distance_format.dart';
import '../../../../core/location/geo_distance.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/external_link.dart';
import '../../../../core/widgets/map/app_map_view.dart';
import '../../../../design_system/design_system.dart';
import '../../../../models/bike.dart';
import '../../../bus/data/model/bus_station_model.dart';
import '../../../bus/data/pages/bus_stop_info_page.dart';
import '../../../nearby_stations/data/services/nearby_station_service.dart';
import '../services/get_bike.dart';
import '../services/nearby_bike_service.dart';

/// YouBike 站點頁（跨交通跳轉的目的地）：地圖、即時可借／可還、步行導航，
/// 以及附近公車站（點擊回到公車站牌頁，形成雙向轉乘）。
class YouBikeStationPage extends StatefulWidget {
  const YouBikeStationPage({
    super.key,
    required this.bike,
    this.availabilityLoader,
    this.busStationLoader,
  });

  final NearbyBike bike;

  /// 測試可注入；預設 [getBikeAvailability]。
  final Future<BikeAvailability> Function(String city, String stationId)?
      availabilityLoader;

  /// 測試可注入；預設 [NearbyStationService.fetchNearbyBusStations]。
  final Future<List<BusStationInfo>> Function(double lat, double lng)?
      busStationLoader;

  @override
  State<YouBikeStationPage> createState() => _YouBikeStationPageState();
}

class _YouBikeStationPageState extends State<YouBikeStationPage> {
  late BikeAvailability? _availability = widget.bike.availability;
  Object? _availabilityError;
  bool _refreshing = false;
  late Future<List<BusStationInfo>> _busStations;

  YouBikeStation get _station => widget.bike.station;

  @override
  void initState() {
    super.initState();
    _loadBusStations();
    if (_availability == null) unawaited(_refresh());
  }

  void _loadBusStations() {
    final loader = widget.busStationLoader ??
        const NearbyStationService().fetchNearbyBusStations;
    _busStations = loader(widget.bike.lat, widget.bike.lng);
  }

  Future<void> _refresh() async {
    final city = widget.bike.city;
    if (city.isEmpty || _refreshing) return;
    setState(() => _refreshing = true);
    try {
      final loader = widget.availabilityLoader ?? getBikeAvailability;
      final a = await loader(city, _station.stationID);
      if (!mounted) return;
      setState(() {
        _availability = a;
        _availabilityError = null;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _availabilityError = e);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  String _name(BuildContext context) =>
      context.isEnglishUi && _station.stationName.en.isNotEmpty
          ? _station.stationName.en
          : _station.stationName.zhTw;

  String _address(BuildContext context) =>
      context.isEnglishUi && _station.stationAddress.en.isNotEmpty
          ? _station.stationAddress.en
          : _station.stationAddress.zhTw;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final position = LatLng(widget.bike.lat, widget.bike.lng);
    final a = _availability;
    return Scaffold(
      appBar: AppCustomBar(
        title: _name(context),
        actions: [
          appBarActionButton(
            context: context,
            icon: Icons.refresh_rounded,
            tooltip: l10n.transferRefresh,
            onPressed: () => unawaited(_refresh()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          ClipRRect(
            borderRadius: AppRadius.roundedLg,
            child: SizedBox(
              height: 200,
              child: AppMapView(
                initialCameraPosition:
                    CameraPosition(target: position, zoom: 17),
                markers: {
                  Marker(
                    markerId: MarkerId('bike:${_station.stationUID}'),
                    position: position,
                    infoWindow: InfoWindow(title: _name(context)),
                  ),
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppYouBikeStationCard(
            name: _name(context),
            availableBikes: a?.availableRentBikes ?? 0,
            availableDocks: a?.availableReturnBikes ?? 0,
            electricBikes:
                (a?.electricBikes ?? 0) > 0 ? a!.electricBikes : null,
            distanceLabel: _address(context).isEmpty ? null : _address(context),
          ),
          if (_availabilityError != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppErrorView(
              error: _availabilityError!,
              compact: true,
              onRetry: () => unawaited(_refresh()),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.transferWalkHere,
            icon: Icons.directions_walk_rounded,
            onPressed: () => unawaited(openExternalLink(
              context,
              Uri.https('www.google.com', '/maps/dir/', {
                'api': '1',
                'destination': '${position.latitude},${position.longitude}',
                'travelmode': 'walking',
              }),
            )),
          ),
          AppSectionHeader(
            title: l10n.transferNearbyBusTitle,
            padding: const EdgeInsets.only(
                top: AppSpacing.xl, bottom: AppSpacing.sm),
          ),
          FutureBuilder<List<BusStationInfo>>(
            future: _busStations,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return AppErrorView(
                  error: snapshot.error!,
                  compact: true,
                  onRetry: () => setState(_loadBusStations),
                );
              }
              final stations = snapshot.data;
              if (stations == null) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: CircularProgressIndicator.adaptive()),
                );
              }
              if (stations.isEmpty) {
                return Text(l10n.transferNoBusNearby);
              }
              return Column(
                children: [
                  for (final s in stations.take(6))
                    _BusStationTile(station: s, from: position),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BusStationTile extends StatelessWidget {
  const _BusStationTile({required this.station, required this.from});

  final BusStationInfo station;
  final LatLng from;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final english = context.isEnglishUi;
    final name = english && station.stationNameEn.isNotEmpty
        ? station.stationNameEn
        : station.stationNameZh;
    final routes = <String>{
      for (final stop in station.stops)
        if (stop.routeName is Map)
          ((stop.routeName as Map)[english ? 'En' : 'Zh_tw'] ??
                  (stop.routeName as Map)['Zh_tw'])
              .toString(),
    }.toList();
    final meters = GeoDistance.meters(from.latitude, from.longitude,
        station.positionLat, station.positionLon);
    final city = TaiwanCity.tryParse(station.locationCityCode)?.tdxCityName;
    return AppListTile(
      leadingIcon: Icons.directions_bus_rounded,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      title: name,
      subtitle: [
        formatDistance(context, meters),
        if (routes.isNotEmpty)
          l10n.transferBusRoutes(
              routes.take(6).join(l10n.busFareListSeparator)),
      ].join(' · '),
      showChevron: city != null,
      onTap: city == null
          ? null
          : () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      BusStopInfo(station.stationNameZh, city: city),
                ),
              ),
    );
  }
}

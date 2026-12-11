import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/location/distance_format.dart';
import '../../../../core/location/geo_distance.dart';
import '../../../../design_system/design_system.dart';
import '../../../bus/data/model/bus_station_model.dart';
import '../../../metro/data/repositories/metro_data_repository.dart';
import '../../../youbike/data/services/nearby_bike_service.dart';
import '../../../youbike/data/widgets/nearby_bike_transfers.dart';
import '../services/nearby_station_service.dart';

/// 轉乘選項（捷運站、公車站牌）。
class TransferStop {
  const TransferStop({
    required this.name,
    required this.distanceMeters,
    this.lines = const [],
  });

  final String name;
  final double distanceMeters;

  /// 捷運路線名或公車路線名（去重後依出現順序）。
  final List<String> lines;
}

typedef TransferLoader = Future<List<TransferStop>> Function(
    double lat, double lng);

/// 捷運轉乘半徑：步行約 10 分鐘。
const int kMetroTransferRadius = 800;

/// 公車轉乘半徑：與附近站牌查詢（TDX NearBy 400 公尺）一致。
const int kBusTransferRadius = 400;

String? _zh(Object? v, {bool en = false}) {
  if (v is String) return v.trim().isEmpty ? null : v.trim();
  if (v is Map) {
    final a = v[en ? 'En' : 'Zh_tw'], b = v[en ? 'Zh_tw' : 'En'];
    for (final x in [a, b]) {
      if (x is String && x.trim().isNotEmpty) return x.trim();
    }
  }
  return null;
}

/// 附近公車站牌（同站名合併），依距離排序。失敗時拋出。
List<TransferStop> busTransfersFrom(
  List<BusStationInfo> stations,
  double lat,
  double lng, {
  bool english = false,
  int limit = 4,
}) {
  final byName = <String, ({double distance, List<String> routes})>{};
  for (final s in stations) {
    final name = english && s.stationNameEn.isNotEmpty
        ? s.stationNameEn
        : s.stationNameZh;
    if (name.isEmpty) continue;
    final d = GeoDistance.meters(lat, lng, s.positionLat, s.positionLon);
    final routes = [
      for (final stop in s.stops)
        if (_zh(stop.routeName, en: english) case final r?) r,
    ];
    final current = byName[name];
    if (current == null) {
      byName[name] = (distance: d, routes: routes);
    } else {
      byName[name] = (
        distance: d < current.distance ? d : current.distance,
        routes: [...current.routes, ...routes],
      );
    }
  }
  final result = [
    for (final e in byName.entries)
      TransferStop(
        name: e.key,
        distanceMeters: e.value.distance,
        lines: e.value.routes.toSet().toList(),
      ),
  ]..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  return result.take(limit).toList();
}

/// 附近捷運站（站群，含路線名）。失敗時拋出。
Future<List<TransferStop>> loadMetroTransfers(
  MetroDataRepository repository,
  double lat,
  double lng, {
  bool english = false,
  int limit = 3,
}) async {
  final catalog = (await repository.loadCatalog()).catalog;
  final result = <TransferStop>[];
  for (final g in catalog.groups) {
    if (!g.hasPosition) continue;
    final d = GeoDistance.meters(lat, lng, g.lat!, g.lon!);
    if (d > kMetroTransferRadius) continue;
    final name = (english ? g.name.en ?? g.name.zh : g.name.zh ?? g.name.en);
    if (name == null) continue;
    result.add(TransferStop(
      name: name,
      distanceMeters: d,
      lines: <String>{
        for (final uid in g.lineUids)
          if (catalog.lineByUid[uid]?.name case final n?)
            if ((english ? n.en ?? n.zh : n.zh ?? n.en) case final s?) s,
      }.toList(),
    ));
  }
  result.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  return result.take(limit).toList();
}

/// 臺鐵／高鐵車站列（`StationPosition` 可能是 JSON 字串或物件）中找座標。
(double, double)? railStationPosition(
    List<Map<String, dynamic>> rows, String stationId) {
  for (final row in rows) {
    if ('${row['StationID']}' != stationId) continue;
    final raw = row['StationPosition'];
    Object? pos = raw;
    if (raw is String && raw.isNotEmpty) {
      try {
        pos = json.decode(raw);
      } on FormatException {
        return null;
      }
    }
    if (pos is! Map) return null;
    final lat = pos['PositionLat'], lon = pos['PositionLon'];
    if (lat is! num || lon is! num || (lat == 0 && lon == 0)) return null;
    return (lat.toDouble(), lon.toDouble());
  }
  return null;
}

/// 車站頁頂部列的「轉乘建議」按鈕：查出車站座標後開啟 [StationTransfers]。
class StationTransfersButton extends StatelessWidget {
  const StationTransfersButton({super.key, required this.locate});

  /// 車站座標；找不到時回傳 null。
  final Future<(double, double)?> Function() locate;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final noPosition = context.l10n.transferNoPosition;
    (double, double)? pos;
    try {
      pos = await locate();
    } on Exception {
      pos = null;
    }
    if (!context.mounted) return;
    if (pos == null) {
      messenger?.showSnackBar(SnackBar(content: Text(noPosition)));
      return;
    }
    final (lat, lng) = pos;
    await showAppBottomSheet<void>(
      context,
      builder: (sheet) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin, 0, AppSpacing.pageMargin, AppSpacing.xl),
        child: StationTransfers(lat: lat, lng: lng),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.transferTitle,
      icon: const Icon(Icons.transfer_within_a_station_rounded),
      onPressed: () => _open(context),
    );
  }
}

/// 轉乘建議：捷運（800 公尺）→ 公車（400 公尺）→ YouBike，各自依距離排序。
///
/// 各來源獨立載入：一個失敗只在該區顯示可重試的錯誤，不影響其他區。
class StationTransfers extends StatefulWidget {
  const StationTransfers({
    super.key,
    required this.lat,
    required this.lng,
    this.metroLoader,
    this.busLoader,
    this.bikeLoader,
  });

  final double lat;
  final double lng;
  final TransferLoader? metroLoader;
  final TransferLoader? busLoader;
  final Future<List<NearbyBike>> Function(double lat, double lng)? bikeLoader;

  @override
  State<StationTransfers> createState() => _StationTransfersState();
}

class _StationTransfersState extends State<StationTransfers> {
  late Future<List<TransferStop>> _metro = _loadMetro();
  late Future<List<TransferStop>> _bus = _loadBus();

  bool get _english => Localizations.localeOf(context).languageCode == 'en';

  Future<List<TransferStop>> _loadMetro() {
    final custom = widget.metroLoader;
    if (custom != null) return custom(widget.lat, widget.lng);
    return loadMetroTransfers(
        context.read<MetroDataRepository>(), widget.lat, widget.lng,
        english: _english);
  }

  Future<List<TransferStop>> _loadBus() async {
    final custom = widget.busLoader;
    if (custom != null) return custom(widget.lat, widget.lng);
    final english = _english;
    final stations = await const NearbyStationService()
        .fetchNearbyBusStations(widget.lat, widget.lng);
    return busTransfersFrom(stations, widget.lat, widget.lng, english: english);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSectionHeader(
          // 與下方各段同一左緣（元件預設有左右內距）。
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          title: l10n.transferTitle,
          trailing: Text(l10n.transferSorted,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: context.appColors.textSecondary)),
        ),
        _Section(
          title: l10n.transferMetro,
          icon: Icons.subway_outlined,
          future: _metro,
          empty: l10n.transferNoMetro(kMetroTransferRadius),
          onRetry: () => setState(() {
            _metro = _loadMetro();
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        _Section(
          title: l10n.transferBus,
          icon: Icons.directions_bus_outlined,
          future: _bus,
          empty: l10n.transferNoBus(kBusTransferRadius),
          onRetry: () => setState(() {
            _bus = _loadBus();
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        NearbyBikeTransfers(
            lat: widget.lat, lng: widget.lng, loader: widget.bikeLoader),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.future,
    required this.empty,
    required this.onRetry,
  });

  final String title;
  final IconData icon;
  final Future<List<TransferStop>> future;
  final String empty;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodySmall
        ?.copyWith(color: context.appColors.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: AppSizes.iconSm),
            const SizedBox(width: AppSpacing.xs),
            Text(title, style: theme.textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        FutureBuilder<List<TransferStop>>(
          future: future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator(minHeight: 2);
            }
            if (snap.hasError) {
              return AppErrorView(
                  error: snap.error!, onRetry: onRetry, compact: true);
            }
            final stops = snap.data!;
            if (stops.isEmpty) return Text(empty, style: secondary);
            return Column(
              children: [
                for (final s in stops)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.name, style: theme.textTheme.bodyLarge),
                              if (s.lines.isNotEmpty)
                                Text(_linesText(context, s.lines),
                                    style: secondary),
                            ],
                          ),
                        ),
                        Text(formatDistance(context, s.distanceMeters),
                            style: secondary),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  static String _linesText(BuildContext context, List<String> lines) {
    const shown = 6;
    if (lines.length <= shown) return lines.join('、');
    return '${lines.take(shown).join('、')} '
        '${context.l10n.transferMoreRoutes(lines.length)}';
  }
}

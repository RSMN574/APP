import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/location/distance_format.dart';
import '../../../../design_system/design_system.dart';
import '../pages/youbike_station_page.dart';
import '../services/nearby_bike_service.dart';

/// 「附近轉乘」區塊：某個站點附近的 YouBike，點一下跳到 [YouBikeStationPage]。
///
/// 用在公車站牌頁等「站點詳情」畫面；只是附加資訊，失敗時以精簡錯誤顯示、
/// 不影響主內容。附近沒有站時顯示一行說明（與「載入失敗」區分）。
class NearbyBikeTransfers extends StatefulWidget {
  const NearbyBikeTransfers({
    super.key,
    required this.lat,
    required this.lng,
    this.radiusMeters = 300,
    this.limit = 3,
    this.loader,
  });

  final double lat;
  final double lng;
  final int radiusMeters;
  final int limit;

  /// 測試可注入；預設 [NearbyBikeService.near]。
  final Future<List<NearbyBike>> Function(double lat, double lng)? loader;

  @override
  State<NearbyBikeTransfers> createState() => _NearbyBikeTransfersState();
}

class _NearbyBikeTransfersState extends State<NearbyBikeTransfers> {
  late Future<List<NearbyBike>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(NearbyBikeTransfers old) {
    super.didUpdateWidget(old);
    if (old.lat != widget.lat || old.lng != widget.lng) _load();
  }

  void _load() {
    final loader = widget.loader ??
        (lat, lng) => const NearbyBikeService().near(lat, lng,
            radiusMeters: widget.radiusMeters, limit: widget.limit);
    _future = loader(widget.lat, widget.lng);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSectionHeader(
          title: l10n.transferNearbyTitle,
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        FutureBuilder<List<NearbyBike>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return AppErrorView(
                error: snapshot.error!,
                compact: true,
                onRetry: () => setState(_load),
              );
            }
            final bikes = snapshot.data;
            if (bikes == null) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(child: CircularProgressIndicator.adaptive()),
              );
            }
            if (bikes.isEmpty) {
              return Text(
                l10n.transferNoBikeNearby(widget.radiusMeters),
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: context.appColors.textSecondary),
              );
            }
            return Column(
              children: [
                for (final (i, bike) in bikes.indexed) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  NearbyBikeCard(bike: bike),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// 單一附近 YouBike 卡片（點擊開啟站點頁）。
class NearbyBikeCard extends StatelessWidget {
  const NearbyBikeCard({super.key, required this.bike});

  final NearbyBike bike;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final english = context.isEnglishUi;
    final name = english && bike.station.stationName.en.isNotEmpty
        ? bike.station.stationName.en
        : bike.station.stationName.zhTw;
    final a = bike.availability;
    return AppYouBikeStationCard(
      name: name,
      availableBikes: a?.availableRentBikes ?? 0,
      availableDocks: a?.availableReturnBikes ?? 0,
      electricBikes: (a?.electricBikes ?? 0) > 0 ? a!.electricBikes : null,
      distanceLabel: [
        formatDistance(context, bike.distanceMeters),
        if (a == null) l10n.transferBikeNoLiveData,
      ].join(' · '),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => YouBikeStationPage(bike: bike),
        ),
      ),
    );
  }
}

/// 站點頁頂端的一行「附近轉乘」提示：顯示最近的 YouBike 與可借數，
/// 點擊開啟完整清單（[NearbyBikeTransfers]，含錯誤與重試）。
///
/// 只是附加資訊：附近沒有站時整列隱藏；查詢失敗仍顯示入口，錯誤在清單內呈現。
class NearbyBikeTransferBar extends StatefulWidget {
  const NearbyBikeTransferBar({
    super.key,
    required this.lat,
    required this.lng,
    this.loader,
  });

  final double lat;
  final double lng;
  final Future<List<NearbyBike>> Function(double lat, double lng)? loader;

  @override
  State<NearbyBikeTransferBar> createState() => _NearbyBikeTransferBarState();
}

class _NearbyBikeTransferBarState extends State<NearbyBikeTransferBar> {
  late Future<List<NearbyBike>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(NearbyBikeTransferBar old) {
    super.didUpdateWidget(old);
    if (old.lat != widget.lat || old.lng != widget.lng) _load();
  }

  void _load() {
    final loader = widget.loader ??
        (lat, lng) => const NearbyBikeService().near(lat, lng, limit: 3);
    _future = loader(widget.lat, widget.lng);
  }

  void _openSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin, 0, AppSpacing.pageMargin, AppSpacing.xl),
          child: NearbyBikeTransfers(
            lat: widget.lat,
            lng: widget.lng,
            loader: widget.loader,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<List<NearbyBike>>(
      future: _future,
      builder: (context, snapshot) {
        final bikes = snapshot.data;
        if (bikes != null && bikes.isEmpty) return const SizedBox.shrink();
        final nearest = bikes?.first;
        final english = context.isEnglishUi;
        final String subtitle;
        if (nearest != null) {
          final name = english && nearest.station.stationName.en.isNotEmpty
              ? nearest.station.stationName.en
              : nearest.station.stationName.zhTw;
          subtitle = [
            name,
            formatDistance(context, nearest.distanceMeters),
            if (nearest.availability != null)
              l10n.transferBikesAvailable(
                  nearest.availability!.availableRentBikes),
          ].join(' · ');
        } else if (snapshot.hasError) {
          subtitle = l10n.transferTapToRetry;
        } else {
          subtitle = l10n.transferLoading;
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin, AppSpacing.sm, AppSpacing.pageMargin, 0),
          child: AppCard(
            outlined: true,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            onTap: _openSheet,
            child: Row(
              children: [
                const Icon(Icons.pedal_bike_rounded, size: AppSizes.iconMd),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${l10n.transferNearbyTitle} · $subtitle',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, size: AppSizes.iconMd),
              ],
            ),
          ),
        );
      },
    );
  }
}

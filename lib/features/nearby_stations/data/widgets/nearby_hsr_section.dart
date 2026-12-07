import 'package:flutter/material.dart';

import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/location/distance_format.dart';
import 'package:com.rsmn574.app/core/transit/favorite_station_mode.dart';
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/core/widgets/favorite_station_button.dart';
import 'package:com.rsmn574.app/design_system/foundations/app_design_tokens.dart';
import 'package:com.rsmn574.app/design_system/foundations/transit_brand_colors.dart';

import '../../../railway/data/pages/hsr_station_page.dart';
import 'nearby_station_card.dart';

/// 附近站點「高鐵」分頁：最近的高鐵站（與臺鐵分頁相同的卡片），
/// 每站可收藏；點卡片開啟該站今天接下來的班次。
class NearbyHsrList extends StatelessWidget {
  const NearbyHsrList({
    super.key,
    required this.stations,
    required this.onRetry,
    this.controller,
  });

  /// `fetchNearbyHsrStations` 的結果：每筆含 StationID、StationName（Map）、distance（公里）。
  final Future<List<Map<String, dynamic>>> stations;
  final VoidCallback onRetry;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: controller,
      padding: const EdgeInsets.only(bottom: kNearbyFabClearance),
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: stations,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppErrorView(error: snapshot.error!, onRetry: onRetry),
            );
          }
          final rows = snapshot.data ?? const [];
          if (rows.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Center(
                child: Text(
                  context.l10n.nearbyHsrEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [for (final row in rows) _card(context, row)],
            ),
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context, Map<String, dynamic> row) {
    final names = row['StationName'];
    final zh = names is Map ? (names['Zh_tw']?.toString() ?? '') : '';
    final en = names is Map ? (names['En']?.toString() ?? '') : '';
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final title = isEnglish && en.isNotEmpty ? en : (zh.isNotEmpty ? zh : en);
    final id = row['StationID']?.toString() ?? '';
    final km = row['distance'];
    return NearbyStationCard(
      accent: TransitBrandColors.readableOn(TransitBrandColors.thsr,
          Theme.of(context).colorScheme.surfaceContainerLow),
      icon: Icons.directions_railway_rounded,
      title: title,
      subtitle: context.l10n.hsrStationTitle(title),
      distance: km is num ? formatDistance(context, km * 1000) : null,
      trailing: id.isEmpty
          ? null
          : FavoriteStationButton(
              mode: FavoriteStationMode.thsr,
              stationId: id,
              nameZh: zh.isNotEmpty ? zh : en,
              nameEn: en.isEmpty ? null : en,
            ),
      onTap: id.isEmpty
          ? null
          : () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HsrStationPage(
                  stationId: id,
                  stationName: zh.isNotEmpty ? zh : en,
                  stationNameEn: en,
                ),
              )),
    );
  }
}

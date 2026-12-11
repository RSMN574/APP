import 'dart:async';

import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:com.rsmn574.app/models/bike.dart';
import 'package:flutter/material.dart';
import 'package:com.rsmn574.app/const/app_colors.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/const/transit_brand_colors.dart';
import 'package:com.rsmn574.app/core/city/city_provider.dart';
import 'package:com.rsmn574.app/features/youbike/data/pages/cycling_routes_page.dart';
import 'package:provider/provider.dart';
import 'package:com.rsmn574.app/design_system/foundations/app_design_tokens.dart';

class BikeDefaultContent extends StatefulWidget {
  const BikeDefaultContent({
    super.key,
    required this.stations,
    required this.onStationSelected,
  });

  final List<YouBikeStation> stations;
  final ValueChanged<YouBikeStation> onStationSelected;

  @override
  State<BikeDefaultContent> createState() => _BikeState();
}

class _BikeState extends State<BikeDefaultContent> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _searchHistory = [];
  static const int _maxHistoryCount = 5;

  void _clearSearch() {
    setState(() {
      _searchController.clear();
    });
  }

  Timer? _analyticsDebounce;

  /// 停止輸入 1.5 秒後記錄一次搜尋（只送結果區間與城市代碼，不送搜尋文字）。
  void _scheduleSearchAnalytics(String text) {
    _analyticsDebounce?.cancel();
    if (text.trim().isEmpty) return;
    _analyticsDebounce = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      final count = fuzzySearchStations(_searchController.text).length;
      final city = context.read<CityProvider>().currentCity.cityCode;
      final analytics = AnalyticsService.instance;
      unawaited(analytics.logYouBikeSearch(city: city, resultCount: count));
      unawaited(analytics.logSearch(
          searchType: 'youbike_station', resultCount: count, city: city));
    });
  }

  @override
  void dispose() {
    _analyticsDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<YouBikeStation> fuzzySearchStations(String keyword) {
    if (keyword.isEmpty) return [];
    final keywordLower = keyword.toLowerCase();

    return widget.stations.where((station) {
      final stationName = station.stationName.zhTw.toLowerCase();
      return stationName.contains(keywordLower) ||
          stationName.startsWith(keywordLower) ||
          stationName.endsWith(keywordLower);
    }).toList();
  }

  void _addToSearchHistory(String query) {
    if (query.isEmpty) return;
    setState(() {
      _searchHistory.removeWhere((item) => item == query);
      _searchHistory.insert(0, query);
      if (_searchHistory.length > _maxHistoryCount) {
        _searchHistory.removeLast();
      }
    });
  }

  void _removeFromHistory(String query) {
    setState(() {
      _searchHistory.remove(query);
    });
  }

  Widget _buildDefaultContent(IconData icon, String text) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 30, bottom: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: context.appColors.mutedBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                ActionChip(
                  avatar: const Icon(
                    Icons.directions_bike_rounded,
                    size: AppSizes.iconSm,
                  ),
                  label: Text(context.l10n.cyclingEntry),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CyclingRoutesPage(
                        tdxCity: context.read<CityProvider>().tdxCode,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_searchHistory.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: context.appColors.mutedBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.history_rounded,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                      child: Text(
                    AppLocalizations.of(context)!.text_142,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )),
                ],
              ),
            ),
          if (_searchHistory.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _searchHistory
                    .map((query) => _buildHistoryChip(query))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryChip(String query) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _searchController.text = query;
          setState(() {});
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: context.appColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: context.appColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(
              color: context.appColors.shadow,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                  child: Text(
                query,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _removeFromHistory(query),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: context.appColors.border,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          SizedBox(
            height: 80,
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.appColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: context.appColors.shadow,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (searchText) {
                      setState(() {});
                      _scheduleSearchAnalytics(searchText);
                    },
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)!.text_143,
                      hintStyle: TextStyle(
                        color: context.appColors.textHint,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 16, right: 8),
                        child: Icon(
                          Icons.search_rounded,
                          color: context.appColors.textSecondary,
                          size: 22,
                        ),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _clearSearch,
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  margin: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: context.appColors.border,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.clear_rounded,
                                    size: 16,
                                    color: context.appColors.textSecondary,
                                  ),
                                ),
                              ),
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 16,
                      ),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.stations.isEmpty
                // 載入中與失敗由首頁處理；到這裡的空清單就是此縣市沒有站點（AUD-05）。
                ? _buildDefaultContent(
                    Icons.pedal_bike_outlined,
                    context.l10n.youbikeNoStationsInCity(
                      context.read<CityProvider>().currentCity.displayName(
                            Localizations.localeOf(context).languageCode,
                          ),
                    ),
                  )
                : _searchController.text.isEmpty
                    ? _buildDefaultContent(Icons.location_off_outlined,
                        context.l10n.youbikePickStation)
                    : _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    final List<YouBikeStation> results =
        fuzzySearchStations(_searchController.text);

    if (results.isEmpty) {
      // 鍵盤彈出時面板只剩幾十像素：可捲動，避免溢位（AUD-06）。
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: context.appColors.mutedBackground,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.search_off_rounded,
                      size: 32,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.youbikeNoMatch(_searchController.text),
                    style: TextStyle(
                      fontSize: 15,
                      color: context.appColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final station = results[index];

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              _addToSearchHistory(_searchController.text);
              widget.onStationSelected(station);
            },
            splashColor:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            highlightColor: context.appColors.mutedBackground,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.appColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: context.appColors.shadow,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: context.appColors.shadow),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF34C759),
                          Color(0xFF28A745),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.electric_bike_rounded,
                      size: 24,
                      color: TransitBrandColors.onBrand,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          station.stationName.zhTw,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          station.stationAddress.zhTw,
                          style: TextStyle(
                            fontSize: 13,
                            color: context.appColors.textSecondary,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: context.appColors.textHint,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'dart:async';

import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';

import 'package:flutter/material.dart';

import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/state/load_state.dart';
import 'package:com.rsmn574.app/core/transit/favorite_station_mode.dart';
import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/core/widgets/favorite_station_button.dart';
import 'package:com.rsmn574.app/design_system/components/app_custom_bar.dart';
import 'package:com.rsmn574.app/design_system/foundations/app_design_tokens.dart';
import 'package:com.rsmn574.app/design_system/foundations/transit_brand_colors.dart';

import '../../../nearby_stations/data/widgets/station_transfers.dart';
import '../services/rail_departure_adapter.dart';
import '../services/thsr/thsr_schedule_service.dart';
import '../services/thsr/thsr_station_service.dart';

/// 取得某高鐵站從 [now] 起的當日班次。
typedef HsrStationDeparturesLoader = Future<List<NextDeparture>> Function(
    String stationId, DateTime now);

/// 高鐵車站時刻：今天這一站接下來的班次（依當日站別時刻表），標題列可收藏本站。
class HsrStationPage extends StatefulWidget {
  const HsrStationPage({
    super.key,
    required this.stationId,
    required this.stationName,
    this.stationNameEn = '',
    this.loader,
    this.clock,
  });

  final String stationId;
  final String stationName;
  final String stationNameEn;

  /// 測試可替換。
  final HsrStationDeparturesLoader? loader;
  final DateTime Function()? clock;

  /// 預設資料來源：TDX 高鐵當日站別時刻表。
  static Future<List<NextDeparture>> defaultLoader(
      String stationId, DateTime now) async {
    final date = '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final rows = await const ThsrScheduleService()
        .fetchStationTimetable(stationId, date);
    final list = RailDepartureAdapter.fromThsrStationTimetable(
      rows.map((r) => {...r, 'StationID': r['StationID'] ?? stationId}),
      now: now,
    )..sort((a, b) => a.departAt.compareTo(b.departAt));
    return list;
  }

  @override
  State<HsrStationPage> createState() => _HsrStationPageState();
}

class _HsrStationPageState extends State<HsrStationPage> {
  LoadState<List<NextDeparture>> _state = const LoadState.initial();
  int _request = 0;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    unawaited(AnalyticsService.instance.logTimetableView(transportType: 'hsr'));
    unawaited(_load());
  }

  @override
  void didUpdateWidget(HsrStationPage old) {
    super.didUpdateWidget(old);
    if (old.stationId != widget.stationId) unawaited(_load());
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() => _state = LoadState.loading(previous: _state.data));
    try {
      final list = await (widget.loader ?? HsrStationPage.defaultLoader)(
          widget.stationId, _now());
      if (!mounted || request != _request) return;
      setState(() => _state = list.isEmpty
          ? LoadState.empty(updatedAt: _now())
          : LoadState.success(list, updatedAt: _now()));
    } on Exception catch (e) {
      if (!mounted || request != _request) return;
      setState(() => _state = LoadState.error(e, previous: _state.data));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final name = isEnglish && widget.stationNameEn.trim().isNotEmpty
        ? widget.stationNameEn
        : widget.stationName;
    return Scaffold(
      appBar: AppCustomBar(
        title: l10n.hsrStationTitle(name),
        actions: [
          StationTransfersButton(
            locate: () async => railStationPosition(
              await const ThsrStationService().fetchStations(),
              widget.stationId,
            ),
          ),
          FavoriteStationButton(
            mode: FavoriteStationMode.thsr,
            stationId: widget.stationId,
            nameZh: widget.stationName,
            nameEn: widget.stationNameEn.isEmpty ? null : widget.stationNameEn,
          ),
        ],
      ),
      body: RefreshIndicator(onRefresh: _load, child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final data = _state.data;
    if (data == null) {
      if (_state.hasError) {
        return _scrollable(AppErrorView(error: _state.error!, onRetry: _load));
      }
      if (_state.isEmpty) {
        return _scrollable(Text(
          l10n.hsrStationEmpty,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ));
      }
      return const Center(child: CircularProgressIndicator());
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pageMargin, vertical: AppSpacing.md),
      itemCount: data.length + 2,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _state.hasError
              ? AppErrorView(
                  error: _state.error!, onRetry: _load, compact: true)
              : Text(l10n.hsrStationFootnote,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant));
        }
        if (index == data.length + 1) {
          return const SizedBox(height: AppSpacing.xl);
        }
        return _DepartureTile(departure: data[index - 1], now: _now());
      },
    );
  }

  Widget _scrollable(Widget child) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: child,
              ),
            ),
          ),
        ),
      );
}

class _DepartureTile extends StatelessWidget {
  const _DepartureTile({required this.departure, required this.now});

  final NextDeparture departure;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(departure.departAt));
    final minutes = departure.minutesFrom(now);
    final direction = switch (departure.direction) {
      0 => l10n.hsrDirectionSouth,
      1 => l10n.hsrDirectionNorth,
      _ => null,
    };
    final headsign = departure.headsign(lang);
    final accent = TransitBrandColors.readableOn(
        TransitBrandColors.thsr, cs.surfaceContainerLow);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: AppRadius.roundedLg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(time,
                    style: text.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700, color: accent)),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  [
                    l10n.hsrStationTrainNo(departure.lineId),
                    if (direction != null) direction,
                    if (headsign.isNotEmpty) l10n.nearbyFastestToward(headsign),
                  ].join(' · '),
                  style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Text(
            TransitFormat.minutes(l10n, minutes, l10n.hsrStationMinutes),
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

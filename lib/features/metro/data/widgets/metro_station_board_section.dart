import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../const/app_design_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/state/load_state.dart';
import '../../../../core/widgets/app_loading.dart';
import '../model/metro_board_models.dart';
import '../model/metro_models.dart';
import '../state/metro_station_board_view_model.dart';
import 'metro_ui_utils.dart';

/// 預定班距的等候文字；上下限相同時只顯示單一數值（避免「20–20 分鐘」）。
String metroHeadwayText(AppLocalizations l10n, MetroHeadway h) =>
    h.minMinutes == h.maxMinutes
        ? l10n.metroBoardHeadwayExact(h.minMinutes)
        : l10n.metroBoardHeadway(h.minMinutes, h.maxMinutes);

String _hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// 車站詳情中的「列車資訊」區塊（View；資料由 [MetroStationBoardViewModel] 提供）。
///
/// 即時資料與預定時刻分開標示：只有 LiveBoard 的資料會標為「即時到站」，
/// 依時刻表推算的班次一律標為「預定時刻（非即時資料）」。
class MetroStationBoardSection extends StatelessWidget {
  const MetroStationBoardSection({super.key, required this.catalog});

  final MetroCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MetroStationBoardViewModel>();
    final state = vm.state;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;

    Widget body;
    switch (state.status) {
      case ViewState.initial:
      case ViewState.loading:
        body = const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: AppInlineLoading(size: 24)));
      case ViewState.empty:
        body = Text(l10n.metroBoardNoData, style: text.bodyMedium);
      case ViewState.error when state.data == null:
        body = Row(children: [
          Expanded(
              child: Text(l10n.metroBoardLoadFailed, style: text.bodyMedium)),
          TextButton(onPressed: vm.load, child: Text(l10n.commonRetry)),
        ]);
      default:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppRefreshLoading(visible: state.isRefreshing),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(l10n.metroBoardLoadFailed,
                    style: text.bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.error)),
              ),
            for (final board in state.data ?? const <MetroStationBoard>[])
              _BoardView(board: board, catalog: catalog),
          ],
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Text(l10n.metroBoardTitle, style: text.titleMedium),
        ),
        body,
      ],
    );
  }
}

class _BoardView extends StatelessWidget {
  const _BoardView({required this.board, required this.catalog});
  final MetroStationBoard board;
  final MetroCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final locale = metroLocale(context);
    final now = DateTime.now();

    final arrivals = <Widget>[];
    switch (board.source) {
      case MetroArrivalSource.live:
        arrivals
          ..add(_Label(
              icon: Icons.sensors_rounded,
              text: l10n.metroBoardLive,
              color: cs.primary))
          ..addAll(board.live.map((a) => _LiveRow(arrival: a)));
        final at = board.liveUpdatedAt;
        if (at != null) {
          arrivals.add(Text(
              l10n.metroBoardLiveUpdatedAt(_hhmm(TaiwanTime.from(at))),
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)));
        }
      case MetroArrivalSource.scheduled:
        arrivals
          ..add(_Label(
              icon: Icons.schedule_rounded,
              text: l10n.metroBoardScheduled,
              color: cs.onSurfaceVariant))
          ..add(Text(
              board.liveSupported
                  ? l10n.metroBoardNoLiveNow
                  : l10n.metroBoardLiveNotProvided,
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)))
          ..addAll(board.scheduled.map(
              (d) => _ScheduledRow(departure: d, now: now, catalog: catalog)));
      case MetroArrivalSource.none:
        arrivals.add(Text(
            board.liveSupported
                ? l10n.metroBoardNoLiveNow
                : l10n.metroBoardLiveNotProvided,
            style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant)));
    }

    final headway = board.headway;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${board.system} · ${board.stationId}',
                style: text.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            ...arrivals,
            if (headway != null && board.source != MetroArrivalSource.live) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(metroHeadwayText(l10n, headway), style: text.bodyMedium),
            ],
            if (board.firstLast.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _Label(
                  icon: Icons.first_page_rounded,
                  text: l10n.metroBoardFirstLast,
                  color: cs.onSurfaceVariant),
              for (final f in board.firstLast)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    '${l10n.metroBoardTowards(f.destinationName.resolve(locale))}　'
                    '${l10n.busScheduleFirstLast(f.firstTrain, f.lastTrain)}',
                    style: text.bodyMedium,
                  ),
                ),
            ],
            if (board.exits.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _Label(
                  icon: Icons.exit_to_app_rounded,
                  text: l10n.metroBoardExits,
                  color: cs.onSurfaceVariant),
              for (final e in board.exits) _ExitRow(exit: e),
            ],
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(text,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: color)),
        ]),
      );
}

class _LiveRow extends StatelessWidget {
  const _LiveRow({required this.arrival});
  final MetroLiveArrival arrival;

  String _status(BuildContext context) {
    final l10n = context.l10n;
    return switch (arrival.status) {
      MetroServiceStatus.notYetDeparted => l10n.metroStatusNotYetDeparted,
      MetroServiceStatus.notStopping => l10n.metroStatusNotStopping,
      MetroServiceStatus.lastTrainPassed => l10n.metroStatusLastTrainPassed,
      MetroServiceStatus.notOperatingToday => l10n.metroStatusNotOperatingToday,
      _ => switch (arrival.estimateMinutes) {
          null => l10n.metroBoardNoLiveNow,
          0 => l10n.metroBoardArriving,
          final m => l10n.metroBoardMinutes(m),
        },
    };
  }

  @override
  Widget build(BuildContext context) {
    final locale = metroLocale(context);
    final dest = arrival.destinationName.resolve(locale);
    final headSign = dest.isNotEmpty
        ? context.l10n.metroBoardTowards(dest)
        : arrival.tripHeadSign;
    final normal = arrival.status == MetroServiceStatus.normal;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(
            child:
                Text(headSign, style: Theme.of(context).textTheme.bodyLarge)),
        Text(
          _status(context),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: normal ? cs.primary : cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
        ),
      ]),
    );
  }
}

class _ScheduledRow extends StatelessWidget {
  const _ScheduledRow(
      {required this.departure, required this.now, required this.catalog});
  final MetroUpcomingDeparture departure;
  final DateTime now;
  final MetroCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wait = departure.waitFrom(now).inMinutes;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(
          child: Text(
              l10n.metroBoardTowards(
                  departure.destinationName.resolve(metroLocale(context))),
              style: Theme.of(context).textTheme.bodyLarge),
        ),
        Text(
            '${l10n.metroBoardDepartsAt(_hhmm(departure.at))}（${l10n.metroBoardMinutes(wait)}）',
            style: Theme.of(context).textTheme.bodyMedium),
      ]),
    );
  }
}

class _ExitRow extends StatelessWidget {
  const _ExitRow({required this.exit});
  final MetroExit exit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final features = [
      if (exit.hasElevator) l10n.metroExitElevator,
      if (exit.escalators > 0) l10n.metroExitEscalator,
      if (exit.hasStair) l10n.metroExitStairs,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(exit.name.resolve(metroLocale(context)),
            style: Theme.of(context).textTheme.bodyMedium),
        if (exit.description.isNotEmpty || features.isNotEmpty)
          Text(
            [
              if (exit.description.isNotEmpty) exit.description,
              if (features.isNotEmpty) features.join('・')
            ].join('　'),
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
      ]),
    );
  }
}

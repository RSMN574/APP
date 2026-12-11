import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/models/bus_route.dart';

import '../model/taiwan_trip_route.dart';
import '../state/bus_provider.dart';
import '../widgets/bus_list.dart';
import 'taiwan_trip_route_page.dart';

/// 首頁「客運」：台灣好行與公路客運。
///
/// - 台灣好行：TDX Tourism 路線，依縣市分組，點進去看各站預估到站；
/// - 公路客運：國道／公路客運路線（後端 `/api/bus?city=InterCity`），沿用公車路線頁。
///
/// 原本這頁的分頁全部是「即將推出」、路線點擊沒有動作，已整頁改寫。
class IntercityBus extends StatefulWidget {
  const IntercityBus({super.key});

  @override
  State<IntercityBus> createState() => IntercityBusState();
}

class IntercityBusState extends State<IntercityBus>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppCustomBar(
        title: l10n.text_590,
        bottom: AppTabBar(
          controller: _tabs,
          tabs: [
            AppTabItem(
                label: l10n.taiwanTripTitle, icon: Icons.landscape_rounded),
            AppTabItem(
                label: l10n.transportIntercityBus,
                icon: Icons.directions_bus_rounded),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [_TaiwanTripTab(), _InterCityTab()],
      ),
    );
  }
}

// ───────────────────────────── 台灣好行 ─────────────────────────────

class _TaiwanTripTab extends StatefulWidget {
  const _TaiwanTripTab();

  @override
  State<_TaiwanTripTab> createState() => _TaiwanTripTabState();
}

class _TaiwanTripTabState extends State<_TaiwanTripTab>
    with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();
  late Future<List<TaiwanTripRoute>> _future;
  String _query = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _future = context.read<BusProvider>().fetchTaiwanTripRoutes();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// 縣市分組標題：公路總局（THB）與無法辨識者放最後。
  String _groupOf(BuildContext context, TaiwanTripRoute r) {
    final city = TaiwanCity.tryParse(r.city) ?? TaiwanCity.tryParse(r.cityCode);
    if (city == null) return context.l10n.taiwanTripHighwayGroup;
    return context.isEnglishUi ? city.cityNameEn : city.cityNameZh;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final english = context.isEnglishUi;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.pageMargin,
              AppSpacing.md, AppSpacing.pageMargin, AppSpacing.sm),
          child: AppSearchField(
            controller: _search,
            hintText: l10n.taiwanTripSearchHint,
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<TaiwanTripRoute>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return AppErrorView(
                  error: snapshot.error!,
                  onRetry: () => setState(() {
                    _future =
                        context.read<BusProvider>().fetchTaiwanTripRoutes();
                  }),
                );
              }
              final routes = snapshot.data;
              if (routes == null) return const AppPageLoading();
              final filtered = routes.where((r) => r.matches(_query));
              final groups = <String, List<TaiwanTripRoute>>{};
              final order = <String, int>{};
              for (final r in filtered) {
                final g = _groupOf(context, r);
                (groups[g] ??= []).add(r);
                order[g] = (TaiwanCity.tryParse(r.city) ??
                            TaiwanCity.tryParse(r.cityCode))
                        ?.sortOrder ??
                    1 << 20;
              }
              if (groups.isEmpty) {
                return AppEmptyState(
                  icon: Icons.search_off_rounded,
                  message: routes.isEmpty
                      ? l10n.taiwanTripEmpty
                      : l10n.taiwanTripNoMatch(_query),
                );
              }
              final keys = groups.keys.toList()
                ..sort((a, b) => order[a]!.compareTo(order[b]!));
              return ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                children: [
                  for (final g in keys) ...[
                    AppSectionHeader(
                        title: l10n.taiwanTripGroupCount(g, groups[g]!.length)),
                    for (final r in groups[g]!)
                      AppListTile(
                        leadingIcon: Icons.landscape_rounded,
                        title: r.name(english),
                        subtitle: [
                          if (r.headsign(english).isNotEmpty)
                            r.headsign(english),
                          if (r.operators(english).isNotEmpty)
                            r.operators(english),
                        ].join('\n'),
                        showChevron: true,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TaiwanTripRoutePage(route: r),
                          ),
                        ),
                      ),
                  ],
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.pageMargin),
                    child: Text(
                      l10n.taiwanTripSource,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: context.appColors.textSecondary),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

// ───────────────────────────── 公路客運 ─────────────────────────────

class _InterCityTab extends StatefulWidget {
  const _InterCityTab();

  @override
  State<_InterCityTab> createState() => _InterCityTabState();
}

class _InterCityTabState extends State<_InterCityTab>
    with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();
  late Future<List<BusRoute>> _future;
  String _query = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<BusRoute>> _load() async {
    final raw = await context.read<BusProvider>().fetchRawRoutes('InterCity');
    if (raw is! List) throw const FormatException('Unexpected routes');
    return raw.whereType<BusRoute>().toList(growable: false);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static bool _matches(BusRoute r, String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) return true;
    return [
      r.routeZh,
      r.routeName['En']?.toString() ?? '',
      r.departureStopNameZh,
      r.destinationStopNameZh,
      r.departureStopNameEn,
      r.destinationStopNameEn,
    ].any((s) => s.toLowerCase().contains(query));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.pageMargin,
              AppSpacing.md, AppSpacing.pageMargin, AppSpacing.sm),
          child: AppSearchField(
            controller: _search,
            hintText: l10n.intercitySearchHint,
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<BusRoute>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return AppErrorView(
                  error: snapshot.error!,
                  onRetry: () => setState(() => _future = _load()),
                );
              }
              final routes = snapshot.data;
              if (routes == null) return const AppPageLoading();
              final filtered = [
                for (final r in routes)
                  if (_matches(r, _query)) r,
              ];
              return Buslist(
                key: ValueKey(_query),
                suggestions: filtered,
                city: 'InterCity',
              );
            },
          ),
        ),
      ],
    );
  }
}

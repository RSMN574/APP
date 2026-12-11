import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/core/utils/external_link.dart';
import 'package:com.rsmn574.app/core/widgets/map.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

import '../model/ferry_models.dart';
import '../state/ferry_provider.dart';

/// 船運：航線（票價、業者電話與訂位）、港口地圖、航運公告。
///
/// 開放資料沒有船班時刻，頁面明確告知並導向業者。
class FerryPage extends StatefulWidget {
  const FerryPage({super.key});

  @override
  State<FerryPage> createState() => _FerryPageState();
}

class _FerryPageState extends State<FerryPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  late Future<FerryCatalog> _catalog = context.read<FerryProvider>().catalog();
  late Future<List<FerryNews>> _news = context.read<FerryProvider>().news();

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _reload() {
    final ferry = context.read<FerryProvider>();
    setState(() {
      _catalog = ferry.catalog(force: true);
      _news = ferry.news(force: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppCustomBar(
        centerTitle: true,
        title: l10n.ferryTitle,
        actions: [
          IconButton(
            tooltip: l10n.commonRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reload,
          ),
        ],
      ),
      body: Column(
        children: [
          AppTabBar(
            controller: _tabs,
            tabs: [
              AppTabItem(label: l10n.ferryTabRoutes),
              AppTabItem(label: l10n.ferryTabPorts),
              AppTabItem(label: l10n.ferryTabNews),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              // 港口地圖要能左右拖曳，分頁不跟著滑。
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _CatalogView(
                    future: _catalog,
                    onRetry: _reload,
                    builder: (c) => _RoutesTab(catalog: c)),
                _CatalogView(
                    future: _catalog,
                    onRetry: _reload,
                    builder: (c) => _PortsTab(catalog: c)),
                _NewsTab(future: _news, onRetry: _reload),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CatalogView extends StatelessWidget {
  const _CatalogView(
      {required this.future, required this.onRetry, required this.builder});
  final Future<FerryCatalog> future;
  final VoidCallback onRetry;
  final Widget Function(FerryCatalog) builder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FerryCatalog>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const AppLoadingIndicator();
        }
        if (snap.hasError) {
          return AppErrorView(error: snap.error!, onRetry: onRetry);
        }
        return builder(snap.data!);
      },
    );
  }
}

String _lang(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

String _portName(BuildContext context, FerryCatalog c, String id) =>
    c.portsById[id]?.name.of(_lang(context)) ?? id;

TextStyle? _secondary(BuildContext context) => Theme.of(context)
    .textTheme
    .bodySmall
    ?.copyWith(color: context.appColors.textSecondary);

// ---------------------------------------------------------------------------
// 航線
// ---------------------------------------------------------------------------

class _RoutesTab extends StatefulWidget {
  const _RoutesTab({required this.catalog});
  final FerryCatalog catalog;

  @override
  State<_RoutesTab> createState() => _RoutesTabState();
}

class _RoutesTabState extends State<_RoutesTab>
    with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(FerryRoute r, String q) {
    if (q.isEmpty) return true;
    final c = widget.catalog;
    final haystack = [
      r.name.zh,
      r.name.en ?? '',
      for (final id in [r.startPortId, r.endPortId]) ...[
        c.portsById[id]?.name.zh ?? '',
        c.portsById[id]?.name.en ?? '',
        c.portsById[id]?.city ?? '',
      ],
    ].join(' ').toLowerCase();
    return haystack.contains(q.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _search,
      builder: (context, value, _) {
        final q = value.text.trim();
        final routes =
            widget.catalog.routes.where((r) => _matches(r, q)).toList();
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          itemCount: routes.length + 2,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                child: AppSearchField(
                    controller: _search, hintText: l10n.ferrySearchHint),
              );
            }
            if (i == 1) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xs),
                child: routes.isEmpty
                    ? Text(l10n.ferryNoMatch,
                        style: Theme.of(context).textTheme.bodyMedium)
                    : Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              size: AppSizes.iconSm,
                              color: context.appColors.textSecondary),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(l10n.ferryNoTimetable,
                                style: _secondary(context)),
                          ),
                        ],
                      ),
              );
            }
            final route = routes[i - 2];
            return _RouteCard(catalog: widget.catalog, route: route);
          },
        );
      },
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.catalog, required this.route});
  final FerryCatalog catalog;
  final FerryRoute route;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lang = _lang(context);
    final from = _portName(context, catalog, route.startPortId);
    final to = _portName(context, catalog, route.endPortId);
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        onTap: () => showFerryRouteSheet(context, catalog, route),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(route.name.of(lang),
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                ),
                if (!route.inService)
                  AppBadge(label: l10n.ferrySuspended, tone: AppTone.warning),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(from == to ? from : '$from → $to', style: _secondary(context)),
            if (route.price != null)
              Text(route.price!.of(lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// 航線詳情：說明、航程、票價、業者（電話、訂位、官網）、船舶、航線海象。
Future<void> showFerryRouteSheet(
    BuildContext context, FerryCatalog catalog, FerryRoute route) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheet) {
      final l10n = sheet.l10n;
      final lang = _lang(sheet);
      final theme = Theme.of(sheet);
      final operators = catalog.operatorsOf(route);
      Widget link(String label, IconData icon, String url) => AppButton(
            label: label,
            icon: icon,
            variant: AppButtonVariant.tonal,
            onPressed: () => openExternalLink(sheet, Uri.parse(url)),
          );
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSectionHeader(
              // 表單已有左右內距：標題與內容同一左緣。
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              title: route.name.of(lang),
              trailing: route.inService
                  ? null
                  : AppBadge(label: l10n.ferrySuspended, tone: AppTone.warning),
            ),
            if (route.description != null)
              Text(route.description!, style: theme.textTheme.bodyLarge),
            if (route.distanceKm != null)
              Text(l10n.ferryDistance(route.distanceKm!.toStringAsFixed(1)),
                  style: _secondary(sheet)),
            if (route.price != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(l10n.ferryFare, style: theme.textTheme.titleSmall),
              Text(route.price!.of(lang), style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(l10n.ferryNoTimetable, style: _secondary(sheet)),
            if (operators.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(l10n.ferryOperators, style: theme.textTheme.titleSmall),
              for (final o in operators)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.name.of(lang), style: theme.textTheme.bodyLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          if (o.reservationPhone ?? o.phone case final phone?)
                            link(l10n.ferryPhone(phone), Icons.call_rounded,
                                'tel:${phone.replaceAll(RegExp(r'[^0-9+#]'), '')}'),
                          if (o.reservationUrl case final url?)
                            link(l10n.ferryReservation,
                                Icons.event_available_rounded, url),
                          if (o.website case final url?)
                            if (url != o.reservationUrl)
                              link(
                                  l10n.ferryWebsite, Icons.public_rounded, url),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
            if (route.vessels.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(l10n.ferryVessels, style: theme.textTheme.titleSmall),
              Text(route.vessels.map((v) => v.of(lang)).join('、'),
                  style: theme.textTheme.bodyMedium),
            ],
            if (route.routeMapUrl != null) ...[
              const SizedBox(height: AppSpacing.md),
              link(l10n.ferryRouteMap, Icons.waves_rounded, route.routeMapUrl!),
            ],
          ],
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// 港口地圖
// ---------------------------------------------------------------------------

class _PortsTab extends StatelessWidget {
  const _PortsTab({required this.catalog});
  final FerryCatalog catalog;

  /// 臺灣本島＋澎湖、金門、馬祖都在畫面內。
  static const _taiwan = CameraPosition(target: LatLng(23.9, 120.4), zoom: 6.4);

  void _showPort(BuildContext context, FerryPort port) {
    final routes = catalog.routesAt(port.id);
    showAppBottomSheet<void>(
      context,
      builder: (sheet) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: AppSectionHeader(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                title: port.name.of(_lang(sheet)),
                trailing: Text(sheet.l10n.ferryPortRoutes(routes.length),
                    style: _secondary(sheet)),
              ),
            ),
            for (final r in routes) _RouteCard(catalog: catalog, route: r),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = _lang(context);
    final markers = <Marker>{
      for (final p in catalog.servedPorts)
        Marker(
          markerId: MarkerId('port:${p.id}'),
          position: LatLng(p.lat, p.lon),
          infoWindow: InfoWindow(
            title: p.name.of(lang),
            snippet:
                context.l10n.ferryPortRoutes(catalog.routesAt(p.id).length),
          ),
          onTap: () => _showPort(context, p),
        ),
    };
    return map(
      initialCameraPosition: _taiwan,
      followUserOnStart: false,
      // 澎湖、金門港口密集，聚合後才點得到。
      markers: const <Marker>{},
      clusteredMarkers: markers,
    );
  }
}

// ---------------------------------------------------------------------------
// 航運公告
// ---------------------------------------------------------------------------

class _NewsTab extends StatelessWidget {
  const _NewsTab({required this.future, required this.onRetry});
  final Future<List<FerryNews>> future;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<List<FerryNews>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const AppLoadingIndicator();
        }
        if (snap.hasError) {
          return AppErrorView(error: snap.error!, onRetry: onRetry);
        }
        final news = snap.data!;
        if (news.isEmpty) {
          return AppEmptyState(
              icon: Icons.campaign_outlined, message: l10n.ferryNoNews);
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          itemCount: news.length,
          itemBuilder: (context, i) => _NewsCard(news: news[i]),
        );
      },
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.news});
  final FerryNews news;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final period = [
      if (news.start != null)
        TransitFormat.date(context, TaiwanTime.from(news.start!)),
      if (news.end != null)
        TransitFormat.date(context, TaiwanTime.from(news.end!)),
    ].join(' – ');
    final meta = [
      if (news.department != null) news.department!,
      if (period.isNotEmpty) period,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(news.title,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            if (news.description != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(news.description!, style: theme.textTheme.bodyMedium),
            ],
            if (meta.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(meta, style: _secondary(context)),
            ],
            if (news.url != null)
              Align(
                alignment: Alignment.centerRight,
                child: AppButton(
                  label: context.l10n.ferryOpenNews,
                  variant: AppButtonVariant.text,
                  onPressed: () =>
                      openExternalLink(context, Uri.parse(news.url!)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../design_system/design_system.dart';
import '../model/bus_fare_summary.dart';
import '../state/bus_provider.dart';

/// 公車票價說明（隨城市切換）。
///
/// 內容由 TDX `RouteFare` 彙整：計費方式、段次計費的一段票價、免費路線數；
/// 臺中另外保留市民雙十優惠說明（TDX 沒有這類政策資料）。
/// 實際票價以業者公告為準（頁尾註明資料來源）。
class BusFareInfoView extends StatefulWidget {
  const BusFareInfoView({
    super.key,
    required this.city,
    required this.cityLabel,
    this.loader,
  });

  /// TDX 城市代碼（`Taipei`、`InterCity`；`all` 表示尚未選擇縣市）。
  final String city;
  final String cityLabel;

  /// 測試可注入；預設走 [BusProvider.fetchFareSummary]。
  final Future<BusFareSummary> Function(String city)? loader;

  @override
  State<BusFareInfoView> createState() => _BusFareInfoViewState();
}

class _BusFareInfoViewState extends State<BusFareInfoView> {
  Future<BusFareSummary>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(BusFareInfoView old) {
    super.didUpdateWidget(old);
    if (old.city != widget.city) _load();
  }

  void _load() {
    if (!_hasCity) {
      _future = null;
      return;
    }
    final loader =
        widget.loader ?? context.read<BusProvider>().fetchFareSummary;
    _future = loader(widget.city);
  }

  bool get _hasCity => widget.city.isNotEmpty && widget.city != 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!_hasCity) {
      return _Note(
          icon: Icons.location_on_outlined, text: l10n.busFareSelectCity);
    }
    if (widget.city == 'InterCity') {
      return _FareBody(
        children: [
          _Section(
            title: l10n.busFarePricingTitle,
            icon: Icons.route_rounded,
            body: l10n.busFareInterCityBody,
          ),
          const _ETicketSection(),
          _Footer(text: l10n.busFareDisclaimer),
        ],
      );
    }
    return FutureBuilder<BusFareSummary>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: AppErrorView(
              error: snapshot.error!,
              compact: true,
              onRetry: () => setState(_load),
            ),
          );
        }
        final summary = snapshot.data;
        if (summary == null) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: AppPageLoading(),
          );
        }
        return _FareBody(children: _sections(context, summary));
      },
    );
  }

  List<Widget> _sections(BuildContext context, BusFareSummary s) {
    final l10n = context.l10n;
    final taichung = widget.city == 'Taichung';
    if (!s.hasData && !taichung) {
      return [
        _Section(
          title: l10n.busFarePricingTitle,
          icon: Icons.info_outline_rounded,
          body: l10n.busFareNoData(widget.cityLabel),
        ),
        const _ETicketSection(),
        _Footer(text: l10n.busFareDisclaimer),
      ];
    }
    final dominant = s.dominant;
    final mixed = s.pricing.length > 1;
    return [
      if (dominant != null)
        _Section(
          title: l10n.busFarePricingTitle,
          icon: Icons.route_rounded,
          body: [
            _pricingText(l10n, dominant),
            if (mixed)
              l10n.busFarePricingMixed([
                for (final MapEntry(key: type, value: count)
                    in s.pricing.entries)
                  if (type != BusFarePricing.other)
                    l10n.busFarePricingCount(_pricingName(l10n, type), count),
              ].join(l10n.busFareListSeparator)),
          ].join('\n'),
        ),
      if (s.hasSectionFares)
        _Section(
          title: l10n.busFareSectionTitle,
          icon: Icons.confirmation_number_outlined,
          rows: [
            if (s.cashAdult != null)
              (l10n.busFareCashAdult, l10n.busFareYuan(s.cashAdult!)),
            if (s.eTicketAdult != null)
              (l10n.busFareETicketAdult, l10n.busFareYuan(s.eTicketAdult!)),
            if (s.eTicketStudent != null)
              (l10n.busFareETicketStudent, l10n.busFareYuan(s.eTicketStudent!)),
            if (s.eTicketSenior != null)
              (l10n.busFareETicketSenior, l10n.busFareYuan(s.eTicketSenior!)),
          ],
        ),
      if (s.freeRoutes > 0)
        _Section(
          title: l10n.busFareFreeTitle,
          icon: Icons.volunteer_activism_outlined,
          body: l10n.busFareFreeRoutes(s.freeRoutes),
        ),
      if (taichung)
        _Section(
          title: l10n.busFareLocalTitle(widget.cityLabel),
          icon: Icons.badge_outlined,
          body: [l10n.text_22, l10n.text_23, l10n.text_24].join('\n\n'),
        ),
      const _ETicketSection(),
      _Footer(
        text: s.hasData
            ? '${l10n.busFareSource(s.routeCount)}\n${l10n.busFareDisclaimer}'
            : l10n.busFareDisclaimer,
      ),
    ];
  }

  static String _pricingName(AppLocalizations l10n, BusFarePricing p) =>
      switch (p) {
        BusFarePricing.section => l10n.busFarePricingNameSection,
        BusFarePricing.mileage => l10n.busFarePricingNameMileage,
        BusFarePricing.stage => l10n.busFarePricingNameStage,
        BusFarePricing.other => '',
      };

  static String _pricingText(AppLocalizations l10n, BusFarePricing p) =>
      switch (p) {
        BusFarePricing.section => l10n.busFarePricingSection,
        BusFarePricing.mileage => l10n.busFarePricingMileage,
        BusFarePricing.stage => l10n.busFarePricingStage,
        BusFarePricing.other => l10n.busFarePricingOther,
      };
}

class _FareBody extends StatelessWidget {
  const _FareBody({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          child,
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    this.body,
    this.rows = const [],
  });

  final String title;
  final IconData icon;
  final String? body;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppInfoCard(
      title: title,
      icon: icon,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (body != null)
            Text(body!, style: text.bodyLarge?.copyWith(height: 1.5)),
          for (final (label, value) in rows)
            AppKeyValueRow(label: label, value: value),
        ],
      ),
    );
  }
}

class _ETicketSection extends StatelessWidget {
  const _ETicketSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Section(
      title: l10n.busFareETicketTitle,
      icon: Icons.credit_card_rounded,
      body: l10n.busFareETicketBody,
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .bodySmall
          ?.copyWith(color: context.appColors.textSecondary, height: 1.5),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Icon(icon,
              size: AppSizes.iconLg, color: context.appColors.textSecondary),
          const SizedBox(height: AppSpacing.sm),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

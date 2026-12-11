import 'package:flutter/material.dart';

import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';

import '../model/rail_fare.dart';

/// 起訖查詢結果上方的單程票價列（高鐵、臺鐵共用）。
///
/// 票價失敗不擋時刻表：只在這一列顯示可重試的精簡錯誤。
class RailFareStrip extends StatefulWidget {
  const RailFareStrip({super.key, required this.load});

  /// 讀取票價；`force` 為 true 時略過快取（重試用）。
  final Future<List<RailFare>> Function({bool force}) load;

  @override
  State<RailFareStrip> createState() => _RailFareStripState();
}

class _RailFareStripState extends State<RailFareStrip> {
  late Future<List<RailFare>> _future = widget.load();

  void _retry() {
    setState(() {
      _future = widget.load(force: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl20, 0, AppSpacing.xl20, AppSpacing.sm),
      child: FutureBuilder<List<RailFare>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LinearProgressIndicator(minHeight: 2);
          }
          if (snapshot.hasError) {
            return AppErrorView(
                error: snapshot.error!, onRetry: _retry, compact: true);
          }
          return SizedBox(
            width: double.infinity,
            child: _FareCard(fares: snapshot.data ?? const []),
          );
        },
      ),
    );
  }
}

class _FareCard extends StatelessWidget {
  const _FareCard({required this.fares});
  final List<RailFare> fares;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodySmall
        ?.copyWith(color: context.appColors.textSecondary);
    final hasConcession = fares.any((f) => f.concession != null);
    // 外層頁面多為置中 Column：撐滿寬度，並與下方列車卡同為白底外框。
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      outlined: true,
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.railFareTitle, style: secondary),
          const SizedBox(height: AppSpacing.xs),
          if (fares.isEmpty)
            Text(l10n.railFareEmpty, style: theme.textTheme.bodyMedium)
          else
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.xs,
              children: [
                for (final fare in fares)
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '${railFareLabel(l10n, fare.kind)} '),
                      TextSpan(
                        text: l10n.railFarePrice(fare.adult),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (fare.concession != null)
                        TextSpan(
                          text: l10n.railFareConcession(fare.concession!),
                          style: secondary,
                        ),
                    ]),
                    style: theme.textTheme.bodyMedium,
                  ),
              ],
            ),
          if (hasConcession) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.railFareConcessionNote, style: secondary),
          ],
        ],
      ),
    );
  }
}

String railFareLabel(AppLocalizations l10n, RailFareKind kind) =>
    switch (kind) {
      RailFareKind.thsrStandard => l10n.railFareStandard,
      RailFareKind.thsrBusiness => l10n.railFareBusiness,
      RailFareKind.thsrNonReserved => l10n.railFareNonReserved,
      RailFareKind.traTzeChiang => l10n.railFareTzeChiang,
      RailFareKind.traChuKuang => l10n.railFareChuKuang,
      RailFareKind.traLocal => l10n.railFareLocal,
    };

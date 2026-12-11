import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/localization/transit_formatters.dart';
import '../../../../design_system/design_system.dart';
import '../model/mileage_trip.dart';
import '../repositories/mileage_history_repository.dart';
import '../state/mileage_history_provider.dart';

/// 里程紀錄的顯示文字與圖示（列表、詳細資料共用）。
extension MileageKindDisplay on MileageKind {
  String label(BuildContext context) => switch (this) {
        MileageKind.tra => context.l10n.transportTra,
        MileageKind.hsr => context.l10n.transportThsr,
        MileageKind.flight => context.l10n.transportAviation,
      };

  IconData get icon => switch (this) {
        MileageKind.tra => Icons.train_rounded,
        MileageKind.hsr => Icons.train_outlined,
        MileageKind.flight => Icons.flight_takeoff_rounded,
      };

  AppIconTone get tone => switch (this) {
        MileageKind.tra => AppIconTone.primary,
        MileageKind.hsr => AppIconTone.tertiary,
        MileageKind.flight => AppIconTone.muted,
      };
}

extension MileageTripDisplay on MileageTrip {
  /// 車次或「航空公司 航班」。
  String get reference =>
      [carrier, number].where((s) => s.isNotEmpty).join(' ');

  String route() => '$origin → $destination';

  /// 鐵道顯示到分鐘；航班只記日期。
  String when(BuildContext context) => kind.isRail
      ? '${TransitFormat.date(context, travelledAt)} ${TransitFormat.time(travelledAt)}'
      : TransitFormat.date(context, travelledAt);

  String distance(BuildContext context) =>
      TransitFormat.distance(context, distanceKm * 1000);
}

/// 一筆里程紀錄：類型圖示、路線、類型／車次／時間、里程。點擊開啟詳細資料。
class MileageTripTile extends StatelessWidget {
  const MileageTripTile({super.key, required this.trip, this.onTap});

  final MileageTrip trip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      trip.kind.label(context),
      if (trip.reference.isNotEmpty) trip.reference,
      trip.when(context),
    ].join(' · ');
    return AppListTile(
      leadingIcon: trip.kind.icon,
      iconTone: trip.kind.tone,
      title: trip.route(),
      subtitle: subtitle,
      onTap: onTap,
      trailing: Text(
        trip.distance(context),
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// 紀錄詳細資料（BottomSheet）。按下刪除時回傳 `true`，由呼叫端確認並刪除。
Future<bool?> showMileageTripDetails(BuildContext context, MileageTrip trip) {
  return showAppBottomSheet<bool>(
    context,
    builder: (context) {
      final l10n = context.l10n;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          0,
          AppSpacing.pageMargin,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(trip.route(), style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            AppKeyValueRow(
                label: l10n.mileageHistoryKind,
                value: trip.kind.label(context)),
            if (trip.reference.isNotEmpty)
              AppKeyValueRow(
                label: trip.kind.isRail
                    ? l10n.mileageTrainNo
                    : l10n.mileageFlightNo,
                value: trip.reference,
              ),
            AppKeyValueRow(
                label: trip.kind.isRail
                    ? l10n.mileageTime
                    : l10n.mileageTravelDate,
                value: trip.when(context)),
            AppKeyValueRow(
                label: l10n.mileageHistoryDistance,
                value: trip.distance(context)),
            if (trip.note.isNotEmpty)
              AppKeyValueRow(label: l10n.mileageHistoryNote, value: trip.note),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.mileageHistoryDelete,
              icon: Icons.delete_outline_rounded,
              variant: AppButtonVariant.danger,
              expand: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      );
    },
  );
}

/// 開啟詳細資料 → 確認 → 刪除，並以 Snackbar 回報結果（主頁與歷史查詢頁共用）。
Future<void> openMileageTrip(
    BuildContext context, MileageHistoryProvider vm, MileageTrip trip) async {
  final wantsDelete = await showMileageTripDetails(context, trip);
  if (wantsDelete != true || !context.mounted) return;
  final l10n = context.l10n;
  final confirmed = await showAppDialog(
    context,
    title: l10n.mileageHistoryDeleteTitle,
    message: l10n.mileageHistoryDeleteMessage,
    confirmLabel: l10n.mileageHistoryDelete,
    cancelLabel: l10n.commonCancel,
    destructive: true,
    icon: Icons.delete_outline_rounded,
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await vm.delete(trip);
    if (!context.mounted) return;
    showAppSnackBar(context,
        message: l10n.mileageHistoryDeleted, tone: AppTone.success);
  } on MileageCloudSyncException {
    if (!context.mounted) return;
    showAppSnackBar(context,
        message: l10n.mileageHistoryCloudDeleteFailed, tone: AppTone.warning);
  } on Exception {
    if (!context.mounted) return;
    showAppSnackBar(context,
        message: l10n.mileageHistoryDeleteFailed, tone: AppTone.danger);
  }
}

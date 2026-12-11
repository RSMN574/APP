import 'package:flutter/material.dart';

import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';

/// 座位狀態徽章（高鐵車次卡「標準座艙／商務座艙」）。
///
/// 外觀交給設計系統 [AppBadge]，這裡只負責把座位狀態對應到色調與圖示：
/// - `true`  → 有座位（success）
/// - `false` → 無座位（danger）
/// - `null`  → 未知（neutral）
/// - [isLoading] → 載入中（neutral＋沙漏）
///
/// 朗讀文字帶上狀態（例如「標準座艙：有座」）；原本只讀座艙名稱，
/// 視障使用者聽不出有沒有位子。
class SeatStatusBadge extends StatelessWidget {
  const SeatStatusBadge({
    super.key,
    required this.label,
    required this.hasSeat,
    this.isLoading = false,
  });

  final String label;
  final bool? hasSeat;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (tone, icon, status) = switch ((isLoading, hasSeat)) {
      (true, _) => (
          AppTone.neutral,
          Icons.hourglass_empty_rounded,
          l10n.commonLoading,
        ),
      (false, true) => (
          AppTone.success,
          Icons.check_circle_rounded,
          l10n.text_214,
        ),
      (false, false) => (
          AppTone.danger,
          Icons.cancel_rounded,
          l10n.text_215,
        ),
      (false, null) => (
          AppTone.neutral,
          Icons.help_outline_rounded,
          l10n.text_321,
        ),
    };
    return AppBadge(
      label: isLoading ? '$label …' : label,
      tone: tone,
      icon: icon,
      semanticsLabel: l10n.dsLabeledStatus(label, status),
    );
  }
}

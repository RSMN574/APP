import 'package:flutter/material.dart';

import '../../../../core/city/taiwan_city.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/localization/transit_formatters.dart';
import '../../../../design_system/design_system.dart';
import '../model/achievement.dart';
import 'achievement_text.dart';

/// 成就清單的一列：圖示、名稱、說明；未解鎖時顯示進度條。
class AchievementTile extends StatelessWidget {
  const AchievementTile({super.key, required this.progress});

  final AchievementProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final colors = context.appColors;
    final id = progress.id;
    final unlocked = progress.unlocked;
    final at = progress.unlockedAt;
    final city =
        progress.city == null ? null : TaiwanCity.tryParse(progress.city);
    final cityName =
        city?.displayName(Localizations.localeOf(context).languageCode);

    return AppCard(
      margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pageMargin, vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconContainer(
            tone: unlocked ? AppIconTone.primary : AppIconTone.muted,
            child: Icon(unlocked ? id.icon : Icons.lock_outline_rounded),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(id.title(l10n),
                    style:
                        text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpacing.xxs),
                Text(id.description(l10n),
                    style:
                        text.bodySmall?.copyWith(color: colors.textSecondary)),
                const SizedBox(height: AppSpacing.sm),
                if (unlocked)
                  AppBadge(
                    label: at == null
                        ? l10n.footprintAchievementsUnlocked
                        : l10n.footprintAchievementUnlockedOn(
                            TransitFormat.date(context, at)),
                    tone: AppTone.success,
                  )
                else ...[
                  AppCapacityBar(
                    value: progress.current,
                    max: progress.target,
                    label: id == AchievementId.cityComplete && cityName != null
                        ? l10n.footprintAchievementClosestCity(cityName)
                        : l10n.footprintAchievementProgressLabel,
                    tone: AppTone.info,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

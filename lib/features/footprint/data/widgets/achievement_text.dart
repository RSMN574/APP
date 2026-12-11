import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../model/achievement.dart';

/// 成就的顯示文字與圖示（規則在 model，文字在這裡，不混在一起）。
extension AchievementText on AchievementId {
  String title(AppLocalizations l10n) => switch (this) {
        AchievementId.firstCheckIn => l10n.achievementFirstCheckInTitle,
        AchievementId.districts10 => l10n.achievementDistricts10Title,
        AchievementId.districts50 => l10n.achievementDistricts50Title,
        AchievementId.districts100 => l10n.achievementDistricts100Title,
        AchievementId.cityDistricts5 => l10n.achievementCityDistricts5Title,
        AchievementId.cityComplete => l10n.achievementCityCompleteTitle,
        AchievementId.cities5 => l10n.achievementCities5Title,
        AchievementId.cities11 => l10n.achievementCities11Title,
        AchievementId.allCities => l10n.achievementAllCitiesTitle,
        AchievementId.islandFirst => l10n.achievementIslandFirstTitle,
        AchievementId.islandAll => l10n.achievementIslandAllTitle,
        AchievementId.streak3 => l10n.achievementStreak3Title,
        AchievementId.streak7 => l10n.achievementStreak7Title,
        AchievementId.streak30 => l10n.achievementStreak30Title,
      };

  String description(AppLocalizations l10n) => switch (this) {
        AchievementId.firstCheckIn => l10n.achievementFirstCheckInDesc,
        AchievementId.districts10 => l10n.achievementDistricts10Desc,
        AchievementId.districts50 => l10n.achievementDistricts50Desc,
        AchievementId.districts100 => l10n.achievementDistricts100Desc,
        AchievementId.cityDistricts5 => l10n.achievementCityDistricts5Desc,
        AchievementId.cityComplete => l10n.achievementCityCompleteDesc,
        AchievementId.cities5 => l10n.achievementCities5Desc,
        AchievementId.cities11 => l10n.achievementCities11Desc,
        AchievementId.allCities => l10n.achievementAllCitiesDesc,
        AchievementId.islandFirst => l10n.achievementIslandFirstDesc,
        AchievementId.islandAll => l10n.achievementIslandAllDesc,
        AchievementId.streak3 => l10n.achievementStreak3Desc,
        AchievementId.streak7 => l10n.achievementStreak7Desc,
        AchievementId.streak30 => l10n.achievementStreak30Desc,
      };

  IconData get icon => switch (category) {
        AchievementCategory.explorer => Icons.explore_rounded,
        AchievementCategory.city => Icons.location_city_rounded,
        AchievementCategory.island => Icons.sailing_rounded,
        AchievementCategory.streak => Icons.local_fire_department_rounded,
      };
}

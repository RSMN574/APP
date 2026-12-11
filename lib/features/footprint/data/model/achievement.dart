import '../../../../core/city/taiwan_city.dart';
import 'footprint_models.dart';
import 'taiwan_towns.dart';

/// 成就種類。名稱即保存值（sqflite／Firestore），新增可以、**不可改名**。
enum AchievementCategory { explorer, city, island, streak }

enum AchievementId {
  firstCheckIn(AchievementCategory.explorer, 1),
  districts10(AchievementCategory.explorer, 10),
  districts50(AchievementCategory.explorer, 50),
  districts100(AchievementCategory.explorer, 100),
  cityDistricts5(AchievementCategory.city, 5),
  cityComplete(AchievementCategory.city, 1),
  cities5(AchievementCategory.city, 5),
  cities11(AchievementCategory.city, 11),
  allCities(AchievementCategory.city, 22),
  islandFirst(AchievementCategory.island, 1),
  islandAll(AchievementCategory.island, 3),
  streak3(AchievementCategory.streak, 3),
  streak7(AchievementCategory.streak, 7),
  streak30(AchievementCategory.streak, 30);

  const AchievementId(this.category, this.target);

  final AchievementCategory category;

  /// 解鎖門檻（[cityComplete] 例外：門檻是「進度最高的縣市」的總區數，見 [AchievementRules]）。
  final int target;

  static AchievementId? tryParse(String? name) {
    for (final id in values) {
      if (id.name == name) return id;
    }
    return null;
  }
}

/// 一個成就目前的進度。
class AchievementProgress {
  const AchievementProgress({
    required this.id,
    required this.current,
    required this.target,
    this.unlockedAt,
    this.city,
  });

  final AchievementId id;
  final int current;
  final int target;
  final DateTime? unlockedAt;

  /// 與進度相關的縣市（「同一縣市 N 區」「走遍縣市」顯示用，tdxCityName）。
  final String? city;

  bool get achieved => current >= target;

  /// 已解鎖（有保存的解鎖時間，或規則判定已達成）。
  bool get unlocked => unlockedAt != null || achieved;

  double get ratio =>
      target <= 0 ? 0 : (current / target).clamp(0, 1).toDouble();

  AchievementProgress withUnlockedAt(DateTime? at) => AchievementProgress(
      id: id, current: current, target: target, unlockedAt: at, city: city);
}

/// 成就規則（純函式，不讀資料庫、不讀時間）。
abstract final class AchievementRules {
  /// 依足跡計算所有成就進度，順序與 [AchievementId.values] 相同。
  static List<AchievementProgress> evaluate(FootprintSnapshot s) {
    final byCity = s.townsByCity;
    final known = {
      for (final e in byCity.entries)
        if (TaiwanTowns.byCity.containsKey(e.key)) e.key: e.value,
    };
    final districts = s.checkIns.length;

    // 同一縣市最多區。
    String? topCity;
    var topCount = 0;
    for (final e in known.entries) {
      if (e.value > topCount) {
        topCity = e.key;
        topCount = e.value;
      }
    }

    // 走遍縣市：完成的縣市優先；否則取完成比例最高的縣市。
    String? bestCity;
    var bestVisited = 0;
    var bestTotal = 0;
    for (final e in known.entries) {
      final total = TaiwanTowns.countFor(e.key);
      final visited = e.value.clamp(0, total);
      final better = bestCity == null ||
          visited * bestTotal > bestVisited * total ||
          (visited * bestTotal == bestVisited * total && total < bestTotal);
      if (better) {
        bestCity = e.key;
        bestVisited = visited;
        bestTotal = total;
      }
    }

    final islands =
        known.keys.where(TaiwanTowns.outlyingIslandCities.contains).length;
    final streak = longestStreak(s.visitDays);
    final cityCount = known.length;

    AchievementProgress p(AchievementId id, int current,
            {int? target, String? city}) =>
        AchievementProgress(
          id: id,
          current: current,
          target: target ?? id.target,
          unlockedAt: s.unlocked[id],
          city: city,
        );

    return [
      for (final id in AchievementId.values)
        switch (id) {
          AchievementId.firstCheckIn ||
          AchievementId.districts10 ||
          AchievementId.districts50 ||
          AchievementId.districts100 =>
            p(id, districts),
          AchievementId.cityDistricts5 => p(id, topCount, city: topCity),
          AchievementId.cityComplete => bestCity == null
              ? p(id, 0, target: 1)
              // 已完成時 current == target；未完成時顯示「最接近完成的縣市」的進度。
              : p(id, bestVisited, target: bestTotal, city: bestCity),
          AchievementId.cities5 ||
          AchievementId.cities11 ||
          AchievementId.allCities =>
            p(id, cityCount),
          AchievementId.islandFirst ||
          AchievementId.islandAll =>
            p(id, islands),
          AchievementId.streak3 ||
          AchievementId.streak7 ||
          AchievementId.streak30 =>
            p(id, streak),
        },
    ];
  }

  /// 歷來最長的連續打卡天數（`yyyy-MM-dd` 集合）。
  static int longestStreak(Set<String> days) {
    if (days.isEmpty) return 0;
    final dates = <DateTime>[];
    for (final d in days) {
      final parsed = DateTime.tryParse(d);
      // 以 UTC 午夜比較，避免夏令時間造成相鄰日期差 23／25 小時。
      if (parsed != null) {
        dates.add(DateTime.utc(parsed.year, parsed.month, parsed.day));
      }
    }
    if (dates.isEmpty) return 0;
    dates.sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < dates.length; i++) {
      final gap = dates[i].difference(dates[i - 1]).inDays;
      if (gap == 1) {
        run++;
        if (run > best) best = run;
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }

  /// 22 縣市是否都在鄉鎮清單內（測試用，確保單一來源一致）。
  static bool coversAllCities() => TaiwanCity.all
      .every((c) => TaiwanTowns.byCity.containsKey(c.tdxCityName));
}

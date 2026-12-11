import '../../../../core/city/taiwan_city.dart';
import 'achievement.dart';
import 'footprint_models.dart';
import 'taiwan_towns.dart';

/// 一個縣市的打卡進度。
class CityFootprint {
  const CityFootprint(
      {required this.city, required this.visitedTowns, required this.total});

  final TaiwanCity city;

  /// 已打卡的鄉鎮市區（依首次到達時間，新的在前）。
  final List<FootprintCheckIn> visitedTowns;
  final int total;

  int get visited => visitedTowns.length;
  double get ratio => total == 0 ? 0 : (visited / total).clamp(0, 1).toDouble();
  bool get complete => total > 0 && visited >= total;

  /// 尚未到訪的鄉鎮市區（依官方順序）。
  List<String> get unvisitedTowns {
    final seen = {for (final c in visitedTowns) TaiwanTowns.normalize(c.town)};
    return [
      for (final t in TaiwanTowns.byCity[city.tdxCityName] ?? const <String>[])
        if (!seen.contains(t)) t,
    ];
  }
}

/// 「我的足跡」畫面需要的整理後資料。
class FootprintOverview {
  const FootprintOverview({
    required this.snapshot,
    required this.cities,
    required this.achievements,
  });

  factory FootprintOverview.from(FootprintSnapshot s) {
    final grouped = <String, List<FootprintCheckIn>>{};
    for (final c in s.checkIns) {
      grouped.putIfAbsent(c.city, () => []).add(c);
    }
    final cities = [
      // 依 TaiwanCity 的固定顯示順序；只列出有打卡的縣市。
      for (final city in TaiwanCity.all)
        if (grouped[city.tdxCityName] case final towns?)
          CityFootprint(
            city: city,
            visitedTowns: towns
              ..sort((a, b) => b.firstVisitedAt.compareTo(a.firstVisitedAt)),
            total: TaiwanTowns.countFor(city.tdxCityName),
          ),
    ];
    return FootprintOverview(
      snapshot: s,
      cities: cities,
      achievements: AchievementRules.evaluate(s),
    );
  }

  final FootprintSnapshot snapshot;
  final List<CityFootprint> cities;
  final List<AchievementProgress> achievements;

  bool get isEmpty => snapshot.isEmpty;
  int get districtCount => snapshot.checkIns.length;
  int get cityCount => cities.length;
  int get unlockedCount => achievements.where((a) => a.unlocked).length;

  /// 打卡清單：最近到達的在前。
  List<FootprintCheckIn> get recentCheckIns => [...snapshot.checkIns]
    ..sort((a, b) => b.lastVisitedAt.compareTo(a.lastVisitedAt));
}

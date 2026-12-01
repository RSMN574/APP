/// 跨交通工具共用的「下一班」模型與「最快能搭上」排序。
///
/// 各交通工具的原始資料（公車預估到站、捷運即時看板、臺鐵即時看板、
/// 高鐵站別時刻表）由各自的轉換器（`features/*/data/services/*_departure_adapter.dart`）
/// 轉成 [NextDeparture]，附近頁、小工具、提醒都只依賴這個型別。
library;

import 'dart:math' as math;

/// 交通工具種類。
enum TransitMode { bus, metro, tra, thsr }

/// 時間的來源。
enum DepartureSource {
  /// 營運單位的即時預估（公車 EstimateTime、捷運 LiveBoard、臺鐵含誤點）。
  live,

  /// 固定班表或預計發車時間（非即時）。
  scheduled,
}

/// 某一站、某一路線（方向）的下一班車。
class NextDeparture {
  const NextDeparture({
    required this.mode,
    required this.source,
    required this.stationId,
    required this.stationNameZh,
    required this.stationNameEn,
    required this.lineId,
    required this.lineNameZh,
    required this.lineNameEn,
    required this.departAt,
    this.headsignZh = '',
    this.headsignEn = '',
    this.direction,
    this.delayMinutes,
    this.updatedAt,
  });

  final TransitMode mode;
  final DepartureSource source;

  /// 站點識別碼（公車為 StationID、捷運為站群組 ID、臺鐵與高鐵為 StationID）。
  final String stationId;
  final String stationNameZh;
  final String stationNameEn;

  /// 路線識別碼（公車 RouteID、捷運路線 ID、臺鐵與高鐵為車次）。
  final String lineId;

  /// 顯示用路線名稱（公車「307」、捷運「板南線」、臺鐵「自強 123」）。
  final String lineNameZh;
  final String lineNameEn;

  /// 往哪裡（終點站或方向說明）；沒有資料時為空字串。
  final String headsignZh;
  final String headsignEn;

  /// 原始方向代碼（0 去程、1 返程），沒有時為 null。
  final int? direction;

  /// 預計到站／發車的絕對時間（已含誤點）。
  final DateTime departAt;

  /// 誤點分鐘數（只有臺鐵即時看板有）。
  final int? delayMinutes;

  /// 資料更新時間（營運單位提供；沒有時為 null）。
  final DateTime? updatedAt;

  bool get isLive => source == DepartureSource.live;

  /// 從 [now] 起還要等幾分鐘（無條件捨去，最小為 0）。
  int minutesFrom(DateTime now) {
    final seconds = departAt.difference(now).inSeconds;
    return seconds <= 0 ? 0 : seconds ~/ 60;
  }

  /// 同一站、同一路線、同一方向視為同一個「班次來源」，用於去重。
  String get groupKey =>
      '${mode.name}|$stationId|$lineId|${direction ?? headsignZh}';

  String stationName(String languageCode) =>
      _pick(languageCode, stationNameZh, stationNameEn);

  String lineName(String languageCode) =>
      _pick(languageCode, lineNameZh, lineNameEn);

  String headsign(String languageCode) =>
      _pick(languageCode, headsignZh, headsignEn);

  static String _pick(String languageCode, String zh, String en) {
    if (languageCode == 'en') return en.isNotEmpty ? en : zh;
    return zh.isNotEmpty ? zh : en;
  }

  @override
  String toString() =>
      'NextDeparture(${mode.name} $lineNameZh @$stationNameZh → $headsignZh '
      '${source.name} $departAt)';
}

/// 「走得到、搭得上」的一班車，以及走過去需要的時間。
class CatchableDeparture {
  const CatchableDeparture({
    required this.departure,
    required this.distanceMeters,
    required this.walk,
    required this.slack,
  });

  final NextDeparture departure;

  /// 使用者到該站的直線距離（公尺）。
  final double distanceMeters;

  /// 估計步行時間（含緩衝）。
  final Duration walk;

  /// 到站後還能等多久（車到站時間 − 走到站的時間），一定 ≥ 0。
  final Duration slack;

  /// 從 [now] 起，最晚幾分鐘內要出門（= slack 的分鐘數）。
  int leaveWithinMinutes() => slack.inMinutes;
}

/// 「最快能搭上」排序規則。純函式，不依賴 Flutter。
class CatchableRanker {
  const CatchableRanker({
    this.walkingMetersPerMinute = 70,
    this.buffer = const Duration(minutes: 1),
    this.maxWalkDistanceMeters = 1500,
    this.horizon = const Duration(minutes: 90),
  });

  /// 步行速度（公尺／分），預設約 4.2 km/h。
  final double walkingMetersPerMinute;

  /// 走到站之後的緩衝（找月台、刷卡）。
  final Duration buffer;

  /// 超過這個距離的站不列入（走不到）。
  final double maxWalkDistanceMeters;

  /// 只看接下來這段時間內的班次。
  final Duration horizon;

  /// 估計步行時間：直線距離 × 1.25（街道繞行）÷ 步行速度 + 緩衝。
  Duration walkTime(double distanceMeters) {
    final minutes = distanceMeters * 1.25 / walkingMetersPerMinute;
    return Duration(seconds: (minutes * 60).ceil()) + buffer;
  }

  /// 依「最快能搭上」排序：
  /// 1. 排除走不到（距離過遠）或來不及（車比人先到）的班次；
  /// 2. 同一站、同一路線、同一方向只留最早能搭上的一班；
  /// 3. 依到站時間由早到晚，時間相同時近者優先、即時資料優先。
  ///
  /// [distanceOf] 回傳使用者到該班車站點的距離（公尺）；回傳 null 代表未知，該班略過。
  List<CatchableDeparture> rank(
    Iterable<NextDeparture> departures, {
    required double? Function(NextDeparture departure) distanceOf,
    required DateTime now,
    int? limit,
  }) {
    final best = <String, CatchableDeparture>{};
    final latest = now.add(horizon);
    for (final d in departures) {
      final distance = distanceOf(d);
      if (distance == null || distance.isNaN || distance < 0) continue;
      if (distance > maxWalkDistanceMeters) continue;
      if (d.departAt.isAfter(latest)) continue;
      final walk = walkTime(distance);
      final slack = d.departAt.difference(now.add(walk));
      if (slack.isNegative) continue;
      final candidate = CatchableDeparture(
        departure: d,
        distanceMeters: distance,
        walk: walk,
        slack: slack,
      );
      final existing = best[d.groupKey];
      if (existing == null || _compare(candidate, existing) < 0) {
        best[d.groupKey] = candidate;
      }
    }
    final sorted = best.values.toList()..sort(_compare);
    if (limit != null && sorted.length > limit) {
      return sorted.sublist(0, math.max(0, limit));
    }
    return sorted;
  }

  static int _compare(CatchableDeparture a, CatchableDeparture b) {
    final byTime = a.departure.departAt.compareTo(b.departure.departAt);
    if (byTime != 0) return byTime;
    final byDistance = a.distanceMeters.compareTo(b.distanceMeters);
    if (byDistance != 0) return byDistance;
    if (a.departure.isLive != b.departure.isLive) {
      return a.departure.isLive ? -1 : 1;
    }
    return 0;
  }
}

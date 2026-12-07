import 'dart:convert';

import 'package:com.rsmn574.app/core/transit/next_departure.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';

import '../../../nearby_stations/data/services/nearby_departure_service.dart';
import '../../../nearby_stations/data/widgets/nearby_fastest_section.dart'
    show modeLabel;
import '../services/last_location_store.dart';
import 'favorite_stops_widget_payload.dart';
import 'widget_launch_link.dart';

/// 「附近最快」桌面小工具的資料格式（JSON v1）。
///
/// ```json
/// {"v":1,"state":"ok|empty|error|noLocation","updatedAt":…,"locationAt":…,
///  "link":"taiwantransit://widget/nearby",
///  "labels":{"title":"附近最快","updated":"更新 {time}","location":"位置 {time}", …},
///  "rows":[{"line":"307","head":"往 板橋","sub":"公車 · 臺北車站 · 步行約 3 分",
///           "at":…,"leaveBy":…,"live":true}]}
/// ```
///
/// `leaveBy` 是「最晚出門時間」（到站時間減步行時間）：原生端在這之後就不再顯示該班。
abstract final class NearbyFastestWidgetPayload {
  static const version = 1;

  static String build({
    required NearbyDepartures result,
    required LastLocation location,
    required AppLocalizations l10n,
    required String languageCode,
    required DateTime now,
  }) {
    return jsonEncode({
      'v': version,
      'state': result.items.isEmpty ? 'empty' : 'ok',
      'updatedAt': now.millisecondsSinceEpoch,
      'locationAt': location.at.millisecondsSinceEpoch,
      'link': const NearbyLink().toUri().toString(),
      'labels': _labels(l10n),
      // 部分交通工具取得失敗時的提示（已翻譯）；全部成功時為空字串。
      'notice': result.failedModes.isEmpty
          ? ''
          : l10n.nearbyFastestPartial(
              result.failedModes.map((m) => modeLabel(l10n, m)).join('、')),
      'rows': [
        for (final item in result.items)
          _row(item, l10n: l10n, languageCode: languageCode),
      ],
    });
  }

  /// 還沒有任何 App 取得的位置。
  static String noLocation({required AppLocalizations l10n}) => jsonEncode({
        'v': version,
        'state': 'noLocation',
        'link': const NearbyLink().toUri().toString(),
        'labels': _labels(l10n),
        'rows': const [],
      });

  /// 取得失敗：保留上次的班次（原生端會隱藏已來不及的班次），標示「暫時無法更新」。
  static String markFailed({
    required String? previous,
    required AppLocalizations l10n,
  }) {
    Map<String, dynamic>? old;
    if (previous != null && previous.isNotEmpty) {
      try {
        final decoded = jsonDecode(previous);
        if (decoded is Map<String, dynamic> && decoded['v'] == version) {
          old = decoded;
        }
      } on FormatException {
        old = null;
      }
    }
    return jsonEncode({
      'v': version,
      'state': 'error',
      'updatedAt': old?['updatedAt'],
      'locationAt': old?['locationAt'],
      'link': const NearbyLink().toUri().toString(),
      'labels': _labels(l10n),
      'rows': old?['rows'] is List ? old!['rows'] : const [],
    });
  }

  /// 排程重繪：每班的「最晚出門時間」（之後該班就搭不上了），最多 [max] 個。
  static List<DateTime> redrawTimes(NearbyDepartures result,
      {required DateTime now, int max = 6}) {
    final times = <int>{
      for (final item in result.items)
        if (_leaveBy(item).isAfter(now)) _leaveBy(item).millisecondsSinceEpoch,
    }.toList()
      ..sort();
    return [
      for (final t in times.take(max)) DateTime.fromMillisecondsSinceEpoch(t),
    ];
  }

  static DateTime _leaveBy(CatchableDeparture item) =>
      item.departure.departAt.subtract(item.walk);

  static Map<String, dynamic> _row(
    CatchableDeparture item, {
    required AppLocalizations l10n,
    required String languageCode,
  }) {
    final d = item.departure;
    final head = d.headsign(languageCode);
    final walkMinutes = (item.walk.inSeconds / 60).ceil();
    return {
      'line': d.lineName(languageCode),
      'head': head.isEmpty ? '' : l10n.nearbyFastestToward(head),
      'sub': '${modeLabel(l10n, d.mode)} · ${d.stationName(languageCode)} · '
          '${l10n.nearbyFastestWalk(walkMinutes)}',
      'at': d.departAt.millisecondsSinceEpoch,
      'leaveBy': _leaveBy(item).millisecondsSinceEpoch,
      'live': d.isLive,
    };
  }

  static Map<String, String> _labels(AppLocalizations l10n) => {
        'title': l10n.homeWidgetNearbyTitle,
        'updated':
            l10n.homeWidgetUpdated(FavoriteStopsWidgetPayload.timePlaceholder),
        'location': l10n.homeWidgetNearbyLocation(
            FavoriteStopsWidgetPayload.timePlaceholder),
        'empty': l10n.homeWidgetNearbyEmpty,
        'noLocation': l10n.homeWidgetNearbyNoLocation,
        'stale': l10n.homeWidgetStale,
        'failed': l10n.homeWidgetFailed,
        'approx': l10n.homeWidgetApprox,
      };
}

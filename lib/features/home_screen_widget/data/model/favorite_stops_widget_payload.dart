import 'dart:convert';

import 'package:com.rsmn574.app/l10n/app_localizations.dart';

import '../services/favorite_stop_departure_service.dart';

/// 「收藏站牌」桌面小工具與 Android 原生端之間的資料格式（JSON 字串，存於小工具儲存區）。
///
/// 原生端只負責排版：文字已依 App 語言翻譯好放在 `labels`；時間以 epoch 毫秒傳遞，
/// 由原生端格式化成 HH:mm 並隱藏已過站的班次。
///
/// ```json
/// {"v":1,"state":"ok|empty|error","updatedAt":1764547200000,
///  "labels":{"title":"收藏站牌","updated":"更新 {time}", ...},
///  "stops":[{"name":"臺北車站","failed":false,"link":"taiwantransit://widget/bus-stop?…",
///            "rows":[{"line":"307","head":"往 板橋","at":1764547500000,"live":true}]}]}
/// ```
abstract final class FavoriteStopsWidgetPayload {
  static const version = 1;

  /// `labels.updated` 內由原生端替換成更新時間的佔位字串。
  static const timePlaceholder = '{time}';

  /// 取得成功（[stops] 為空代表沒有收藏站牌）。
  static String build({
    required List<FavoriteStopDepartures> stops,
    required AppLocalizations l10n,
    required String languageCode,
    required DateTime now,
  }) {
    return jsonEncode({
      'v': version,
      'state': stops.isEmpty ? 'empty' : 'ok',
      'updatedAt': now.millisecondsSinceEpoch,
      'labels': _labels(l10n, now),
      'stops': [
        for (final stop in stops)
          {
            'name': stop.name(languageCode),
            'failed': stop.failed,
            // 點這一站開啟 App 內對應畫面（公車站牌到站詳情、捷運、臺鐵；見 WidgetLaunchLink）。
            'link': stop.link.toUri().toString(),
            'rows': [
              for (final d in stop.departures)
                {
                  'line': d.lineName(languageCode),
                  'head': d.headsign(languageCode).isEmpty
                      ? ''
                      : l10n.nearbyFastestToward(d.headsign(languageCode)),
                  'at': d.departAt.millisecondsSinceEpoch,
                  'live': d.isLive,
                },
            ],
          },
      ],
    });
  }

  /// 取得失敗：保留上次成功的站牌與時間（原生端會隱藏已過站的班次），並標示「暫時無法更新」。
  /// 沒有上次資料時只顯示錯誤提示。
  static String markFailed({
    required String? previous,
    required AppLocalizations l10n,
    required DateTime now,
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
    final updatedAt = old?['updatedAt'] is int
        ? DateTime.fromMillisecondsSinceEpoch(old!['updatedAt'] as int)
        : null;
    return jsonEncode({
      'v': version,
      'state': 'error',
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
      'labels': _labels(l10n, updatedAt),
      'stops': old?['stops'] is List ? old!['stops'] : const [],
    });
  }

  /// 需要排程重繪的時間點：每班車到站時（讓原生端隱藏已過站的班次），最多 [max] 個。
  static List<DateTime> redrawTimes(
    List<FavoriteStopDepartures> stops, {
    required DateTime now,
    int max = 6,
  }) {
    final times = <int>{
      for (final s in stops)
        for (final d in s.departures)
          if (d.departAt.isAfter(now)) d.departAt.millisecondsSinceEpoch,
    }.toList()
      ..sort();
    return [
      for (final t in times.take(max)) DateTime.fromMillisecondsSinceEpoch(t),
    ];
  }

  static Map<String, String> _labels(
          AppLocalizations l10n, DateTime? updatedAt) =>
      {
        'title': l10n.homeWidgetTitle,
        // 範本（例如「更新 {time}」）：原生端以 `updatedAt` 依手機的 12／24 小時制填入，
        // 與班次時間格式一致。
        'updated':
            updatedAt == null ? '' : l10n.homeWidgetUpdated(timePlaceholder),
        'empty': l10n.homeWidgetEmpty,
        'stale': l10n.homeWidgetStale,
        'failed': l10n.homeWidgetFailed,
        'noDeparture': l10n.homeWidgetNoDeparture,
        'stopFailed': l10n.homeWidgetStopFailed,
        // 非即時（時刻表）班次的時間前綴，例如「約 上午6:04」。
        'approx': l10n.homeWidgetApprox,
      };
}

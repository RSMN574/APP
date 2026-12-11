import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'l10n.dart';

/// 台灣時間（UTC+8，無日光節約）。
///
/// 交通資料一律以台灣時間顯示，與裝置時區、介面語言無關：
/// 旅客手機若仍是母國時區，`toLocal()` 會把 08:30 的班次顯示成別的時間。
class TaiwanTime {
  const TaiwanTime._();

  static const Duration offset = Duration(hours: 8);

  /// 把任一時間點轉成「台灣牆上時間」（回傳值的年月日時分即台灣時間）。
  static DateTime from(DateTime instant) => instant.toUtc().add(offset);

  /// 現在的台灣時間。
  static DateTime now() => from(DateTime.now());

  /// 解析 API 的 ISO 8601 時間（例如 TDX `2026-11-20T08:30:00+08:00`）。
  /// 沒有時區資訊的字串視為台灣時間，原樣保留。
  static DateTime? parseApi(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final value = raw.trim();
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return null;
    final hasZone =
        value.endsWith('Z') || RegExp(r'[+-]\d{2}:?\d{2}$').hasMatch(value);
    return hasZone ? from(parsed) : parsed;
  }
}

/// 交通相關的日期、時間、距離、時長格式。所有頁面共用，避免各頁自寫格式。
class TransitFormat {
  const TransitFormat._();

  /// 時刻：24 小時制 `08:05`（交通班表慣例，中英文相同）。
  static String time(DateTime t) => DateFormat('HH:mm').format(t);

  /// 日期：中文 `2026/11/20（週五）`、英文 `Fri, Nov 20, 2026`。
  static String date(BuildContext context, DateTime d) {
    final locale = context.intlLocale;
    if (context.isEnglishUi) {
      return DateFormat('EEE, MMM d, y', locale).format(d);
    }
    return '${DateFormat('y/MM/dd', locale).format(d)}'
        '（${DateFormat('EEE', locale).format(d)}）';
  }

  /// 簡短日期：`11/20`（中）/ `Nov 20`（英）。
  static String shortDate(BuildContext context, DateTime d) =>
      context.isEnglishUi
          ? DateFormat('MMM d', context.intlLocale).format(d)
          : DateFormat('MM/dd').format(d);

  /// 日期 + 時刻。
  static String dateTime(BuildContext context, DateTime d) =>
      '${shortDate(context, d)} ${time(d)}';

  /// 距離：< 1 km 用公尺，其餘 1 位小數公里。單位符號 m / km 中英文通用。
  static String distance(BuildContext context, num meters) {
    final nf = NumberFormat.decimalPattern(context.intlLocale);
    if (meters < 1000) return '${nf.format(meters.round())} m';
    final km =
        NumberFormat('#,##0.0', context.intlLocale).format(meters / 1000);
    return '$km km';
  }

  /// 時長：`1 小時 5 分` / `1 hr 5 min`。
  static String duration(BuildContext context, Duration d) =>
      minutes(context.l10n, d.inMinutes);

  /// 分鐘數顯示：未滿 60 分用 [short]（預設 `unitMinutes`，各頁可傳自己的
  /// 「N 分」「N 分鐘」字串），滿 60 分進位成 `1 小時 5 分` / `1 hr 5 min`。
  ///
  /// 不依賴 BuildContext，service 層（例如 `BusStopTimeFormatter`）也能用。
  static String minutes(
    AppLocalizations l10n,
    int totalMinutes, [
    String Function(int minutes)? short,
  ]) {
    final total = totalMinutes < 0 ? 0 : totalMinutes;
    if (total < 60) return (short ?? l10n.unitMinutes)(total);
    final h = total ~/ 60;
    final m = total % 60;
    return m == 0 ? l10n.unitHours(h) : l10n.unitHoursMinutes(h, m);
  }
}

import 'dart:convert';

import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/core/transit/arrival_status.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';

export 'package:com.rsmn574.app/core/transit/arrival_status.dart';

/// 站牌到站時間的顯示結果（純資料，不依賴 BuildContext）。
class StopArrival {
  final String displayTime; // 「即將進站」、「3 分鐘」、時間字串
  /// 到站狀態（取代舊的字串 colorKey，不再依賴本地化文案判斷）。
  final ArrivalStatus status;
  final String plateNumb;
  final String estimatesJson;
  final String stopPosition;
  final String stopId;

  /// 是否為「有即時資料可自動更新」的狀態（由 formatter 判斷）。
  final bool hasLiveData;

  /// 距離到站／發車的分鐘數（排序用；「即將進站」為 0，固定時刻或無資料為 null）。
  /// 排序不可再解析 [displayTime]：滿 60 分會顯示成「1 小時 5 分」，英文也不含「分鐘」。
  final int? etaMinutes;

  const StopArrival({
    required this.displayTime,
    required this.status,
    required this.plateNumb,
    required this.estimatesJson,
    required this.stopPosition,
    required this.stopId,
    required this.hasLiveData,
    this.etaMinutes,
  });
}

class BusStopTimeFormatter {
  const BusStopTimeFormatter._();

  static StopArrival format({
    required Map<String, dynamic>? stopTime,
    required AppLocalizations l10n,
    required DateTime now,
  }) {
    if (stopTime == null) {
      return StopArrival(
        displayTime: l10n.text_339,
        status: ArrivalStatus.ended,
        plateNumb: '',
        estimatesJson: '',
        stopPosition: '',
        stopId: '',
        hasLiveData: false,
      );
    }

    // ✅ P3：統一從 `Estimates` 收集車牌（原本只在 bus_stop_info_service 有）。
    final plateList = _collectPlateNumbers(stopTime);
    final plate = plateList.isNotEmpty
        ? plateList.first
        : (stopTime['PlateNumb'] ?? '').toString();

    final estimates = (stopTime['Estimates'] ?? '').toString();
    final stopId = (stopTime['StopID'] ?? '').toString();
    final stopPosition = stopTime['StopPosition']?.toString() ?? '';

    // 1) EstimateTime（秒）
    final estimateRaw = stopTime['EstimateTime'];
    if (estimateRaw is num) {
      final minutes = (estimateRaw / 60).floor();
      if (estimateRaw == 0 || minutes < 1) {
        return StopArrival(
          displayTime: l10n.text_316,
          etaMinutes: 0,
          status: ArrivalStatus.arriving,
          plateNumb: plate,
          estimatesJson: estimates,
          stopPosition: stopPosition,
          stopId: stopId,
          hasLiveData: true,
        );
      }
      if (minutes < 3) {
        return StopArrival(
          displayTime: _minutesText(l10n, minutes),
          etaMinutes: minutes,
          status: ArrivalStatus.approaching,
          plateNumb: plate,
          estimatesJson: estimates,
          stopPosition: stopPosition,
          stopId: stopId,
          hasLiveData: true,
        );
      }
      return StopArrival(
        displayTime: _minutesText(l10n, minutes),
        etaMinutes: minutes,
        status: ArrivalStatus.minutes,
        plateNumb: '',
        estimatesJson: estimates,
        stopPosition: stopPosition,
        stopId: stopId,
        hasLiveData: true,
      );
    }

    // 2) NextBusTime（下次發車時間）
    final nextRaw = stopTime['NextBusTime'];
    if (nextRaw is String && nextRaw.isNotEmpty) {
      final parsed = DateTime.tryParse(nextRaw)?.toLocal();
      if (parsed != null) {
        final totalMinutes = parsed.difference(now).inMinutes;
        if (totalMinutes < 0) {
          return StopArrival(
            displayTime: totalMinutes > -5 ? l10n.text_340 : l10n.text_317,
            status: ArrivalStatus.ended,
            plateNumb: '',
            estimatesJson: estimates,
            stopPosition: stopPosition,
            stopId: stopId,
            hasLiveData: false,
          );
        }
        if (totalMinutes < 60) {
          if (totalMinutes < 1) {
            return StopArrival(
              displayTime: l10n.text_316,
              etaMinutes: 0,
              status: ArrivalStatus.arriving,
              plateNumb: plate,
              estimatesJson: estimates,
              stopPosition: stopPosition,
              stopId: stopId,
              hasLiveData: true,
            );
          }
          if (totalMinutes < 3) {
            return StopArrival(
              displayTime: _minutesText(l10n, totalMinutes),
              etaMinutes: totalMinutes,
              status: ArrivalStatus.approaching,
              plateNumb: plate,
              estimatesJson: estimates,
              stopPosition: stopPosition,
              stopId: stopId,
              hasLiveData: true,
            );
          }
          return StopArrival(
            displayTime: _minutesText(l10n, totalMinutes),
            etaMinutes: totalMinutes,
            status: ArrivalStatus.minutes,
            plateNumb: '',
            estimatesJson: estimates,
            stopPosition: stopPosition,
            stopId: stopId,
            hasLiveData: true,
          );
        }
        // 滿 60 分改顯示發車時刻（與原本一致），排序仍可用分鐘數。
        final hh = parsed.hour.toString().padLeft(2, '0');
        final mm = parsed.minute.toString().padLeft(2, '0');
        return StopArrival(
          displayTime: '$hh:$mm',
          etaMinutes: totalMinutes,
          // 尚未發車：NextBusTime 為即時 API 的預計發車時間，不是固定班表。
          status: ArrivalStatus.notDeparted,
          plateNumb: '',
          estimatesJson: estimates,
          stopPosition: stopPosition,
          stopId: stopId,
          hasLiveData: true,
        );
      }
    }

    // 3) 無資料
    return StopArrival(
      displayTime: l10n.text_317,
      status: ArrivalStatus.ended,
      plateNumb: '',
      estimatesJson: estimates,
      stopPosition: stopPosition,
      stopId: stopId,
      hasLiveData: false,
    );
  }

  /// 分鐘數 → 「3 分鐘」；滿 60 分進位成「1 小時 5 分」。
  static String _minutesText(AppLocalizations l10n, int minutes) =>
      TransitFormat.minutes(
          l10n, minutes, (m) => l10n.nearStopMinutes(m.toString()));

  /// 從 `stopTime['Estimates']` 收集車牌清單。
  ///
  /// 支援：
  /// - `List<Map>` 形式（原始 API）
  /// - JSON 字串形式（DB 還原）
  /// - 空字串或缺失時回傳空清單
  static List<String> _collectPlateNumbers(Map<String, dynamic> stopTime) {
    final raw = stopTime['Estimates'];
    dynamic decoded = raw;

    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty || trimmed == 'null') return const [];
      try {
        decoded = json.decode(trimmed);
      } catch (_) {
        return const [];
      }
    }

    if (decoded is! List) return const [];

    // 只保留「當前進站」的車牌：EstimateTime 最小者（無時間資訊者排最後）。
    String? bestPlate;
    num? bestSec;
    for (final e in decoded) {
      if (e is! Map || e['PlateNumb'] == null) continue;
      final plate = e['PlateNumb'].toString().trim();
      if (plate.isEmpty || plate == '-1') continue;
      final sec = num.tryParse(e['EstimateTime']?.toString() ?? '');
      if (bestPlate == null ||
          (sec != null && (bestSec == null || sec < bestSec))) {
        bestPlate = plate;
        bestSec = sec;
      }
    }
    return bestPlate == null ? const [] : [bestPlate];
  }
}

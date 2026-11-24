import '../../../../core/error/app_exception.dart';
import 'dart:async';

import '../../../../core/network/request_cache.dart';
import '../services/metro_schedule_calculator.dart';
import '../services/metro_tdx_service.dart';
import '../model/metro_board_models.dart';

/// 車站看板資料（即時到站、預定時刻、首末班、出入口、班距）。
abstract interface class MetroStationBoardRepository {
  /// [lineIds] 為此站碼所屬路線（班距只取這些路線）。
  /// 部分來源失敗時仍回傳可用部分（記錄在 [MetroStationBoard.partialErrors]）；
  /// 全部失敗才丟出例外。
  ///
  /// [arrivalsOnly] 為 true 時只取到站相關資料（即時看板、站別時刻表、班距），不取首末班與出入口；
  /// 供附近站點等摘要畫面使用，減少請求數。班距每個系統只請求一次（長 TTL）。
  Future<MetroStationBoard> load({
    required String system,
    required String stationId,
    Set<String> lineIds = const {},
    bool forceLive = false,
    bool arrivalsOnly = false,
  });
}

class TdxMetroStationBoardRepository implements MetroStationBoardRepository {
  TdxMetroStationBoardRepository({
    MetroTdxService? service,
    MetroScheduleCalculator calculator = const MetroScheduleCalculator(),
    DateTime Function()? clock,
  })  : _service = service ?? MetroTdxService(),
        _calc = calculator,
        _clock = clock ?? DateTime.now;

  final MetroTdxService _service;
  final MetroScheduleCalculator _calc;
  final DateTime Function() _clock;

  /// 即時看板：短 TTL，同時開啟的畫面共用請求。
  final RequestCache _live = RequestCache(ttl: const Duration(seconds: 20));

  /// 時刻表、首末班、出入口、班距：一天內幾乎不變，長 TTL。
  final RequestCache _static = RequestCache(ttl: const Duration(hours: 6), maxEntries: 200);

  @override
  Future<MetroStationBoard> load({
    required String system,
    required String stationId,
    Set<String> lineIds = const {},
    bool forceLive = false,
    bool arrivalsOnly = false,
  }) async {
    final liveSupported = MetroTdxCapabilities.liveBoard.contains(system);
    final timetableSupported = MetroTdxCapabilities.stationTimeTable.contains(system);
    final errors = <String>[];
    var attempted = 0;
    var failed = 0;

    Future<List<T>> guarded<T>(bool supported, String name, Future<List<T>> Function() run) async {
      if (!supported) return <T>[];
      attempted++;
      try {
        return await run();
      } catch (e) {
        failed++;
        errors.add('$name: $e');
        return <T>[];
      }
    }

    final key = '$system/$stationId';
    final results = await Future.wait<List<Object>>([
      guarded(liveSupported, 'LiveBoard',
          () => _live.get('live/$key', () => _service.liveBoard(system, stationId), force: forceLive)),
      guarded(timetableSupported, 'StationTimeTable',
          () => _static.get('tt/$key', () => _service.stationTimetable(system, stationId))),
      guarded(!arrivalsOnly && MetroTdxCapabilities.firstLastTimetable.contains(system), 'FirstLastTimetable',
          () => _static.get('fl/$key', () => _service.firstLast(system, stationId))),
      guarded(!arrivalsOnly && MetroTdxCapabilities.stationExit.contains(system), 'StationExit',
          () => _static.get('exit/$key', () => _service.exits(system, stationId))),
      guarded(MetroTdxCapabilities.frequency.contains(system), 'Frequency',
          () => _static.get('freq/$system', () => _service.frequency(system))),
    ]);
    if (attempted > 0 && failed == attempted) {
      throw MetroBoardUnavailable(errors);
    }

    final now = _clock();
    final live = results[0].cast<MetroLiveArrival>();
    final scheduled = _calc.upcoming(results[1].cast<MetroStationTimetable>(), now);
    final source = live.isNotEmpty
        ? MetroArrivalSource.live
        : (scheduled.isNotEmpty ? MetroArrivalSource.scheduled : MetroArrivalSource.none);
    return MetroStationBoard(
      system: system,
      stationId: stationId,
      source: source,
      fetchedAt: now,
      live: live,
      scheduled: scheduled,
      firstLast: _calc.firstLastToday(results[2].cast<MetroFirstLast>(), now),
      exits: results[3].cast<MetroExit>(),
      headway: _calc.currentHeadway(results[4].cast<MetroFrequency>(), lineIds, now),
      liveSupported: liveSupported,
      timetableSupported: timetableSupported,
      partialErrors: errors,
    );
  }
}

class MetroBoardUnavailable implements CodedException {
  const MetroBoardUnavailable(this.errors);
  final List<String> errors;

  /// 所有來源都失敗：視為服務端暫時無法提供。
  @override
  ErrorCode get errorCode => ErrorCode.server;
  @override
  String toString() => 'MetroBoardUnavailable(${errors.join('; ')})';
}

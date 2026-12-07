import 'dart:async';

import 'package:com.rsmn574.app/core/cache/api_cache.dart';
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/localization/background_l10n.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';

import '../../../metro/data/repositories/metro_data_repository.dart';
import '../../../metro/data/repositories/metro_station_board_repository.dart';
import '../../../nearby_stations/data/services/nearby_departure_service.dart';
import '../model/nearby_fastest_widget_payload.dart';
import 'favorite_stops_widget_sync.dart'
    show HomeWidgetGateway, PluginHomeWidgetGateway;
import 'last_location_store.dart';

/// 「附近最快」小工具的資料同步：讀取 App 最後位置 → 附近各交通工具下一班 →
/// 依「最快能搭上」排序 → 寫入 → 重繪 → 排程在每班「最晚出門時間」重繪。
class NearbyFastestWidgetSync {
  NearbyFastestWidgetSync({
    NearbyDepartureService Function()? service,
    LastLocationStore locations = const LastLocationStore(),
    HomeWidgetGateway gateway = const PluginHomeWidgetGateway(),
    Future<(AppLocalizations, String)> Function()? l10nLoader,
    DateTime Function()? clock,
  })  : _service = service ?? _defaultService,
        _locations = locations,
        _gateway = gateway,
        _l10nLoader = l10nLoader ?? _backgroundL10n,
        _clock = clock ?? DateTime.now;

  /// 與 `android/.../NearbyFastestWidgetProvider.kt` 的類別名稱一致。
  static const providerClass = 'com.rsmn574.app.NearbyFastestWidgetProvider';

  /// 與原生端讀取的 key 一致。
  static const payloadKey = 'nearby_fastest_payload';

  /// 小工具上「更新」按鈕的 URI 路徑（背景入口依此分派）。
  static const refreshPath = '/nearby-fastest/refresh';

  final NearbyDepartureService Function() _service;
  final LastLocationStore _locations;
  final HomeWidgetGateway _gateway;
  final Future<(AppLocalizations, String)> Function() _l10nLoader;
  final DateTime Function() _clock;

  Future<void>? _inFlight;

  /// 背景 isolate 沒有 App 的 Provider：自行建立捷運資料層（同樣有檔案快取）。
  static NearbyDepartureService _defaultService() => NearbyDepartureService(
        DefaultNearbyDepartureSources(
          metroData: MetroDataRepository(cache: FileApiCache()),
          metroBoards: TdxMetroStationBoardRepository(),
        ),
      );

  static Future<(AppLocalizations, String)> _backgroundL10n() async {
    final l10n = await loadBackgroundL10n();
    return (l10n, l10n.localeName.split('_').first);
  }

  Future<void> syncIfInstalled() async {
    try {
      if (!await _gateway.hasInstalled(providerClass)) return;
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'home_widget', reason: 'nearby_installed_check'));
      return;
    }
    await refresh();
  }

  Future<void> refresh() =>
      _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<void> _refresh() async {
    final (l10n, languageCode) = await _l10nLoader();
    final now = _clock();
    String payload;
    var redraws = const <DateTime>[];
    final location = await _locations.load();
    if (location == null) {
      payload = NearbyFastestWidgetPayload.noLocation(l10n: l10n);
    } else {
      try {
        final result = await _service().load(
          latitude: location.latitude,
          longitude: location.longitude,
          now: now,
        );
        payload = NearbyFastestWidgetPayload.build(
          result: result,
          location: location,
          l10n: l10n,
          languageCode: languageCode,
          now: now,
        );
        redraws = NearbyFastestWidgetPayload.redrawTimes(result, now: now);
      } on Exception catch (e, st) {
        unawaited(AppErrorHandler.recordNonFatal(e, st,
            feature: 'home_widget', reason: 'nearby_refresh'));
        String? previous;
        try {
          previous = await _gateway.read(payloadKey);
        } on Exception {
          previous = null;
        }
        payload = NearbyFastestWidgetPayload.markFailed(
            previous: previous, l10n: l10n);
      }
    }
    try {
      await _gateway.save(payloadKey, payload);
      await _gateway.redraw(providerClass);
      await _gateway.scheduleRedraws(providerClass, redraws);
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'home_widget', reason: 'nearby_save'));
    }
  }
}

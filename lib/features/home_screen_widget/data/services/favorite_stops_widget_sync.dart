import 'dart:async';

import 'package:home_widget/home_widget.dart';

import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/localization/background_l10n.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';

import '../model/favorite_stops_widget_payload.dart';
import 'favorite_stop_departure_service.dart';

/// 對 `home_widget` 外掛的最小包裝（測試可替換）。
abstract interface class HomeWidgetGateway {
  Future<bool> hasInstalled(String providerClass);
  Future<String?> read(String key);
  Future<void> save(String key, String value);
  Future<void> redraw(String providerClass);
  Future<void> scheduleRedraws(String providerClass, List<DateTime> times);
}

class PluginHomeWidgetGateway implements HomeWidgetGateway {
  const PluginHomeWidgetGateway();

  @override
  Future<bool> hasInstalled(String providerClass) async {
    final widgets = await HomeWidget.getInstalledWidgets();
    return widgets.any((w) =>
        w.androidClassName == providerClass ||
        (w.androidClassName?.endsWith(providerClass.split('.').last) ?? false));
  }

  @override
  Future<String?> read(String key) => HomeWidget.getWidgetData<String>(key);

  @override
  Future<void> save(String key, String value) =>
      HomeWidget.saveWidgetData<String>(key, value);

  @override
  Future<void> redraw(String providerClass) =>
      HomeWidget.updateWidget(qualifiedAndroidName: providerClass);

  @override
  Future<void> scheduleRedraws(
      String providerClass, List<DateTime> times) async {
    await HomeWidget.cancelScheduledWidgetUpdates(
        qualifiedAndroidName: providerClass);
    if (times.isEmpty) return;
    await HomeWidget.scheduleWidgetUpdates(times,
        qualifiedAndroidName: providerClass);
  }
}

/// 「收藏站牌」小工具的資料同步：取得收藏站牌下一班 → 寫入小工具儲存區 → 通知重繪
/// → 排程在每班車到站時重繪（原生端據此隱藏已過站的班次，不需聯網）。
///
/// 前景（App 開啟、回前景、收藏變動）與背景（小工具上的「更新」按鈕）共用。
class FavoriteStopsWidgetSync {
  FavoriteStopsWidgetSync({
    FavoriteStopDepartureService? service,
    HomeWidgetGateway gateway = const PluginHomeWidgetGateway(),
    Future<(AppLocalizations, String)> Function()? l10nLoader,
    DateTime Function()? clock,
  })  : _service = service ??
            const FavoriteStopDepartureService(DefaultFavoriteStopSources()),
        _gateway = gateway,
        _l10nLoader = l10nLoader ?? _backgroundL10n,
        _clock = clock ?? DateTime.now;

  /// 與 `android/.../FavoriteStopsWidgetProvider.kt` 的類別名稱一致。
  static const providerClass = 'com.rsmn574.app.FavoriteStopsWidgetProvider';

  /// 與原生端讀取的 key 一致。
  static const payloadKey = 'favorite_stops_payload';

  final FavoriteStopDepartureService _service;
  final HomeWidgetGateway _gateway;
  final Future<(AppLocalizations, String)> Function() _l10nLoader;
  final DateTime Function() _clock;

  Future<void>? _inFlight;

  static Future<(AppLocalizations, String)> _backgroundL10n() async {
    final l10n = await loadBackgroundL10n();
    return (l10n, l10n.localeName.split('_').first);
  }

  /// 桌面上有這個小工具時才更新；沒有時不發出任何網路請求。
  Future<void> syncIfInstalled() async {
    try {
      if (!await _gateway.hasInstalled(providerClass)) return;
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'home_widget', reason: 'installed_check'));
      return;
    }
    await refresh();
  }

  /// 重新整理；同時多次呼叫會合併成一次。
  Future<void> refresh() =>
      _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<void> _refresh() async {
    final (l10n, languageCode) = await _l10nLoader();
    final now = _clock();
    String payload;
    var redraws = const <DateTime>[];
    try {
      final stops = await _service.load(now: now);
      payload = FavoriteStopsWidgetPayload.build(
        stops: stops,
        l10n: l10n,
        languageCode: languageCode,
        now: now,
      );
      redraws = FavoriteStopsWidgetPayload.redrawTimes(stops, now: now);
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'home_widget', reason: 'refresh'));
      String? previous;
      try {
        previous = await _gateway.read(payloadKey);
      } on Exception {
        previous = null;
      }
      payload = FavoriteStopsWidgetPayload.markFailed(
        previous: previous,
        l10n: l10n,
        now: now,
      );
    }
    try {
      await _gateway.save(payloadKey, payload);
      await _gateway.redraw(providerClass);
      await _gateway.scheduleRedraws(providerClass, redraws);
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'home_widget', reason: 'save'));
    }
  }
}

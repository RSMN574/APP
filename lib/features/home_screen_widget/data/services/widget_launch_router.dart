import 'dart:async';

import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

import '../../../../core/error/app_error_handler.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../model/widget_launch_link.dart';

/// 桌面小工具被點擊時開啟對應畫面。
///
/// - 冷啟動（點小工具開啟 App）：讀 `initiallyLaunchedFromHomeWidget`；
/// - App 已在執行：監聽 `widgetClicked`。
///
/// 一律等首頁可互動（[ready]）後才導頁，避免把頁面推到啟動畫面或引導頁上。
class WidgetLaunchRouter {
  WidgetLaunchRouter({
    required Future<void> ready,
    required this.open,
    Stream<Uri?>? clicks,
    Future<Uri?> Function()? initialLink,
  })  : _ready = ready,
        _clicks = clicks ?? HomeWidget.widgetClicked,
        _initialLink =
            initialLink ?? HomeWidget.initiallyLaunchedFromHomeWidget;

  final Future<void> _ready;
  final Stream<Uri?> _clicks;
  final Future<Uri?> Function() _initialLink;

  /// 依連結開啟畫面（由 App 提供，測試可替換）。
  final void Function(WidgetLaunchLink link) open;

  StreamSubscription<Uri?>? _subscription;

  Future<void> start() async {
    _subscription ??= _clicks.listen(
      (uri) => unawaited(_handle(uri)),
      onError: (Object e, StackTrace st) {
        if (e is Exception) {
          unawaited(AppErrorHandler.recordNonFatal(e, st,
              feature: 'home_widget', reason: 'clicked'));
        }
      },
    );
    try {
      await _handle(await _initialLink());
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'home_widget', reason: 'initial_link'));
    }
  }

  Future<void> _handle(Uri? uri) async {
    final link = WidgetLaunchLink.parse(uri);
    if (link == null) return;
    await _ready;
    open(link);
  }

  void dispose() {
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  /// App 預設的導頁方式。
  static void Function(WidgetLaunchLink) defaultOpener({
    required Widget Function(BusStopLink link) busStopPage,
    required Widget Function(TraStationLink link) traStationPage,
    required Widget Function(HsrStationLink link) hsrStationPage,
    required String metroRoute,
  }) {
    return (link) {
      final navigator = appNavigatorKey.currentState;
      void push(Widget Function() page) =>
          navigator?.push(MaterialPageRoute(builder: (_) => page()));
      switch (link) {
        case BusStopLink():
          push(() => busStopPage(link));
        case MetroStationLink():
          navigator?.pushNamed(metroRoute);
        case TraStationLink():
          push(() => traStationPage(link));
        case HsrStationLink():
          push(() => hsrStationPage(link));
        case NearbyLink():
          navigator?.popUntil((route) => route.isFirst);
          appHomeTabRequest.value = AppHomeTab.nearby;
      }
    };
  }
}

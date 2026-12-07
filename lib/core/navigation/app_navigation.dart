import 'package:flutter/widgets.dart';

/// App 根 Navigator（`MaterialApp.navigatorKey`）。
///
/// 只給「沒有 BuildContext 的入口」使用（例如桌面小工具點擊）；頁面內一律用 `Navigator.of(context)`。
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// 首頁下方分頁。
enum AppHomeTab { home, commute, nearby, profile }

/// 要求首頁切換分頁（首頁殼 `TaiwanPass` 監聽並切換後清為 null）。
final ValueNotifier<AppHomeTab?> appHomeTabRequest =
    ValueNotifier<AppHomeTab?>(null);

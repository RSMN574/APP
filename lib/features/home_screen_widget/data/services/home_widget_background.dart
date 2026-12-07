import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/widgets.dart';

import 'package:com.rsmn574.app/core/error/app_error_handler.dart';

import 'favorite_stops_widget_sync.dart';
import 'nearby_fastest_widget_sync.dart';

/// 桌面小工具「更新」按鈕的背景入口（在獨立 isolate 執行，必須是頂層函式）。
///
/// home_widget 一個 App 只能註冊一個背景回呼：依按鈕的 URI 分派給對應的小工具。
@pragma('vm:entry-point')
Future<void> homeWidgetBackgroundCallback(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  try {
    if (uri?.path == NearbyFastestWidgetSync.refreshPath) {
      await NearbyFastestWidgetSync().refresh();
    } else {
      await FavoriteStopsWidgetSync().refresh();
    }
  } catch (e, st) {
    // home_widget 的背景通道會把回呼的錯誤靜默吞掉（原生端不記錄）：
    // 這裡只負責留下紀錄，然後照樣往上拋，不改變錯誤處理語意。
    debugPrint('[HomeWidget] background refresh failed: '
        '${AppErrorHandler.sanitize('$e')}');
    debugPrint('$st');
    rethrow;
  }
}

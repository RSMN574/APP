import 'package:flutter/services.dart';

/// 重新啟動 App 程序，讓已下載的熱更新修補生效。
///
/// Shorebird 修補只在新程序啟動時載入；`SystemNavigator.pop()` 在 Android 上
/// 只結束 Activity、程序可能仍存活，因此由原生端重新開啟主畫面並結束程序
/// （見 `MainActivity.kt` 的 `app_restart` 通道）。
class AppRestarter {
  const AppRestarter({MethodChannel? channel})
      : _channel = channel ?? _defaultChannel;

  static const _defaultChannel = MethodChannel('com.rsmn574.app/app_restart');

  final MethodChannel _channel;

  /// 成功時程序會結束，不會返回；平台不支援或失敗時拋出 [PlatformException]／[MissingPluginException]。
  Future<void> restart() => _channel.invokeMethod<void>('restart');
}

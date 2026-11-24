import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/l10n.dart';

/// 以外部 App 開啟連結；失敗（回傳 false 或平台丟出例外）時顯示提示，不讓例外未處理。
///
/// 先前各頁直接呼叫 `launchUrl`，只處理回傳 false；Android 上 url_launcher 也可能丟
/// `PlatformException`，會變成未處理的非同步例外而沒有任何回饋。
Future<bool> openExternalLink(BuildContext context, Uri uri, {String? failedMessage}) async {
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception catch (e) {
    debugPrint('openExternalLink failed: $e');
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(failedMessage ?? context.l10n.commonOpenLinkFailed)),
    );
  }
  return opened;
}

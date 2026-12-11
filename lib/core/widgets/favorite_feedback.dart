import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// `favorite_feature.addFavoriteRoute／addFavoriteStop` 的回傳碼 → 統一提示列。
///
/// 公車路線、公車站牌、附近站牌的「加入收藏」原本用 QuickAlert 全螢幕動畫彈窗
/// （每次都要再按一次確定），車站收藏（`FavoriteStationButton`）則是提示列；
/// 統一成提示列：成功 success、已收藏 info、失敗 danger。
///
/// - `100`：成功 → [saved]
/// - `-1`：已在收藏中 → [already]
/// - 其他（`200`）：失敗 → [failed]
void showFavoriteResultSnackBar(
  BuildContext context, {
  required int result,
  required String saved,
  required String already,
  required String failed,
}) {
  final (String message, AppTone tone) = switch (result) {
    100 => (saved, AppTone.success),
    -1 => (already, AppTone.info),
    _ => (failed, AppTone.danger),
  };
  showAppSnackBar(context, message: message, tone: tone);
}

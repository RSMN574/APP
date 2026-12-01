import 'package:flutter/material.dart';

import 'app_colors.dart';

/// 語意色調：所有「狀態型」元件（Banner、Badge、MetricTile、CapacityBar、
/// Snackbar）共用同一組色調，避免各自挑色。
///
/// 顏色永遠是最後才推導出的裝飾：每個色調同時帶有 [icon]，元件也必須顯示文字，
/// 灰階下仍能分辨狀態（docs/design/design_system.md §7）。
enum AppTone { neutral, info, success, warning, danger }

/// 一個色調在目前主題下的實際顏色。
@immutable
class AppToneColors {
  const AppToneColors({
    required this.container,
    required this.foreground,
    required this.accent,
  });

  /// 淡色底（Banner、Badge 背景）。
  final Color container;

  /// 放在 [container] 上的文字／圖示色（≥ 4.5:1）。
  final Color foreground;

  /// 實心色：進度條、圓點、粗邊框（不放小字）。
  final Color accent;
}

extension AppToneX on AppTone {
  AppToneColors resolve(BuildContext context) => resolveWith(context.appColors);

  /// 不需要 BuildContext 的版本（CustomPainter、測試）。
  AppToneColors resolveWith(AppColors c) => switch (this) {
        AppTone.neutral => AppToneColors(
            container: c.mutedBackground,
            foreground: c.textSecondary,
            accent: c.textHint,
          ),
        AppTone.info => AppToneColors(
            container: c.infoContainer,
            foreground: c.primaryText,
            accent: c.info,
          ),
        AppTone.success => AppToneColors(
            container: c.successContainer,
            foreground: c.success,
            accent: c.success,
          ),
        AppTone.warning => AppToneColors(
            container: c.warningContainer,
            foreground: c.warningText,
            accent: c.warning,
          ),
        AppTone.danger => AppToneColors(
            container: c.dangerContainer,
            foreground: c.dangerText,
            accent: c.danger,
          ),
      };

  /// 每個色調的預設圖示（非顏色訊號）。
  IconData get icon => switch (this) {
        AppTone.neutral => Icons.info_outline_rounded,
        AppTone.info => Icons.info_rounded,
        AppTone.success => Icons.check_circle_rounded,
        AppTone.warning => Icons.warning_amber_rounded,
        AppTone.danger => Icons.error_rounded,
      };
}

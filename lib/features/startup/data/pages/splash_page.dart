import 'package:flutter/material.dart';

import '../../../../const/app_design_tokens.dart';
import '../../../../const/transit_brand_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// 啟動畫面：純色底＋字標＋一條「路線」動畫（車點由起站開到終站，經過的站依序點亮）。
///
/// 設計取向：像站牌／路線圖，而不是行銷海報——
/// 不用漸層、發光陰影、彈跳縮放與裝飾性的閃光點（舊版被回饋「太 AI」）。
/// 背景色與 Android 原生啟動畫面（`res/values*/colors.xml` 的 `splash_background`）
/// 相同，原生 → Flutter 轉場不會閃色。
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  /// 路線動畫長度：車點從第一站開到最後一站。
  static const Duration entranceDuration = Duration(milliseconds: 900);

  /// Splash 至少顯示的時間：動畫播完後再停留一下，避免動畫被中途切掉。
  static const Duration minimumVisible = Duration(milliseconds: 1150);

  /// 系統「減少動態效果」時不播動畫，只需短暫顯示品牌。
  static const Duration minimumVisibleReducedMotion =
      Duration(milliseconds: 300);

  /// 與原生啟動畫面同色（不跟 ColorScheme 走，避免轉場閃色）。
  static const _lightBackground =
      Color(0xFFF3F8FF); // ds-allow 原生 splash_background
  static const _darkBackground =
      Color(0xFF071A36); // ds-allow 原生 splash_background（night）

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final text = theme.colorScheme.onSurface;
    final reducedMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    // Splash 在 MaterialApp 之前也可能出現，沒有 l10n 時回退中文。
    final semantics =
        Localizations.of<AppLocalizations>(context, AppLocalizations)
                ?.splashLoadingSemantics ??
            '正在載入台灣通';

    return Scaffold(
      backgroundColor: isDark ? _darkBackground : _lightBackground,
      body: Center(
        child: Semantics(
          label: semantics,
          liveRegion: true,
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 品牌字標：中英文介面都顯示「台灣通」＋ Taiwan Pass。
              Text(
                '台灣通',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: AppTypography.displayLarge,
                  color: text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Taiwan Pass',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: reducedMotion ? 1 : 0, end: 1),
                duration: reducedMotion ? Duration.zero : entranceDuration,
                curve: AppMotion.standard,
                builder: (context, t, _) => CustomPaint(
                  size: const Size(_RouteLinePainter.width, 16),
                  painter: _RouteLinePainter(
                    progress: t,
                    color: TransitBrandColors.brandBlue,
                    track: text.withValues(alpha: 0.16),
                    hole: isDark ? _darkBackground : _lightBackground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 一條水平路線、[stops] 個站；[progress] 0→1 時車點由左開到右，經過的站填滿。
class _RouteLinePainter extends CustomPainter {
  _RouteLinePainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.hole,
  });

  static const double width = 152;
  static const int stops = 4;
  static const double _stopRadius = 5;
  static const double _vehicleRadius = 7;
  static const double _stroke = 3;

  final double progress;
  final Color color;
  final Color track;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    const left = _vehicleRadius;
    final right = size.width - _vehicleRadius;
    final x = left + (right - left) * progress;

    final line = Paint()
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(left, y), Offset(right, y), line..color = track);
    canvas.drawLine(Offset(left, y), Offset(x, y), line..color = color);

    for (var i = 0; i < stops; i++) {
      final sx = left + (right - left) * i / (stops - 1);
      final passed = sx <= x + 0.5;
      final c = Offset(sx, y);
      canvas.drawCircle(
          c, _stopRadius, Paint()..color = passed ? color : track);
      if (!passed) {
        canvas.drawCircle(c, _stopRadius - _stroke / 2, Paint()..color = hole);
      }
    }

    // 車點：實心圓＋底色描邊，壓在線上像路線圖上的目前位置。
    canvas.drawCircle(Offset(x, y), _vehicleRadius, Paint()..color = hole);
    canvas.drawCircle(Offset(x, y), _vehicleRadius - 2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RouteLinePainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.track != track ||
      old.hole != hole;
}

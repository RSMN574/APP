import 'package:flutter/material.dart';

import '../../../../const/app_design_tokens.dart';
import '../../../../const/transit_brand_colors.dart';
import '../../../../l10n/app_localizations.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  /// 進場動畫長度（縮放 900ms、淡入 700ms 取較長者）。
  static const Duration entranceDuration = Duration(milliseconds: 900);

  /// Splash 至少顯示的時間：動畫播完後再停留一下，避免動畫被中途切掉。
  /// （原本 StartupProvider 只等 450ms，動畫約一半就被首頁取代，看起來像閃一下。）
  static const Duration minimumVisible = Duration(milliseconds: 1150);

  /// 系統「減少動態效果」時不播動畫，只需短暫顯示品牌。
  static const Duration minimumVisibleReducedMotion = Duration(milliseconds: 300);

  // 啟動畫面專用的品牌背景漸層（不跟 ColorScheme 走，維持品牌第一印象）。
  static const _lightGradient = [Color(0xFFF3F8FF), Color(0xFFE7F8F5)];
  static const _darkGradient = [Color(0xFF071A36), Color(0xFF102B4C)];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.colorScheme.onSurface;
    final reducedMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark ? _darkGradient : _lightGradient,
          ),
        ),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.82, end: 1),
            duration: reducedMotion ? Duration.zero : entranceDuration,
            curve: AppMotion.standard,
            builder: (context, scale, child) => Transform.scale(
              scale: scale,
              child: child,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              builder: (context, opacity, child) => Opacity(
                opacity: opacity,
                child: child,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _BrandMark(isDark: isDark),
                  const SizedBox(height: 24),
                  // 品牌字標：中英文介面都顯示「台灣通」+ Taiwan Pass。
                  Text(
                    '台灣通',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Taiwan Pass',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: textColor.withValues(alpha: 0.68),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 34),
                  SizedBox(
                    width: 120,
                    child: LinearProgressIndicator(
                      // Splash 在 MaterialApp 之前也可能出現，沒有 l10n 時回退中文。
                      semanticsLabel: Localizations.of<AppLocalizations>(
                                  context, AppLocalizations)
                              ?.splashLoadingSemantics ??
                          '正在載入台灣通',
                      minHeight: 3,
                      borderRadius: BorderRadius.circular(3),
                      backgroundColor: textColor.withValues(alpha: 0.12),
                      valueColor: const AlwaysStoppedAnimation(
                          TransitBrandColors.brandBlue),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF123866) : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl + 12),
        boxShadow: [
          BoxShadow(
            color: TransitBrandColors.brandBlue
                .withValues(alpha: isDark ? 0.2 : 0.14),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: TransitBrandColors.brandGradient,
              ),
            ),
          ),
          const Icon(
            Icons.alt_route_rounded,
            color: TransitBrandColors.onBrand,
            size: 40,
          ),
          Positioned(
            right: 18,
            top: 18,
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: TransitBrandColors.brandSpark,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

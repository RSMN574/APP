import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../const/app_colors.dart';
import '../../const/app_design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../state/load_state.dart';

/// 全 App 統一的 Loading／Empty／Error 元件。
///
/// 使用情境：
/// | 情境 | 元件 |
/// |---|---|
/// | 頁面首次載入 | [AppPageLoading] 或 [AppSkeleton] |
/// | 局部資料更新、按鈕送出 | [AppInlineLoading] |
/// | 已有資料的重新整理／背景刷新 | [AppRefreshLoading]（不遮擋內容） |
/// | 需要阻擋操作（送出中） | [AppLoadingOverlay] |
/// | 地圖資料載入 | [AppLoadingOverlay] + `barrier: false`（地圖局部） |
/// | API 失敗 | [AppLoadingError] |
/// | 無資料 | [AppEmptyState] |
/// | 依 [LoadState] 自動切換 | [AppLoadStateView] |
///
/// 全部支援深淺色、字體縮放、TalkBack，並尊重系統「減少動態效果」。

bool _reducedMotion(BuildContext context) => MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// 基本載入動畫（原 `AppLoading`）。減少動態效果時改為靜態感較低的進度圈。
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key, this.size = 40.0, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;
    return Center(
      child: _reducedMotion(context)
          ? SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(color: effectiveColor, strokeWidth: 3),
            )
          : LoadingAnimationWidget.stretchedDots(color: effectiveColor, size: size),
    );
  }
}

/// 整頁首次載入（原 `AppLoadingView`）。[message] 同時作為螢幕閱讀器朗讀文字。
class AppPageLoading extends StatelessWidget {
  const AppPageLoading({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      liveRegion: true,
      label: message ?? AppLocalizations.of(context)?.commonLoading,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ExcludeSemantics(child: AppLoadingIndicator()),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.lg),
                ExcludeSemantics(
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: AppTypography.bodyMedium, color: colors.textSecondary),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 局部／列表項目／按鈕內的小型載入指示。
class AppInlineLoading extends StatelessWidget {
  const AppInlineLoading({super.key, this.size = 18, this.color, this.strokeWidth = 2});

  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        color: color ?? Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

/// 已有資料時的刷新提示：頁面頂端細進度條，不遮擋內容。
class AppRefreshLoading extends StatelessWidget {
  const AppRefreshLoading({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: _reducedMotion(context) ? Duration.zero : AppMotion.fast,
      child: visible
          ? Semantics(
              liveRegion: true,
              label: AppLocalizations.of(context)?.commonLoading,
              child: const LinearProgressIndicator(minHeight: 2),
            )
          : const SizedBox(height: 2),
    );
  }
}

/// 疊在內容上的載入層。[barrier] 為 true 時阻擋操作（表單送出），
/// false 時只在右上角顯示小型指示（地圖資料載入，地圖仍可操作）。
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({super.key, required this.loading, required this.child, this.barrier = true});

  final bool loading;
  final bool barrier;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(
      children: [
        child,
        if (loading && barrier)
          Positioned.fill(
            child: AbsorbPointer(
              child: ColoredBox(
                color: cs.surface.withValues(alpha: 0.6),
                child: const AppLoadingIndicator(),
              ),
            ),
          ),
        if (loading && !barrier)
          Positioned(
            top: AppSpacing.md,
            right: AppSpacing.md,
            child: Material(
              color: cs.surfaceContainerHigh,
              shape: const CircleBorder(),
              elevation: 2,
              child: const Padding(padding: EdgeInsets.all(8), child: AppInlineLoading(size: 20)),
            ),
          ),
      ],
    );
  }
}

/// 骨架畫面：列表首次載入時代替空白。減少動態效果時不閃爍。
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, this.itemCount = 6, this.itemHeight = 64});

  final int itemCount;
  final double itemHeight;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reducedMotion(context)) {
      _pulse.stop();
      _pulse.value = 0.5;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.appColors.mutedBackground;
    return Semantics(
      label: AppLocalizations.of(context)?.commonLoading,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) {
            final color = Color.lerp(base, base.withValues(alpha: 0.45), _pulse.value)!;
            return ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: widget.itemCount,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Container(
                  height: widget.itemHeight,
                  decoration: BoxDecoration(color: color, borderRadius: AppRadius.roundedLg),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 沒有資料（原 `AppEmptyView`）。
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String message;
  final String? title;
  final IconData icon;

  /// 選用的動作按鈕，例如「重新整理」。
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      icon: icon,
      iconColor: context.appColors.textHint,
      title: title,
      message: message,
      action: action,
    );
  }
}

/// 錯誤狀態（原 `AppErrorView`）；提供 [onRetry] 時顯示重試按鈕。
class AppLoadingError extends StatelessWidget {
  const AppLoadingError({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.cloud_off_rounded,
    this.onRetry,
    this.retryLabel,
  });

  final String message;
  final String? title;
  final IconData icon;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      icon: icon,
      iconColor: context.appColors.danger,
      title: title,
      message: message,
      action: onRetry == null
          ? null
          : FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(retryLabel ?? AppLocalizations.of(context)?.text_420 ?? 'Retry'),
            ),
    );
  }
}

/// 依 [LoadState] 自動選擇畫面：
/// - initial／loading（無資料）→ [loading] 或 [AppPageLoading]
/// - refreshing → 內容 + 頂端 [AppRefreshLoading]（不遮擋）
/// - empty → [AppEmptyState]；error（無舊資料）→ [AppLoadingError]
/// - error（有舊資料）→ 內容 + 錯誤提示列，舊資料不消失
class AppLoadStateView<T> extends StatelessWidget {
  const AppLoadStateView({
    super.key,
    required this.state,
    required this.builder,
    required this.emptyMessage,
    required this.errorMessage,
    this.onRetry,
    this.loading,
  });

  final LoadState<T> state;
  final Widget Function(BuildContext context, T data) builder;
  final String emptyMessage;
  final String Function(Object error) errorMessage;
  final VoidCallback? onRetry;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    final data = state.data;
    switch (state.status) {
      case ViewState.initial:
      case ViewState.loading:
        if (data == null) return loading ?? const AppPageLoading();
        return Column(children: [
          const AppRefreshLoading(visible: true),
          Expanded(child: builder(context, data)),
        ]);
      case ViewState.refreshing:
        return Column(children: [
          const AppRefreshLoading(visible: true),
          Expanded(child: builder(context, data as T)),
        ]);
      case ViewState.success:
        if (data == null) return AppEmptyState(message: emptyMessage);
        return builder(context, data);
      case ViewState.empty:
        return AppEmptyState(message: emptyMessage);
      case ViewState.error:
        final message = errorMessage(state.error!);
        if (data == null) return AppLoadingError(message: message, onRetry: onRetry);
        return Column(children: [
          _ErrorBanner(message: message, onRetry: onRetry),
          Expanded(child: builder(context, data)),
        ]);
    }
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        child: Row(children: [
          Icon(Icons.error_outline_rounded, size: 18, color: cs.onErrorContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(message, style: TextStyle(color: cs.onErrorContainer))),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context)?.text_420 ?? 'Retry'),
            ),
        ]),
      ),
    );
  }
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.icon,
    required this.iconColor,
    required this.message,
    this.title,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String? title;
  final String message;
  final Widget? action;

  static const double _iconContainerSize = 72;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      // 字體放大時內容可能超出可視高度，允許捲動避免溢出。
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Container(
                width: _iconContainerSize,
                height: _iconContainerSize,
                decoration: BoxDecoration(color: colors.mutedBackground, borderRadius: AppRadius.roundedXl),
                child: Icon(icon, size: 36, color: iconColor),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (title != null) ...[
              Text(
                title!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppTypography.titleMedium,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppTypography.bodyMedium,
                height: AppTypography.bodyHeight,
                color: colors.textSecondary,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.xl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

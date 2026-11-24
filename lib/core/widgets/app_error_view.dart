import 'package:flutter/material.dart';

import '../error/app_exception.dart';
import '../error/error_mapper.dart';
import '../localization/l10n.dart';

/// 統一錯誤畫面：圖示＋在地化訊息＋（可重試時）重試按鈕。
///
/// - 文字一律由 [ErrorMapper] 依錯誤代碼產生，不顯示原始錯誤內容；
/// - 內容可捲動、置中，橫向與大字級不會溢出；
/// - [compact] 用於卡片或清單內的小區塊。
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key, required this.error, this.onRetry, this.message, this.compact = false});

  final Object error;
  final VoidCallback? onRetry;

  /// 覆寫訊息（例如「無法載入班表」這類情境文字）；為 null 時依錯誤代碼產生。
  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final appError = ErrorMapper.map(error);
    final text = message ?? ErrorMapper.message(l10n, error);
    final showRetry = onRetry != null && appError.retryable;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          appError.code == ErrorCode.network ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
          size: compact ? 28 : 48,
          color: cs.error,
        ),
        SizedBox(height: compact ? 8 : 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: (compact ? Theme.of(context).textTheme.bodyMedium : Theme.of(context).textTheme.bodyLarge)
              ?.copyWith(color: cs.onSurface),
        ),
        if (showRetry) ...[
          SizedBox(height: compact ? 8 : 16),
          FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.commonRetry),
          ),
        ],
      ],
    );

    if (compact) {
      return Padding(padding: const EdgeInsets.all(12), child: Center(child: content));
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Semantics(liveRegion: true, child: content),
      ),
    );
  }
}

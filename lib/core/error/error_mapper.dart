import '../../l10n/app_localizations.dart';
import 'app_error_handler.dart';
import 'app_exception.dart';

/// 任何錯誤 → [AppError] → 在地化訊息。UI 只透過這裡取得錯誤文字，
/// 絕不直接顯示 `error.toString()`（可能含 URL、Token、SQL 或主機名稱）。
abstract final class ErrorMapper {
  static AppError map(Object error) => switch (error) {
        AppError e => e,
        CodedException e => AppError(e.errorCode),
        _ => AppError(AppErrorHandler.classify(error)),
      };

  static String message(AppLocalizations l10n, Object error) {
    final code = map(error).code;
    return switch (code) {
      ErrorCode.network => l10n.errorNetwork,
      ErrorCode.timeout => l10n.errorTimeout,
      ErrorCode.auth => l10n.errorAuth,
      ErrorCode.server => l10n.errorServer,
      ErrorCode.notFound => l10n.errorNotFound,
      ErrorCode.rateLimited => l10n.errorRateLimited,
      ErrorCode.parse => l10n.errorParse,
      ErrorCode.cancelled => l10n.errorCancelled,
      ErrorCode.unsupported => l10n.errorUnsupported,
      ErrorCode.unknown => l10n.errorUnknown,
    };
  }
}

import 'app_error_handler.dart';

/// 全 App 錯誤代碼。沿用 [AppErrorCategory]（Crashlytics／Analytics 已使用的固定維度），
/// 不另建第二套列舉。
typedef ErrorCode = AppErrorCategory;

/// 能自行宣告錯誤代碼的例外。各功能的例外實作此介面，
/// `core` 不需要 import 功能模組即可正確分類（依賴方向：feature → core）。
abstract interface class CodedException implements Exception {
  ErrorCode get errorCode;
}

/// 通用例外：資料層無專屬例外型別時使用，保留原始錯誤供紀錄（不顯示給使用者）。
class AppException implements CodedException {
  const AppException(this.errorCode, {this.cause, this.stackTrace, this.feature});

  @override
  final ErrorCode errorCode;

  /// 原始錯誤：只用於紀錄與 Crashlytics（會先經過 sanitize），**不可顯示在 UI**。
  final Object? cause;
  final StackTrace? stackTrace;

  /// 功能代碼（例如 `bus`、`metro`），用於統計。
  final String? feature;

  @override
  String toString() => 'AppException($errorCode${feature == null ? '' : ', $feature'})';
}

/// UI 使用的錯誤值物件：只有代碼與是否可重試，沒有原始內容。
class AppError {
  const AppError(this.code);

  final ErrorCode code;

  /// 重試是否可能成功（例如網路、逾時、伺服器）；不支援、找不到、取消則不顯示重試。
  bool get retryable => switch (code) {
        ErrorCode.network ||
        ErrorCode.timeout ||
        ErrorCode.server ||
        ErrorCode.rateLimited ||
        ErrorCode.auth ||
        ErrorCode.parse ||
        ErrorCode.unknown =>
          true,
        ErrorCode.notFound || ErrorCode.unsupported || ErrorCode.cancelled => false,
      };

  @override
  bool operator ==(Object other) => other is AppError && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'AppError($code)';
}

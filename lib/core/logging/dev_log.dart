import 'package:flutter/foundation.dart';

/// 只在 Debug 輸出的開發用 log。
///
/// `print`／`debugPrint` 在 Release 也會寫進 logcat（可能帶出網址、例外內容），
/// 一般除錯訊息一律改用這個函式；要上報的錯誤用 `AppErrorHandler.recordNonFatal`。
void devLog(Object? message) {
  if (kDebugMode) debugPrint('$message');
}

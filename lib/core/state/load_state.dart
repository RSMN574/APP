/// 全 App 統一的資料載入狀態。
///
/// 由原本 `features/common/state/load_state.dart` 的 `LoadStatus` 整合而來
/// （同一概念不建立第二套），並補上「背景刷新」狀態：
/// 已有資料時重新整理不應再顯示整頁 Loading。
enum ViewState {
  initial,
  loading,
  success,
  empty,
  error,

  /// 已有資料、正在背景更新；畫面保留舊資料並顯示不遮擋的刷新提示。
  refreshing,
}

/// 單一值描述一次載入，頁面不需要同時維護多個 bool。
class LoadState<T> {
  const LoadState._(this.status, this.data, this.error, this.updatedAt);

  const LoadState.initial() : this._(ViewState.initial, null, null, null);

  /// 首次載入（沒有資料）。若有 [previous]，代表重新載入但需遮擋（例如切換查詢條件）。
  const LoadState.loading({T? previous}) : this._(ViewState.loading, previous, null, null);

  const LoadState.success(T data, {DateTime? updatedAt}) : this._(ViewState.success, data, null, updatedAt);

  const LoadState.empty({DateTime? updatedAt}) : this._(ViewState.empty, null, null, updatedAt);

  /// 錯誤；[previous] 為失敗前最後一次有效資料（可在錯誤提示下方繼續顯示）。
  const LoadState.error(Object error, {T? previous}) : this._(ViewState.error, previous, error, null);

  /// 背景刷新：保留 [previous]。
  const LoadState.refreshing(T previous, {DateTime? updatedAt})
      : this._(ViewState.refreshing, previous, null, updatedAt);

  final ViewState status;
  final T? data;
  final Object? error;

  /// 資料取得時間（顯示「更新於 HH:mm」用）。
  final DateTime? updatedAt;

  bool get isLoading => status == ViewState.loading;
  bool get isRefreshing => status == ViewState.refreshing;
  bool get hasError => status == ViewState.error;
  bool get isEmpty => status == ViewState.empty;
  bool get hasData => data != null;

  /// 有資料時改用背景刷新，沒有資料才顯示首次載入。
  LoadState<T> toLoading() {
    final d = data;
    return d != null ? LoadState.refreshing(d, updatedAt: updatedAt) : const LoadState.loading();
  }
}

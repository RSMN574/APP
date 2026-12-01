import 'package:com.rsmn574.app/core/state/load_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('first load is a full loading state', () {
    final s = const LoadState<int>.initial().toLoading();
    expect(s.status, ViewState.loading);
    expect(s.hasData, isFalse);
  });

  test('reloading with data becomes refreshing and keeps the data', () {
    final t = DateTime(2026, 11, 23, 8);
    final s = LoadState.success([1, 2], updatedAt: t).toLoading();
    expect(s.status, ViewState.refreshing);
    expect(s.isRefreshing, isTrue);
    expect(s.data, [1, 2]);
    expect(s.updatedAt, t);
  });

  test('error keeps the last good data when provided', () {
    final s = LoadState<List<int>>.error(StateError('x'), previous: [7]);
    expect(s.hasError, isTrue);
    expect(s.data, [7]);
  });

  test('empty has no data', () {
    expect(const LoadState<int>.empty().isEmpty, isTrue);
    expect(const LoadState<int>.empty().hasData, isFalse);
  });
}

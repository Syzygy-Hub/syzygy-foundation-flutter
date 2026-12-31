import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:test/test.dart';

void main() {
  const error = FoundationTimeoutError();

  test('a new state is loading with no previous value', () {
    const state = LoadState<int>();
    expect(state, const LoadState<int>.loading());
    expect(state.isLoading, isTrue);
    expect(state.value, isNull);
    expect(state.error, isNull);
  });

  test('value is the loaded value, else previous, else nothing', () {
    expect(const LoadState.loaded(1).value, 1);
    expect(const LoadState.loading(previous: 2).value, 2);
    expect(const LoadState<int>.failed(error, previous: 3).value, 3);
    expect(const LoadState<int>.failed(error).value, isNull);
    expect(const LoadState<int>.empty().value, isNull);
  });

  test('error is set only when failed; isLoading only when loading', () {
    expect(const LoadState<int>.failed(error).error, same(error));
    for (final state in const <LoadState<int>>[
      LoadState.loading(),
      LoadState.loaded(1),
      LoadState.empty(),
    ]) {
      expect(state.error, isNull);
    }
    expect(const LoadState.loaded(1).isLoading, isFalse);
    expect(const LoadState<int>.empty().isLoading, isFalse);
    expect(const LoadState<int>.failed(error).isLoading, isFalse);
  });

  test('startLoading keeps the value', () {
    expect(const LoadState.loaded(1).startLoading(),
        const LoadState.loading(previous: 1));
    expect(const LoadState<int>.failed(error, previous: 2).startLoading(),
        const LoadState.loading(previous: 2));
    expect(const LoadState<int>.empty().startLoading(),
        const LoadState<int>.loading());
  });

  test('succeed returns loaded, or empty when isEmpty', () {
    const state = LoadState<int>();
    expect(state.succeed(4), const LoadState.loaded(4));
    expect(state.succeed(4, isEmpty: true), const LoadState<int>.empty());
  });

  test('fail keeps the value as previous', () {
    expect(const LoadState.loaded(1).fail(error),
        const LoadState.failed(error, previous: 1));
    expect(const LoadState.loading(previous: 2).fail(error),
        const LoadState.failed(error, previous: 2));
    expect(
        const LoadState<int>().fail(error), const LoadState<int>.failed(error));
  });

  test('map transforms value and previous, keeping state and error', () {
    String text(int v) => 'n$v';
    expect(const LoadState.loaded(1).map(text), const LoadState.loaded('n1'));
    expect(const LoadState.loading(previous: 2).map(text),
        const LoadState.loading(previous: 'n2'));
    expect(const LoadState<int>.loading().map(text),
        const LoadState<String>.loading());
    expect(const LoadState<int>.failed(error, previous: 3).map(text),
        const LoadState.failed(error, previous: 'n3'));
    expect(const LoadState<int>.failed(error).map(text),
        const LoadState<String>.failed(error));
    expect(const LoadState<int>.empty().map(text),
        const LoadState<String>.empty());
  });

  test('failed states are equal by error code, message and previous', () {
    LoadState<List<int>> failed(SyzygyError e, List<int> previous) =>
        LoadState.failed(e, previous: previous);
    final a = failed(FoundationTimeoutError(message: 'slow'), [1]);
    final b = failed(FoundationTimeoutError(message: 'slow'), [1]);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(failed(FoundationTimeoutError(message: 'other'), [1])));
    expect(a, isNot(failed(FoundationNetworkError(message: 'slow'), [1])));
    expect(a, isNot(failed(FoundationTimeoutError(message: 'slow'), [2])));
  });

  test('equality compares values deeply', () {
    expect(LoadState.loaded([1, 2]), LoadState.loaded([1, 2]));
    expect(
        LoadState.loaded([1, 2]).hashCode, LoadState.loaded([1, 2]).hashCode);
    expect(const LoadState.loaded(1), isNot(const LoadState.loaded(2)));
  });
}

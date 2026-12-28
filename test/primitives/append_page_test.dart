import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:test/test.dart';

SyzygyPage<int> page(
  int number,
  List<int> items, {
  int total = 6,
  int size = 2,
}) =>
    SyzygyPage(
      items: items,
      totalCount: total,
      pageNumber: number,
      pageSize: size,
    );

void main() {
  final first = page(1, [1, 2]);
  final second = page(2, [3, 4]);
  final two = LoadState.loaded(page(2, [1, 2, 3, 4]));
  const error = FoundationTimeoutError();

  test('with no current value the result holds next', () {
    for (final current in <LoadState<SyzygyPage<int>>>[
      const LoadState(),
      const LoadState.empty(),
      const LoadState.failed(error),
    ]) {
      expect(appendPage(current, second), LoadState.loaded(second));
    }
  });

  test('page 1 replaces the value', () {
    expect(appendPage(two, first), LoadState.loaded(first));
  });

  test('the following page is joined, with details from next', () {
    final result = appendPage(
      LoadState.loaded(first),
      page(2, [3, 4], total: 9, size: 3),
    );
    expect(result, LoadState.loaded(page(2, [1, 2, 3, 4], total: 9, size: 3)));
  });

  test('joins onto the previous value while loading or failed', () {
    expect(appendPage(LoadState.loading(previous: first), second), two);
    expect(appendPage(LoadState.failed(error, previous: first), second), two);
  });

  test('repeated, old and skipped page numbers are ignored', () {
    final current = LoadState.loaded(page(3, [1, 2, 3, 4, 5, 6]));
    for (final number in [3, 2, 5]) {
      expect(appendPage(current, page(number, [7, 8])), current);
    }
    expect(
      appendPage(LoadState.loading(previous: first), page(3, [5, 6])),
      LoadState.loaded(first),
    );
  });

  test('a resulting page with no items is empty', () {
    final none = page(1, [], total: 0);
    expect(appendPage(const LoadState<SyzygyPage<int>>(), none),
        const LoadState<SyzygyPage<int>>.empty());
    expect(appendPage(two, none), const LoadState<SyzygyPage<int>>.empty());
  });

  test('an empty following page keeps the earlier items', () {
    expect(appendPage(LoadState.loaded(first), page(2, [])),
        LoadState.loaded(page(2, [1, 2])));
  });
}

import '../state/load_state.dart';
import 'syzygy_page.dart';

/// Joins [next] onto the page held by [current].
///
/// - With no current value, or when `next` is page 1, the result holds [next].
/// - When [next] is the following page, the items are joined and the page
///   number, page size and total count come from [next].
/// - Any other page number (repeated, old or skipping ahead) is ignored.
///
/// The result is loaded, or empty when the resulting page has no items.
LoadState<SyzygyPage<T>> appendPage<T>(
  LoadState<SyzygyPage<T>> current,
  SyzygyPage<T> next,
) {
  final value = current.value;
  final SyzygyPage<T> page;
  if (value == null || next.pageNumber == 1) {
    page = next;
  } else if (next.pageNumber == value.pageNumber + 1) {
    page = SyzygyPage<T>(
      items: [...value.items, ...next.items],
      totalCount: next.totalCount,
      pageNumber: next.pageNumber,
      pageSize: next.pageSize,
    );
  } else {
    page = value;
  }
  return page.isEmpty
      ? LoadState<SyzygyPage<T>>.empty()
      : LoadState<SyzygyPage<T>>.loaded(page);
}

import 'dart:typed_data';
import 'package:test/test.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

AnalyticsEvent _event(int nested) => AnalyticsEvent(
      name: 'e',
      timestamp: const SyzygyTimestamp(0),
      properties: {
        'o': AnalyticsValue.object({
          'l': AnalyticsValue.list([AnalyticsValue.integer(nested)]),
        }),
      },
    );

NetworkResponse _response(int byte) => NetworkResponse(
      statusCode: 200,
      data: Uint8List.fromList([byte]),
      headers: {'a': 'b'},
    );

NetworkRequest _request(int byte) => NetworkRequest(
      url: 'https://example.com',
      method: NetworkMethod.post,
      headers: {'a': 'b'},
      body: Uint8List.fromList([byte]),
    );

SyzygyPage<List<int>> _page(int item) => SyzygyPage(
      items: [
        [item]
      ],
      totalCount: 1,
      pageNumber: 1,
      pageSize: 1,
    );

void _expectEqualAndUnequal(Object Function(int) make) {
  expect(make(1), make(1));
  expect(make(1).hashCode, make(1).hashCode);
  expect(make(1), isNot(make(2)));
}

void main() {
  test('analytics.equal-when-properties-deep-equal', () {
    expect(_event(1), _event(1));
    expect(_event(1).hashCode, _event(1).hashCode);
  });

  test('analytics.unequal-when-nested-value-differs', () {
    expect(_event(1), isNot(_event(2)));
  });

  test('analytics values of different types differ', () {
    expect(const AnalyticsValue.integer(1),
        isNot(const AnalyticsValue.decimal(1)));
    expect(const AnalyticsValue.string('true'),
        isNot(const AnalyticsValue.boolean(true)));
  });

  test('NetworkRequest compares headers and body deeply',
      () => _expectEqualAndUnequal(_request));

  test('NetworkResponse compares headers and data deeply',
      () => _expectEqualAndUnequal(_response));

  test('SyzygyPage compares items deeply',
      () => _expectEqualAndUnequal(_page));
}

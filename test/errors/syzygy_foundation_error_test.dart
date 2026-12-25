import 'package:test/test.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

void main() {
  test('errors.foundation-mapping', () {
    const expected = <SyzygyFoundationError, (String, SyzygyErrorSeverity)>{
      FoundationNetworkError(): (
        'network_unavailable',
        SyzygyErrorSeverity.error
      ),
      FoundationAuthError(): ('unauthenticated', SyzygyErrorSeverity.error),
      FoundationNotFoundError(): ('not_found', SyzygyErrorSeverity.error),
      FoundationTimeoutError(): ('timeout', SyzygyErrorSeverity.error),
      FoundationCancelledError(): ('cancelled', SyzygyErrorSeverity.info),
      FoundationUnknownError(): ('unknown', SyzygyErrorSeverity.error),
    };

    for (final MapEntry(key: error, value: (code, severity))
        in expected.entries) {
      expect(error, isA<SyzygyError>());
      expect(error.code.rawValue, code);
      expect(error.severity, severity);
      expect(error.message, isNotEmpty);
    }
  });

  test('underlying is exposed as underlyingError', () {
    final cause = Exception('cause');
    expect(
        FoundationNetworkError(underlying: cause).underlyingError, same(cause));
  });
}

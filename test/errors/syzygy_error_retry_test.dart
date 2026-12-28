import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:test/test.dart';

void main() {
  test('only timeout, server_error and network_unavailable are retryable', () {
    final retryable = {
      SyzygyErrorCode.timeout,
      SyzygyErrorCode.serverError,
      SyzygyErrorCode.networkUnavailable,
    };
    for (final code in const [
      SyzygyErrorCode.unknown,
      SyzygyErrorCode.cancelled,
      SyzygyErrorCode.timeout,
      SyzygyErrorCode.unauthenticated,
      SyzygyErrorCode.forbidden,
      SyzygyErrorCode.notFound,
      SyzygyErrorCode.serverError,
      SyzygyErrorCode.networkUnavailable,
      SyzygyErrorCode.decodingFailed,
      SyzygyErrorCode.encodingFailed,
      SyzygyErrorCode('custom'),
    ]) {
      expect(code.isRetryable, retryable.contains(code), reason: '$code');
    }
    expect(const SyzygyErrorCode('server_error').isRetryable, isTrue);
  });

  test('an error follows its code', () {
    const SyzygyError timeout = FoundationTimeoutError();
    const SyzygyError auth = FoundationAuthError();
    expect(timeout.isRetryable, isTrue);
    expect(auth.isRetryable, isFalse);
  });
}

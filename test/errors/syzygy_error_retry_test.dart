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

  test('server_error_500 to server_error_599 are retryable', () {
    for (var status = 500; status <= 599; status++) {
      expect(SyzygyErrorCode('server_error_$status').isRetryable, isTrue);
    }
    for (final other in [
      'server_error_499',
      'server_error_600',
      'server_error_50',
      'server_error_5000',
      'server_error_',
      'xserver_error_500',
    ]) {
      expect(SyzygyErrorCode(other).isRetryable, isFalse, reason: other);
    }
  });

  test('an error follows its code', () {
    const SyzygyError timeout = FoundationTimeoutError();
    const SyzygyError auth = FoundationAuthError();
    expect(timeout.isRetryable, isTrue);
    expect(auth.isRetryable, isFalse);
  });
}

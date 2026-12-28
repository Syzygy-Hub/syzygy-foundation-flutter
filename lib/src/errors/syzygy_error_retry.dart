import 'syzygy_error.dart';
import 'syzygy_error_code.dart';

/// Whether trying again can help.
extension SyzygyErrorCodeRetry on SyzygyErrorCode {
  /// True only for `timeout`, `server_error` and `network_unavailable`.
  bool get isRetryable =>
      this == SyzygyErrorCode.timeout ||
      this == SyzygyErrorCode.serverError ||
      this == SyzygyErrorCode.networkUnavailable;
}

/// Whether trying again can help, worked out from [SyzygyError.code].
extension SyzygyErrorRetry on SyzygyError {
  /// True only for `timeout`, `server_error` and `network_unavailable`.
  bool get isRetryable => code.isRetryable;
}

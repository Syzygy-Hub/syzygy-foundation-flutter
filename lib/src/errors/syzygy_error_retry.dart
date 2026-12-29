import 'syzygy_error.dart';
import 'syzygy_error_code.dart';

/// Whether trying again can help.
extension SyzygyErrorCodeRetry on SyzygyErrorCode {
  /// True only for `timeout`, `network_unavailable`, `server_error` and
  /// `server_error_500` to `server_error_599`.
  bool get isRetryable =>
      this == SyzygyErrorCode.timeout ||
      this == SyzygyErrorCode.serverError ||
      this == SyzygyErrorCode.networkUnavailable ||
      _serverStatusCode.hasMatch(rawValue);
}

final _serverStatusCode = RegExp(r'^server_error_5[0-9]{2}$');

/// Whether trying again can help, worked out from [SyzygyError.code].
extension SyzygyErrorRetry on SyzygyError {
  /// True when [code] is retryable.
  bool get isRetryable => code.isRetryable;
}

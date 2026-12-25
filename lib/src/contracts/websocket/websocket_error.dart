import '../../errors/syzygy_error.dart';
import '../../errors/syzygy_error_code.dart';
import '../../errors/syzygy_error_severity.dart';

/// A WebSocket failure, such as sending while not connected or connecting after
/// dispose. Code `network_unavailable` unless another is given.
class WebSocketError extends SyzygyError {
  @override
  final SyzygyErrorCode code;
  @override
  final String message;
  @override
  final Object? underlyingError;

  const WebSocketError(
    this.message, {
    this.code = SyzygyErrorCode.networkUnavailable,
    this.underlyingError,
  });

  @override
  SyzygyErrorSeverity get severity => SyzygyErrorSeverity.error;
}

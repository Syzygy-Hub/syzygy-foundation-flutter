import '../errors/syzygy_error.dart';
import '../errors/syzygy_error_code.dart';
import '../errors/syzygy_error_severity.dart';

/// Sealed error hierarchy for Syzygy Foundation.
///
/// Every subtype is a [SyzygyError]. Callers can exhaustively switch on this
/// type to handle every case.
sealed class SyzygyFoundationError extends SyzygyError {
  @override
  final String message;

  /// The original error, if any.
  final Object? underlying;

  const SyzygyFoundationError(this.message, {this.underlying});

  @override
  Object? get underlyingError => underlying;

  @override
  SyzygyErrorSeverity get severity => SyzygyErrorSeverity.error;
}

/// A network-layer failure. Code `network_unavailable`.
class FoundationNetworkError extends SyzygyFoundationError {
  const FoundationNetworkError(
      {String message = 'Network unavailable', super.underlying})
      : super(message);

  @override
  SyzygyErrorCode get code => SyzygyErrorCode.networkUnavailable;
}

/// An authentication failure (invalid credentials, expired token, etc.).
/// Code `unauthenticated`.
class FoundationAuthError extends SyzygyFoundationError {
  const FoundationAuthError(
      {String message = 'Authentication failed', super.underlying})
      : super(message);

  @override
  SyzygyErrorCode get code => SyzygyErrorCode.unauthenticated;
}

/// The requested resource could not be found. Code `not_found`.
class FoundationNotFoundError extends SyzygyFoundationError {
  const FoundationNotFoundError(
      {String message = 'Resource not found', super.underlying})
      : super(message);

  @override
  SyzygyErrorCode get code => SyzygyErrorCode.notFound;
}

/// An operation exceeded its time limit. Code `timeout`.
class FoundationTimeoutError extends SyzygyFoundationError {
  const FoundationTimeoutError(
      {String message = 'Operation timed out', super.underlying})
      : super(message);

  @override
  SyzygyErrorCode get code => SyzygyErrorCode.timeout;
}

/// An operation was cancelled before it could complete. Code `cancelled`,
/// severity [SyzygyErrorSeverity.info].
class FoundationCancelledError extends SyzygyFoundationError {
  const FoundationCancelledError(
      {String message = 'Operation cancelled', super.underlying})
      : super(message);

  @override
  SyzygyErrorCode get code => SyzygyErrorCode.cancelled;

  @override
  SyzygyErrorSeverity get severity => SyzygyErrorSeverity.info;
}

/// A catch-all for errors that do not fit a more specific subtype.
/// Code `unknown`.
class FoundationUnknownError extends SyzygyFoundationError {
  const FoundationUnknownError(
      {String message = 'Unknown error', super.underlying})
      : super(message);

  @override
  SyzygyErrorCode get code => SyzygyErrorCode.unknown;
}

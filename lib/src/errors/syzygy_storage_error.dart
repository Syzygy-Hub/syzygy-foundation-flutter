import 'syzygy_error.dart';
import 'syzygy_error_code.dart';
import 'syzygy_error_severity.dart';

/// A storage failure. [code] is [SyzygyErrorCode.decodingFailed] or
/// [SyzygyErrorCode.encodingFailed] for conversion failures; implementations
/// may use other codes for platform failures.
class SyzygyStorageError extends SyzygyError {
  @override
  final SyzygyErrorCode code;
  @override
  final String message;
  @override
  final Object? underlyingError;

  const SyzygyStorageError({
    required this.code,
    required this.message,
    this.underlyingError,
  });

  @override
  SyzygyErrorSeverity get severity => SyzygyErrorSeverity.error;
}

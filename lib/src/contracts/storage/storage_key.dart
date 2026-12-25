import '../../errors/syzygy_error_code.dart';
import '../../errors/syzygy_storage_error.dart';
import 'storage_codec.dart';

/// A typed key for use with [StorageProvider]. The key knows how to convert its
/// values; identity is the [identifier] alone.
class StorageKey<T> {
  final String identifier;
  final StorageCodec<T> codec;
  final T? defaultValue;

  const StorageKey(this.identifier, this.codec, {this.defaultValue});

  static StorageKey<String> string(String identifier, {String? defaultValue}) =>
      StorageKey(identifier, const StringStorageCodec(),
          defaultValue: defaultValue);

  static StorageKey<int> integer(String identifier, {int? defaultValue}) =>
      StorageKey(identifier, const IntStorageCodec(),
          defaultValue: defaultValue);

  static StorageKey<double> decimal(String identifier,
          {double? defaultValue}) =>
      StorageKey(identifier, const DoubleStorageCodec(),
          defaultValue: defaultValue);

  static StorageKey<bool> boolean(String identifier, {bool? defaultValue}) =>
      StorageKey(identifier, const BoolStorageCodec(),
          defaultValue: defaultValue);

  /// Encodes [value] with [codec]. Providers should use this rather than the
  /// codec directly, so failures are reported as [SyzygyStorageError] with code
  /// `encoding_failed`.
  String encode(T value) {
    try {
      return codec.encode(value);
    } catch (e) {
      throw SyzygyStorageError(
        code: SyzygyErrorCode.encodingFailed,
        message: "Could not encode value for key '$identifier'",
        underlyingError: e,
      );
    }
  }

  /// Decodes [encoded] with [codec], reporting failures as
  /// [SyzygyStorageError] with code `decoding_failed`.
  T decode(String encoded) {
    try {
      return codec.decode(encoded);
    } catch (e) {
      throw SyzygyStorageError(
        code: SyzygyErrorCode.decodingFailed,
        message: "Could not decode value for key '$identifier'",
        underlyingError: e,
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is StorageKey && identifier == other.identifier;

  @override
  int get hashCode => identifier.hashCode;
}

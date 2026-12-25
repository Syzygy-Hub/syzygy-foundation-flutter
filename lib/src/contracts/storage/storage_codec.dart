/// Converts values of [T] to and from the string that storage persists.
///
/// Implementations throw on input they cannot convert; [StorageKey] reports
/// that as a `SyzygyError`.
abstract class StorageCodec<T> {
  const StorageCodec();

  String encode(T value);
  T decode(String encoded);
}

/// Stores a [String] unchanged.
class StringStorageCodec extends StorageCodec<String> {
  const StringStorageCodec();

  @override
  String encode(String value) => value;

  @override
  String decode(String encoded) => encoded;
}

/// Stores an [int] as decimal text.
class IntStorageCodec extends StorageCodec<int> {
  const IntStorageCodec();

  @override
  String encode(int value) => value.toString();

  @override
  int decode(String encoded) => int.parse(encoded);
}

/// Stores a [double] as text.
class DoubleStorageCodec extends StorageCodec<double> {
  const DoubleStorageCodec();

  @override
  String encode(double value) => value.toString();

  @override
  double decode(String encoded) => double.parse(encoded);
}

/// Stores a [bool] as `true` or `false`. Anything else fails to decode.
class BoolStorageCodec extends StorageCodec<bool> {
  const BoolStorageCodec();

  @override
  String encode(bool value) => value.toString();

  @override
  bool decode(String encoded) => switch (encoded) {
        'true' => true,
        'false' => false,
        _ => throw FormatException('Not a boolean', encoded),
      };
}

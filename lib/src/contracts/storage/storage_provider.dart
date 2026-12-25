import 'storage_key.dart';

/// Abstract asynchronous key-value storage contract.
///
/// Every operation may fail with a `SyzygyError`. Values are persisted as the
/// string produced by the key's codec (see [StorageKey.encode]).
abstract class StorageProvider {
  /// The stored value; otherwise [StorageKey.defaultValue]; otherwise null.
  ///
  /// Fails with code `decoding_failed` if the stored value cannot be decoded.
  Future<T?> get<T>(StorageKey<T> key);

  /// Stores [value]. Fails with code `encoding_failed` if it cannot be encoded.
  Future<void> set<T>(T value, StorageKey<T> key);

  /// Removes the value. Removing a missing key succeeds.
  Future<void> remove<T>(StorageKey<T> key);

  /// Removes every value.
  Future<void> clear();
}

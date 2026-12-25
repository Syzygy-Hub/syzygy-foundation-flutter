import '../../contracts/storage/storage_key.dart';
import '../../contracts/storage/storage_provider.dart';

/// Test double for [StorageProvider]. Keeps the encoded strings in memory, so
/// key codecs are exercised.
class MockStorageProvider implements StorageProvider {
  final Map<String, String> _storage = {};

  /// Encoded values by key identifier.
  Map<String, String> get storage => Map.unmodifiable(_storage);

  /// Writes an encoded value directly, for example to simulate corrupt data.
  void setEncoded(String identifier, String encoded) =>
      _storage[identifier] = encoded;

  @override
  Future<T?> get<T>(StorageKey<T> key) async {
    final encoded = _storage[key.identifier];
    return encoded == null ? key.defaultValue : key.decode(encoded);
  }

  @override
  Future<void> set<T>(T value, StorageKey<T> key) async {
    _storage[key.identifier] = key.encode(value);
  }

  @override
  Future<void> remove<T>(StorageKey<T> key) async {
    _storage.remove(key.identifier);
  }

  @override
  Future<void> clear() async => _storage.clear();
}

import 'package:test/test.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter_testing.dart';

class _ThrowingCodec extends StorageCodec<String> {
  const _ThrowingCodec();

  @override
  String encode(String value) => throw StateError('encode');

  @override
  String decode(String encoded) => throw StateError('decode');
}

Matcher _fails(SyzygyErrorCode code) =>
    throwsA(isA<SyzygyError>().having((e) => e.code, 'code', code));

void main() {
  group('MockStorageProvider', () {
    late MockStorageProvider store;

    setUp(() => store = MockStorageProvider());

    test('storage.missing-returns-default', () async {
      expect(await store.get(StorageKey.integer('n', defaultValue: 7)), 7);
    });

    test('storage.missing-no-default-returns-null', () async {
      expect(await store.get(StorageKey.string('s')), isNull);
    });

    test('storage.roundtrip', () async {
      await store.set('hello', StorageKey.string('s'));
      await store.set(42, StorageKey.integer('i'));
      await store.set(1.5, StorageKey.decimal('d'));
      await store.set(false, StorageKey.boolean('b'));

      expect(await store.get(StorageKey.string('s')), 'hello');
      expect(await store.get(StorageKey.integer('i')), 42);
      expect(await store.get(StorageKey.decimal('d')), 1.5);
      expect(await store.get(StorageKey.boolean('b', defaultValue: true)),
          isFalse);
      expect(store.storage, {'s': 'hello', 'i': '42', 'd': '1.5', 'b': 'false'});
    });

    test('storage.corrupt-value-fails-decoding_failed', () async {
      store.setEncoded('k', 'not-a-value');
      for (final key in [
        StorageKey.integer('k', defaultValue: 1),
        StorageKey.decimal('k'),
        StorageKey.boolean('k'),
      ]) {
        await expectLater(
            store.get(key), _fails(SyzygyErrorCode.decodingFailed));
      }
    });

    test('encode failure fails with encoding_failed and stores nothing',
        () async {
      await expectLater(
        store.set('x', const StorageKey('k', _ThrowingCodec())),
        _fails(SyzygyErrorCode.encodingFailed),
      );
      expect(store.storage, isEmpty);
    });

    test('storage.remove-missing-ok', () async {
      await expectLater(store.remove(StorageKey.string('none')), completes);
    });

    test('remove deletes the value', () async {
      await store.set('hello', StorageKey.string('s'));
      await store.remove(StorageKey.string('s'));
      expect(await store.get(StorageKey.string('s')), isNull);
    });

    test('storage.clear-empties', () async {
      await store.set('a', StorageKey.string('key1'));
      await store.set('b', StorageKey.string('key2'));
      await store.clear();
      expect(store.storage, isEmpty);
    });

    test('key identity is the identifier', () {
      expect(StorageKey.string('a'), StorageKey.integer('a'));
      expect(StorageKey.string('a').hashCode, StorageKey.integer('a').hashCode);
      expect(StorageKey.string('a'), isNot(StorageKey.string('b')));
    });
  });
}

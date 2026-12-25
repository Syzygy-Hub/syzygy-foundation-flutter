import 'package:test/test.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter_testing.dart';

void main() {
  group('MockNetworkClient v2.0.0', () {
    test('dispose() can be called without error', () {
      final client = MockNetworkClient();
      expect(() => client.dispose(), returnsNormally);
    });
  });

  group('MockConnectivityProvider v2.0.0', () {
    test('dispose() can be called without error', () {
      final provider = MockConnectivityProvider();
      expect(() => provider.dispose(), returnsNormally);
    });
  });

  group('MockAuthProvider v2.0.0', () {
    late MockAuthProvider auth;

    setUp(() => auth = MockAuthProvider());

    test('canUseBiometric() returns bool', () {
      expect(auth.canUseBiometric(), isA<bool>());
    });

    test('authenticateWithBiometric returns bool (async)', () async {
      final result = await auth.authenticateWithBiometric('Test reason');
      expect(result, isA<bool>());
    });

    test('refreshToken() returns bool (async)', () async {
      final result = await auth.refreshToken();
      expect(result, isA<bool>());
    });

    test('setRefreshTokenResult controls refreshToken() return value', () async {
      auth.setRefreshTokenResult(true);
      expect(await auth.refreshToken(), isTrue);
      auth.setRefreshTokenResult(false);
      expect(await auth.refreshToken(), isFalse);
    });
  });

  group('SyzygyFoundationError v2.0.0', () {
    test('FoundationNetworkError is a SyzygyFoundationError', () {
      const e = FoundationNetworkError();
      expect(e, isA<SyzygyFoundationError>());
    });

    test('FoundationAuthError is a SyzygyFoundationError', () {
      const e = FoundationAuthError();
      expect(e, isA<SyzygyFoundationError>());
    });

    test('FoundationNotFoundError is a SyzygyFoundationError', () {
      const e = FoundationNotFoundError();
      expect(e, isA<SyzygyFoundationError>());
    });

    test('FoundationTimeoutError is a SyzygyFoundationError', () {
      const e = FoundationTimeoutError();
      expect(e, isA<SyzygyFoundationError>());
    });

    test('FoundationCancelledError is a SyzygyFoundationError', () {
      const e = FoundationCancelledError();
      expect(e, isA<SyzygyFoundationError>());
    });

    test('FoundationUnknownError is a SyzygyFoundationError', () {
      const e = FoundationUnknownError();
      expect(e, isA<SyzygyFoundationError>());
    });

    test('FoundationNetworkError carries optional underlying', () {
      final cause = Exception('connection refused');
      final e = FoundationNetworkError(underlying: cause);
      expect(e.underlying, same(cause));
    });

    test('SyzygyFoundationError implements Exception', () {
      const e = FoundationTimeoutError();
      expect(e, isA<Exception>());
    });
  });
}

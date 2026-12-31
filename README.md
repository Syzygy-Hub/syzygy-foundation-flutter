[![Flutter](https://img.shields.io/badge/Flutter-Dart-7F77DD?style=flat)](https://flutter.dev/) [![Dart](https://img.shields.io/badge/Dart-3.9-1D9E75?logo=dart&logoColor=white&style=flat)](https://dart.dev) [![CI](https://img.shields.io/github/actions/workflow/status/Syzygy-Hub/syzygy-foundation-flutter/ci.yml?label=ci&style=flat)](https://github.com/Syzygy-Hub/syzygy-foundation-flutter/actions/workflows/ci.yml) [![Version](https://img.shields.io/badge/version-3.5.7-D85A30?style=flat)](https://github.com/Syzygy-Hub/syzygy-foundation-flutter/releases) [![License](https://img.shields.io/badge/License-MIT-green?style=flat)](LICENSE)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Syzygy-Hub/.github/main/brand/assets/banners/syzygy-banner-dark-1200.png">
  <img src="https://raw.githubusercontent.com/Syzygy-Hub/.github/main/brand/assets/banners/syzygy-banner-light-1200.png" alt="Syzygy" width="600">
</picture>

# syzygy-foundation-flutter

The root layer of the Syzygy ecosystem — providing SharedTypes, base protocols, and shared contracts that every peer layer builds on.

## About

syzygy-foundation-flutter is the base layer every other Syzygy Flutter library depends on. It defines the abstract classes that Services implements, the value types that UI and Core consume, and the error types the whole stack shares. Nothing in Foundation has behaviour beyond property storage — no network calls, no platform APIs, no business logic. Swap any implementation in Services or Core by extending these contracts; Foundation never needs to change.

### Role in the Syzygy Ecosystem

`syzygy-foundation-flutter` is the root layer — the only dependency shared by all peer layers. It depends on nothing. Every peer layer (UI, Core, Services, AI) depends on Foundation and nothing else.

Full ecosystem architecture: [ecosystem-fragment.md](https://github.com/Syzygy-Hub/.github/blob/main/docs/ecosystem-fragment.md)

### Shared Contracts

Foundation defines the shared contracts that all peer layers consume. These contracts are the abstraction layer that allows UI, Core, Services and AI to each depend on Foundation without depending on each other.

- **`NetworkClientProtocol`** — abstracts HTTP networking so any peer layer can make network requests without depending on a concrete implementation. `syzygy-services-flutter` provides `HttpNetworkClient`.
- **`AuthProvider`** — abstracts authentication and token management. `syzygy-services-flutter` provides `TokenAuthProvider`.
- **`StorageProvider`** — abstracts local persistence. `syzygy-services-flutter` provides `SecureStorageProvider`.
- **`WebSocketProvider`** — abstracts WebSocket connections. `syzygy-services-flutter` provides `DartWebSocketProvider`.
- **`ConnectivityProvider`** — abstracts the online/offline state. `syzygy-services-flutter` implements it.
- **`LoggerProtocol`** — abstracts logging so all peer layers can log without depending on a specific logging framework.

## Platforms

| Platform | Min Version | Package Manager | Status |
|---|---|---|---|
| Flutter | Any (pure Dart 3.9+) | pub.dev | ✅ Supported |

## Requirements

- Dart 3.9+ (no Flutter SDK needed)

## Installation

```yaml
dependencies:
  syzygy_foundation_flutter: ^3.5.7
```

```dart
// Runtime
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

// Test support (test files only)
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter_testing.dart';
```

## Architecture

SyzygyFoundation exposes two libraries:

- **syzygy_foundation_flutter.dart** — runtime exports. Import in your app and library source files.
- **syzygy_foundation_flutter_testing.dart** — test support. Import in test files only.

**Depends on:** nothing

**Used by:** syzygy-ui-flutter, syzygy-core-flutter, syzygy-services-flutter, syzygy-ai-flutter

For the full ecosystem architecture see [syzygy-ecosystem.md](https://github.com/Syzygy-Hub/.github/blob/main/engineering/architecture/syzygy-ecosystem.md).

## API

### Primitives

- `SyzygyID<T>` — phantom-typed identifier preventing accidental ID mixing; `generate()` uses a secure random source
- `SyzygyPage<T>` / `PaginationRequest` — paginated data structures
- `SyzygyTimestamp` / `SyzygyDuration` / `TimeProvider` / `SystemTimeProvider` — cross-platform time primitives
- `ValidationResult` / `ValidationRule` — validation contract and result type
- `LoadState<T>` — screen state: `loading`, `loaded`, `empty` or `failed`; a refresh or failure keeps the last value. Two failed states are equal when the error `code` and `message` and the previous values are equal
- `appendPage` — joins the next `SyzygyPage<T>` onto a `LoadState<SyzygyPage<T>>`; a repeated, old or skipped page number leaves it unchanged
- `DateFormatting` / `SyzygyDateStyle` — date formatting contract (`short`, `medium`, `time`, `relative`); Foundation ships no implementation

### Contracts

**`NetworkClientProtocol`**

```dart
// Declared by the package; shown here for reference.
abstract class NetworkClientProtocol {
  Future<NetworkResponse> execute(NetworkRequest request);
  void dispose(); // cancels in-flight requests and releases resources
}
```

**`StorageProvider` / `StorageKey` / `StorageCodec`**

Asynchronous key-value persistence. The key knows how to convert its value, and the provider stores the encoded `String`.

```dart
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

class UriCodec extends StorageCodec<Uri> {
  const UriCodec();

  @override
  String encode(Uri value) => value.toString();

  @override
  Uri decode(String encoded) => Uri.parse(encoded);
}

const endpoint = StorageKey<Uri>('endpoint', UriCodec());

Future<void> remember(StorageProvider storage) async {
  final launches = StorageKey.integer('launches', defaultValue: 0);
  final count = await storage.get(launches) ?? 0;
  await storage.set(count + 1, launches);
  await storage.set(Uri.parse('https://example.com'), endpoint);
  await storage.remove(endpoint); // removing a missing key also succeeds
}
```

- `get` returns the stored value, else the key's `defaultValue`, else `null`.
- A value that cannot be decoded fails with a `SyzygyError` (`decoding_failed`); an encode failure uses `encoding_failed`.
- Built-in factories: `StorageKey.string`, `.integer`, `.decimal`, `.boolean`.
- Keys are equal when their identifiers are equal.

**`AuthProvider`**

```dart
// Declared by the package; shown here for reference.
abstract class AuthProvider {
  Stream<AuthState> get stateStream;
  AuthState get state;
  void authenticate(AuthToken token);
  Future<AuthToken> refresh(); // canonical refresh
  void signOut();
  bool canUseBiometric();
  Future<bool> authenticateWithBiometric(String reason);
  Future<bool> refreshToken(); // bool convenience form of refresh()
}
```

To observe auth state, read `state` for the current value and listen to `stateStream` for changes:

```dart
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

void observe(AuthProvider auth, void Function(bool signedIn) onChange) {
  onChange(auth.state.isAuthenticated);
  auth.stateStream.listen((state) => onChange(state.isAuthenticated));
}
```

**`ConnectivityProvider`**

```dart
// Declared by the package; shown here for reference.
abstract class ConnectivityProvider {
  Stream<ConnectivityState> get stateStream;
  ConnectivityState get state;
  bool get isConnected;
  void dispose(); // cancels subscriptions and releases resources
}
```

**`AnalyticsProvider` / `AnalyticsEvent` / `AnalyticsValue`**

Event properties and identify traits are both `Map<String, AnalyticsValue>`. A value is a string, integer, decimal, boolean, list or object; there is no null.

```dart
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

void report(AnalyticsProvider analytics) {
  analytics.identify('user-123', {
    'plan': const AnalyticsValue.string('pro'),
  });
  analytics.track(AnalyticsEvent(
    name: 'checkout',
    properties: const {
      'items': AnalyticsValue.integer(2),
      'total': AnalyticsValue.decimal(19.5),
      'gift': AnalyticsValue.boolean(false),
      'tags': AnalyticsValue.list([AnalyticsValue.string('new')]),
      'cart': AnalyticsValue.object({'id': AnalyticsValue.string('c1')}),
    },
  ));
}
```

**`WebSocketProvider`**

```dart
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

Future<void> chat(
  WebSocketProvider socket,
  void Function(String) onText,
) async {
  socket.messages.listen((message) {
    switch (message) {
      case WebSocketTextMessage(:final text):
        onText(text);
      case WebSocketBinaryMessage(:final data):
        onText('${data.length} bytes');
    }
  });
  await socket.connect('wss://example.com');
  await socket.sendText('hello');
  await socket.sendBinary([1, 2, 3]);
  await socket.disconnect(); // never triggers reconnection
  socket.dispose(); // releases everything; later connect fails
}
```

`connectionState` is the current value and `connectionStateStream` reports changes. Both streams stay open across `disconnect()` and close on `dispose()`. Sending while not connected, or connecting after `dispose()`, fails with a `WebSocketError` (`network_unavailable`).

**`LoggerProtocol` / `LogLevel` / `LogEntry`**

Structured logging contract.

**`DateFormatting` / `SyzygyDateStyle`**

Formats a `SyzygyTimestamp` as `short`, `medium`, `time` or `relative`. Contract only.

### Shared Types

- `SyzygyEnvironment` — debug / staging / production
- `SyzygyConfiguration` — app configuration contract
- `SyzygyBuildInfo` — consumer-injected build metadata
- `SyzygyVersion` — semantic version with comparison support

### Errors

**`SyzygyError`**

- `SyzygyError` — base error abstract class: `code`, `message`, `severity`, `underlyingError`
- `SyzygyErrorCode` — typed, extensible error codes
- `SyzygyErrorSeverity` — error severity levels
- `SyzygyStorageError` — storage conversion and platform failures
- `isRetryable` — on `SyzygyErrorCode` and `SyzygyError`; true for `server_error`, every `server_error_500` to `server_error_599`, `timeout` and `network_unavailable`

**`SyzygyFoundationError`**

A Dart `sealed class` hierarchy of `SyzygyError`s. Use in exhaustive `switch` expressions:

```dart
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

String describe(SyzygyFoundationError error) => switch (error) {
      FoundationNetworkError() => 'network-layer failure',
      FoundationAuthError() => 'authentication failure',
      FoundationNotFoundError() => 'resource not found',
      FoundationTimeoutError() => 'operation timed out',
      FoundationCancelledError() => 'operation cancelled',
      FoundationUnknownError() => 'unclassified error',
    };
```

| Subtype | Code | Severity |
|---|---|---|
| `FoundationNetworkError` | `network_unavailable` | error |
| `FoundationAuthError` | `unauthenticated` | error |
| `FoundationNotFoundError` | `not_found` | error |
| `FoundationTimeoutError` | `timeout` | error |
| `FoundationCancelledError` | `cancelled` | info |
| `FoundationUnknownError` | `unknown` | error |

Every subtype accepts an optional `message` and `underlying` original error.

### Testing Support

Import `syzygy_foundation_flutter_testing.dart` in test files only.

- `MockLogger`, `MockConnectivityProvider`, `MockAuthProvider`, `MockStorageProvider`, `MockNetworkClient`, `MockWebSocketProvider`
- `SpyAnalyticsProvider`
- `FixtureProvider`, `FixedTimeProvider`

## Usage

### Implementing a contract

```dart
import 'dart:io';
import 'dart:typed_data';

import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

class IoNetworkClient extends NetworkClientProtocol {
  final _client = HttpClient();

  @override
  Future<NetworkResponse> execute(NetworkRequest request) async {
    final outgoing = await _client.openUrl(
        request.method.value, Uri.parse(request.url));
    request.headers.forEach(outgoing.headers.set);
    final body = request.body;
    if (body != null) outgoing.add(body);
    final response = await outgoing.close();
    final bytes = BytesBuilder();
    await response.forEach(bytes.add);
    return NetworkResponse(
      statusCode: response.statusCode,
      data: bytes.takeBytes(),
    );
  }

  @override
  void dispose() => _client.close(force: true);
}
```

### Using a primitive

```dart
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

class User {}
class Post {}

void main() {
  final userId = SyzygyID.generate<User>();
  final postId = SyzygyID.generate<Post>();
  assert(userId.rawValue != postId.rawValue);
  // `userId` cannot be passed where a SyzygyID<Post> is expected.
}
```

### Using test support

```dart
import 'dart:typed_data';

import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter_testing.dart';
import 'package:test/test.dart';

void main() {
  test('execute returns queued response', () async {
    final client = MockNetworkClient();
    client.responses.add(NetworkResponse(statusCode: 200, data: Uint8List(0)));
    final result = await client.execute(const NetworkRequest(
      url: 'https://example.com',
      method: NetworkMethod.get,
    ));
    expect(result.statusCode, equals(200));
  });
}
```

## Platform Notes

- Async pattern: `Future`
- `SyzygyError` is an abstract class implementing `Exception`
- `SyzygyFoundationError` is a Dart `sealed class` (not an enum) — use exhaustive `switch` for compile-time coverage
- `ConnectivityProvider`: a contract only; `syzygy-services-flutter` ships `ReportedConnectivityProvider` and `PollingConnectivityProvider`, no native detector
- `SyzygyBuildInfo`: consumer-injected — populate at app startup

## Contributing

Contributions are welcome. Please follow the [Syzygy engineering standards](https://github.com/Syzygy-Hub/.github/tree/main/engineering/standards) when submitting pull requests.

### Linting

`lints: ^5.0.0` (pure Dart, no Flutter SDK required). `flutter_lints` was removed in v2.0.0. `analysis_options.yaml` is fetched from `Syzygy-Hub/.github` at CI runtime and is gitignored locally.

## Releases

Releases follow the Syzygy tag-push release flow:

1. Create a `release/X.X.X` branch
2. Bump the version in `syzygy.yml`, `pubspec.yaml`, the README badge, and `CHANGELOG.md`
3. Open a PR to `main` and wait for CI to pass
4. Merge the PR
5. Push the tag: `git tag X.X.X` and `git push origin X.X.X`
6. The tag push triggers the org-level release workflow which validates `syzygy.yml` matches the tag, extracts the CHANGELOG entry, publishes to pub.dev, and creates the GitHub Release

For the full release standard see the [Syzygy-Hub/.github release standard](https://github.com/Syzygy-Hub/.github/blob/main/engineering/standards/release-standard.md).

### Upgrading from 3.0.0

See the "Migration from 3.0.0" list in [CHANGELOG.md](CHANGELOG.md).

## License

MIT. Copyright (c) 2026 [Ayush Kumar Sethi](https://github.com/aks5686). See [LICENSE](LICENSE).

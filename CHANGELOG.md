# Changelog

All notable changes to `syzygy-foundation-flutter` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

## [3.5.7] - 2026-12-31

### Changed
- Minimum Dart raised to 3.9.

### Added
- `LoadState<T>` (`LoadStateLoading`, `LoadStateLoaded`, `LoadStateEmpty`, `LoadStateFailed`)
- `appendPage` to join paged results onto a `LoadState<SyzygyPage<T>>`
- `isRetryable` on `SyzygyErrorCode` and `SyzygyError`, as extensions
- `DateFormatting` contract with `SyzygyDateStyle`; no implementation is shipped

### Fixed
- Two failed `LoadState`s are equal when the error `code` and `message` and the previous values are equal; before, the error was compared by identity
- `isRetryable` is also true for `server_error_500` to `server_error_599`

## [3.5.0] - 2026-12-25

### Added
- `StorageCodec<T>` with `StringStorageCodec`, `IntStorageCodec`, `DoubleStorageCodec`, `BoolStorageCodec`; `StorageKey.string`, `.integer`, `.decimal`, `.boolean`
- `SyzygyStorageError`
- `AnalyticsValue` (string, integer, decimal, boolean, list, object)
- WebSocket contract: `WebSocketProvider`, `WebSocketConnectionState`, `WebSocketMessage`, `WebSocketError`; `MockWebSocketProvider` in the testing library
- `SystemTimeProvider`

### Changed
- **Breaking:** storage is asynchronous and converts through the key's codec
- **Breaking:** analytics properties and traits are `Map<String, AnalyticsValue>`
- **Breaking:** `SyzygyFoundationError` is a `SyzygyError`; its subtypes are renamed
- **Breaking:** `Page` renamed to `SyzygyPage`
- `refresh()` documented as the canonical refresh and `refreshToken()` as the `bool` convenience

### Fixed
- `SyzygyID.generate()` uses `Random.secure()`
- `SyzygyVersion.current` is 3.5.0 (was 2.0.0) and is tested against `syzygy.yml`
- Equality of `NetworkRequest`, `NetworkResponse`, `AnalyticsEvent` and `SyzygyPage` compares bodies, headers, properties and items deeply
- README install line, contract descriptions and snippets

### Migration from 3.0.0

1. `Page` is now `SyzygyPage`.
   - Before: `Page<User>(items: users, totalCount: 2, pageNumber: 1, pageSize: 20)`
   - After: `SyzygyPage<User>(items: users, totalCount: 2, pageNumber: 1, pageSize: 20)`
2. Foundation errors are renamed: `NetworkError`, `AuthenticationError`, `NotFoundError`, `TimeoutError`, `CancelledError`, `UnknownError` become `FoundationNetworkError`, `FoundationAuthError`, `FoundationNotFoundError`, `FoundationTimeoutError`, `FoundationCancelledError`, `FoundationUnknownError`.
   - Before: `throw const NetworkError();`
   - After: `throw const FoundationNetworkError();`
3. `StorageKey` requires a codec.
   - Before: `const StorageKey<String>('token')`
   - After: `StorageKey.string('token')` or `const StorageKey('token', StringStorageCodec())`
4. `StorageProvider` methods return futures. Implementations persist `key.encode(value)` and read with `key.decode(stored)`.
   - Before: `final token = storage.get(key); storage.set('abc', key);`
   - After: `final token = await storage.get(key); await storage.set('abc', key);`
5. `MockStorageProvider.storage` holds encoded strings.
   - Before: `expect(storage.storage['count'], 1);`
   - After: `expect(storage.storage['count'], '1');`
6. Analytics values are typed; null is not allowed (omit the key). Affects `AnalyticsEvent.properties`, `AnalyticsProvider.identify` and `SpyAnalyticsProvider`.
   - Before: `identify('u1', {'plan': 'pro', 'age': 30})`
   - After: `identify('u1', {'plan': const AnalyticsValue.string('pro'), 'age': const AnalyticsValue.integer(30)})`
7. Equality is now by content.
   - Before: two responses with the same status code and headers map but different `data` were equal
   - After: they are equal only if `data` holds the same bytes too
8. The WebSocket contract now lives in Foundation. Code with its own `WebSocketProvider` or `WebSocketConnectionState` should drop them and use these.
   - Before: `await socket.sendBytes(data);`
   - After: `await socket.sendBinary(data);`
9. Sending while not connected, or connecting after `dispose()`, fails with `WebSocketError`.
   - Before: `on StateError catch (e)`
   - After: `on WebSocketError catch (e)`

## [3.0.0] - 2026-10-01

### Changed
- CI migrated from inline workflow to Syzygy-Hub reusable workflow (`flutter-ci.yml`)

## [2.0.0] - 2026-09-29

### Added
- `dispose()` added to `NetworkClientProtocol` abstract class — cancels in-flight requests and releases resources (**breaking**)
- `dispose()` added to `ConnectivityProvider` abstract class — aligns contract with `MockConnectivityProvider` implementation (**breaking**)
- `canUseBiometric()` added to `AuthProvider` — returns `true` if biometric authentication is available and enrolled (**breaking**)
- `authenticateWithBiometric(String reason)` added to `AuthProvider` — triggers system biometric prompt; returns `true` on success (**breaking**)
- `refreshToken()` added to `AuthProvider` — silently refreshes the current session token; returns `true` on success (**breaking**)
- `SyzygyFoundationError` — new `sealed class` error hierarchy with six subtypes: `NetworkError`, `AuthenticationError`, `NotFoundError`, `TimeoutError`, `CancelledError`, `UnknownError`; all implement `Exception` (**breaking**)
- `test/contracts/contract_v2_test.dart` — test coverage for all v2.0.0 additions

### Changed
- Replaced `flutter_lints` dev dependency with pure-Dart `lints: ^5.0.0` — eliminates analyzer errors on cold run (Flutter SDK no longer required to resolve lints) (**breaking** for consumers extending `package:flutter_lints/flutter.yaml`)
- `analysis_options.yaml` updated to `include: package:lints/recommended.yaml`; Flutter-only lint rules (`prefer_const_constructors`, `avoid_unnecessary_containers`, `sized_box_for_whitespace`) removed
- CI workflow migrated to pure-Dart toolchain — `dart analyze` and `dart test` replace `flutter analyze` and `flutter test`; `analysis_options.yaml` is fetched from `Syzygy-Hub/.github` at CI runtime and is gitignored locally

### Breaking Changes Summary
- `NetworkClientProtocol` — `dispose()` must be implemented by all concrete subclasses
- `ConnectivityProvider` — `dispose()` must be implemented by all concrete subclasses
- `AuthProvider` — `canUseBiometric()`, `authenticateWithBiometric(String reason)`, and `refreshToken()` must be implemented by all concrete subclasses
- `SyzygyFoundationError` — new sealed hierarchy in error-handling switch expressions must now be exhaustive
- `flutter_lints` removed — update `analysis_options.yaml` includes if extending Flutter-specific lint rules

---

## [1.2.0] - 2026-09-18

### Fixed
- Restored missing doc comment on `NetworkClientProtocol`
- Removed stray blank line in `AuthProvider`

### Changed
- CI: Flutter channel pinned to stable, version 3.44.8

---

## [1.1.0] — 2026-09-03

### Changed
- Ecosystem repositioned as AI-enabled cross-platform engineering framework for mobile, web and enterprise
- CI workflow refactored — inline release job removed, release now handled by org-level tag-push workflow
- Lint configuration migrated to `Syzygy-Hub/.github/engineering/tooling/`
- Lint step reordered to run before build and test
- README updated with ecosystem architecture, shared contracts documentation, and release process

### Added
- `syzygy.yml` confirmed as canonical version source of truth
- Shared contracts section documenting `NetworkClientProtocol`, `AuthProvider`, `StorageProvider`, `LoggerProtocol`

---

## [1.0.0] - 2026-08-06

### Added

#### Primitives
- `SyzygyID<T>` — generic typed identifier wrapping a UUID string; value equality; `generate()` factory
- `SyzygyPage<T>` — paginated result wrapper with `hasNextPage`, `hasPreviousPage`, `isEmpty`, `totalPages`
- `PaginationRequest` — page number, page size, optional cursor; defaults to page 1, size 20
- `SyzygyTimestamp` — immutable millisecond-precision Unix-epoch instant; `Comparable`; `toDateTime()`; `now()` factory
- `SyzygyDuration` — immutable millisecond-precision duration; `.fromSeconds`, `.fromMinutes`, `.fromHours` factories
- `TimeProvider` — abstract class for injectable clock abstraction
- `ValidationResult` — `Valid` / `Invalid(messages)` sealed class; `isValid` computed property; `ValidationResultX` extension
- `ValidationRule<T>` — abstract single-method validation contract

#### Contracts — Network
- `NetworkMethod` — `get`, `post`, `put`, `patch`, `delete`, `head` enum
- `NetworkRequest` — outgoing request value type; `Uint8List` body
- `NetworkResponse` — incoming response value type; `isSuccess`, `isClientError`, `isServerError`
- `NetworkClientProtocol` — abstract `Future<NetworkResponse> execute(NetworkRequest)` method

#### Contracts — Storage
- `StorageKey<T>` — typed key with `identifier` and optional `defaultValue`
- `StorageProvider` — abstract `get`/`set`/`remove`/`clear` with serializer/deserializer callbacks

#### Contracts — Auth
- `AuthToken` — access token, optional refresh token, optional expiry; `isExpired` computed property
- `AuthState` — sealed class: `Unauthenticated`, `Authenticated`, `AuthExpired`, `Refreshing`; `AuthStateX` extension
- `AuthProvider` — `Stream<AuthState>` + `authenticate`, `refresh`, `signOut` abstract methods

#### Contracts — Analytics
- `AnalyticsEvent` — named event with `Map<String, Object?>` properties and timestamp
- `AnalyticsProvider` — abstract `track`, `identify`, `reset` contract

#### Contracts — Logging
- `LogLevel` — `debug`, `info`, `warning`, `error`, `critical` enum
- `LogEntry` — structured entry with level, message, timestamp, `Map<String, String>` metadata, optional `Exception`
- `LoggerProtocol` — abstract `log(entry)` + `debug`, `info`, `warning`, `error`, `critical` convenience methods

#### Contracts — Connectivity
- `ConnectivityState` — `connected`, `disconnected`, `unknown` sealed class with `isConnected`
- `ConnectivityProvider` — abstract `Stream<ConnectivityState>` + `isConnected` snapshot

#### Shared Types
- `SyzygyEnvironment` — `debug`, `staging`, `production` sealed class; `isDebug`, `isProduction`
- `SyzygyConfiguration` — abstract top-level app configuration
- `SyzygyBuildInfo` — consumer-injected app metadata (name, bundle ID, build number, version)
- `SyzygyVersion` — semantic version value type; `Comparable`; `SyzygyVersion.current` = `1.0.0`

#### Errors
- `SyzygyErrorSeverity` — `info`, `warning`, `error`, `critical` enum
- `SyzygyErrorCode` — typed error code; predefined: `unknown`, `cancelled`, `timeout`, `unauthenticated`, `forbidden`, `notFound`, `serverError`, `networkUnavailable`, `decodingFailed`, `encodingFailed`
- `SyzygyError` — abstract class implementing `Exception`; `code`, `message`, `severity`, `underlyingError`

#### Testing (`syzygy_foundation_flutter_testing.dart` — `dev_dependencies` only)
- `MockLogger` — records `LogEntry` instances; filterable by `LogLevel`; `clear()`
- `MockConnectivityProvider` — `StreamController`-backed; `setState()` for test control
- `MockAuthProvider` — tracks `refreshCallCount`, `signOutCallCount`; configurable `refreshResult`
- `MockStorageProvider` — in-memory map; accessible for direct assertions
- `MockNetworkClient` — FIFO response queue; `requests` list; configurable `error`
- `SpyAnalyticsProvider` — records `trackedEvents`, `identifiedUsers`, `resetCallCount`; `eventsNamed` filter
- `FixtureProvider<T>` — abstract fixture factory protocol
- `FixedTimeProvider` — deterministic `TimeProvider` with mutable `fixedTime`

#### Repository
- `syzygy.yml` manifest added

### Changed
- CI lint step now fetches `analysis_options.yaml` from `Syzygy-Hub/.github/main/engineering/tooling/flutter/`
- CI coverage step added: `flutter test --coverage` + lcov line coverage summary written to `GITHUB_STEP_SUMMARY`
- README rewritten to Syzygy engineering standard

[Unreleased]: https://github.com/Syzygy-Hub/syzygy-foundation-flutter/compare/3.5.7...HEAD
[3.5.7]: https://github.com/Syzygy-Hub/syzygy-foundation-flutter/compare/3.5.0...3.5.7
[3.5.0]: https://github.com/Syzygy-Hub/syzygy-foundation-flutter/compare/3.0.0...3.5.0
[3.0.0]: https://github.com/Syzygy-Hub/syzygy-foundation-flutter/compare/2.0.0...3.0.0
[2.0.0]: https://github.com/Syzygy-Hub/syzygy-foundation-flutter/compare/1.2.0...2.0.0
[1.2.0]: https://github.com/Syzygy-Hub/syzygy-foundation-flutter/compare/1.1.0...1.2.0
[1.1.0]: https://github.com/Syzygy-Hub/syzygy-foundation-flutter/compare/1.0.0...1.1.0
[1.0.0]: https://github.com/Syzygy-Hub/syzygy-foundation-flutter/releases/tag/1.0.0

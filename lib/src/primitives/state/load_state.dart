import '../../errors/syzygy_error.dart';
import '../../internal/deep_equality.dart';

/// The state of something that is loaded, such as the data behind a screen.
///
/// One of [LoadStateLoading], [LoadStateLoaded], [LoadStateEmpty] or
/// [LoadStateFailed]. A refresh keeps the last value: see [startLoading] and
/// [fail]. Equality compares values deeply; two
/// errors are equal when their `code` and `message` are equal.
sealed class LoadState<T> {
  const LoadState._();

  /// A new state: loading, with no previous value.
  const factory LoadState() = LoadStateLoading<T>;

  const factory LoadState.loading({T? previous}) = LoadStateLoading<T>;
  const factory LoadState.loaded(T value) = LoadStateLoaded<T>;
  const factory LoadState.empty() = LoadStateEmpty<T>;
  const factory LoadState.failed(SyzygyError error, {T? previous}) =
      LoadStateFailed<T>;

  /// The loaded value, else the previous one, else null.
  T? get value => switch (this) {
        LoadStateLoaded<T>(:final value) => value,
        LoadStateLoading<T>(:final previous) => previous,
        LoadStateFailed<T>(:final previous) => previous,
        LoadStateEmpty<T>() => null,
      };

  /// The error when failed, else null.
  SyzygyError? get error => null;

  /// True only while loading.
  bool get isLoading => this is LoadStateLoading<T>;

  /// Loading again, keeping [value] as the previous value.
  LoadState<T> startLoading() => LoadState<T>.loading(previous: value);

  /// The state after a successful load. Pass [isEmpty] when [newValue] holds
  /// nothing to show.
  LoadState<T> succeed(T newValue, {bool isEmpty = false}) =>
      isEmpty ? LoadState<T>.empty() : LoadState<T>.loaded(newValue);

  /// Failed with [error], keeping [value] as the previous value.
  LoadState<T> fail(SyzygyError error) =>
      LoadState<T>.failed(error, previous: value);

  /// The same state and error with the value or previous value transformed.
  LoadState<R> map<R>(R Function(T value) transform) {
    R? convert(T? value) => value == null ? null : transform(value);
    return switch (this) {
      LoadStateLoaded<T>(:final value) => LoadState<R>.loaded(transform(value)),
      LoadStateLoading<T>(:final previous) =>
        LoadState<R>.loading(previous: convert(previous)),
      LoadStateFailed<T>(:final error, :final previous) =>
        LoadState<R>.failed(error, previous: convert(previous)),
      LoadStateEmpty<T>() => LoadState<R>.empty(),
    };
  }
}

/// A load is in progress. [previous] is the value from before, if any.
final class LoadStateLoading<T> extends LoadState<T> {
  final T? previous;
  const LoadStateLoading({this.previous}) : super._();

  @override
  bool operator ==(Object other) =>
      other is LoadStateLoading<T> && deepEquals(previous, other.previous);

  @override
  int get hashCode => Object.hash(LoadStateLoading, deepHash(previous));

  @override
  String toString() => 'LoadState.loading(previous: $previous)';
}

/// Loaded successfully.
final class LoadStateLoaded<T> extends LoadState<T> {
  @override
  final T value;
  const LoadStateLoaded(this.value) : super._();

  @override
  bool operator ==(Object other) =>
      other is LoadStateLoaded<T> && deepEquals(value, other.value);

  @override
  int get hashCode => Object.hash(LoadStateLoaded, deepHash(value));

  @override
  String toString() => 'LoadState.loaded($value)';
}

/// Loaded successfully, with nothing to show.
final class LoadStateEmpty<T> extends LoadState<T> {
  const LoadStateEmpty() : super._();

  @override
  bool operator ==(Object other) => other is LoadStateEmpty<T>;

  @override
  int get hashCode => (LoadStateEmpty).hashCode;

  @override
  String toString() => 'LoadState.empty';
}

/// The load failed. [previous] is the value from before, if any.
final class LoadStateFailed<T> extends LoadState<T> {
  @override
  final SyzygyError error;
  final T? previous;
  const LoadStateFailed(this.error, {this.previous}) : super._();

  @override
  bool operator ==(Object other) =>
      other is LoadStateFailed<T> &&
      error.code == other.error.code &&
      error.message == other.error.message &&
      deepEquals(previous, other.previous);

  @override
  int get hashCode => Object.hash(
        LoadStateFailed,
        error.code,
        error.message,
        deepHash(previous),
      );

  @override
  String toString() => 'LoadState.failed($error, previous: $previous)';
}

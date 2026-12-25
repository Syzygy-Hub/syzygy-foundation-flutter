import 'dart:typed_data';

/// Structural equality for lists, sets, maps and typed data, recursively.
bool deepEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !deepEquals(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is Set && b is Set) {
    return a.length == b.length && a.containsAll(b);
  }
  return a == b;
}

/// Hash code consistent with [deepEquals].
int deepHash(Object? value) {
  if (value is Uint8List) return Object.hashAll(value);
  if (value is List) return Object.hashAll(value.map(deepHash));
  if (value is Set) return Object.hashAllUnordered(value);
  if (value is Map) {
    return Object.hashAllUnordered(
      value.entries.map((e) => Object.hash(e.key, deepHash(e.value))),
    );
  }
  return value.hashCode;
}

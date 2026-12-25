import '../../internal/deep_equality.dart';

/// A value attached to an analytics event property or user trait.
///
/// One of: string, integer, decimal, boolean, list or object. There is no null
/// value; omit the key instead. Equality is deep.
sealed class AnalyticsValue {
  const AnalyticsValue();

  const factory AnalyticsValue.string(String value) = AnalyticsString;
  const factory AnalyticsValue.integer(int value) = AnalyticsInteger;
  const factory AnalyticsValue.decimal(double value) = AnalyticsDecimal;
  const factory AnalyticsValue.boolean(bool value) = AnalyticsBoolean;
  const factory AnalyticsValue.list(List<AnalyticsValue> value) = AnalyticsList;
  const factory AnalyticsValue.object(Map<String, AnalyticsValue> value) =
      AnalyticsObject;

  /// The wrapped Dart value. Lists and objects still hold [AnalyticsValue]s.
  Object get value;

  @override
  bool operator ==(Object other) =>
      other is AnalyticsValue &&
      other.runtimeType == runtimeType &&
      deepEquals(value, other.value);

  @override
  int get hashCode => Object.hash(runtimeType, deepHash(value));

  @override
  String toString() => '$value';
}

final class AnalyticsString extends AnalyticsValue {
  @override
  final String value;
  const AnalyticsString(this.value);
}

final class AnalyticsInteger extends AnalyticsValue {
  @override
  final int value;
  const AnalyticsInteger(this.value);
}

final class AnalyticsDecimal extends AnalyticsValue {
  @override
  final double value;
  const AnalyticsDecimal(this.value);
}

final class AnalyticsBoolean extends AnalyticsValue {
  @override
  final bool value;
  const AnalyticsBoolean(this.value);
}

final class AnalyticsList extends AnalyticsValue {
  @override
  final List<AnalyticsValue> value;
  const AnalyticsList(this.value);
}

final class AnalyticsObject extends AnalyticsValue {
  @override
  final Map<String, AnalyticsValue> value;
  const AnalyticsObject(this.value);
}

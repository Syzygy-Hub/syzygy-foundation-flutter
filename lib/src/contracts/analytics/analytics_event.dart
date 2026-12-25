import '../../internal/deep_equality.dart';
import '../../primitives/time/syzygy_timestamp.dart';
import 'analytics_value.dart';

/// A named analytics event with typed properties.
///
/// Equality compares [name], [timestamp] and [properties] (deeply).
class AnalyticsEvent {
  final String name;
  final Map<String, AnalyticsValue> properties;
  final SyzygyTimestamp timestamp;

  AnalyticsEvent({
    required this.name,
    this.properties = const {},
    SyzygyTimestamp? timestamp,
  }) : timestamp = timestamp ?? SyzygyTimestamp.now();

  @override
  bool operator ==(Object other) =>
      other is AnalyticsEvent &&
      name == other.name &&
      timestamp == other.timestamp &&
      deepEquals(properties, other.properties);

  @override
  int get hashCode => Object.hash(name, timestamp, deepHash(properties));
}

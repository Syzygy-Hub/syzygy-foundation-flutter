import 'analytics_event.dart';
import 'analytics_value.dart';

/// Abstract analytics contract.
abstract class AnalyticsProvider {
  void track(AnalyticsEvent event);
  void identify(String userId, Map<String, AnalyticsValue> traits);
  void reset();
}

import 'syzygy_duration.dart';
import 'syzygy_timestamp.dart';
import 'time_provider.dart';

/// [TimeProvider] backed by the system clock.
class SystemTimeProvider implements TimeProvider {
  const SystemTimeProvider();

  @override
  SyzygyTimestamp now() => SyzygyTimestamp.now();

  @override
  SyzygyDuration since(SyzygyTimestamp timestamp) =>
      SyzygyDuration.fromMilliseconds(
        now().millisecondsSinceEpoch - timestamp.millisecondsSinceEpoch,
      );
}

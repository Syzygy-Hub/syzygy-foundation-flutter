import '../../primitives/time/syzygy_timestamp.dart';

/// How [DateFormatting] writes a timestamp.
enum SyzygyDateStyle {
  /// A compact date.
  short,

  /// A date with the month named.
  medium,

  /// The time of day.
  time,

  /// Relative to now, such as "5 minutes ago".
  relative,
}

/// Turns timestamps into display text. Foundation ships no implementation.
abstract class DateFormatting {
  /// Formats [timestamp] in [style]. [now] is used by
  /// [SyzygyDateStyle.relative] only, so results can be tested.
  String format({
    required SyzygyTimestamp timestamp,
    required SyzygyDateStyle style,
    required SyzygyTimestamp now,
  });
}

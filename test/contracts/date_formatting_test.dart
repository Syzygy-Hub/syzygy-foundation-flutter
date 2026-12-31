import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:test/test.dart';

class _Recording extends DateFormatting {
  @override
  String format({
    required SyzygyTimestamp timestamp,
    required SyzygyDateStyle style,
    required SyzygyTimestamp now,
  }) =>
      '${style.name} ${timestamp.millisecondsSinceEpoch} '
      '${now.millisecondsSinceEpoch}';
}

void main() {
  test('has the four styles', () {
    expect(SyzygyDateStyle.values.map((s) => s.name),
        ['short', 'medium', 'time', 'relative']);
  });

  test('an implementation receives timestamp, style and now', () {
    final DateFormatting formatting = _Recording();
    expect(
      formatting.format(
        timestamp: const SyzygyTimestamp(1),
        style: SyzygyDateStyle.relative,
        now: const SyzygyTimestamp(2),
      ),
      'relative 1 2',
    );
  });
}

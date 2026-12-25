import 'dart:io';

import 'package:test/test.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

void main() {
  group('SyzygyVersion', () {
    test('toString without prerelease', () {
      expect(const SyzygyVersion(1, 2, 3).toString(), '1.2.3');
    });

    test('toString with prerelease', () {
      expect(
        const SyzygyVersion(1, 0, 0, prerelease: 'beta').toString(),
        '1.0.0-beta',
      );
    });

    test('compareTo', () {
      const a = SyzygyVersion(1, 0, 0);
      const b = SyzygyVersion(2, 0, 0);
      expect(a.compareTo(b), isNegative);
    });

    test('version.matches-manifest', () {
      String versionIn(String path) =>
          RegExp(r'^version:\s*(\S+)', multiLine: true)
              .firstMatch(File(path).readAsStringSync())!
              .group(1)!;

      expect(SyzygyVersion.current.toString(), versionIn('syzygy.yml'));
      expect(SyzygyVersion.current.toString(), versionIn('pubspec.yaml'));
    });
  });
}

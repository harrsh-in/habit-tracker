import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/app_update/is_older_version.dart';

void main() {
  for (final (version, minimumVersion, isOlder) in [
    ('3.0.0', '3.0.0', false),
    ('2.9.9', '3.0.0', true),
    ('3.0.0', '3.0.1', true),
    ('3.2.0', '3.10.0', true),
    ('4.0.0', '3.9.9', false),
    // Build metadata does not count.
    ('3.0.0+4', '3.0.0', false),
    ('2.0.0+9', '3.0.0+1', true),
    // No version is never older.
    ('', '3.0.0', false),
    ('3.0', '3.0.1', false),
    ('v1.0.0', '3.0.0', false),
    ('1.0.0', 'latest', false),
  ]) {
    test('"$version" below "$minimumVersion" is $isOlder', () {
      expect(isOlderVersion(version, minimumVersion), isOlder);
    });
  }
}

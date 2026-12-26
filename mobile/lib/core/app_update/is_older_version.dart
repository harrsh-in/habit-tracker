// `x.y.z`, as the `version` of pubspec.yaml before its build number.
final _versionPattern = RegExp(r'^\d+\.\d+\.\d+$');

/// Whether [version] comes before [minimumVersion].
///
/// Build metadata after a "+" does not count. A text that is no version is never older, so a wrong answer locks nobody out. The server has the same rule (`api/src/lib/version.ts`).
bool isOlderVersion(String version, String minimumVersion) {
  final currentParts = _partsOf(version);
  final minimumParts = _partsOf(minimumVersion);
  if (currentParts == null || minimumParts == null) return false;
  for (final (position, part) in currentParts.indexed) {
    final gap = part.compareTo(minimumParts[position]);
    if (gap != 0) return gap < 0;
  }
  return false;
}

List<int>? _partsOf(String version) {
  final release = version.split('+').first;
  return _versionPattern.hasMatch(release)
      ? release.split('.').map(int.parse).toList()
      : null;
}

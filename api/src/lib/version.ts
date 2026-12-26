// `x.y.z`, as the `version` of `mobile/pubspec.yaml` before its build number.
export const versionPattern = /^\d+\.\d+\.\d+$/u;

// Without the build metadata after a "+".
function partsOf(version: string): number[] | undefined {
  const [release = ''] = version.split('+', 1);
  return versionPattern.test(release)
    ? release.split('.').map(Number)
    : undefined;
}

// True when [version] comes before [minimum]. Build metadata does not count, and a text that is no version is never older, so it locks nobody out. The app has the same rule (`mobile/lib/core/app_update/is_older_version.dart`).
export function isOlderVersion(version: string, minimum: string): boolean {
  const [current, oldest] = [partsOf(version), partsOf(minimum)];
  if (!current || !oldest) return false;
  const gap = current
    .map((part, index) => part - (oldest[index] ?? 0))
    .find((part) => part !== 0);
  return (gap ?? 0) < 0;
}

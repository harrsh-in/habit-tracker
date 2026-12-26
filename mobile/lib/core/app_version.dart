import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

// "1.0.0", the `version` of pubspec.yaml.
final appVersionProvider = FutureProvider(
  (_) async => (await PackageInfo.fromPlatform()).version,
);

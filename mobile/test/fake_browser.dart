import 'package:flutter/services.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

// Takes the links the app opens.
class FakeBrowser extends UrlLauncherPlatform {
  final opened = <String>[];
  // False when no app takes the link.
  bool canOpen = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    if (!canOpen) throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    return true;
  }
}

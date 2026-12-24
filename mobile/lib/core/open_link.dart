import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

// Opens [address] in another app, or shows [failedMessage] when no app takes it.
Future<void> openLink(
  ScaffoldMessengerState messenger,
  Uri address, {
  required String failedMessage,
}) async {
  try {
    if (await launchUrl(address, mode: LaunchMode.externalApplication)) return;
  } on PlatformException {
    // Android throws when no app takes the address.
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(failedMessage)));
}

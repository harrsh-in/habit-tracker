import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Values in the Android Keystore. By default the plugin erases everything after a Keystore error. A new database key could never open the old file, so a failed read must stay an error that can pass.
const secureStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(resetOnError: false),
);

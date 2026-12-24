import 'package:material_ui/material_ui.dart';

// Shows [message] in a snackbar, in place of an open one.
void tell(ScaffoldMessengerState messenger, String message) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));

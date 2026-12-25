import 'package:material_ui/material_ui.dart';

// Whether the screen or sheet of [context] is the open one. False when another one, such as a dialog, is over it or when it is closing already: a pop would then close the wrong one.
bool isOnTop(BuildContext context) =>
    ModalRoute.of(context)?.isCurrent ?? false;

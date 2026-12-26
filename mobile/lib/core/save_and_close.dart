import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/is_on_top.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/usage_data/collection.dart';

// The Save and Delete of a form: one write at a time, then the form closes. A failure stays on the form in [saveError], as a sheet would cover a snackbar.
mixin SaveAndClose<T extends StatefulWidget> on State<T> {
  var isSaving = false;
  String? saveError;

  Future<void> saveAndClose(Future<void> Function() write) async {
    if (isSaving || !mounted) return;
    isSaving = true;
    setState(() => saveError = null);
    try {
      await write();
      if (mounted && isOnTop(context)) Navigator.pop(context);
    } on Exception catch (error, stack) {
      reportError(error, stack);
      if (mounted) setState(() => saveError = saveFailedMessage);
    } finally {
      isSaving = false;
    }
  }
}

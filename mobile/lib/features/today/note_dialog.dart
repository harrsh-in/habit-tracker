import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';

const addNoteLabel = 'Add note ...';

// Returns the new note (empty clears it), or null when cancelled.
Future<String?> showNoteDialog(BuildContext context, {String? initial}) =>
    showDialog<String>(context: context, builder: (_) => _NoteDialog(initial));

class _NoteDialog extends StatefulWidget {
  const _NoteDialog(this.initial);

  final String? initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DialogFrame(
    title: 'Note',
    confirmLabel: 'Save',
    onConfirm: () => Navigator.pop(context, _controller.text.trim()),
    child: Padding(
      padding: const EdgeInsets.all(sidePadding),
      child: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 4,
        minLines: 1,
        maxLength: noteMaxLength,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: addNoteLabel),
      ),
    ),
  );
}

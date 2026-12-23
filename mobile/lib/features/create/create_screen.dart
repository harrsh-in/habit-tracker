import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/widgets/leave_button.dart';
import 'package:nudge/features/create/action_form.dart';

// The form as a whole screen: a close button and a heading that follows the chosen type.
class CreateScreen extends StatefulWidget {
  const CreateScreen({required this.kind, this.item, super.key});

  final ActionKind kind;
  // The item to edit. Null creates a new one.
  final ActionItem? item;

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  late ActionKind _kind = widget.kind;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const LeaveButton(isClose: true),
      title: Text(
        '${widget.item == null ? 'New' : 'Edit'} ${_kind.label.toLowerCase()}',
      ),
    ),
    body: ActionForm(
      kind: widget.kind,
      item: widget.item,
      onKindChanged: (kind) => setState(() => _kind = kind),
    ),
  );
}

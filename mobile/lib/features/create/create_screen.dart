import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/features/create/action_form.dart';
import 'package:material_ui/material_ui.dart';

// The form as a whole screen: a close button and a heading that follows the chosen type.
class CreateScreen extends StatefulWidget {
  const CreateScreen({required this.kind, this.item, super.key});

  final String kind;
  // The item to edit. Null creates a new one.
  final ActionItem? item;

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  late String _kind = widget.kind;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const CloseButton(),
      title: Text(
        '${widget.item == null ? 'New' : 'Edit'} ${creatableKinds[_kind]!.toLowerCase()}',
      ),
    ),
    body: ActionForm(
      kind: widget.kind,
      item: widget.item,
      onKindChanged: (kind) => setState(() => _kind = kind),
    ),
  );
}

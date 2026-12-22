import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:habit_tracker/core/widgets/option_row.dart';
import 'package:material_ui/material_ui.dart';

Future<Set<int>?> showWeekdayDialog(BuildContext context, Set<int> initial) =>
    showDialog<Set<int>>(
      context: context,
      builder: (_) => _WeekdayDialog(initial),
    );

class _WeekdayDialog extends StatefulWidget {
  const _WeekdayDialog(this.initial);

  final Set<int> initial;

  @override
  State<_WeekdayDialog> createState() => _WeekdayDialogState();
}

class _WeekdayDialogState extends State<_WeekdayDialog> {
  late final _picked = {...widget.initial};

  @override
  Widget build(BuildContext context) => DialogFrame(
    title: 'Days of the week',
    onConfirm: () => Navigator.pop(context, _picked),
    child: Column(
      children: [
        for (final (index, name) in weekdayNames.indexed)
          OptionRow(
            multi: true,
            label: name,
            selected: _picked.contains(index + 1),
            onTap: () => setState(
              () => _picked.remove(index + 1) || _picked.add(index + 1),
            ),
          ),
      ],
    ),
  );
}

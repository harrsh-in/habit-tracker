import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/date_tile.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';

Future<Set<int>?> showMonthDatesDialog(
  BuildContext context,
  Set<int> initial,
) => showDialog<Set<int>>(
  context: context,
  builder: (_) => _MonthDatesDialog(initial),
);

class _MonthDatesDialog extends StatefulWidget {
  const _MonthDatesDialog(this.initial);

  final Set<int> initial;

  @override
  State<_MonthDatesDialog> createState() => _MonthDatesDialogState();
}

class _MonthDatesDialogState extends State<_MonthDatesDialog> {
  late final _picked = {...widget.initial};

  @override
  Widget build(BuildContext context) => DialogFrame(
    title: 'Dates of the month',
    onConfirm: () => Navigator.pop(context, _picked),
    child: GridView.count(
      crossAxisCount: DateTime.daysPerWeek,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(space12),
      children: [
        for (final date in [
          ...List.generate(31, (index) => index + 1),
          lastDay,
        ])
          DateTile(
            selected: _picked.contains(date),
            margin: const EdgeInsets.all(space2),
            onTap: () =>
                setState(() => _picked.remove(date) || _picked.add(date)),
            child: Text(monthDateLabel(date), style: hintStyle),
          ),
      ],
    ),
  );
}

import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:material_ui/material_ui.dart';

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
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DialogFrame(
      title: 'Dates of the month',
      onConfirm: () => Navigator.pop(context, _picked),
      child: GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        children: [
          for (final d in [...List.generate(31, (i) => i + 1), lastDay])
            Semantics(
              button: true,
              selected: _picked.contains(d),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    setState(() => _picked.remove(d) || _picked.add(d)),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _picked.contains(d)
                        ? colors.highlightSoft
                        : Colors.transparent,
                  ),
                  child: Center(
                    child: Text(
                      d == lastDay ? 'Last' : '$d',
                      style: rowStyle.copyWith(
                        fontSize: 13,
                        color: _picked.contains(d)
                            ? colors.highlight
                            : colors.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

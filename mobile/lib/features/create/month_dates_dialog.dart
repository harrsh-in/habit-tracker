import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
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
        padding: const EdgeInsets.all(space16),
        mainAxisSpacing: space4,
        crossAxisSpacing: space4,
        children: [
          for (final date in [
            ...List.generate(31, (index) => index + 1),
            lastDay,
          ])
            Semantics(
              button: true,
              selected: _picked.contains(date),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    setState(() => _picked.remove(date) || _picked.add(date)),
                child: AnimatedContainer(
                  duration: fadeDuration,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _picked.contains(date)
                        ? colors.highlightSoft
                        : Colors.transparent,
                  ),
                  child: Center(
                    child: Text(
                      date == lastDay ? 'Last' : '$date',
                      style: hintStyle.copyWith(
                        color: _picked.contains(date)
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

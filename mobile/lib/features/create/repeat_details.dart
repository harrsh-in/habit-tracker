import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/period.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/repeat_type.dart';
import 'package:nudge/core/widgets/dropdown.dart';
import 'package:nudge/features/create/day_chips.dart';
import 'package:nudge/features/create/input_row.dart';
import 'package:nudge/features/create/weekday_row.dart';

// The fields under the chosen repeat type: a count per period, the weekdays, or the picked dates. Every day has none.
class RepeatDetails extends StatelessWidget {
  const RepeatDetails({
    required this.rule,
    required this.count,
    required this.onChanged,
    required this.onAdd,
    super.key,
  });

  final Recurrence rule;
  final TextEditingController count;
  final ValueChanged<Recurrence> onChanged;
  // Asks for one more date.
  final VoidCallback onAdd;

  void _toggle(int day) {
    final days = {...rule.days};
    if (!days.remove(day)) days.add(day);
    onChanged(rule.copyWith(days: days));
  }

  @override
  Widget build(BuildContext context) => switch (rule.type) {
    RepeatType.daily => const SizedBox.shrink(),
    RepeatType.times => Column(
      children: [
        InputRow(
          label: 'Days (1-${rule.period.max})',
          icon: Icons.tag,
          controller: count,
          hint: '1',
          numeric: true,
          integer: true,
          onChanged: (text) =>
              onChanged(rule.copyWith(count: int.tryParse(text) ?? 0)),
        ),
        Dropdown<Period>(
          title: 'Per',
          icon: calendarIcon,
          value: rule.period,
          values: Period.values,
          label: (period) => period.label,
          onChanged: (period) => onChanged(rule.copyWith(period: period)),
        ),
      ],
    ),
    RepeatType.weekdays => WeekdayRow(picked: rule.days, onToggle: _toggle),
    _ => DayChips(
      days: rule.sortedDays,
      label: rule.label,
      onRemove: _toggle,
      onAdd: onAdd,
    ),
  };
}

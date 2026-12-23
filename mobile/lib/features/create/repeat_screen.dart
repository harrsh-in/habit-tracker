import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/widgets/dropdown.dart';
import 'package:nudge/core/widgets/field_hint.dart';
import 'package:nudge/core/widgets/leave_button.dart';
import 'package:nudge/core/widgets/option_row.dart';
import 'package:nudge/core/widgets/reveal.dart';
import 'package:nudge/features/create/day_chips.dart';
import 'package:nudge/features/create/input_row.dart';
import 'package:nudge/features/create/month_dates_dialog.dart';
import 'package:nudge/features/create/weekday_row.dart';
import 'package:nudge/features/create/year_date_sheet.dart';

class RepeatScreen extends StatefulWidget {
  const RepeatScreen({required this.initial, super.key});

  final Recurrence initial;

  @override
  State<RepeatScreen> createState() => _RepeatScreenState();
}

class _RepeatScreenState extends State<RepeatScreen> {
  late var _rule = widget.initial;
  late final _count = TextEditingController(text: '${widget.initial.count}');

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  void _select(RepeatType type) {
    if (type == _rule.type) return;
    _count.text = '1';
    setState(() => _rule = Recurrence(type: type));
  }

  void _toggle(int day) {
    final days = {..._rule.days};
    if (!days.remove(day)) days.add(day);
    setState(() => _rule = _rule.copyWith(days: days));
  }

  Future<Set<int>?> _pick() {
    final days = _rule.days;
    return _rule.type == RepeatType.monthDates
        ? showMonthDatesDialog(context, days)
        : showYearDateSheet(context)
              .then((date) => date == null ? null : {...days, date});
  }

  Future<void> _add() async {
    final picked = await _pick();
    if (picked != null && mounted) {
      setState(() => _rule = _rule.copyWith(days: picked));
    }
  }

  Widget _details() => switch (_rule.type) {
    RepeatType.daily => const SizedBox.shrink(),
    RepeatType.times => Column(
      children: [
        InputRow(
          label: 'Days (1-${_rule.period.max})',
          icon: Icons.tag,
          controller: _count,
          hint: '1',
          numeric: true,
          integer: true,
          onChanged: (text) => setState(
            () => _rule = _rule.copyWith(count: int.tryParse(text) ?? 0),
          ),
        ),
        Dropdown<Period>(
          title: 'Per',
          icon: Icons.date_range_outlined,
          value: _rule.period,
          values: Period.values,
          label: (period) => period.label,
          onChanged: (period) =>
              setState(() => _rule = _rule.copyWith(period: period)),
        ),
      ],
    ),
    RepeatType.weekdays => WeekdayRow(picked: _rule.days, onToggle: _toggle),
    _ => DayChips(
      days: _rule.sortedDays,
      label: _rule.label,
      onRemove: _toggle,
      onAdd: _add,
    ),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const LeaveButton(isClose: true),
      title: const Text('Repeat'),
    ),
    body: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final type in RepeatType.values) ...[
            OptionRow(
              label: type.label,
              selected: type == _rule.type,
              onTap: () => _select(type),
            ),
            Reveal(
              child: type == _rule.type
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [_details(), FieldHint(_rule.error)],
                    )
                  : null,
            ),
          ],
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(sidePadding),
        child: FilledButton(
          onPressed: withHaptic(
            _rule.error == null ? () => Navigator.pop(context, _rule) : null,
          ),
          child: const Text('Done'),
        ),
      ),
    ),
  );
}

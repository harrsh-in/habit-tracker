import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/categories.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/date_picker/date_picker_sheet.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/limits.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/widgets/dropdown.dart';
import 'package:habit_tracker/core/widgets/field_hint.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:habit_tracker/core/widgets/input_row.dart';
import 'package:habit_tracker/features/create/advanced_options.dart';
import 'package:habit_tracker/features/create/create_action.dart';
import 'package:habit_tracker/features/create/reminder_dialog.dart';
import 'package:habit_tracker/features/create/repeat_screen.dart';
import 'package:habit_tracker/features/create/title_field.dart';
import 'package:material_ui/material_ui.dart';

class CreateScreen extends ConsumerStatefulWidget {
  const CreateScreen({required this.kind, super.key});

  final String kind;

  @override
  ConsumerState<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends ConsumerState<CreateScreen> {
  final _title = TextEditingController();
  final _target = TextEditingController();
  final _unit = TextEditingController();
  late String _kind = widget.kind;
  DateTime _start = today();
  DateTime? _end;
  ReminderValue? _reminder;
  var _recurrence = const Recurrence();
  int _priority = defaultPriority;
  var _category = categories.last;
  var _numeric = false;
  var _saving = false;
  String? _saveError;

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  String? get _targetError =>
      !_numeric || (double.tryParse(_target.text) ?? 0) > 0
      ? null
      : 'Enter a target above 0.';

  String? get _unitError => !_numeric || _unit.text.trim().isNotEmpty
      ? null
      : 'Enter a unit, for example km.';

  bool get _canSave =>
      _title.text.trim().isNotEmpty &&
      _targetError == null &&
      _unitError == null;

  String _format(DateTime d) =>
      MaterialLocalizations.of(context).formatMediumDate(d);

  Future<void> _pickStart() async {
    final d = await showDatePickerSheet(context, initial: _start);
    if (d == null) return;
    setState(() {
      _start = d;
      if (_end?.isBefore(d) ?? false) _end = null;
    });
  }

  Future<void> _pickEnd() async {
    final d = await showDatePickerSheet(
      context,
      initial: _end ?? _start,
      firstDate: _start,
    );
    if (d != null) setState(() => _end = d);
  }

  Future<void> _pickReminder() async {
    final v = await showReminderDialog(context, initial: _reminder);
    if (v != null) setState(() => _reminder = v);
  }

  Future<void> _pickRepeat() async {
    final v = await Navigator.push<Recurrence>(
      context,
      MaterialPageRoute(builder: (_) => RepeatScreen(initial: _recurrence)),
    );
    if (v != null) setState(() => _recurrence = v);
  }

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    setState(() => _saveError = null);
    try {
      await createAction(
        ref.read(databaseProvider),
        title: _title.text.trim(),
        kind: _kind,
        start: _start,
        end: _end,
        reminder: _reminder,
        recurrence: _recurrence,
        priority: _priority,
        category: _category,
        target: _numeric ? double.parse(_target.text) : null,
        unit: _numeric ? _unit.text.trim() : null,
      );
      if (mounted) Navigator.pop(context);
    } on Exception {
      if (mounted) setState(() => _saveError = 'Could not save. Try again.');
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reminder = _reminder;
    final end = _end;
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text('New ${creatableKinds[_kind]!.toLowerCase()}'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleField(controller: _title, onChanged: (_) => setState(() {})),
            FieldRow(
              label: 'Repeat',
              icon: Icons.repeat,
              value: _recurrence.summary,
              onTap: _pickRepeat,
            ),
            FieldRow(
              label: 'Time',
              icon: Icons.notifications_outlined,
              value: reminder == null
                  ? null
                  : '${reminder.time.format(context)} · ${reminder.reminder.label}',
              onTap: _pickReminder,
              onClear: () => setState(() => _reminder = null),
            ),
            Dropdown<bool>(
              title: 'Tracking',
              icon: Icons.show_chart,
              value: _numeric,
              values: const [false, true],
              label: (n) => n ? 'Numeric' : 'Yes / No',
              onChanged: (n) => setState(() => _numeric = n),
            ),
            if (_numeric) ...[
              InputRow(
                label: 'Target',
                icon: Icons.track_changes,
                controller: _target,
                hint: '0',
                numeric: true,
                onChanged: (_) => setState(() {}),
              ),
              FieldHint(_targetError),
              InputRow(
                label: 'Unit',
                icon: Icons.straighten,
                controller: _unit,
                hint: 'e.g. km',
                onChanged: (_) => setState(() {}),
              ),
              FieldHint(_unitError),
            ],
            AdvancedOptions(
              children: [
                FieldRow(
                  label: 'Start',
                  icon: Icons.event_outlined,
                  value: _format(_start),
                  onTap: _pickStart,
                ),
                FieldRow(
                  label: 'End',
                  icon: Icons.event_busy_outlined,
                  value: end == null ? null : _format(end),
                  onTap: _pickEnd,
                  onClear: () => setState(() => _end = null),
                ),
                Dropdown<String>(
                  title: 'Type',
                  icon: Icons.layers_outlined,
                  value: _kind,
                  values: creatableKinds.keys.toList(),
                  label: (k) => creatableKinds[k]!,
                  onChanged: (k) => setState(() => _kind = k),
                ),
                Dropdown<int>(
                  title: 'Priority',
                  icon: Icons.flag_outlined,
                  value: _priority,
                  values: const [1, 2, 3, 4],
                  label: (p) => 'P$p',
                  onChanged: (p) => setState(() => _priority = p),
                ),
                Dropdown<String>(
                  title: 'Category',
                  icon: Icons.category_outlined,
                  value: _category,
                  values: categories,
                  label: (c) => c,
                  onChanged: (c) => setState(() => _category = c),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FieldHint(_saveError, indent: sidePadding),
            Padding(
              padding: const EdgeInsets.all(sidePadding),
              child: FilledButton(
                onPressed: _canSave ? _save : null,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

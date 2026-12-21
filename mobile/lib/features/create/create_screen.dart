import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/categories.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/widgets/dropdown.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:habit_tracker/core/widgets/input_row.dart';
import 'package:habit_tracker/features/create/create_action.dart';
import 'package:habit_tracker/features/create/reminder_dialog.dart';
import 'package:habit_tracker/features/create/title_field.dart';
import 'package:material_ui/material_ui.dart';

const _kinds = {'habit': 'Habit', 'recurring': 'Recurring task'};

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
  DateTime _start = DateUtils.dateOnly(DateTime.now());
  DateTime? _end;
  ReminderValue? _reminder;
  int _priority = 1;
  var _category = categories.last;
  var _numeric = false;

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  bool get _canSave =>
      _title.text.trim().isNotEmpty &&
      (!_numeric || (double.tryParse(_target.text) ?? 0) > 0);

  String _format(DateTime d) =>
      MaterialLocalizations.of(context).formatMediumDate(d);

  Future<void> _pickStart() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    setState(() {
      _start = d;
      if (_end?.isBefore(d) ?? false) _end = null;
    });
  }

  Future<void> _pickEnd() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _end ?? _start,
      firstDate: _start,
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _end = d);
  }

  Future<void> _pickReminder() async {
    final v = await showReminderDialog(context, initial: _reminder);
    if (v != null) setState(() => _reminder = v);
  }

  Future<void> _save() async {
    await createAction(
      ref.read(databaseProvider),
      title: _title.text.trim(),
      kind: _kind,
      start: _start,
      end: _end,
      reminder: _reminder,
      priority: _priority,
      category: _category,
      target: _numeric ? double.parse(_target.text) : null,
      unit: _numeric ? _unit.text.trim() : '',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final reminder = _reminder;
    final end = _end;
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text('New ${_kinds[_kind]!.toLowerCase()}'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleField(controller: _title, onChanged: (_) => setState(() {})),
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
            FieldRow(
              label: 'Time',
              icon: Icons.notifications_outlined,
              value: reminder == null
                  ? null
                  : '${reminder.time.format(context)} · ${reminder.reminder.label}',
              onTap: _pickReminder,
              onClear: () => setState(() => _reminder = null),
            ),
            Dropdown<String>(
              title: 'Type',
              icon: Icons.layers_outlined,
              value: _kind,
              values: _kinds.keys.toList(),
              label: (k) => _kinds[k]!,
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
              InputRow(
                label: 'Unit',
                icon: Icons.straighten,
                controller: _unit,
                hint: 'e.g. km',
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: FilledButton(
            onPressed: _canSave ? _save : null,
            child: const Text('Save'),
          ),
        ),
      ),
    );
  }
}

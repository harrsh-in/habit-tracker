import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/categories.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/date_picker/date_picker_sheet.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/delete_action.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/limits.dart';
import 'package:habit_tracker/core/number_format.dart';
import 'package:habit_tracker/core/priorities.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/widgets/category_icon.dart';
import 'package:habit_tracker/core/widgets/dropdown.dart';
import 'package:habit_tracker/core/widgets/field_hint.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:habit_tracker/core/widgets/input_row.dart';
import 'package:habit_tracker/core/widgets/reminder_dialog.dart';
import 'package:habit_tracker/core/widgets/reveal.dart';
import 'package:habit_tracker/features/create/advanced_options.dart';
import 'package:habit_tracker/features/create/delete_row.dart';
import 'package:habit_tracker/features/create/discard_dialog.dart';
import 'package:habit_tracker/features/create/repeat_screen.dart';
import 'package:habit_tracker/features/create/save_action.dart';
import 'package:habit_tracker/features/create/title_field.dart';
import 'package:material_ui/material_ui.dart';

// The form to create an item or edit one, with its Save button. Saving or deleting closes the route it is in. Leaving with edits asks first.
class ActionForm extends ConsumerStatefulWidget {
  const ActionForm({
    required this.kind,
    this.item,
    this.autofocus = true,
    this.onKindChanged,
    super.key,
  });

  final ActionKind kind;
  // The item to edit. Null creates a new one.
  final ActionItem? item;
  // Whether the title field opens the keyboard on its own.
  final bool autofocus;
  // Tells the screen around the form which type was picked, for its heading.
  final ValueChanged<ActionKind>? onKindChanged;

  @override
  ConsumerState<ActionForm> createState() => _ActionFormState();
}

class _ActionFormState extends ConsumerState<ActionForm> {
  final _title = TextEditingController();
  final _target = TextEditingController();
  final _unit = TextEditingController();
  late ActionKind _kind = widget.kind;
  DateTime _start = today();
  DateTime? _end;
  ReminderValue? _reminder;
  var _recurrence = const Recurrence();
  int _priority = defaultPriority;
  var _category = categories.last;
  var _isNumeric = false;
  var _isSaving = false;
  String? _saveError;
  // The form as first shown, to tell whether the user changed anything.
  late final Object _initial;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) _fill(item);
    _initial = _snapshot;
  }

  Object get _snapshot => (
    _title.text,
    _target.text,
    _unit.text,
    _kind,
    _start,
    _end,
    _reminder,
    _recurrence.toRule(),
    _priority,
    _category,
    _isNumeric,
  );

  void _fill(ActionItem item) {
    final end = item.endDate;
    final target = item.target;
    _title.text = item.title;
    _start = DateTime.parse(item.startDate);
    _end = end == null ? null : DateTime.parse(end);
    _reminder = item.reminderValue;
    _recurrence = Recurrence.fromRule(item.recurrenceRule);
    _priority = item.priority;
    _category = item.category;
    if (target != null) {
      _isNumeric = true;
      _target.text = formatNumber(target);
      _unit.text = item.unit ?? '';
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  String? get _targetError =>
      !_isNumeric || (double.tryParse(_target.text) ?? 0) > 0
      ? null
      : 'Enter a target above 0.';

  String? get _unitError => !_isNumeric || _unit.text.trim().isNotEmpty
      ? null
      : 'Enter a unit, for example km.';

  bool get _canSave =>
      _title.text.trim().isNotEmpty &&
      _targetError == null &&
      _unitError == null;

  String _format(DateTime date) =>
      MaterialLocalizations.of(context).formatMediumDate(date);

  Future<void> _pickStart() async {
    final picked = await showDatePickerSheet(context, initial: _start);
    if (picked == null || !mounted) return;
    setState(() {
      _start = picked;
      if (_end?.isBefore(picked) ?? false) _end = null;
    });
  }

  Future<void> _pickEnd() async {
    final picked = await showDatePickerSheet(
      context,
      initial: _end ?? _start,
      firstDate: _start,
    );
    if (picked != null && mounted) setState(() => _end = picked);
  }

  Future<void> _pickReminder() async {
    final picked = await showReminderDialog(context, initial: _reminder);
    if (picked != null && mounted) setState(() => _reminder = picked);
  }

  Future<void> _pickRepeat() async {
    final picked = await Navigator.push<Recurrence>(
      context,
      MaterialPageRoute(builder: (_) => RepeatScreen(initial: _recurrence)),
    );
    if (picked != null && mounted) setState(() => _recurrence = picked);
  }

  Future<void> _save() async {
    if (_isSaving) return;
    _isSaving = true;
    setState(() => _saveError = null);
    try {
      await saveAction(
        ref.read(databaseProvider),
        actionId: widget.item?.actionId,
        title: _title.text.trim(),
        kind: _kind,
        start: _start,
        end: _end,
        reminder: _reminder,
        recurrence: _recurrence,
        priority: _priority,
        category: _category,
        target: _isNumeric ? double.parse(_target.text) : null,
        unit: _isNumeric ? _unit.text.trim() : null,
      );
      if (mounted) Navigator.pop(context);
    } on Exception {
      if (mounted) setState(() => _saveError = 'Could not save. Try again.');
    } finally {
      _isSaving = false;
    }
  }

  Future<void> _delete(ActionItem item) async {
    final deleted = await confirmDeleteAction(
      context,
      ref.read(databaseProvider),
      item,
    );
    if (deleted && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final reminder = _reminder;
    final end = _end;
    // A one-off task has one date: no repeat, tracking, end or other type.
    final isOneOff = _kind == ActionKind.oneOff;
    final startRow = FieldRow(
      label: isOneOff ? 'Date' : 'Start',
      icon: Icons.event_outlined,
      value: _format(_start),
      onTap: _pickStart,
    );
    return PopScope(
      canPop: _snapshot == _initial,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await confirmDiscard(context);
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleField(
                    controller: _title,
                    autofocus: widget.autofocus,
                    onChanged: (_) => setState(() {}),
                  ),
                  if (isOneOff)
                    startRow
                  else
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
                  if (!isOneOff) ...[
                    // Tracking and Type are fixed once the item is saved (user choice).
                    Dropdown<bool>(
                      title: 'Tracking',
                      icon: Icons.show_chart,
                      value: _isNumeric,
                      values: const [false, true],
                      label: (isNumeric) => isNumeric ? 'Numeric' : 'Yes / No',
                      onChanged: item == null
                          ? (isNumeric) =>
                                setState(() => _isNumeric = isNumeric)
                          : null,
                    ),
                    Reveal(
                      child: _isNumeric
                          ? Column(
                              children: [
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
                            )
                          : null,
                    ),
                  ],
                  AdvancedOptions(
                    children: [
                      if (!isOneOff) ...[
                        startRow,
                        FieldRow(
                          label: 'End',
                          icon: Icons.event_busy_outlined,
                          value: end == null ? null : _format(end),
                          onTap: _pickEnd,
                          onClear: () => setState(() => _end = null),
                        ),
                        Dropdown<ActionKind>(
                          title: 'Type',
                          icon: Icons.layers_outlined,
                          value: _kind,
                          values: ActionKind.repeating,
                          label: (kind) => kind.label,
                          onChanged: item == null
                              ? (kind) {
                                  setState(() => _kind = kind);
                                  widget.onKindChanged?.call(kind);
                                }
                              : null,
                        ),
                      ],
                      Dropdown<int>(
                        title: 'Priority',
                        icon: Icons.flag_outlined,
                        value: _priority,
                        values: priorities,
                        label: priorityLabel,
                        valueColor: priorityColor(context.colors, _priority),
                        trailing: (priority) => Icon(
                          Icons.flag_outlined,
                          size: rowIconSize,
                          color:
                              priorityColor(context.colors, priority) ??
                              context.colors.muted,
                        ),
                        onChanged: (priority) =>
                            setState(() => _priority = priority),
                      ),
                      Dropdown<String>(
                        title: 'Category',
                        icon: Icons.category_outlined,
                        value: _category,
                        values: categories,
                        label: (category) => category,
                        trailing: CategoryIcon.new,
                        onChanged: (category) =>
                            setState(() => _category = category),
                      ),
                    ],
                  ),
                  if (item != null)
                    DeleteRow(
                      label: 'Delete ${item.kind.label.toLowerCase()}',
                      onTap: () => _delete(item),
                    ),
                ],
              ),
            ),
          ),
          SafeArea(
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
        ],
      ),
    );
  }
}

// Values stored in the `status` column of the actions table.
const activeStatus = 'active';

// Values stored in the `value_type` column.
const yesNoValueType = 'yes_no';
const numericValueType = 'numeric';

// Stored by name in the `kind` column of the actions table.
enum ActionKind {
  habit('Habit'),
  recurring('Recurring task'),
  oneOff('Task');

  const ActionKind(this.label);

  final String label;

  // Kinds the create form offers: a one-off task has no create flow yet.
  static const creatable = [habit, recurring];
}

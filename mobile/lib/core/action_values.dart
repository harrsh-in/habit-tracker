// Values stored in the `kind` and `status` columns of the actions table.
const habitKind = 'habit';
const recurringKind = 'recurring';
const oneOffKind = 'one_off';
const activeStatus = 'active';

// Values stored in the `value_type` column.
const yesNoValueType = 'yes_no';
const numericValueType = 'numeric';

// Kind value to the name shown to the user.
const kindLabels = {
  habitKind: 'Habit',
  recurringKind: 'Recurring task',
  oneOffKind: 'Task',
};

// Kinds the create form offers: a one-off task has no create flow yet.
final creatableKinds = {...kindLabels}..remove(oneOffKind);

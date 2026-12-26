// One row of each synced table, as the app sends it. A test changes what it is about.
export const category = {
  categoryId: 'other',
  name: 'Other',
  icon: 'Shapes',
  color: 0xffcc4d33,
  createdAt: '1970-01-01T00:00:00.013Z',
  updatedAt: '1970-01-01T00:00:00.000Z',
  deletedAt: null,
};

export const action = {
  actionId: '00000000-0000-4000-8000-000000000001',
  categoryId: category.categoryId,
  title: 'Run',
  kind: 'habit',
  priority: 4,
  startDate: '2026-12-24',
  endDate: null,
  scheduledTime: '09:05',
  reminder: 'alarm',
  recurrenceRule: { type: 'times', count: 3, period: 'week' },
  target: 2.5,
  unit: 'km',
  updatedAt: '2026-12-24T10:00:00.123Z',
  deletedAt: null,
};

export const dayEntry = {
  actionId: action.actionId,
  date: action.startDate,
  status: 'done',
  note: 'Easy',
  amount: 3,
  target: 2.5,
  updatedAt: action.updatedAt,
  deletedAt: null,
};

export const activity = {
  activityId: '00000000-0000-4000-8000-000000000002',
  actionId: action.actionId,
  date: dayEntry.date,
  status: dayEntry.status,
  amount: dayEntry.amount,
  changedAt: dayEntry.updatedAt,
};

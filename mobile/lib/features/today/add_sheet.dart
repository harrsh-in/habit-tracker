import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _options = [
  (
    title: 'Habit',
    kind: 'habit',
    description: 'Activity that repeats over time. It has detailed tracking and statistics.',
  ),
  (
    title: 'Recurring task',
    kind: 'recurring',
    description: 'Activity that repeats over time with basic statistics.',
  ),
  (
    title: 'Task',
    kind: null,
    description: 'Single instance activity without tracking or statistics.',
  ),
];

Future<void> showAddSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  builder: (sheetContext) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final o in _options)
            InkWell(
              onTap: () {
                Navigator.pop(sheetContext);
                if (o.kind != null) context.push('/new?kind=${o.kind}');
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(o.title, style: const TextStyle(fontSize: 16)),
                    Text(
                      o.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  ),
);

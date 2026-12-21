import 'package:habit_tracker/core/app_colors.dart';
import 'package:material_ui/material_ui.dart';

const _options = [
  (
    icon: Icon(Icons.emoji_events),
    title: 'Habit',
    description: 'Activity that repeats over time. It has detailed tracking and statistics.',
  ),
  (
    icon: Icon(Icons.loop),
    title: 'Recurring task',
    description: 'Activity that repeats over time with basic statistics.',
  ),
  (
    icon: Icon(Icons.check),
    title: 'Task',
    description: 'Single instance activity without tracking or statistics.',
  ),
];

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      body: const Center(child: Text('Today')),
      floatingActionButton: FloatingActionButton(
        foregroundColor: colors.onHighlight,
        backgroundColor: colors.highlight,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          useRootNavigator: true,
          builder: (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final o in _options)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colors.highlightSoft,
                      foregroundColor: colors.highlight,
                      child: o.icon,
                    ),
                    title: Text(o.title),
                    subtitle: Text(o.description),
                    onTap: () => Navigator.pop(context),
                  ),
              ],
            ),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

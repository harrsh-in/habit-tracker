import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/widgets/load_error.dart';
import 'package:nudge/features/habit/habit_log_provider.dart';

// What [builder] makes of the log of [item], once it is read.
class HabitLogView extends ConsumerWidget {
  const HabitLogView({required this.item, required this.builder, super.key});

  final ActionItem item;
  final Widget Function(HabitLog log) builder;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final logAsync = widgetRef.watch(habitLogProvider(item));
    if (logAsync.hasError) return const LoadError();
    return switch (logAsync.value) {
      final log? => builder(log),
      null => const SizedBox.shrink(),
    };
  }
}

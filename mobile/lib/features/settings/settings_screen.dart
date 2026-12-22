import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/theme_mode.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:habit_tracker/core/widgets/segmented_bar.dart';
import 'package:material_ui/material_ui.dart';

const _modes = [
  SegmentedBarItem(value: ThemeMode.dark, label: 'Dark', icon: Icons.dark_mode),
  SegmentedBarItem(
    value: ThemeMode.light,
    label: 'Light',
    icon: Icons.light_mode,
  ),
  SegmentedBarItem(
    value: ThemeMode.system,
    label: 'System',
    icon: Icons.computer,
  ),
];

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const Text('Theme', style: rowStyle),
          SegmentedBar(
            items: _modes,
            selected: ref.watch(themeModeProvider),
            onSelected: ref.read(themeModeProvider.notifier).select,
          ),
        ],
      ),
    ),
  );
}

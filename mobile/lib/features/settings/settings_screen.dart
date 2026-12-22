import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/theme_mode.dart';
import 'package:habit_tracker/core/widgets/section_header.dart';
import 'package:habit_tracker/core/widgets/segmented_bar.dart';
import 'package:material_ui/material_ui.dart';

const _modes = [
  SegmentedBarItem(
    value: ThemeMode.dark,
    label: 'Dark',
    icon: Icons.dark_mode_outlined,
  ),
  SegmentedBarItem(
    value: ThemeMode.light,
    label: 'Light',
    icon: Icons.light_mode_outlined,
  ),
  SegmentedBarItem(
    value: ThemeMode.system,
    label: 'System',
    icon: Icons.desktop_windows_outlined,
  ),
];

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Semantics(
          header: true,
          child: const Text('Settings', style: titleStyle),
        ),
        const SizedBox(height: 24),
        const SectionHeader('APPEARANCE'),
        SegmentedBar(
          items: _modes,
          selected: ref.watch(themeModeProvider),
          onSelected: ref.read(themeModeProvider.notifier).select,
        ),
      ],
    ),
  );
}

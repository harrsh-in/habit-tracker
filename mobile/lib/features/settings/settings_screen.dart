import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/theme_mode.dart';
import 'package:habit_tracker/core/widgets/dropdown.dart';
import 'package:material_ui/material_ui.dart';

const _modes = {
  ThemeMode.dark: 'Dark',
  ThemeMode.light: 'Light',
  ThemeMode.system: 'System',
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Dropdown<ThemeMode>(
          title: 'Theme',
          icon: Icons.brightness_6_outlined,
          value: ref.watch(themeModeProvider),
          values: _modes.keys.toList(),
          label: (m) => _modes[m]!,
          onChanged: ref.read(themeModeProvider.notifier).select,
        ),
      ),
    );
  }
}

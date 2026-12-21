import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/theme_mode.dart';
import 'package:material_ui/material_ui.dart';

const _modes = [
  (mode: ThemeMode.dark, label: 'Dark', icon: Icons.dark_mode),
  (mode: ThemeMode.light, label: 'Light', icon: Icons.light_mode),
  (mode: ThemeMode.system, label: 'System', icon: Icons.brightness_auto),
];

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themeModeProvider);
    final primary = context.colors.highlight;
    return SafeArea(
      child: ListTile(
        title: const Text('Theme'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final m in _modes)
              IconButton(
                tooltip: m.label,
                icon: Icon(m.icon),
                color: m.mode == selected ? primary : null,
                style: const ButtonStyle(
                  overlayColor: WidgetStatePropertyAll(Colors.transparent),
                ),
                onPressed: () =>
                    ref.read(themeModeProvider.notifier).select(m.mode),
              ),
          ],
        ),
      ),
    );
  }
}

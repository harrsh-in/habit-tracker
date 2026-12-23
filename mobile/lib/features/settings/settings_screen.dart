import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/app_route.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/save_or_tell.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/theme_mode.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:habit_tracker/core/widgets/section_header.dart';
import 'package:habit_tracker/core/widgets/segmented_bar.dart';
import 'package:habit_tracker/features/settings/notification_settings.dart';
import 'package:habit_tracker/features/settings/privacy_settings.dart';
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
  Widget build(BuildContext context, WidgetRef widgetRef) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: sidePadding,
        vertical: space20,
      ),
      children: [
        Semantics(
          header: true,
          child: const Text('Settings', style: titleStyle),
        ),
        const SizedBox(height: space24),
        const SectionHeader('GENERAL'),
        FieldRow(
          label: 'Categories',
          icon: Icons.category_outlined,
          inset: 0,
          trailing: Icon(
            Icons.chevron_right,
            size: rowIconSize,
            color: context.colors.muted,
          ),
          onTap: () => context.pushNamed(AppRoute.categories.name),
        ),
        const SizedBox(height: space24),
        const SectionHeader('NOTIFICATIONS'),
        const NotificationSettings(),
        const SizedBox(height: space24),
        const SectionHeader('APPEARANCE'),
        SegmentedBar(
          items: _modes,
          selected: widgetRef.watch(themeModeProvider),
          onSelected: (mode) => saveOrTell(
            ScaffoldMessenger.of(context),
            () => widgetRef.read(themeModeProvider.notifier).select(mode),
          ),
        ),
        const SizedBox(height: space24),
        const SectionHeader('PRIVACY'),
        const PrivacySettings(),
      ],
    ),
  );
}

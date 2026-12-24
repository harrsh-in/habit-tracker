import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/theme_mode.dart';
import 'package:nudge/core/widgets/section_header.dart';
import 'package:nudge/core/widgets/segmented_bar.dart';
import 'package:nudge/features/settings/about_settings.dart';
import 'package:nudge/features/settings/account_settings.dart';
import 'package:nudge/features/settings/log_out_row.dart';
import 'package:nudge/features/settings/notification_settings.dart';
import 'package:nudge/features/settings/page_row.dart';
import 'package:nudge/features/settings/privacy_settings.dart';
import 'package:nudge/features/settings/switch_row.dart';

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
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final isHapticsOn = widgetRef.watch(hapticsProvider);
    return SafeArea(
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
          const SectionHeader('ACCOUNT'),
          const AccountSettings(),
          const SizedBox(height: space24),
          const SectionHeader('GENERAL'),
          const PageRow(
            label: 'Categories',
            icon: Icons.category_outlined,
            route: AppRoute.categories,
          ),
          SwitchRow(
            label: 'Haptic feedback',
            icon: Icons.vibration,
            value: isHapticsOn,
            onTap: () => saveOrTell(
              ScaffoldMessenger.of(context),
              () => widgetRef
                  .read(hapticsProvider.notifier)
                  .turn(isOn: !isHapticsOn),
            ),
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
          const SizedBox(height: space24),
          const SectionHeader('ABOUT'),
          const AboutSettings(),
          const LogOutRow(),
        ],
      ),
    );
  }
}

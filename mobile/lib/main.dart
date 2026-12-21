import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/router.dart';
import 'package:habit_tracker/core/theme_mode.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ProviderScope(child: HabitTrackerApp()));
}

ThemeData _theme(Brightness brightness) {
  final c = AppColors.of(brightness);
  return ThemeData(
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.sheet),
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: c.highlight,
          brightness: brightness,
        ).copyWith(
          primary: c.highlight,
          onPrimary: c.onHighlight,
          surface: c.background,
          surfaceContainer: c.background,
          onSurface: c.text,
          onSurfaceVariant: c.text,
        ),
  );
}

class HabitTrackerApp extends ConsumerWidget {
  const HabitTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Habit Tracker',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

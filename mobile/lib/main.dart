import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/router.dart';
import 'package:habit_tracker/core/theme_mode.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ProviderScope(child: HabitTrackerApp()));
}

const _highlight = Color(0xFFC71C56);

ThemeData _theme(Brightness brightness) {
  final (background, text) = brightness == Brightness.light
      ? (Colors.white, Colors.black)
      : (Colors.black, Colors.white);
  return ThemeData(
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: _highlight,
          brightness: brightness,
        ).copyWith(
          primary: _highlight,
          onPrimary: Colors.white,
          surface: background,
          surfaceContainer: background,
          onSurface: text,
          onSurfaceVariant: text,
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

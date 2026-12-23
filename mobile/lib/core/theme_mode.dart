import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/usage_data/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'theme_mode';

Future<ThemeMode> readThemeMode() async {
  try {
    return ThemeMode.values.asNameMap()[await SharedPreferencesAsync()
            .getString(_key)] ??
        ThemeMode.system;
  } on Exception {
    // Runs before the first frame, so settings that cannot be read must not keep the app from opening.
    return ThemeMode.system;
  }
}

class ThemeModeNotifier extends Notifier<ThemeMode> {
  ThemeModeNotifier([this._saved = ThemeMode.system]);

  final ThemeMode _saved;

  @override
  ThemeMode build() => _saved;

  Future<void> select(ThemeMode mode) async {
    await SharedPreferencesAsync().setString(_key, mode.name);
    state = mode;
    logEvent('theme_changed', {'theme': mode.name});
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

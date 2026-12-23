import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'theme_mode';

Future<ThemeMode> readThemeMode() async =>
    ThemeMode.values.asNameMap()[await SharedPreferencesAsync().getString(
      _key,
    )] ??
    ThemeMode.system;

class ThemeModeNotifier extends Notifier<ThemeMode> {
  ThemeModeNotifier([this._saved = ThemeMode.system]);

  final ThemeMode _saved;

  @override
  ThemeMode build() => _saved;

  Future<void> select(ThemeMode mode) async {
    await SharedPreferencesAsync().setString(_key, mode.name);
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

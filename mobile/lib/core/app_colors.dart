import 'package:material_ui/material_ui.dart';

class AppColors {
  const AppColors._({
    required this.background,
    required this.text,
    required this.sheet,
    required this.hairline,
    required this.muted,
    required this.attention,
  });

  static const light = AppColors._(
    background: Colors.white,
    text: Colors.black,
    sheet: Colors.white,
    hairline: Color(0xFFE6E6E6),
    muted: Color(0xFF767676),
    attention: Color(0xFFB45309),
  );

  static const dark = AppColors._(
    background: Colors.black,
    text: Colors.white,
    sheet: Color(0xFF0F0F0F),
    hairline: Color(0xFF262626),
    muted: Color(0xFF8A8A8A),
    attention: Color(0xFFD97706),
  );

  static AppColors of(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;

  final Color background;
  final Color text;
  final Color sheet;
  final Color hairline;
  final Color muted;
  final Color attention;
  final Color highlight = const Color(0xFFC71C56);
  final Color onHighlight = Colors.white;
  final Color highlightSoft = const Color(0x33C71C56);
}

extension AppColorsContext on BuildContext {
  AppColors get colors => AppColors.of(Theme.of(this).brightness);
}

import 'package:material_ui/material_ui.dart';

class AppColors {
  const AppColors._({
    required this.background,
    required this.text,
    required this.sheet,
  });

  static const light = AppColors._(
    background: Colors.white,
    text: Colors.black,
    sheet: Colors.white,
  );

  static const dark = AppColors._(
    background: Colors.black,
    text: Colors.white,
    sheet: Color(0xFF0F0F0F),
  );

  static AppColors of(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;

  final Color background;
  final Color text;
  final Color sheet;
  final Color highlight = const Color(0xFFC71C56);
  final Color onHighlight = Colors.white;
  final Color highlightSoft = const Color(0x33C71C56);
}

extension AppColorsContext on BuildContext {
  AppColors get colors => AppColors.of(Theme.of(this).brightness);
}

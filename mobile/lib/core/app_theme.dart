import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/picker_theme.dart';
import 'package:material_ui/material_ui.dart';

ThemeData appTheme(Brightness brightness) {
  final c = AppColors.of(brightness);
  final nav = selectedColor(c.highlight, c.muted);
  return ThemeData(
    bottomSheetTheme: const BottomSheetThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: c.highlight,
          brightness: brightness,
        ).copyWith(
          primary: c.highlight,
          onPrimary: c.onHighlight,
          surface: c.background,
          surfaceContainer: c.background,
          surfaceContainerLow: c.sheet,
          surfaceContainerHigh: c.sheet,
          surfaceTint: Colors.transparent,
          onSurface: c.text,
          onSurfaceVariant: c.muted,
          outlineVariant: c.hairline,
        ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: c.background,
      toolbarHeight: 52,
      titleSpacing: 0,
      titleTextStyle: TextStyle(fontSize: 17, color: c.text),
      iconTheme: const IconThemeData(size: 20),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      border: InputBorder.none,
      isCollapsed: true,
      hintStyle: TextStyle(fontWeight: FontWeight.w300, color: c.muted),
      counterStyle: TextStyle(fontSize: 11, color: c.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(44),
        shape: const StadiumBorder(),
        elevation: 0,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        disabledBackgroundColor: c.hairline,
        disabledForegroundColor: c.muted,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.highlight,
        textStyle: const TextStyle(fontSize: 14),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.highlight,
      foregroundColor: c.onHighlight,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      disabledElevation: 0,
      shape: const CircleBorder(),
      sizeConstraints: const BoxConstraints.tightFor(width: 48, height: 48),
      iconSize: 22,
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      height: 60,
      backgroundColor: c.background,
      indicatorColor: Colors.transparent,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(fontSize: 11, color: nav.resolve(s)),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(size: 22, color: nav.resolve(s)),
      ),
    ),
    datePickerTheme: datePickerTheme(c),
    timePickerTheme: timePickerTheme(c),
  );
}

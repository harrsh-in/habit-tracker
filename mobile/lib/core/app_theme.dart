import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dialog_shape.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/picker_theme.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

ThemeData appTheme(Brightness brightness) {
  final c = AppColors.of(brightness);
  final nav = selectedColor(c.highlight, c.muted);
  return ThemeData(
    // No tap ripple anywhere in the app (user rule).
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: c.border,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.elevated,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: dialogShape(c, 20),
    ),
    // Not fromSeed: it would add its own tints. Every accent role, including
    // error, is the black and white highlight; containers are neutral.
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: c.highlight,
      onPrimary: c.onHighlight,
      secondary: c.highlight,
      onSecondary: c.onHighlight,
      tertiary: c.highlight,
      onTertiary: c.onHighlight,
      error: c.highlight,
      onError: c.onHighlight,
      primaryContainer: c.hairline,
      onPrimaryContainer: c.text,
      secondaryContainer: c.hairline,
      onSecondaryContainer: c.text,
      tertiaryContainer: c.hairline,
      onTertiaryContainer: c.text,
      errorContainer: c.hairline,
      onErrorContainer: c.text,
      inversePrimary: c.highlight,
      surface: c.background,
      surfaceContainer: c.background,
      surfaceContainerLow: c.surface,
      surfaceContainerHigh: c.elevated,
      surfaceTint: Colors.transparent,
      onSurface: c.text,
      onSurfaceVariant: c.text,
      outline: c.border,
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
      hintStyle: TextStyle(color: c.muted),
      counterStyle: TextStyle(fontSize: 11, color: c.text),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(44),
        shape: const StadiumBorder(),
        elevation: 0,
        textStyle: rowStyle,
        disabledBackgroundColor: c.hairline,
        disabledForegroundColor: c.muted,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.highlight,
        textStyle: labelStyle,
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
    // Selected tab is the text color with a highlight underline. No ripple.
    tabBarTheme: TabBarThemeData(
      labelColor: c.text,
      unselectedLabelColor: c.muted,
      labelStyle: rowStyle,
      unselectedLabelStyle: rowStyle,
      indicatorColor: c.highlight,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: c.hairline,
      dividerHeight: hairlineWidth,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.elevated,
      elevation: 0,
      shape: dialogShape(c, 12),
      contentTextStyle: rowStyle.copyWith(color: c.text),
      actionTextColor: c.highlight,
    ),
    timePickerTheme: timePickerTheme(c),
  );
}

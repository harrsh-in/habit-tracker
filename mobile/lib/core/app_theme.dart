import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dialog_shape.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/picker_theme.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

ThemeData appTheme(Brightness brightness) {
  final colors = AppColors.of(brightness);
  final navigationColor = selectedColor(colors.highlight, colors.muted);
  return ThemeData(
    extensions: [colors],
    // No tap ripple anywhere in the app (user rule).
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: colors.border,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.elevated,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: dialogShape(colors, 20),
    ),
    // Not fromSeed: it would add its own tints. Every accent role, including error, is the black and white highlight; containers are neutral.
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: colors.highlight,
      onPrimary: colors.onHighlight,
      secondary: colors.highlight,
      onSecondary: colors.onHighlight,
      tertiary: colors.highlight,
      onTertiary: colors.onHighlight,
      error: colors.highlight,
      onError: colors.onHighlight,
      primaryContainer: colors.hairline,
      onPrimaryContainer: colors.text,
      secondaryContainer: colors.hairline,
      onSecondaryContainer: colors.text,
      tertiaryContainer: colors.hairline,
      onTertiaryContainer: colors.text,
      errorContainer: colors.hairline,
      onErrorContainer: colors.text,
      inversePrimary: colors.highlight,
      surface: colors.background,
      surfaceContainer: colors.background,
      surfaceContainerLow: colors.surface,
      surfaceContainerHigh: colors.elevated,
      surfaceTint: Colors.transparent,
      onSurface: colors.text,
      onSurfaceVariant: colors.text,
      outline: colors.border,
      outlineVariant: colors.hairline,
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: colors.background,
      toolbarHeight: 52,
      titleSpacing: 0,
      titleTextStyle: TextStyle(fontSize: 17, color: colors.text),
      iconTheme: const IconThemeData(size: mediumIconSize),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      border: InputBorder.none,
      isCollapsed: true,
      hintStyle: TextStyle(color: colors.muted),
      counterStyle: tinyStyle.copyWith(color: colors.text),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(44),
        shape: const StadiumBorder(),
        elevation: 0,
        textStyle: rowStyle,
        disabledBackgroundColor: colors.hairline,
        disabledForegroundColor: colors.muted,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.highlight,
        textStyle: labelStyle,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.highlight,
      foregroundColor: colors.onHighlight,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      disabledElevation: 0,
      shape: const CircleBorder(),
      sizeConstraints: const BoxConstraints.tightFor(
        width: tapTargetSize,
        height: tapTargetSize,
      ),
      iconSize: 22,
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      height: 60,
      backgroundColor: colors.background,
      indicatorColor: Colors.transparent,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => tinyStyle.copyWith(color: navigationColor.resolve(states)),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) =>
            IconThemeData(size: 22, color: navigationColor.resolve(states)),
      ),
    ),
    // Selected tab is the text color with a highlight underline. No ripple.
    tabBarTheme: TabBarThemeData(
      labelColor: colors.text,
      unselectedLabelColor: colors.muted,
      labelStyle: rowStyle,
      unselectedLabelStyle: rowStyle,
      indicatorColor: colors.highlight,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: colors.hairline,
      dividerHeight: hairlineWidth,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.elevated,
      elevation: 0,
      shape: dialogShape(colors, 12),
      contentTextStyle: rowStyle.copyWith(color: colors.text),
      actionTextColor: colors.highlight,
    ),
    timePickerTheme: timePickerTheme(colors),
  );
}

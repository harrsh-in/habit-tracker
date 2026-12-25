import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/dialog_shape.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/hairline.dart';

WidgetStateColor selectedColor(Color selected, Color other) =>
    WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected) ? selected : other,
    );

TimePickerThemeData timePickerTheme(AppColors colors) {
  final hairline = hairlineSide(colors);
  return TimePickerThemeData(
    backgroundColor: colors.surface,
    elevation: 0,
    shape: dialogShape(colors),
    helpTextStyle: captionStyle.copyWith(color: colors.text),
    dialBackgroundColor: colors.subtle,
    dialHandColor: colors.highlight,
    dialTextStyle: labelStyle,
    dialTextColor: selectedColor(colors.onHighlight, colors.text),
    hourMinuteColor: selectedColor(colors.highlight, Colors.transparent),
    hourMinuteTextStyle: displayStyle,
    hourMinuteTextColor: selectedColor(colors.onHighlight, colors.text),
    hourMinuteShape: RoundedRectangleBorder(
      borderRadius: corners,
      side: hairline,
    ),
    timeSelectorSeparatorColor: WidgetStatePropertyAll(colors.text),
    timeSelectorSeparatorTextStyle: const WidgetStatePropertyAll(displayStyle),
    dayPeriodColor: selectedColor(colors.highlight, Colors.transparent),
    dayPeriodTextColor: selectedColor(colors.onHighlight, colors.muted),
    dayPeriodBorderSide: hairline,
    dayPeriodShape: const RoundedRectangleBorder(borderRadius: corners),
    entryModeIconColor: colors.text,
    // The fields of the keyboard mode.
    inputDecorationTheme: InputDecorationThemeData(
      border: const OutlineInputBorder(borderRadius: corners),
      enabledBorder: OutlineInputBorder(
        borderRadius: corners,
        borderSide: hairline,
      ),
      contentPadding: EdgeInsets.zero,
      filled: true,
      hintStyle: displayStyle.copyWith(color: colors.muted),
    ),
  );
}

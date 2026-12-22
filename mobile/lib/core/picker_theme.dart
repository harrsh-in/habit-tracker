import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dialog_shape.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:material_ui/material_ui.dart';

WidgetStateColor selectedColor(Color selected, Color other) =>
    WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected) ? selected : other,
    );

const _timeStyle = TextStyle(fontSize: 48);

TimePickerThemeData timePickerTheme(AppColors colors) {
  final hairline = hairlineSide(colors);
  return TimePickerThemeData(
    backgroundColor: colors.elevated,
    elevation: 0,
    shape: dialogShape(colors, 16),
    helpTextStyle: captionStyle.copyWith(color: colors.text),
    dialBackgroundColor: colors.hairline,
    dialHandColor: colors.highlight,
    dialTextStyle: labelStyle,
    dialTextColor: selectedColor(colors.onHighlight, colors.text),
    hourMinuteColor: Colors.transparent,
    hourMinuteTextStyle: _timeStyle,
    hourMinuteTextColor: selectedColor(colors.highlight, colors.text),
    hourMinuteShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: hairline,
    ),
    timeSelectorSeparatorColor: WidgetStatePropertyAll(colors.text),
    timeSelectorSeparatorTextStyle: const WidgetStatePropertyAll(_timeStyle),
    dayPeriodColor: selectedColor(colors.highlight, Colors.transparent),
    dayPeriodTextColor: selectedColor(colors.onHighlight, colors.muted),
    dayPeriodBorderSide: hairline,
    dayPeriodShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(smallRadius),
    ),
    entryModeIconColor: colors.text,
  );
}

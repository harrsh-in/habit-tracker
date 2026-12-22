import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dialog_shape.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:material_ui/material_ui.dart';

WidgetStateColor selectedColor(Color selected, Color other) =>
    WidgetStateColor.resolveWith(
      (s) => s.contains(WidgetState.selected) ? selected : other,
    );

const _timeStyle = TextStyle(fontSize: 48);

TimePickerThemeData timePickerTheme(AppColors c) {
  final hairline = hairlineSide(c);
  return TimePickerThemeData(
    backgroundColor: c.elevated,
    elevation: 0,
    shape: dialogShape(c, 16),
    helpTextStyle: captionStyle.copyWith(color: c.text),
    dialBackgroundColor: c.hairline,
    dialHandColor: c.highlight,
    dialTextStyle: labelStyle,
    dialTextColor: selectedColor(c.onHighlight, c.text),
    hourMinuteColor: Colors.transparent,
    hourMinuteTextStyle: _timeStyle,
    hourMinuteTextColor: selectedColor(c.highlight, c.text),
    hourMinuteShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: hairline,
    ),
    timeSelectorSeparatorColor: WidgetStatePropertyAll(c.text),
    timeSelectorSeparatorTextStyle: const WidgetStatePropertyAll(_timeStyle),
    dayPeriodColor: selectedColor(c.highlight, Colors.transparent),
    dayPeriodTextColor: selectedColor(c.onHighlight, c.muted),
    dayPeriodBorderSide: hairline,
    dayPeriodShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(smallRadius),
    ),
    entryModeIconColor: c.text,
  );
}

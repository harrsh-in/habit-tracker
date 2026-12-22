import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dialog_shape.dart';
import 'package:material_ui/material_ui.dart';

WidgetStateColor selectedColor(Color selected, Color other) =>
    WidgetStateColor.resolveWith(
      (s) => s.contains(WidgetState.selected) ? selected : other,
    );

const _timeStyle = TextStyle(fontSize: 48);

DatePickerThemeData datePickerTheme(AppColors c) {
  final filled = selectedColor(c.highlight, Colors.transparent);
  return DatePickerThemeData(
    backgroundColor: c.elevated,
    elevation: 0,
    shape: dialogShape(c, 16),
    headerBackgroundColor: c.elevated,
    headerForegroundColor: c.text,
    headerHeadlineStyle: const TextStyle(fontSize: 28),
    headerHelpStyle: TextStyle(fontSize: 12, color: c.text),
    dividerColor: c.hairline,
    weekdayStyle: TextStyle(fontSize: 12, color: c.text),
    dayStyle: const TextStyle(fontSize: 14),
    yearStyle: const TextStyle(fontSize: 14),
    dayForegroundColor: WidgetStateColor.resolveWith(
      (s) => s.contains(WidgetState.disabled)
          ? c.muted
          : selectedColor(c.onHighlight, c.text).resolve(s),
    ),
    dayBackgroundColor: filled,
    todayForegroundColor: selectedColor(c.onHighlight, c.highlight),
    todayBackgroundColor: filled,
    todayBorder: BorderSide(color: c.highlight, width: 0.8),
    dayOverlayColor: const WidgetStatePropertyAll(Colors.transparent),
    yearForegroundColor: selectedColor(c.onHighlight, c.text),
    yearBackgroundColor: filled,
  );
}

TimePickerThemeData timePickerTheme(AppColors c) {
  final hairline = BorderSide(color: c.hairline, width: 0.5);
  return TimePickerThemeData(
    backgroundColor: c.elevated,
    elevation: 0,
    shape: dialogShape(c, 16),
    helpTextStyle: TextStyle(fontSize: 12, color: c.text),
    dialBackgroundColor: c.hairline,
    dialHandColor: c.highlight,
    dialTextStyle: const TextStyle(fontSize: 14),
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
      borderRadius: BorderRadius.circular(8),
    ),
    entryModeIconColor: c.text,
  );
}

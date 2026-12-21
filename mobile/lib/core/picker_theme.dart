import 'package:habit_tracker/core/app_colors.dart';
import 'package:material_ui/material_ui.dart';

WidgetStateColor selectedColor(Color selected, Color other) =>
    WidgetStateColor.resolveWith(
      (s) => s.contains(WidgetState.selected) ? selected : other,
    );

const _thin = TextStyle(fontSize: 48, fontWeight: FontWeight.w200);

DatePickerThemeData datePickerTheme(AppColors c) {
  final filled = selectedColor(c.highlight, Colors.transparent);
  return DatePickerThemeData(
    backgroundColor: c.sheet,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    headerBackgroundColor: c.sheet,
    headerForegroundColor: c.text,
    headerHeadlineStyle: const TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w300,
    ),
    headerHelpStyle: TextStyle(fontSize: 12, color: c.muted),
    dividerColor: c.hairline,
    weekdayStyle: TextStyle(fontSize: 12, color: c.muted),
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
    backgroundColor: c.sheet,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    helpTextStyle: TextStyle(fontSize: 12, color: c.muted),
    dialBackgroundColor: c.hairline,
    dialHandColor: c.highlight,
    dialTextStyle: const TextStyle(fontSize: 14),
    dialTextColor: selectedColor(c.onHighlight, c.text),
    hourMinuteColor: Colors.transparent,
    hourMinuteTextStyle: _thin,
    hourMinuteTextColor: selectedColor(c.highlight, c.text),
    hourMinuteShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: hairline,
    ),
    timeSelectorSeparatorColor: WidgetStatePropertyAll(c.text),
    timeSelectorSeparatorTextStyle: const WidgetStatePropertyAll(_thin),
    dayPeriodColor: selectedColor(c.highlight, Colors.transparent),
    dayPeriodTextColor: selectedColor(c.onHighlight, c.muted),
    dayPeriodBorderSide: hairline,
    dayPeriodShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
    entryModeIconColor: c.muted,
  );
}

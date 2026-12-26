import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/date_picker/date_picker_sheet.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/haptic_icon_button.dart';
import 'package:nudge/features/today/log_day.dart';
import 'package:nudge/features/today/selected_date.dart';

// "Today" or the selected date on the left, the date sheet button on the right.
class DateHeader extends ConsumerWidget {
  const DateHeader({super.key});

  Future<void> _pick(BuildContext context, WidgetRef widgetRef) async {
    final date = await showDatePickerSheet(
      context,
      initial: widgetRef.read(selectedDateProvider),
    );
    if (date != null && context.mounted) {
      logDay(date, source: 'picker');
      widgetRef.read(selectedDateProvider.notifier).select(date);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final title = dateTitle(
      widgetRef.watch(selectedDateProvider),
      widgetRef.watch(todayProvider),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(sidePadding, space8, space8, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: FadeOnChange(
                value: title,
                child: Text(title, style: titleStyle),
              ),
            ),
          ),
          HapticIconButton(
            tooltip: 'Pick date',
            icon: calendarIcon,
            onPressed: () => _pick(context, widgetRef),
          ),
        ],
      ),
    );
  }
}

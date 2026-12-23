import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_icons.dart';
import 'package:habit_tracker/core/date_picker/date_picker_sheet.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:material_ui/material_ui.dart';

// "Today" or the selected date on the left, the date sheet button on the right.
class DateHeader extends ConsumerWidget {
  const DateHeader({super.key});

  Future<void> _pick(BuildContext context, WidgetRef widgetRef) async {
    final date = await showDatePickerSheet(
      context,
      initial: widgetRef.read(selectedDateProvider),
    );
    if (date != null && context.mounted) {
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
          IconButton(
            tooltip: 'Pick date',
            icon: const Icon(calendarIcon),
            onPressed: () => _pick(context, widgetRef),
          ),
        ],
      ),
    );
  }
}

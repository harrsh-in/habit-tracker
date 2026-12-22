import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/date_picker/date_picker_sheet.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:material_ui/material_ui.dart';

// "Today" or the selected date on the left, the date sheet button on the right.
class DateHeader extends ConsumerWidget {
  const DateHeader({super.key});

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final date = await showDatePickerSheet(
      context,
      initial: ref.read(selectedDateProvider),
    );
    if (date != null) ref.read(selectedDateProvider.notifier).select(date);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              dateTitle(
                ref.watch(selectedDateProvider),
                ref.watch(todayProvider),
              ),
              style: titleStyle,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Pick date',
          icon: const Icon(Icons.calendar_month_outlined),
          onPressed: () => _pick(context, ref),
        ),
      ],
    ),
  );
}

import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:material_ui/material_ui.dart';

// The notes written in [month], one row for each day.
class NotesCard extends StatelessWidget {
  const NotesCard({required this.log, required this.month, super.key});

  final HabitLog log;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final muted = rowStyle.copyWith(color: context.colors.muted);
    final notes = log.notesIn(month);
    return SectionPanel(
      icon: Icons.chat_bubble_outline,
      title: 'Notes',
      child: notes.isEmpty
          ? Text('No notes for this month', style: muted)
          : Column(
              spacing: space12,
              children: [
                for (final dayNote in notes)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: space16,
                    children: [
                      SizedBox(
                        width: 56,
                        child: Text(
                          '${abbreviate(monthNames[dayNote.day.month - 1])} ${dayNote.day.day}',
                          style: muted,
                        ),
                      ),
                      Expanded(child: Text(dayNote.note, style: rowStyle)),
                    ],
                  ),
              ],
            ),
    );
  }
}

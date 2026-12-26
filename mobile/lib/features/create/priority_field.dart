import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/priorities.dart';
import 'package:nudge/core/widgets/dropdown.dart';

// The priority of an item, each with a flag in its color.
class PriorityField extends StatelessWidget {
  const PriorityField({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Dropdown<int>(
      title: 'Priority',
      icon: priorityIcon,
      value: value,
      values: priorities,
      label: priorityLabel,
      valueColor: priorityColor(colors, value),
      trailing: (priority) => Icon(
        priorityIcon,
        size: rowIconSize,
        color: priorityColor(colors, priority) ?? colors.muted,
      ),
      onChanged: onChanged,
    );
  }
}

import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/limits.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

class TitleField extends StatelessWidget {
  const TitleField({
    required this.controller,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(sidePadding, 8, sidePadding, 16),
    child: TextField(
      controller: controller,
      autofocus: true,
      maxLength: titleMaxLength,
      textCapitalization: TextCapitalization.sentences,
      style: titleStyle,
      decoration: const InputDecoration(hintText: 'Title'),
      onChanged: onChanged,
    ),
  );
}

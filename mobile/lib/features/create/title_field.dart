import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/limits.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

class TitleField extends StatelessWidget {
  const TitleField({
    required this.controller,
    required this.onChanged,
    this.autofocus = true,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      sidePadding,
      space8,
      sidePadding,
      space16,
    ),
    child: TextField(
      controller: controller,
      autofocus: autofocus,
      maxLength: titleMaxLength,
      textCapitalization: TextCapitalization.sentences,
      style: titleStyle,
      decoration: const InputDecoration(hintText: 'Title'),
      onChanged: onChanged,
    ),
  );
}

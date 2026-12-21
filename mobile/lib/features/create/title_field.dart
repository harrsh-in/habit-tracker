import 'package:habit_tracker/core/limits.dart';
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
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
    child: TextField(
      controller: controller,
      autofocus: true,
      maxLength: titleMaxLength,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w300),
      decoration: const InputDecoration(hintText: 'Title'),
      onChanged: onChanged,
    ),
  );
}

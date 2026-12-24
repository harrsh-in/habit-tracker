import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/features/account/account_field.dart';

class NameField extends StatelessWidget {
  const NameField({
    required this.controller,
    required this.onChanged,
    required this.problem,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? problem;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => AccountField(
    label: 'Name',
    controller: controller,
    onChanged: onChanged,
    keyboardType: TextInputType.name,
    problem: problem,
    onSubmitted: onSubmitted,
    autofillHints: const [AutofillHints.name],
    capitalization: TextCapitalization.words,
    maxLength: nameMaxLength,
  );
}

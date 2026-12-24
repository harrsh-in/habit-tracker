import 'package:material_ui/material_ui.dart';
import 'package:nudge/features/account/account_field.dart';

class EmailField extends StatelessWidget {
  const EmailField({
    required this.controller,
    required this.onChanged,
    required this.problem,
    this.label = 'Email',
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? problem;
  final String label;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => AccountField(
    label: label,
    controller: controller,
    onChanged: onChanged,
    keyboardType: TextInputType.emailAddress,
    problem: problem,
    onSubmitted: onSubmitted,
    autofillHints: const [AutofillHints.email],
  );
}

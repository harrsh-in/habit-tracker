import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';

// A quiet text button on an account page.
class AccountLink extends StatelessWidget {
  const AccountLink(
    this.label, {
    required this.onTap,
    this.alignment = Alignment.centerLeft,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, tapTargetSize),
        padding: const EdgeInsets.symmetric(horizontal: space4),
      ),
      onPressed: withHaptic(onTap),
      child: Text(label),
    ),
  );
}

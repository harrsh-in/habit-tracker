import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/features/account/account_link.dart';

// What to do when the code does not come. Says itself that a new one went out, as a snackbar would cover the page.
class CodeNote extends StatelessWidget {
  const CodeNote({required this.isNewSent, required this.onNew, super.key});

  final bool isNewSent;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: space12),
      Text(
        // `codeMinutes` of the API (api/src/modules/auth/auth.ts).
        'The code works for 5 minutes. If it is missing, look in spam.',
        style: hintStyle.copyWith(color: context.colors.muted),
      ),
      Semantics(
        liveRegion: true,
        child: AccountLink(
          isNewSent ? 'New code sent. Send another' : 'Send a new code',
          onTap: onNew,
        ),
      ),
    ],
  );
}

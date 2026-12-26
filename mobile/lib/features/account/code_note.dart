import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/widgets/hint_text.dart';
import 'package:nudge/core/widgets/quiet_button.dart';

// The heading and the line of the page that waits for the code.
const checkEmailTitle = 'Check your email';
String codeSentNote(String email) =>
    'Enter the $codeLength-digit code we sent to $email.';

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
      const HintText(
        // `codeMinutes` of the API (api/src/modules/auth/auth.ts).
        'The code works for 5 minutes. If it is missing, look in spam.',
      ),
      Semantics(
        liveRegion: true,
        child: QuietButton(
          isNewSent ? 'New code sent. Send another' : 'Send a new code',
          alignment: Alignment.centerLeft,
          onPressed: onNew,
        ),
      ),
    ],
  );
}

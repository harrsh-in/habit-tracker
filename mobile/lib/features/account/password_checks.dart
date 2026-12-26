import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/features/account/password_bar.dart';
import 'package:nudge/features/account/password_check.dart';
import 'package:nudge/features/account/password_level.dart';
import 'package:nudge/features/account/password_rules.dart';

// How strong the password is and what it still needs. Both follow the typing, so nobody has to send the form to find out.
class PasswordChecks extends StatelessWidget {
  const PasswordChecks(this.password, {required this.hasProblem, super.key});

  final String password;
  final bool hasProblem;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(space4, space12, space4, space8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: space6,
      children: [
        PasswordBar(PasswordLevel.of(password)),
        const Padding(
          padding: EdgeInsets.only(top: space6),
          child: Text('Your password must contain:', style: labelStyle),
        ),
        for (final (:label, :pattern) in passwordRules)
          PasswordCheck(
            label,
            isMet: passwordRegExp(pattern).hasMatch(password),
            hasProblem: hasProblem,
          ),
      ],
    ),
  );
}

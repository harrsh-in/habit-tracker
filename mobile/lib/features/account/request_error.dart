import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';

class RequestError extends StatelessWidget {
  const RequestError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: space12),
        padding: const EdgeInsets.all(space14),
        decoration: BoxDecoration(
          color: colors.failedSoft,
          borderRadius: BorderRadius.circular(mediumRadius),
        ),
        child: Row(
          spacing: space12,
          children: [
            Icon(Icons.error_outline, size: rowIconSize, color: colors.failed),
            Expanded(child: Text(message, style: labelStyle)),
          ],
        ),
      ),
    );
  }
}

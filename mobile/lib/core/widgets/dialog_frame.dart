import 'package:habit_tracker/core/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class DialogFrame extends StatelessWidget {
  const DialogFrame({
    required this.title,
    required this.child,
    this.actions = true,
    this.onConfirm,
    super.key,
  });

  final String title;
  final Widget child;
  final bool actions;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final line = Divider(height: 0.5, thickness: 0.5, color: colors.hairline);
    return Dialog(
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: colors.muted),
            ),
          ),
          line,
          Flexible(child: SingleChildScrollView(child: child)),
          if (actions) ...[
            line,
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _Action(
                      label: 'Cancel',
                      color: colors.text,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  VerticalDivider(
                    width: 0.5,
                    thickness: 0.5,
                    color: colors.hairline,
                  ),
                  Expanded(
                    child: _Action(
                      label: 'Confirm',
                      color: colors.highlight,
                      onPressed: onConfirm,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      foregroundColor: color,
      minimumSize: const Size.fromHeight(52),
      shape: const RoundedRectangleBorder(),
    ),
    onPressed: onPressed,
    child: Text(label),
  );
}

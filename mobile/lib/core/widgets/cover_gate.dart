import 'package:material_ui/material_ui.dart';

// Sits above the router, so no back, notification or address can pass [cover]. [child] stays alive below it.
class CoverGate extends StatelessWidget {
  const CoverGate({
    required this.isCovered,
    required this.cover,
    required this.child,
    super.key,
  });

  final bool isCovered;
  final Widget cover;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ExcludeFocus(excluding: isCovered, child: child),
      if (isCovered) BlockSemantics(child: cover),
    ],
  );
}

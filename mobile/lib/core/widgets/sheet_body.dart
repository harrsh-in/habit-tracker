import 'package:material_ui/material_ui.dart';

// The content of a short sheet. It scrolls only when large text, or a phone held sideways, makes it taller than the screen.
class SheetBody extends StatelessWidget {
  const SheetBody(this.children, {this.padding, super.key});

  final List<Widget> children;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: padding,
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}

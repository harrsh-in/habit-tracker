import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_update/update_required_provider.dart';
import 'package:nudge/core/widgets/cover_gate.dart';
import 'package:nudge/features/app_update/force_update_screen.dart';

// The update screen in place of the app, while the server takes only a newer one.
class ForceUpdateGate extends ConsumerWidget {
  const ForceUpdateGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) => CoverGate(
    isCovered: widgetRef.watch(isUpdateRequiredProvider),
    cover: const ForceUpdateScreen(),
    child: child,
  );
}

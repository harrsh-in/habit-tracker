import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/sync/first_download.dart';
import 'package:nudge/core/widgets/cover_gate.dart';
import 'package:nudge/features/download/download_screen.dart';

// The download screen in place of the app, until the first download ends.
class FirstDownloadGate extends ConsumerWidget {
  const FirstDownloadGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) => CoverGate(
    isCovered: widgetRef.watch(isFirstDownloadProvider),
    cover: const DownloadScreen(),
    child: child,
  );
}

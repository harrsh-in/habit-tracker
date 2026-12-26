import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/sync/first_download.dart';
import 'package:nudge/features/download/download_screen.dart';

// Sits above the router, so no back, notification or address can pass the download screen. [child] stays alive below it.
class FirstDownloadGate extends ConsumerWidget {
  const FirstDownloadGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final isDownloading = widgetRef.watch(isFirstDownloadProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(excluding: isDownloading, child: child),
        if (isDownloading) const BlockSemantics(child: DownloadScreen()),
      ],
    );
  }
}

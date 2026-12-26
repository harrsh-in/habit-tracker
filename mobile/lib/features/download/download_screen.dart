import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/log_out.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/sync/first_download.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/features/download/download_animation.dart';

// Shown in place of the app until the first download ends (user choice). When it does not work, the user tries again or logs out, and goes on without an account.
class DownloadScreen extends ConsumerWidget {
  const DownloadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final problem = widgetRef.watch(syncProvider);
    final since = widgetRef.watch(downloadedSinceProvider);
    final account = widgetRef.watch(accountProvider).value;
    final quiet = TextStyle(color: context.colors.muted);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(sidePadding),
            child: Column(
              spacing: space12,
              children: [
                DownloadAnimation(isMoving: problem == null),
                const SizedBox(height: space4),
                Semantics(
                  header: true,
                  child: Text(
                    problem == null
                        ? 'Getting your data'
                        : 'Could not get your data',
                    style: titleStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    problem ?? 'Your habits, tasks and notes are on the way. You can leave the app, this goes on by itself.',
                    style: rowStyle.merge(quiet),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (since != null)
                  Text(
                    since,
                    style: hintStyle.merge(quiet),
                    textAlign: TextAlign.center,
                  ),
                if (problem != null && account != null) ...[
                  const SizedBox(height: space4),
                  FilledButton(
                    onPressed: withHaptic(
                      widgetRef.read(syncProvider.notifier).sync,
                    ),
                    child: const Text('Try again'),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.text,
                      minimumSize: const Size.fromHeight(tapTargetSize),
                    ),
                    onPressed: withHaptic(
                      () => saveOrTell(
                        ScaffoldMessenger.of(context),
                        () => logOut(
                          widgetRef,
                          account,
                          (database) => eraseDownload(database, account.userId),
                        ),
                      ),
                    ),
                    child: const Text('Log out and use offline'),
                  ),
                  Text(
                    'What was on this phone before stays.',
                    style: hintStyle.merge(quiet),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

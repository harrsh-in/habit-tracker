import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/log_out.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/sync/first_download.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/heading.dart';
import 'package:nudge/core/widgets/hint_text.dart';
import 'package:nudge/core/widgets/quiet_button.dart';
import 'package:nudge/core/widgets/try_again_button.dart';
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
                Heading(
                  problem == null
                      ? 'Getting your data'
                      : 'Could not get your data',
                  textAlign: TextAlign.center,
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    problem ?? 'Your habits, tasks and notes are on the way. You can leave the app, this goes on by itself.',
                    style: rowStyle.merge(quiet),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (since != null) HintText(since, textAlign: TextAlign.center),
                if (problem != null && account != null) ...[
                  const SizedBox(height: space4),
                  TryAgainButton(
                    onPressed: widgetRef.read(syncProvider.notifier).sync,
                  ),
                  QuietButton(
                    'Log out and use offline',
                    onPressed: () => saveOrTell(
                      ScaffoldMessenger.of(context),
                      () => logOut(
                        widgetRef,
                        account,
                        (database) => eraseDownload(database, account.userId),
                      ),
                    ),
                  ),
                  const HintText(
                    'What was on this phone before stays.',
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

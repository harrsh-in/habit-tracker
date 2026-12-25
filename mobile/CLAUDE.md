# Mobile

Flutter Android app, offline-first. Dart package `nudge`, application id `com.harrsh.nudge`.

## Always enforced

- Use the `karpathy-guidelines` skill for every code change.
- Lints: `analysis_options.yaml` (flutter_lints plus stricter rules). Format: `dart format`. Never hand-format.
- After a change, run `dart format .`, `flutter analyze` and `flutter test` in `mobile`. Report failures as they are.
- No `package.json` here. The API lives in `../api`.

## Naming

- No short or cryptic names anywhere, loop indexes included: `index`, `day`, `entry`, `colors`, not `i`, `d`, `e`, `c`. Same for lambda parameters (`(entry) =>`, not `(e) =>`). Also `database` (not `db`), `widgetRef` or `providerRef` (not `ref`), `actionId` or `categoryId` (not `id`). Only `_` for an unused parameter, and Riverpod's own `ref` property inside `ConsumerState` and `Notifier`, stay.
- Names state intent in full words: `UpperCamelCase` types, `lowerCamelCase` members, `snake_case` files named after the one thing they hold.
- Boolean locals and private fields start with `is`, `has`, `can` or `should` (`_isSaving`, `isInMonth`). Public named widget parameters follow Flutter and Effective Dart instead (`selected`, `enabled`, `autofocus`).

## Comments and strings

- Comment only the why: a user choice, a constraint, a platform quirk. Drop comments that repeat the code.
- A one-line comment is always `//`, also above a declaration.
- `///` only for a doc comment that truly needs several lines, such as a summary line, a blank `///` line, then a paragraph.
- Never hard-wrap a comment or a string. Each paragraph is one line. `dart format` does not wrap comments and no line-length lint is on, so long lines stay.
- Same for `#` comments in YAML and `//` or `<!-- -->` comments in `android/`.

## Code safety

- No `!` on a nullable value. Use a pattern (`if (value case final text?)`, `switch (value) { final time? => ..., null => ... }`) or a local copy.
- After every `await` in a widget, check `mounted` (or `context.mounted`) before `setState`, `ref` or `context`.
- A save that closes its own screen or sheet: the screen can already be closing by then, and a pop would close the one below. Block back while saving, or check `isOnTop` (`core/is_on_top.dart`) first. A delete does the same.
- A bottom sheet scrolls when it does not fit: `isScrollControlled: true` and a `SingleChildScrollView`, with a `SheetFooter` outside it. Test it with `useLargeText`, upright and with `sidewaysPhone`.
- The time of a change comes from `timestamp()` (`core/dates.dart`), never `DateTime.now()`, so tests can move time.
- Never count down to a `DateTime` built from local parts. When summer time ends, it can be an hour off. Subtract what has passed instead (`core/now_provider.dart`).
- Ask before a loss with `showConfirmDialog` (`core/widgets/confirm_dialog.dart`). Open another app with `openLink` (`core/open_link.dart`), which says so when no app takes the link.
- `third_party/flutter_local_notifications` is a copy of the plugin with a few changes, each marked `Nudge:`. Never edit or format anything else there. How to update it is in `pubspec.yaml`.
- Plan a notification only with `scheduleNotification`. It falls back to inexact times when Android 12 refuses exact ones.
- Dispose every controller, focus node and subscription in `dispose`.
- No secrets in code. Sensitive values go in `flutter_secure_storage` only, never plain storage. Keep `resetOnError: false`: the plugin default erases the database key after a Keystore error.
- Every write from a screen, settings included, goes through `saveOrTell` (`core/save_or_tell.dart`), so a failed save is never silent. The create form shows the same message above Save.
- `MainActivity` is exported, so another app can send it anything. A route that needs `extra` has the `_needsExtra` redirect, and an unknown address goes to Today. The payload of a notification is read only in `AlarmActivity`, which is not exported. Deep links stay off in the manifest until the app has links.
- Addresses live only in `AppRoute` (`core/app_route.dart`). Open a screen by name (`pushNamed`), or with `openItem` and `openCreate`. Never write an address by hand in `lib/`.
- Only `core/usage_data/collection.dart` sends to PostHog, and only after consent. A call to PostHog ends with `.ignore()`, or a failed one counts as a crash. Log what the user does with `logEvent`, with a name from `UsageEvent`, and what the app does on its own with `logLine`. Property names are fixed `snake_case`, a yes or no is a `bool`. Never pass a text the user typed, a category or an id. A new kind of data also goes in the consent dialog and `../web/public/privacy.html`, and raises `policyVersion` (`core/usage_data/consent.dart`), so everyone is asked again.
- A screen whose data cannot be read shows `LoadError` and keeps its back button.
- Theme: light, dark and system (default), chosen in Settings. Never force one mode. Colors, text sizes and sizes come from `lib/core/` (see the root `CLAUDE.md`).
- Heavy work (big JSON, crypto, file I/O) stays off the UI isolate. Prefer `const` constructors.
- Screens only compose widgets. Prefer small widget classes over `_build*()` helper methods.
- A snackbar with an action needs `persist: false`. Flutter keeps it on screen until it is closed by hand otherwise.
- What `main` awaits before `runApp` must not throw, or the app opens on a blank screen.
- Full gate, 100% line coverage included: `bash ../scripts/check.sh`.
- `integration_test/` runs the real app with the Keystore, so only on a connected phone, never on an emulator on this computer (user rule): `flutter test integration_test/app_test.dart -d <device>`, and `bash ../scripts/e2e.sh` for login and sync. The gate does not run them. Run `e2e.sh` after a change of login or sync.
- Spacing, radii, icon sizes and tap targets come from `lib/core/layout.dart` (`space4`, `mediumRadius`, `smallIconSize`, `tapTargetSize`). Add a value there before a second use.

## State and routing (Riverpod, go_router)

- Watch the smallest value: `todayProvider` for the day, `nowProvider` only in the widget that shows a time. Use `read` in callbacks, `watch` only in `build` and providers.
- A query for one screen or sheet is a `StreamProvider.autoDispose`, so it stops when the screen closes. Only data the bottom tabs always show stays alive.
- Pages behind a `TabBar` go in `TabPages`. It mutes hidden pages with `TickerMode`, and Riverpod then pauses their listeners. The bottom tabs get the same from `StatefulShellRoute.indexedStack`.
- A `redirect` only checks what the route was given. No database read in a redirect or a route builder.
- Work that runs after every change of the data reads only the items and dates that can matter, such as `syncNotifications` and `watchPeriodGoals` (`oldestCountedDate`).

## Database (Drift)

- Tables, indexes and the migration are in `core/database.dart`. Name an index after its table and columns (`activities_action_id_date_changed_at`).
- `drift_schemas/` holds one snapshot for each schema version. Commit it. Never edit or replace the snapshot of a released version.
- To change a table after release: raise `schemaVersion`, run `dart run build_runner build`, then `dart run drift_dev make-migrations`. It writes the migration steps and their tests. Use the steps in `onUpgrade`.
- `updated_at` moves with every change, a note too, which also marks the row to be sent (`SyncColumns`). A new synced column needs the same one in `../api/src/db/schemas/sync.ts` and `../api/src/contracts/`. When a day was marked is in `activities`.
- To run something after each change of the data, listen to `dataChanges` (`core/database.dart`), never `tableUpdates()`. A sync writes its own note each time, and would start the next sync.
- Foreign keys are on. Save an item before its entries, in tests too (`habitDatabase` in `test/habit_fixtures.dart`).

## Release (Google Play)

- Follow `../docs/release.md`. It has the signing, the build command and the phone test.
- Keys, `android/key.properties` and `.env` never go in git.
- Android only. There is no `ios/` folder.

<!-- posthog:setup:start -->
## PostHog

This folder sends data to PostHog project 418116 on https://eu.posthog.com, set in `posthog.json`. Start PostHog tasks with these commands:

- Adding tracking for a new feature: `hog skills read instrument-product-analytics`
- Feature flags and experiments: `hog skills read instrument-feature-flags`, `hog skills read instrument-experiments`
- Debugging errors (error tracking): `hog skills read instrument-error-tracking`
- Logs, metrics, and tracing (APM): `hog skills read instrument-logs`, `hog skills read instrument-metrics`, `hog skills read instrument-tracing`
- Querying data from other tools (data warehouse): `hog skills read instrument-data-warehouse`
- Tracking how agents use an MCP server (MCP analytics): `hog skills read instrument-mcp-analytics`
- Checking metrics or answering product questions: pass the HogQL on stdin, as in `hog query run - < query.sql` (see `hog skills search query data` for how to write HogQL)
- Sending PostHog's browser requests through the app's own domain (reverse proxy): `hog skills read instrument-reverse-proxy`
- Anything else: `hog skills search <keywords>`
<!-- posthog:setup:end -->

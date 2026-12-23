# Mobile

Flutter Android app, offline-first. Dart package `habit_tracker`, application id `com.harrsh.habittracker`.

## Always enforced

- Use the `karpathy-guidelines` skill for every code change.
- Lints: `analysis_options.yaml` (flutter_lints plus stricter rules). Format: `dart format`. Never hand-format.
- After a change, run `dart format .`, `flutter analyze` and `flutter test` in `mobile`. Report failures as they are.
- No `package.json` here. The API lives in `../api`.

## Naming

- No short or cryptic names anywhere, loop indexes included: `index`, `day`, `entry`, `colors`, not `i`, `d`, `e`, `c`. Same for lambda parameters (`(entry) =>`, not `(e) =>`). Also `database` (not `db`), `widgetRef` or `providerRef` (not `ref`), `actionId` or `entryId` (not `id`). Only `_` for an unused parameter, and Riverpod's own `ref` property inside `ConsumerState` and `Notifier`, stay.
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
- Dispose every controller, focus node and subscription in `dispose`.
- No secrets in code. Sensitive values go in `flutter_secure_storage` only, never plain storage. Keep `resetOnError: false`: the plugin default erases the database key after a Keystore error.
- Every write from a screen, settings included, goes through `saveOrTell` (`core/save_or_tell.dart`), so a failed save is never silent. The create form shows the same message above Save.
- `MainActivity` is exported, so another app can send it anything. A route that needs `extra` has the `_needsExtra` redirect, an unknown address goes to Today, and a notification payload that cannot be read is ignored. Deep links stay off in the manifest until the app has links.
- Addresses live only in `AppRoute` (`core/app_route.dart`). Open a screen by name (`pushNamed`), or with `openItem` and `openCreate`. Never write an address by hand in `lib/`.
- A screen whose data cannot be read shows `LoadError` and keeps its back button.
- Theme: light, dark and system (default), chosen in Settings. Never force one mode. Colors, text sizes and sizes come from `lib/core/` (see the root `CLAUDE.md`).
- Heavy work (big JSON, crypto, file I/O) stays off the UI isolate. Prefer `const` constructors.
- Screens only compose widgets. Prefer small widget classes over `_build*()` helper methods.
- Full gate, 100% line coverage included: `bash ../scripts/check.sh`.
- `integration_test/` runs the real app with the Keystore, so only on a phone or emulator: `flutter test integration_test -d <device>`. The gate does not run it.
- Spacing, radii, icon sizes and tap targets come from `lib/core/layout.dart` (`space4`, `mediumRadius`, `smallIconSize`, `tapTargetSize`). Add a value there before a second use.

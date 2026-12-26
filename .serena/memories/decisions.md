# Project decisions

## Project

- The app works fully offline and without an account. Login is optional and only in Settings (user choice). A login turns sync on.
- The app will be published on Google Play. Android only.
- Only the user uses the app, so until the first public release the database of the phone and of the server may change freely. The server may be reset and migrated again (user choice). Before the first public release the server has one migration only (user choice).
- Version 2.1.0 is the first release for the public (user choice). 1.0.0 and 2.0.0 were never public, and their data may be lost (user choice). Until 2.1.0 is published, a change does not raise the version (user choice).
- Release notes have one file per version, `docs/play-store/release-notes/<version>.md`, with the commit it was published from. The next notes are written from the changes since that commit. Old files stay.
- The store descriptions in `docs/play-store/listing.md` are checked against the app at every release.
- Commits go on `master` directly, with no branch, and never include temporary files.
- One README, at the root.
- Docs and memories hold only the current state, with no history. Only the release notes keep one file per version.
- A deploy is started by hand from `scripts/manage.sh`. The only CI/CD is the workflow for the old privacy policy page on GitHub.

## Names

- App name `Nudge - Habit Tracker` everywhere: Google Play, under the app icon, in the app and in document titles (user choice, although a launcher can cut it). Only sentences in the store texts, the privacy policy and the docs may say `Nudge`.
- Application id, Android namespace and Kotlin package are all `com.harrsh.nudge`.
- Every technical name is `nudge`: repository, privacy policy address, Dart package, database file, API package, ESLint plugin, Docker and Serena project.
- Docker, folders, packages and the ESLint plugin use lowercase words joined by hyphens. Docker volumes and networks get an explicit `name:`.
- Ids are `actionId`, `categoryId` and so on, never `id`. An entry has no id: its key is the item and the date.
- The data class of the `actions` table is `ActionItem`, as Flutter has an `Action` class.
- `ActionKind` is stored by name. `api/src/contracts/action.ts` uses the same names.

# Technical and project decisions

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

## Mobile

- Riverpod for state, go_router for routing, Drift for the database, fl_chart for charts.
- Internet is known by Android's own check in our Kotlin code, not by `connectivity_plus`, which misses a Wi-Fi with no internet behind it (user choice).
- Moments (`created_at`, `updated_at`, `deleted_at`, `changed_at`) are stored as UTC, in milliseconds since 1970, so they stay the same after sync. Dates and times of day (`date`, `start_date`, `scheduled_time`) are stored as plain local values with no time zone, never as UTC.
- Rows have a UUIDv4, `updated_at`, `deleted_at` as a tombstone, and `synced_at`. A row waits to be sent while `synced_at` differs from `updated_at`. A reset keeps the row as a tombstone.
- The database file is encrypted (SQLite3MultipleCiphers). The random key is in the Android Keystore.
- Version 1 has no home screen widget (user decision, so the release does not wait for it). All of it is on the branch `feat/home-widget`. To bring it back: merge `master` into that branch, then revert there the commit that removed the widget from `master`.
- The `home_widget` package stays only to run Dart for a new time zone with the app closed, which plans the reminders again.
- No own copy of `home_widget` (user choice). Flutter's Kotlin Gradle Plugin warning for it is a false alarm: Flutter searches the text of the build file, and the plugin does not apply it with built-in Kotlin on.
- Android backup and transfer to a new phone are off, as the key never leaves the phone. Without an account, history is lost on a new phone or after a reinstall.
- Schema version 1 is one fresh schema with its indexes and foreign keys. Nothing is public on Google Play yet. No version was public before 2.1.0, and the data of the testers may be lost (user choice), so the schema can still change until the first public release. After it, each change is a new version with a migration. An older development build needs its app data cleared.
- Logic for streak, score and counts starts from `HabitLog`, with no database or widgets in it.
- 100% line coverage of `mobile/lib`, checked by `scripts/check.sh`. Code that never runs in a test is marked with `coverage:ignore`.
- `integration_test/` runs on a connected phone only, never on a simulator or emulator on this computer (user rule). `app_test.dart` adds a habit to its database on every run.

## Usage data

- PostHog only, project 418116 on servers in the European Union, only after opt-in consent. No Firebase, Google Analytics or other tracking (user choice). Same setup as the user's app `focus-pomodoro-timer`.
- The address of PostHog is fixed in the code, as its SDK uses the servers in the United States without one. A debug build sends nothing.
- Turning it off uses reset, then close, as an opt-out alone keeps the upload queue of PostHog running.
- The user wants as much data as the consent allows, to improve features: events, crash reports, the state of the app at each start (counts only) and PostHog Logs with one line for each request to the server. A build installed from a computer counts as a test in PostHog, so charts can leave it out. The default location of PostHog stays on, with the city (user choice).
- No session replay, as the screens show titles and notes. No surveys or feature flags. No capture of native C/C++ crashes: its first run also sends crashes from before the consent.
- A yes is for the named company only. Another company needs a higher policy version, so everyone is asked again.
- Only a bundle for Google Play sends the Kotlin code names to PostHog, as a failed upload stops the build.
- Never sent, in any case: texts the user typed, categories (a health category would be health data), ids of items, the advertising ID, a user id. Of an error only its type is sent, as its text can hold typed values.
- Back or closing the question is a no. It is asked once per version of the privacy policy, also after a no.
- "Allow" is the filled button. "No thanks" is an outlined button of the same size with full text color, never plain or faded text: CNIL (France) treats a weaker way to refuse as a dark pattern. The EDPB sets no color rule and judges case by case.
- After a no, in the question or with the switch in Settings, one short message says where the switch is. Turning it off never asks to confirm, as taking consent back must be as easy as giving it (GDPR article 7).
- The answer is kept on the phone with its time and the version of the policy, as proof of the consent.
- The app is for people aged 16 and older, the highest age of consent in the European Union.
- The PostHog token comes from a file that is not in git. Without it the app builds and sends nothing.
- The privacy policy is `web/public/privacy.html`, at `https://nudge.harrsh.com/privacy`. It is the only full policy (user choice). `docs/privacy-policy.md` and its page on GitHub only point to it until the next release, as version 1.0.0 links there and still uses Firebase.

## Web and server

- `https://nudge.harrsh.com` has the start page, the privacy policy and how to delete an account. Plain HTML served from the same server as the API, with no React or other framework (user choice). No JavaScript, no cookies and nothing from other sites, as the privacy policy says so.
- The web pages use the width of a wide screen (user choice): up to 1320px, with the heading on the left and its text on the right. The text grows with the screen, so a line stays at about 85 characters.
- The user deletes the account in the app, at once. Without the app only an email to the contact address is possible, which is done by hand and takes longer (user choice). There is no form for it. A request by email deletes the whole account, never only a part of the data (user choice), so the Data safety form of Google Play says No to deleting data without the account.
- The server is at Hostinger in India. Other sites run on it too, so the nginx that was already there has port 443 for all of them (user choice) and refuses everybody but Cloudflare (Authenticated Origin Pulls). The site of Nudge is `api/nginx/nudge.conf`, copied to the server by hand. Everything else runs from `api/docker-compose.yml`, with ports on `127.0.0.1` only. The Cloudflare proxy is in front, not a tunnel (user choice).
- A deploy builds on the server over SSH from this computer, so no code and no Infisical login has to be there.
- Backups go to Cloudflare R2 (user choice), encrypted with restic, and are deleted after 30 days, as the privacy policy says.

## API

- The public address of the API is `https://api-nudge.harrsh.com` (user choice).
- better-auth with email and password. The email must be verified before the first sign-in (user choice).
- A password has 8 to 128 characters with a small letter, a capital letter, a number and one of the symbols ! @ # $ % & * - _ . (common ones only, as a long list confuses). Other characters are allowed, but do not count as a symbol. The user wants these rules, although NIST SP 800-63B-4 and OWASP advise against them and ask for length (15 without a second factor) and a check for leaked passwords. The strength bar gives its top level only for 15 or more characters. One pattern for login, sign-up, reset and change, the same in the app and the API (user choice). A test of the app compares the two.
- A new password is checked against Have I Been Pwned on sign-up, reset and change, not on login. If it does not answer, 3 tries within 10 seconds, then the password is accepted with `accounts.is_password_checked` false. A leaked password is only a warning: the user can choose another one, which is the highlighted button, or use it anyway (header `x-accept-leaked-password`). That choice is not stored. The strength bar does not change for a leaked password: it shows only the rules and the length. No automatic check later for now (user choice).
- Verification and password reset use a 6-digit code typed in the app, not a link (user choice).
- Emails go out through Resend (user choice).
- Every public page with a form and every API path that works without a session is behind Cloudflare Turnstile (user choice). `/live` and `/health` are the exceptions, as an uptime service calls them. The Android app gets its token from the page `GET /turnstile` in a WebView.
- Better Auth paths that the app does not use are closed.
- Postgres and Redis never get a port on the server. They are reached from inside it only (user choice).
- Sign-up says when an email is already registered (user choice), so the user goes to login instead of waiting for a code. Password reset does not say whether an email is known.
- No CORS plugin is used: the app is not a browser, and CORS does not keep attackers out.
- The app sends the signed token from the `set-auth-token` header as a bearer token, and must not send cookies: a cookie without an `Origin` is refused.
- Sessions are in Postgres and Redis, so losing Redis signs nobody out. Codes and rate limits are only in Redis.
- Deleting an account is a hard delete, for the GDPR and Google Play (user choice): the rows of the user, password and sessions are erased, never soft deleted. The app, the sign-up page and the privacy policy must say so clearly. It asks for the password.
- A new email needs only a code sent to the new address. No code from the old one (user choice).
- A build with no flag, such as the bundle for Google Play, uses the public address. The scripts that run the app from the command line use `http://localhost:8000` (user choice).
- Logging out always works on the phone, also offline, where it can lose changes that were not synced yet. The server is told if it can be reached.
- Docker images are the latest version of Postgres and Redis, pinned by digest.
- TypeScript stays below 6.1 while typescript-eslint does not support newer, and ioredis on 5 while the Better Auth Redis package asks for it.
- Migrations are in `api/drizzle/`, found from the working directory, so run API commands inside `api/`.
- Secrets come from Infisical, path `/`. Local work uses the environment `dev`, the server only `prod` (user choice). Both have the host names of the server, and `api/scripts/run-local.sh` points local commands to the Docker services on this computer.
- Sync has two endpoints only, `POST /sync/push` and `GET /sync/pull?after=<change>&before=<day>`, with at most 500 rows each, repeated until all is sent (user choice). A pull gives the newest days first (user choice). At the request limit of the server the app waits and goes on.
- After a login the app shows only a download screen until all data of the account has come (user choice). There is no way past it. With no internet or a server fault it offers Retry and Log out, and that log out keeps what was on the phone before the login.
- A change is sent 0.5 seconds after it. What the app cannot finish while it is not in front (first download, unsent changes, a mark from a notification) is done by a `workmanager` task (user choice). There is no Sync row and no manual sync (user choice). The screens read only the database of the phone, so endpoints per table would have no caller.
- The last write wins by `updated_at`, the time of the phone.
- A logout erases all habits, tasks, results and categories from the phone, after a clear question, so the next login starts clean (user choice). It syncs first, and says so when some changes could not be sent.
- A login asks what to do with data that is on the phone: add it to the account, or delete it from the phone (user choice). A new account is empty, so the data is added with no question.
- When the server ends a login, nothing is erased, except for a blocked user (below). The phone remembers which account its data belongs to, so the same account goes on with no question.
- Blocking a user (user choice): done from `scripts/manage.sh`. The server refuses the user at once, and the app erases the data of that account from the phone at its next contact with the server, unsent changes included. An offline phone keeps its data until then. The data on the server stays.
- Sessions stay one rolling token, with no separate refresh token (user choice).
- Play Integrity (user choice): checked only where a user signs up, logs in or asks for a code, not on each request. The Google Cloud project is linked. `PLAY_INTEGRITY_MODE` in Infisical `prod` is `log` first, later `enforce`. The optional responses in Play Console stay off, as the server does not read them and less data goes to Google. While Google cannot be asked or the quota is used up, requests pass, so nobody is locked out.
- `change` is the number of the push, counted per user. Not a time, as a push that waited for another one would save a time older than one a phone has already read.
- A push saves the good rows and reports the places of the bad ones in `rejected`. The app must not send those again and again.
- The app must pull before it pushes. If the push then gets the number right after the last pull, no other phone wrote in between, and the app can skip pulling its own rows.
- A trigger in the database of the app gives each edit an `updated_at` higher than the one before it. Otherwise a phone with a slow clock loses its edit on the server but keeps it on the phone.
- Habits and notes of a logged-in user are on the server, and can be health data. The privacy policy says so. Whether an explicit consent is needed is open.
- The tables of the app have a copy on the server (`api/src/db/schemas/sync.ts`) with the same column names. Every key starts with `user_id`, as the app makes the ids and the default categories have the same ids for all users.
- `entries` is `action_entries` on the server. Its key is the item and the date in both, with no id, as two phones can mark the same day offline.
- The limits of texts and numbers are the same in the app (`mobile/lib/core/limits.dart`) and the API (`api/src/contracts/limits.ts`), and a test of the app compares the two (user choice). The database has none: the app counts what the user sees as one character, Postgres does not. So the sync endpoint must check every row with its schema in `api/src/contracts/`.

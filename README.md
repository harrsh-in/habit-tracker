# Nudge - Habit Tracker

Your daily routine planner for Android. One app for habits, recurring tasks and single tasks. It works fully offline and without an account, for up to 5 habits and tasks. Nudge Pro, sold through Google Play, has no limit and adds an account that keeps habits, tasks and notes the same on each phone. Without one they stay on the phone. Usage and crash data is sent only if the user allows it.

## Features

- Repeat rules: every day, days of the week, dates of the month or year, or some days per period.
- Yes/no items, or numbers with a target and a unit.
- Streaks, scores, a calendar and statistics for each habit.
- Reminders, alarms over the lock screen, and a daily overview.
- Own categories with icons and colors. Dark and light theme.
- No ads and no ad tracking. Usage and crash data is off until allowed ([privacy policy](https://nudge.harrsh.com/privacy)).

## Folders

- `mobile/`: the Flutter app (`com.harrsh.nudge`). Riverpod, go_router, Drift.
- `api/`: Fastify, PostgreSQL, Redis, Drizzle, better-auth. Accounts with sign-up, sign-in and password reset, and the sync of habits, tasks and results. The app needs it only for a user with an account.
- `web/`: the pages of <https://nudge.harrsh.com>: start page, privacy policy and how to delete an account. Plain HTML and CSS.
- `docs/`: [visual design](docs/visual-design.md), [app release steps](docs/release.md), [server release steps](docs/api-release.md) and [running the server](docs/server.md).
- `scripts/`: the commands below.

## Setup

- App: Flutter with Dart 3.14.3 or newer, the Android SDK and Java 25 (an older version cannot build the app). Then `cd mobile && flutter pub get`.
- API: Node 26 or newer and pnpm. Then `cd api && pnpm install`. Docker and the Infisical CLI are needed for the local Postgres and Redis and for the secrets.
- API secrets in Infisical, in `dev` for this computer and in `prod` for the server: `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`, `DATABASE_URL`, `REDIS_PASSWORD`, `REDIS_URL`, `BETTER_AUTH_URL`, `BETTER_AUTH_SECRET` (32 characters or more), `RESEND_API_KEY`, `EMAIL_FROM`, `TURNSTILE_SECRET_KEY`, `TURNSTILE_SITE_KEY`.
- Optional: `ALLOW_INSECURE_ORIGINS` (`true` allows an `http://` address, for local work only), `DATABASE_POOL_MAX` (10), `DATABASE_STATEMENT_TIMEOUT_MS` (30000), `REDIS_MAXMEMORY` (`192mb`, always below the 256 MB of the container), `REDIS_STARTUP_RETRY_WINDOW_MS` (30000), `LOG_LEVEL` (`info`), `IS_FORCE_UPDATE_ENABLED` (`false`) and `MIN_ANDROID_VERSION` (`0.0.0`, the oldest app allowed once it is on).
- For the server only: `ORIGIN_CERTIFICATE`, `ORIGIN_KEY`, `RESTIC_REPOSITORY`, `RESTIC_PASSWORD`, `BACKUP_ACCESS_KEY_ID`, `BACKUP_SECRET_ACCESS_KEY` ([server release steps](docs/api-release.md)).
- Run the API: start Docker and apply the migrations with `bash scripts/manage.sh`, then `cd api && pnpm dev`. The commands for local work use the Docker services on this computer and the Turnstile test keys (`api/scripts/run-local.sh`).
- Sign-up, sign-in and codes need a Turnstile token in the `x-captcha-response` header. For local work it is `XXXX.DUMMY.TOKEN.XXXX`. The page with the widget is <http://localhost:8000/turnstile>.

## Commands

- `bash scripts/dev.sh`: run the app on a connected phone as a release build. Add `--hot` for a debug build with hot reload. The app then uses the API on this computer, <http://localhost:8000>, through the cable. Start it with `cd api && pnpm dev`. A bundle for Google Play and a plain `flutter run` use `https://api-nudge.harrsh.com`.
- `bash scripts/check.sh`: fix, format and test the app and the API.
- `bash scripts/seed.sh`: fill the connected phone with test data. **It first deletes all data of the app on that phone, settings included, without asking.**
- `bash scripts/e2e.sh`: test login and sync from end to end on a connected phone, never on an emulator, with the API and databases on this computer. **It first removes the app and all its data from that phone, without asking**, and puts the normal build back at the end.
- `bash scripts/manage.sh`: menu for the local Postgres and Redis, migrations and reset of the API, and the deploy to the server. Asks before it deletes or deploys anything.
- `docker build -t nudge-web web && docker run --rm -p 8080:80 nudge-web`: open the web pages on this computer, <http://localhost:8080>.

## License

[AGPL-3.0](LICENSE)

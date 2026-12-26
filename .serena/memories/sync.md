# Sync

- Sync has two endpoints only, `POST /sync/push` and `GET /sync/pull?after=<change>&before=<day>`, with at most 500 rows each, repeated until all is sent (user choice). A pull gives the newest days first (user choice). At the request limit of the server the app waits and goes on.
- After a login the app shows only a download screen until all data of the account has come (user choice). There is no way past it. With no internet or a server fault it offers Retry and Log out, and that log out keeps what was on the phone before the login.
- A change is sent 0.5 seconds after it. What the app cannot finish while it is not in front (first download, unsent changes, a mark from a notification) is done by a `workmanager` task (user choice). There is no Sync row and no manual sync (user choice). The screens read only the database of the phone, so endpoints per table would have no caller.
- The last write wins by `updated_at`, the time of the phone.
- `change` is the number of the push, counted per user. Not a time, as a push that waited for another one would save a time older than one a phone has already read.
- A push saves the good rows and reports the places of the bad ones in `rejected`. The app must not send those again and again.
- The app must pull before it pushes. If the push then gets the number right after the last pull, no other phone wrote in between, and the app can skip pulling its own rows.
- A trigger in the database of the app gives each edit an `updated_at` higher than the one before it. Otherwise a phone with a slow clock loses its edit on the server but keeps it on the phone.
- Habits and notes of a logged-in user are on the server, and can be health data. The privacy policy says so. Whether an explicit consent is needed is open.
- The tables of the app have a copy on the server (`api/src/db/schemas/sync.ts`) with the same column names. Every key starts with `user_id`, as the app makes the ids and the default categories have the same ids for all users.
- `entries` is `action_entries` on the server. Its key is the item and the date in both, with no id, as two phones can mark the same day offline.
- The limits of texts and numbers are the same in the app (`mobile/lib/core/limits.dart`) and the API (`api/src/contracts/limits.ts`), and a test of the app compares the two (user choice). The database has none: the app counts what the user sees as one character, Postgres does not. So the sync endpoint must check every row with its schema in `api/src/contracts/`.

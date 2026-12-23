# Product

Habit Tracker: your daily routine planner. One app for habits, recurring tasks and one-off tasks. No paywall, no clutter.

## Data

- One `Action` entity. Fields: `actionId` (client UUIDv4), `title`, `kind` (`habit`, `recurring`, `oneOff`), `start_date`, `end_date` (optional, not for oneOff), `scheduled_time`, `reminder` (`none`, `notification`, `alarm`), `priority` (P1 most urgent to P4 default, sort order and small colored marker only), `category` (hardcoded JSON in the app: Health, Fitness, Finance, Work, Learning, Home, Personal, Other), `value_type` (`yes_no`, `numeric` with target and unit; done means target reached; not for oneOff; fixed once the item is saved), `recurrence_rule`, `status`, `updated_at`, `deleted_at` (tombstone).
- Recurrence rule is JSON in `recurrence_rule`: `{type, days?, count?, period?}`. `days`: weekdays 1 (Monday) to 7, month dates 1-31 or -1 (Last), yearly dates month*100+day (June 15 = 615). Fixed days (daily, chosen weekdays, chosen month dates, yearly date) or N times per period (week, month, year). N per period: any day counts, shown as "2 of 4 this week". Same rules for habit and recurring.
- Offline first. Every read and write hits local SQLite first. UI never waits for network.
- Sync (later, only when backend is added; not in phase 1): `POST /sync/push` (batched changes), `GET /sync/pull?since=<timestamp>`. Last write wins by `updated_at`. Deletes are soft.
- Theme (System default, Light, Dark) is saved in device local storage.

## Behaviour

- Date and time are entered manually by the user.
- Home: top row is a horizontal date strip over a rolling range, 24 years back and 24 ahead of this year (user choice), default today. Any date in that range can be opened. Future items cannot be marked done. Past items can be marked done late.
- Streaks: habits only, plain numbers, for encouragement. A skip neither adds to nor breaks the streak (user choice, replaces "skipping breaks the streak"). A past day left unmarked counts as missed (failed) for streak and score. Recurring and oneOff tasks are only a record of what happened.
- Reminder per item: notification or alarm (rings). Both have snooze. Only the notification has a "Mark done" action, except for a numeric item. Alarm needs Android exact-alarm and full-screen permissions.
- Daily overview notification at a time the user sets in Settings. It lists all of that day's items, early ones (for example 5am) included.

## Targets

- Cold launch under 1 s. Create a task in 3 taps or fewer.
- Visual design: `docs/visual-design.md`.

# Product

Habit Tracker: your daily routine planner. One app for habits, recurring tasks and one-off tasks. No paywall, no clutter.

- One `Action` entity. Fields: `id` (client UUIDv4), `title`, `kind` (`habit`, `recurring`, `one_off`), `scheduled_date`, `scheduled_time`, `recurrence_rule`, `floor_target`, `status` (`active`, `done`, `skipped`, `archived`), `updated_at`, `deleted_at` (tombstone).
- Offline first. Every read and write hits local SQLite first. UI never waits for network.
- Sync: `POST /sync/push` (batched changes), `GET /sync/pull?since=<timestamp>`. Last write wins by `updated_at`. Deletes are soft.
- Themes: System (default), Light, Dark. Saved locally.
- Home groups: `Now`, `Later Today`, `Anytime`.
- Floor mode: optional 2-minute fallback target. Defer moves to tomorrow or Anytime, with no streak shame.
- Micro-step split: one tap splits a stalled task into 3 sub-tasks, through an API proxy to a free LLM API.
- Local notifications from `scheduled_date` and `scheduled_time`.
- Out of scope for v1: gamification, social, analytics dashboards, on-device LLM.
- Targets: cold launch under 1 s. Create a task in 3 taps or fewer.

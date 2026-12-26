# Project instructions

## Serena

Serena MCP is set up for this repo (TypeScript and Dart language servers, `.serena/project.yml`). Use it wherever it is better than the built-in tools.

Use Serena for code symbols:

- Overview of a file: `s.lsp.get_symbols_overview`, before reading any code file.
- Find a function, class, type or constant: `s.lsp.find_symbol`. Read bodies only for the symbols needed.
- Find callers and usages: `s.lsp.find_referencing_symbols`, not grep.
- Rename or delete a symbol: `s.lsp.rename_symbol`, `s.lsp.safe_delete_symbol`.
- Edit a whole function or class: `s.edit.replace_symbol_body`, `s.edit.insert_before_symbol`, `s.edit.insert_after_symbol`.
- Edit a few lines inside a symbol: `s.edit.replace_content` with `mode="literal"`. No regex mode.
- Check a file for type errors after an edit: `s.lsp.get_diagnostics_for_file`.
- Memories: `s.mem.read_memory`, `s.mem.edit_memory`, `s.mem.write_memory`.

Grep is disabled by a hook (`.claude/hooks/block-grep.sh`). It blocks the Grep tool and `grep`, `egrep`, `fgrep`, `rg`, `ag`, `ack`, `git grep`, `sed` in Bash. It also blocks `cat`, `bat`, `head`, `tail`, `less`, `more`, `nl` and `awk` on code files (`.dart`, `.ts`, `.js`, `.mjs`) and memories. For text search use `s.fs.search_for_pattern`. For file names use `s.fs.find_file`. To read a whole file use `s.fs.read_file`.

Use the built-in tools (Read, Glob, Edit, Bash) for:

- Config, Docker, YAML, JSON, SQL, markdown, `.env.example`.
- Logs and error messages.
- Reading a full file when full context is needed.
- Git, build, lint and test commands.

If Serena fails or returns nothing, fall back to the built-in tools and say so.

Serena needs version 2 or newer. It has one tool, `serena_repl`, which runs Python code on the object `s`. It is deferred: load it and `initial_instructions` with ToolSearch before first use, and pass the session id from `initial_instructions`. Use only the facades of `s` in it. A hook (`.claude/hooks/guard-serena-repl.sh`) blocks shell commands, direct file access, secret files and regex mode. Serena line numbers are 0-based.

## Layout

- Three folders only. Not a monorepo.
- `api/`: Fastify API (TypeScript), one pnpm package. Docker, ESLint, Prettier, TypeScript and Drizzle config live here. Skill: `fastify-api`. Before work here, open `api/CLAUDE.md` with the built-in Read tool. The skill is unknown until then, and a read with Serena does not count.
- `mobile/`: Flutter Android app. Own lints in `mobile/analysis_options.yaml`. Before any plan or edit here, open `mobile/CLAUDE.md` with the built-in Read tool.
- `web/`: the pages of `https://nudge.harrsh.com`, privacy policy included. Plain HTML and CSS in `web/public/`, no framework and no JavaScript. Caddy serves them. The colors are copies of `mobile/lib/core/app_colors.dart`.
- Run the app (release build): `bash scripts/dev.sh`. Hot reload (debug build): `bash scripts/dev.sh --hot`. It does not start the API.
- Full gate: `bash scripts/check.sh`. It covers the API and Flutter.

## Planning

Plan every big task with Opus before any code change. The user approves the plan first.

- Big task: it touches more than one folder or more than 3 files, or sync, accounts, the database, the API contract, notifications or usage data, or it has more than one sensible design. A small fix needs no plan.
- First gather on the current model: the memories, and with Serena the symbols, callers and tests the change touches.
- Then call `EnterPlanMode`. `.claude/settings.json` sets the model `opusplan`, so plan mode runs on Opus with the same conversation. Plan from what is already there. Read again only for a missing fact, and start no agent to explore.
- The plan names each file and symbol to change, how to verify it, the risks and the open questions, so the work after it needs no new exploring.
- Use a planning agent (`model: "opus"`) only when the user asks for one or plan mode is not possible. The `Plan` agent does not get this file, so its brief holds everything: the user's words, the rules that apply, the facts from memory, each file with its role and the code that matters pasted in, the tests, what is decided and what is open. Tell it to read a file only for a fact the brief does not have.

## Errors

Every error must be fixed, whoever caused it. Do not call an error pre-existing or not yours. Lint errors, type errors, build failures and failing tests all block "done" until fixed.

## Reuse first (DRY)

Strict. Applies to every code change, plan and agent brief, in `api/` and `mobile/`. A change that repeats existing logic, UI or a literal is not done.

Before writing new code:

- Search by behaviour, not only by name: `s.fs.search_for_pattern` for the call or literal you are about to write, `s.lsp.find_symbol` for likely names. Check `core/`, `core/widgets/`, the feature folder and section 5 of `docs/visual-design.md`.
- It exists: use it. It almost fits: extend it and update its callers. Never copy it and change the copy.
- The same logic is written inline elsewhere: move it to one home, then use it in both places, in the same change.
- It does not exist: write it once. The second use gets a named home in the same change: `core/` if two features use it, else the feature folder.
- Keep a repeat only if the two differ on purpose, or if sharing needs type casts or flags that make callers harder to read. Report it.

Never build these by hand:

| Need | Use |
| --- | --- |
| Filled button, "Try again" | `MainButton`, `TryAgainButton` |
| Text button, link | `QuietButton` |
| Button of a dialog or sheet footer | `BarButton` |
| Main button at the foot of a screen or sheet | `BottomButtonBar` |
| Icon button, add button | `HapticIconButton`, `AddButton` |
| Bottom sheet | `showAppSheet`, `SheetBody` |
| Dialog | `DialogFrame`, `showConfirmDialog`, `DialogButtons` |
| Row, single choice, date tile | `FieldRow`, `SheetRow`, `Dropdown`, `SegmentedBar`, `DateTile` |
| Cells split by hairlines | `DividedRow` |
| Heading, quiet text | `Heading`, `HintText` |
| Dot, icon on a circle | `Dot`, `IconDisc` |
| Save, then close a form | `SaveAndClose` |
| Account request, its fields and button | `AccountRequest`, `SubmitButton`, `AccountDialog` |
| Settings row | `PageRow`, `LinkRow`, `SwitchRow` |
| Tap area, hint under a field, hairline | `Tappable`, `FieldHint`, `Hairline` |
| Read error, empty list | `LoadError`, `EmptyState` |
| Fade, grow or swipe | `FadeOnChange`, `Reveal`, `SwipeSteps` |
| Date sheet frame, the log of one item | `PickerSheetLayout`, `HabitLogView` |
| Write an item or an entry, find an entry | `updateAction`, `saveEntry`, `entryOf`, `isEntryOf` |
| Who the data belongs to, what is not sent yet | `syncOwner`, `hasUnsent` |
| Status of a day, target of a day, name of a status | `ItemStatus.on`, `targetOn`, `statusName`, `statusAction` |
| Dates of an item, the reminder to plan | `ItemDates`, `activeReminder` |
| "1 day", "3 days" | `plural` |
| "week" or "habit" in a sentence, "Habit \| P1" | `Period.unit`, `ActionKind.noun`, `kindLabel` |
| Status choices of a day, mark or reset a day from a sheet | `StatusCells`, `markDay`, `resetDay` |
| Name or email field of an account | `AccountField.name`, `AccountField.email` |
| Icon used on several screens | `core/app_icons.dart` |
| Grid of date tiles by week | `weekGrid` |
| Start of code that Android runs apart from the app | `startBackground` |
| API: row times, amounts, owner column, no-store | `syncMoments`, `amountSchema`, `targetSchema`, `ownerId`, `noStore` |
| API: one field of a body, rate limit, rows in a batch, Better Auth database | `bodyField`, `perMinute`, `countRows`, `postgresAdapter` |
| API: the auth with the real services, refuse a blocked user | `createServerAuth`, `refuseBlocked` |
| App tests: database, container, tap or type then settle | `widgetDatabase`, `memoryDatabase`, `useHabitDatabase`, `databaseContainer`, `tapAndSettle`, `type` |
| Tests on a phone: start the app, find a part or a field | `startApp`, `appContainer`, `test/finders.dart` |
| API tests: rows, database, email code, rate limit hits | `test/rows.ts`, `createTestDatabase`, `readCode`, `countLimited` |

- The only hand-made buttons: `SubmitButton` (spinner), `PageSwitch` (two colors), `EmptyState` (small, centered). A new exception needs the user's yes. `mobile/test/shared_widgets_test.dart` fails on a hand-made button or bottom sheet anywhere else: use the shared widget, do not add the file to the test.
- A new shared widget or helper goes into this table, and a widget also into `docs/visual-design.md`, in the same change.

Before "done", report:

- What you searched for, what you reused and what you centralized.
- Every repeat you left, with its reason, and every repeat or misplaced file you found outside the change.

## Code size

Applies to every code change, in every session.

- Write the least code that does the job. No dead code: no unused code, branches, styles, props, imports, types or files.
- Remove anything your own change makes unused, in the same change.
- Before you finish, read your own diff and shorten it: merge steps, drop single-use variables, use destructuring and spread, use one expression where it stays clear.
- Add a helper or type only when it is used twice or a test needs it. Derive types from existing ones instead of writing them again.
- Tests are short too: share fixtures, one case per rule, no repeated cases.
- Shorter must stay readable. Do not shrink code into something hard to follow.

## Structure

Applies to every code change, in every session. Modular and central: each thing has one job and one home.

- One job per file. One widget or one class per file, named after what it holds. A file that does two jobs is split.
- Screens only compose widgets. Logic (queries, rules, mapping, formatting) lives in its own file or provider, never inside `build`.
- Group by feature: `features/<name>/`. Code used by two or more features moves to `core/` (shared widgets in `core/widgets/`). Features use `core/`. `core/` does not use features, except `router.dart`, which wires the screens.
- One source of truth. A fact lives in one place: colors (`app_colors.dart`), text sizes (`text_styles.dart`), spacing, sizes and durations (`layout.dart`), hairlines (`widgets/hairline.dart`), dates and time formats (`dates.dart`), limits (`limits.dart`), stored values such as kind and status (`action_kind.dart`, `item_status.dart`), sizes that depend on each other. All of these are in `mobile/lib/core/`. Never repeat a literal or copy a mapping.
- Use the framework or library tool first (Flutter, Riverpod, Drift, go_router, Fastify, Drizzle). Write your own only when none fits.
- Follow the standards of the stack: Effective Dart and the lints in `mobile/analysis_options.yaml`, ESLint and Prettier in `api/`. Do not invent patterns.

## Memory

Serena memory is the only project memory. Do not use Claude auto memory here.

- Read `mem:core` first. It links to the other memories.
- Keep memories short and current: business rules, decisions and constraints that code does not show.
- No long docs, history, or things easy to read from code.
- Write memory automatically. Do not ask first.
- Write only verified facts. Not sure: check code or ask.
- Decide for yourself: after a task, did the user decide something new, or change an earlier decision? If yes, write or update the memory in the same turn.
- What to save: business rules, product decisions, constraints, and why a choice was made.
- Do not save: code details, one-off task notes, things easy to read from code, or anything already in a memory.
- A changed decision replaces the old text. Delete wrong or stale memories. Never keep both.
- Check for an existing memory before adding one. Update it instead of duplicating.
- After a memory change, say in one line what was saved or changed. Run `serena memories check`.

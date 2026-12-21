# Visual design

Visual design for the Habit Tracker Android app (Flutter). Product rules come from `.serena/memories/product.md` (source of truth). Style input comes from the `ui-ux-pro-max` skill (`.agents/skills/ui-ux-pro-max/`). Contrast rules come from WCAG 2.2.

## 1. Principles

- **Minimal.** One primary action per screen. One flat list per day. Secondary actions live in a bottom sheet, not on the row. (skill: Minimalism and Swiss Style, density 3 spacious)
- **Calm.** Warm neutral surfaces, one accent color, flat surfaces, little motion. (skill: motion 2, variance 2)
- **Plain tracker.** Record what happened. No points, no badges, no coaching copy. (product.md)
- **Neutral streaks.** Habits show a plain streak number for encouragement. A skip breaks the streak. No red, no warning, no guilt copy. (product.md)
- **Offline feel.** Every action is instant and local. No spinners for local reads or writes. Offline is a quiet icon, not an error. (product.md: offline first)
- **Fast.** Create in 3 taps or fewer. Cold launch under 1 s: no font fetch, no splash animation, no network on start. (product.md)

Skill advice not followed:

- The skill "Pattern" section is for landing pages. Ignored.
- The skill says "Avoid: muted colors, low energy". This clashes with a calm product. This design picks calm: muted surfaces, one accent.
- The skill primary `#D97706` fails text contrast (3.07:1 on `#FFFBEB`, white on it 3.19:1). Tuned to `#B45309` in light mode.

## 2. Color tokens

- One accent (amber) for actions, selected date and P1 marker. One success color (green) only for done marks and done days. Everything else is warm neutral.
- No new colors for streak, priority or disabled. They reuse the roles below.
- Contrast computed with the WCAG 2.x relative luminance formula. Text needs 4.5:1 (WCAG 1.4.3). Non-text UI parts need 3:1 (WCAG 1.4.11). Disabled controls are exempt from both, but their reason text is not.
- `outline` and `outlineVariant` are for borders and dividers only. Never for text.

### Light

| ColorScheme role | Hex | Use | Contrast |
|---|---|---|---|
| `surface` | `#FFFBF5` | Screen background | - |
| `onSurface` | `#1C1917` | Main text | 16.96 on `surface`, 16.00 on `surfaceContainerLow` |
| `onSurfaceVariant` | `#57534E` | Time, labels, streak number, P2 and P3 markers, reason text | 7.40 on `surface`, 6.98 on `surfaceContainerLow`, 6.67 on `surfaceContainer`, 6.27 on `surfaceContainerHigh` |
| `surfaceContainerLowest` | `#FFFFFF` | Text fields | `onSurface` 17.49, `outline` 4.80 |
| `surfaceContainerLow` | `#FAF4EC` | Bottom sheet, menu | `onSurfaceVariant` 6.98 |
| `surfaceContainer` | `#F5EFE6` | Unselected chips, info banner | `onSurface` 15.30 |
| `surfaceContainerHigh` | `#EFE8DE` | Pressed rows | `onSurface` 14.38 |
| `primary` | `#B45309` | FAB, filled button, selected date fill, today ring, P1 marker | 4.87 on `surface`, 4.60 on `surfaceContainerLow`, 4.51 on `primaryContainer` |
| `onPrimary` | `#FFFFFF` | Text on primary (selected date) | 5.02 |
| `primaryContainer` | `#FEF3C7` | Selected chip, selected segment | - |
| `onPrimaryContainer` | `#78350F` | Text on it | 8.15 |
| `secondary` | `#57534E` | Tonal buttons | `onSecondary` `#FFFFFF` 7.63 |
| `secondaryContainer` | `#EDE6DC` | Tonal button fill | `onSecondaryContainer` `#1C1917` 14.12 |
| `tertiary` | `#047857` | Done check, progress ring, done day fill | 5.32 on `surface`, 5.02 on `surfaceContainerLow` |
| `onTertiary` | `#FFFFFF` | Day number on done day | 5.48 |
| `tertiaryContainer` | `#D1FAE5` | - | `onTertiaryContainer` `#064E3B` 8.57 |
| `error` | `#B91C1C` | Real errors only (save failed, invalid field) | 6.28 on `surface`, `onError` `#FFFFFF` 6.47 |
| `errorContainer` | `#FEE2E2` | Error banner | `onErrorContainer` `#7F1D1D` 8.20 |
| `outline` | `#78716C` | Check circle, ring track, field border | 4.65 on `surface`, 4.39 on `surfaceContainerLow` (needs 3:1) |
| `outlineVariant` | `#E7E0D6` | Dividers (decorative) | 1.27, decorative only |
| `inverseSurface` | `#292524` | Snackbar | `onInverseSurface` `#FAFAF9` 14.52 |
| `inversePrimary` | `#FBBF24` | Snackbar action | 9.09 on `inverseSurface` |

### Dark

| ColorScheme role | Hex | Use | Contrast |
|---|---|---|---|
| `surface` | `#14120F` | Screen background | - |
| `onSurface` | `#F5F5F4` | Main text | 17.14 on `surface`, 16.24 on `surfaceContainerLow` |
| `onSurfaceVariant` | `#A8A29E` | Time, labels, streak number, P2 and P3 markers, reason text | 7.41 on `surface`, 7.02 on `surfaceContainerLow`, 6.80 on `surfaceContainer`, 5.95 on `surfaceContainerHigh` |
| `surfaceContainerLowest` | `#0F0D0B` | Text fields | `outline` 5.19 |
| `surfaceContainerLow` | `#1A1815` | Bottom sheet, menu | `onSurfaceVariant` 7.02 |
| `surfaceContainer` | `#1E1B18` | Unselected chips, info banner | `onSurface` 15.71 |
| `surfaceContainerHigh` | `#2A2622` | Pressed rows | `onSurface` 13.76 |
| `primary` | `#FBBF24` | FAB, filled button, selected date fill, today ring, P1 marker | 11.20 on `surface`, 10.61 on `surfaceContainerLow`, 7.03 on `primaryContainer` |
| `onPrimary` | `#1C1917` | Text on primary (selected date) | 10.48 |
| `primaryContainer` | `#4A3410` | Selected chip, selected segment | - |
| `onPrimaryContainer` | `#FEF3C7` | Text on it | 10.54 |
| `secondary` | `#D6D3D1` | Tonal buttons | `onSecondary` `#1C1917` 11.74 |
| `secondaryContainer` | `#2F2A25` | Tonal button fill | `onSecondaryContainer` `#F5F5F4` 13.02 |
| `tertiary` | `#34D399` | Done check, progress ring, done day fill | 9.73 on `surface`, 9.22 on `surfaceContainerLow` |
| `onTertiary` | `#052E16` | Day number on done day | 7.75 |
| `tertiaryContainer` | `#064E3B` | - | `onTertiaryContainer` `#D1FAE5` 8.57 |
| `error` | `#F87171` | Real errors only | 6.76 on `surface`, `onError` `#450A0A` 5.84 |
| `errorContainer` | `#5C1A1A` | Error banner | `onErrorContainer` `#FECACA` 8.97 |
| `outline` | `#8A837D` | Check circle, ring track, field border | 5.01 on `surface`, 4.74 on `surfaceContainerLow` (needs 3:1) |
| `outlineVariant` | `#3A3530` | Dividers (decorative) | 1.54, decorative only |
| `inverseSurface` | `#E7E5E4` | Snackbar | `onInverseSurface` `#1C1917` 13.93 |
| `inversePrimary` | `#92400E` | Snackbar action | 5.65 on `inverseSurface` |

- Dark surfaces are warm near-black, not pure `#000000`, to cut glare. Dark primary is lighter amber, so it stays readable.
- Disabled check (future items): Material default `onSurface` at 38% opacity. Computed result: light `#A9A5A1` 2.37 on `surface`, dark `#6A6866` 3.37. Below 3:1 in light, allowed for inactive controls (WCAG 1.4.11 exception). The reason line next to it uses `onSurfaceVariant` (7.40 / 7.41), so the reason stays readable.

## 3. Typography

- One family: **Roboto**, the Android system font and the Material default. No bundled font, no network fetch.
- Skill suggested Lora plus Raleway. Not used: two families add weight and noise. Raleway uses old-style numbers by default, which makes times like `18:30` harder to scan.
- Sizes follow the Material 3 type scale defaults. Only these roles are used.

| TextTheme role | Size / line height (sp) | Weight | Use |
|---|---|---|---|
| `headlineSmall` | 24 / 32 | 400 | Screen title, alarm title, streak numbers on habit detail |
| `titleMedium` | 16 / 24 | 500 | Month label, sheet title, form section label |
| `bodyLarge` | 16 / 24 | 400 | Item title, text fields, date number in strip |
| `bodyMedium` | 14 / 20 | 400 | Helper copy, empty state, reason line |
| `labelLarge` | 14 / 20 | 500 | Buttons, chips, segments |
| `labelMedium` | 12 / 16 | 500 | Time, weekday in strip, progress, streak number, priority marker |

- Respect system font scale. Layouts must work at 200% (WCAG 1.4.4). Rows grow; text wraps, never clips. Date strip cells grow in height.
- Tabular figures (`FontFeature.tabularFigures()`) for times, counts and streaks, so numbers line up.

## 4. Spacing, shape, elevation, icons, touch

- Spacing scale (dp): 4, 8, 12, 16, 24, 32. Screen side padding 16. Form section gap 24.
- Radius (dp): chips and fields 8, buttons fully rounded, bottom sheet top 28, FAB 16 (Material 3 defaults).
- Elevation: flat. Rows have no cards and no shadow. Only FAB, menu and bottom sheet keep Material 3 default elevation (tonal surface color).
- Icons: Material Icons, outlined style, 24dp, bundled icon font. No emoji as icons (skill).

| Meaning | Icon |
|---|---|
| Create (FAB) | `Icons.add` |
| Not done | `Icons.radio_button_unchecked` |
| Done | `Icons.check_circle` (`tertiary`) |
| Skipped | `Icons.remove_circle_outline` (`onSurfaceVariant`) |
| Habit | `Icons.loop` |
| Recurring task | `Icons.event_repeat_outlined` |
| One-off task | none on rows; `Icons.event_outlined` in the create menu |
| Streak | `Icons.link` (a chain of days; no flame) |
| Reminder: notification / alarm | `Icons.notifications_none` / `Icons.alarm` |
| Jump to date | `Icons.calendar_month_outlined` |
| Offline | `Icons.cloud_off_outlined` |
| Settings | `Icons.settings_outlined` |
| Health, Fitness, Finance, Work | `Icons.favorite_outline`, `Icons.fitness_center`, `Icons.account_balance_wallet_outlined`, `Icons.work_outline` |
| Learning, Home, Personal, Other | `Icons.school_outlined`, `Icons.home_outlined`, `Icons.person_outline`, `Icons.category_outlined` |

- Touch targets at least 48x48dp, at least 8dp apart (skill, Android guideline). 24dp icons sit inside 48dp tap areas.

## 5. Components

- **Date strip** (top of Home, horizontal `ListView.builder`, no end in either direction):
  - Cell: weekday (`labelMedium`) over date number (`bodyLarge`). 48dp wide minimum.
  - Selected date: `primary` filled circle, `onPrimary` number. Today (when not selected): `primary` 2dp ring. Shape differs, so not color alone.
  - Opens on today. App bar shows the month of the selected date, a "Today" `TextButton` when not on today, and a jump icon that opens `showDatePicker` for far dates.
- **Item row** (`ListTile`, min height 56dp, no card):
  - Leading, 48dp tap area: yes/no item shows check circle, one tap marks done. Numeric item shows a progress ring (`tertiary` on `outline` track); tap opens the numeric log sheet.
  - Title: `bodyLarge`, max 2 lines then ellipsis.
  - Subtitle (`labelMedium`, `onSurfaceVariant`): time, kind icon, then progress text when it applies: "3 of 8 glasses", "2 of 4 this week".
  - Trailing: priority marker, then streak (habits only, hidden when 0).
  - Tap row body: opens the item sheet. No swipe actions (no hidden gestures).
- **Priority marker**: text label "P1", "P2", "P3" in `labelMedium`. P1 in `primary`, P2 and P3 in `onSurfaceVariant`. P4 shows no marker. The text carries the meaning; color is extra (WCAG 1.4.1).
- **Streak** on a row: `Icons.link` 16dp plus number, `onSurfaceVariant`. Semantics: "Streak 12". No color change, no animation when it grows or breaks.
- **Daily progress**: one line under the date strip, `labelMedium`, `onSurfaceVariant`: "3 of 7 done". No bar, no percent.
- **FAB**: `FloatingActionButton` (`Icons.add`, label "Add"), bottom right. Opens the create menu (`MenuAnchor`) with 2 items: "One-off task" and "New habit or task".
- **Bottom sheet** (`showModalBottomSheet`, `surfaceContainerLow`, drag handle): item sheet, numeric log, repeat rule.
- **Form controls**: `TextField` with visible label above (skill: no placeholder-only labels). `SegmentedButton` for kind, reminder, priority, value type and period. `ChoiceChip` with icon for category. Selected segment or chip: `primaryContainer` fill plus check icon (not color alone). `ListTile` rows open date and time pickers.
- **Date and time entry**: `showDatePicker` and `showTimePicker`, both allow switching to keyboard entry (Material input mode). Time is optional; date has a default.
- **Buttons**: one `FilledButton` per screen or sheet (main action). `TextButton` or tonal for others.
- **Info banner** (future date): `surfaceContainer` strip, `Icons.info_outline`, `bodyMedium` `onSurfaceVariant`. Not dismissible.
- **Empty state**: one line of text plus one `TextButton` (skill). No illustration.
- **Snackbar** (`inverseSurface`, floating): after done, skip, delete, late done. Text plus "Undo" (`inversePrimary`). 4 s. One at a time.
- **Offline marker**: `Icons.cloud_off_outlined` in the app bar, tooltip "Offline. Changes are saved on this phone."

## 6. Screens

### Home

- Order of rows: by time, early first. Items without time at the end. Same time, or both without time: P1 first, then title A to Z. Priority changes only order and marker.
- Done items stay in place (check filled, title `onSurfaceVariant`). The list does not jump on tap.

```
+--------------------------------------+
| December 2026     Today  [cal] [gear]|
| Sat  Sun (Mon) Tue  Wed  Thu  Fri  > |
| 19   20  [21]  22   23   24   25     |
| 3 of 6 done                          |
|--------------------------------------|
| (v) Morning run                      |
|     05:30 [loop]          P1  [ln] 12|
| (3) Drink water                      |
|     08:00 [loop] 3 of 8 glasses [ln]4|
| ( ) Pay electricity bill             |
|     10:00                        P2  |
| (v) Gym                              |
|     18:30 [loop] 2 of 4 this week    |
| ( ) Read 10 pages                    |
|     [loop]                           |
| ( ) Water plants                     |
|     [repeat]                         |
|                                 [+]  |
+--------------------------------------+
[21] selected  (v) done  (3) progress ring  [ln] streak  [cal] jump to date
```

- Future date: info banner "Future date. You can mark these done on the day." under the progress line. Leading controls disabled. Progress line hidden.
- Past date: same list. Not-done items show "Not done" in the subtitle (`onSurfaceVariant`) and stay tappable. Marking done shows snackbar "Marked done for Mon, 14 Dec." with Undo.

### Create menu (FAB)

```
+--------------------------------------+
|        +---------------------------+ |
|        | [event] One-off task      | |
|        | [loop]  New habit or task | |
|        +---------------------------+ |
|                                 [x]  |
+--------------------------------------+
```

- Menu opens above the FAB; FAB icon turns to close while open. Tap outside or back closes it.

### One-off task form (full screen)

- Fields (product.md): Title, Date (default: selected Home date), Time (default none), Reminder (default None), Priority (default P4), Category (default Other).

```
+--------------------------------------+
| [x]  New one-off task       [ Save ] |
| Title                                |
| [ Pay electricity bill_            ] |
| [event] Date          Mon, 21 Dec  > |
| [time]  Time              No time  > |
| Reminder  (None) (Notify) (Alarm)    |
| Priority  ( P1 )( P2 )( P3 )(P4 v)   |
| Category                             |
| (Health)(Fitness)(Finance)(Work)     |
| (Learning)(Home)(Personal)(Other v)  |
+--------------------------------------+
|            keyboard                  |
+--------------------------------------+
```

- Title focused on open; keyboard shows at once. Save disabled until title has text. Keyboard "Done" also saves.
- Reminder disabled until a time is set: "Set a time to add a reminder." Alarm without permission: "Alarms need permission." plus "Allow" (opens Android settings).

### New habit or task form (full screen)

```
+--------------------------------------+
| [x]  New habit or task      [ Save ] |
| Title                                |
| [ Drink water_                     ] |
| Kind      (Habit v) (Recurring task) |
| Repeat               Every day     > |
| Start date            Mon, 21 Dec  > |
| End date               No end      > |
| Time                     08:00     > |
| Reminder  (None) (Notify v) (Alarm)  |
| Track     (Yes/No) (Number v)        |
| Target [ 8   ]  Unit [ glasses   ]   |
| Priority  ( P1 )( P2 )( P3 )(P4 v)   |
| Category  (Health v) (Fitness) ...   |
+--------------------------------------+
```

- Defaults: kind Habit, repeat every day, start date = selected Home date, no end, no time, reminder None, Yes/No, P4, Other.
- Target and Unit show only when "Number" is picked. Target uses number keyboard, must be above 0.
- End date before start date: inline `error` text "End date must be after start date." Save disabled.
- Kind helper line: Habit "Shows a streak." Recurring task "Kept as a record only." (product.md)

### Repeat rule sheet

```
Fixed days                         Times per period
+------------------------------+   +------------------------------+
| Repeat                       |   | Repeat                       |
| (Fixed days v) (Times per..) |   | (Fixed days) (Times per.. v) |
| (Daily)(Weekdays v)          |   | [ - ]   4   [ + ]  times per |
| (Month dates)(Yearly)        |   | (Week v) (Month) (Year)      |
| M  T  W  T  F  S  S          |   | Any day counts.              |
|[M][T] W [T] F  S  S          |   | Shown as "2 of 4 this week". |
|               [   Done   ]   |   |               [   Done   ]   |
+------------------------------+   +------------------------------+
```

- Fixed days: Daily; Weekdays (7 toggle chips); Month dates (1 to 31 grid of toggle chips); Yearly (date picker for day and month). Done disabled until one day is picked.
- Times per period: stepper, min 1, max = days in the period (7, 31, 366). (product.md: N per period)
- Summary on the form row: "Mon, Tue, Thu", "4 times a week".

### Numeric log sheet

```
+--------------------------------------+
|              ----                    |
| Drink water            Mon, 21 Dec   |
|      [ - ]      3      [ + ]         |
|            3 of 8 glasses            |
| Or type: [ 3      ]      [  Save  ]  |
+--------------------------------------+
```

- Stepper changes by 1. Typed value replaces the count. Min 0; above target allowed.
- Done when value reaches target (product.md): ring full, check inside. Works on past dates; on future dates the ring is disabled.

### Item sheet (tap a row)

```
+--------------------------------------+
|              ----                    |
| Morning run                          |
| 05:30, every day, Health             |
| [link] Streak 12                     |  habits only
| [       Mark done        ]           |  FilledButton ("Undo done" if done)
| Skip                                 |
| View details                         |  habits only
| Edit                        Delete   |
+--------------------------------------+
```

- Future date: "Mark done" and "Skip" disabled, same reason line as the banner. Delete asks once: "Delete Morning run? Past records are removed too." Buttons "Cancel", "Delete". Snackbar with Undo after.

### Habit detail

```
+--------------------------------------+
| [<]  Morning run         [edit] [:]  |
| Every day, 05:30, Health             |
|   Current        Best                |
|   12 days        30 days             |
| [<]      December 2026          [>]  |
|  M   T   W   T   F   S   S           |
|     (1) (2) (3)  4  (5) (6)          |
| (7) (8) (9)(10)(11)(12)(13)          |
| (14)...                  _21_        |
+--------------------------------------+
(n) = done day (filled circle)   _21_ = today (underline)
```

- Numbers `headlineSmall`, labels `labelMedium`. No chart, no percent, no dashboard (product.md: out of scope).
- Done day: `tertiary` filled circle, `onTertiary` number (5.48 / 7.75). Not done: plain number. Today: `primary` underline. Read only; logging happens on Home.
- Broken streak, calm: "Current 0 days" next to "Best 30 days". No message, no color change.
- N per period habit: streak counts periods, shown as "3 weeks" (see open questions).

### Settings

```
+--------------------------------------+
| [<]  Settings                        |
| Theme                                |
| (o) System default                   |
| ( ) Light                            |
| ( ) Dark                             |
| Daily overview               [ on ]  |
| Time                       07:00   > |
| Notifications          Allowed       |
| Alarms          Not allowed  [Allow] |
| Alarms ring at the set time, even    |
| when the phone is locked.            |
+--------------------------------------+
```

- Theme: `RadioListTile` x3. Default System. Applies at once, no Save. Stored in device local storage, not SQLite, not synced (product.md).
- Daily overview: `SwitchListTile`. Turning on asks for notification permission if needed, then opens the time picker. Time row disabled while off. No default time chosen by the app; user picks it.
- Permission rows: status text plus "Allow" `TextButton` only when not allowed. Opens Android settings. (product.md: exact-alarm and full-screen permissions)

### Daily overview notification

```
+--------------------------------------+
| Habit Tracker                  07:00 |
| Today: 6 items                       |
| 05:30 Morning run                    |
| 08:00 Drink water                    |
| 10:00 Pay electricity bill           |
| Read 10 pages                        |
+--------------------------------------+
```

- Lists all of that day's items in Home order, early ones included (product.md). Android may cut long lists; tap opens Home on today. Zero items: "Nothing planned today."

### Reminder notification and alarm screen

```
Notification                         Alarm (full screen, lock screen)
+------------------------------+   +------------------------------+
| Habit Tracker          08:00 |   |            08:00             |
| Drink water                  |   |         Drink water          |
| [ Mark done ]                |   |       [heart] Health         |
+------------------------------+   |   [       Mark done      ]   |
                                   |   [        Snooze        ]   |
                                   |   [         Stop         ]   |
                                   +------------------------------+
```

- Alarm: time `headlineSmall` or larger, title `titleMedium`. Rings until "Snooze", "Stop" or "Mark done". Snooze length is not set yet. Numeric items: "Mark done" becomes "Open" (log needs a number).

## 7. States

| State | Look | Copy |
|---|---|---|
| Loading | Nothing shown. Local SQLite read is fast; no spinner, no skeleton | - |
| Empty (date) | Centered text plus `TextButton` that opens the create menu | "Nothing on this day." Button: "Add" |
| Empty (first run) | Same layout | "No habits or tasks yet." Button: "Add" |
| Error (local write) | `errorContainer` banner on top of the list | "Could not save. Please try again." |
| Error (form field) | `error` text under the field, Save disabled | Field specific, for example "End date must be after start date." |
| Offline | App bar icon only. Sync runs later | Tooltip: "Offline. Changes are saved on this phone." |
| Done | `tertiary` check, title `onSurfaceVariant`, stays in place | Snackbar "Done." plus Undo |
| Done late (past date) | Same as done | Snackbar "Marked done for Mon, 14 Dec." plus Undo |
| Skipped | `Icons.remove_circle_outline`, "Skipped" in subtitle, `onSurfaceVariant`, no red, no strike | Snackbar "Skipped." plus Undo |
| Not done (past date) | Empty check, "Not done" in subtitle, still tappable | - |
| Future (disabled) | Check at 38% `onSurface`, banner with reason | "Future date. You can mark these done on the day." |
| Streak broken | Row streak hidden (0). Detail shows "Current 0 days" | No message |

## 8. Motion

- Durations 150 to 300 ms (skill). Standard Material easing.
- Allowed: bottom sheet slide, menu fade, check icon fill (150 ms), ring fill (200 ms), date strip scroll to selected, snackbar slide.
- Not allowed: confetti, bounce, streak count-up, celebration, looping animation on idle screens, splash animation.
- Reduce motion: when `MediaQuery.disableAnimationsOf(context)` is true, set durations to zero (skill).
- Haptics: light click on done. Nothing else.

## 9. Accessibility checklist

- [ ] Text contrast at least 4.5:1, UI parts at least 3:1, both themes (WCAG 1.4.3, 1.4.11). Tables above.
- [ ] No info by color alone: done is an icon shape, chips and segments show a check, priority is text, kind is icon plus label, selected date is a fill, today is a ring (WCAG 1.4.1).
- [ ] Touch targets at least 48x48dp, 8dp apart (skill, Android).
- [ ] Every icon button has a tooltip and a `Semantics` label.
- [ ] Screen reader labels: row "Morning run, 05:30, habit, priority 1, streak 12, not done"; future control "Can be marked done on Wed, 23 Dec"; date cell "Monday, 21 December, today, selected".
- [ ] Works at 200% font scale with no clipped text (WCAG 1.4.4).
- [ ] Visible focus on all controls (skill).
- [ ] Every form field has a visible label (skill).
- [ ] Snackbar Undo reachable with TalkBack before it hides.
- [ ] Reduce motion respected.
- [ ] No hardcoded colors in widgets; only `Theme.of(context)` (skill).

## 10. Flutter mapping

- Current setup (`mobile/`): `main.dart` is the template, imports `package:material_ui/material_ui.dart`, uses `ColorScheme.fromSeed(Colors.deepPurple)` and only `theme`. No theme files yet.
- Proposed files:
  - `mobile/lib/theme/app_theme.dart`: two `ColorScheme` constants (light, dark) with the full `ColorScheme(...)` constructor and the hex values in section 2. Not `fromSeed`; seed output does not match the checked contrast values.
  - One function `ThemeData buildTheme(ColorScheme scheme)` for both themes, so component themes are written once.
- `MaterialApp`: `theme: buildTheme(lightScheme)`, `darkTheme: buildTheme(darkScheme)`, `themeMode` from the saved setting, default `ThemeMode.system`.
- Theme storage: `shared_preferences` (device local storage, product.md). Needs adding to `pubspec.yaml`.
- `ThemeData` settings in `buildTheme`:
  - `colorScheme: scheme`, `scaffoldBackgroundColor: scheme.surface`.
  - `textTheme`: Material 3 default (Roboto). Only change: tabular figures where numbers show.
  - `listTileTheme`, `chipTheme`, `segmentedButtonTheme`, `filledButtonTheme`, `bottomSheetTheme` (`showDragHandle: true`), `snackBarTheme` (`behavior: SnackBarBehavior.floating`), `dividerTheme` (`outlineVariant`).
  - `pageTransitionsTheme`: default Android transition.
- Token mapping:

| Token | Flutter |
|---|---|
| Colors | `Theme.of(context).colorScheme.<role>` |
| Type | `Theme.of(context).textTheme.<role>` |
| Spacing | one small `abstract final class Space` with the 6 values, only if used in 2 or more places |
| Radius | component themes in `buildTheme`, not per widget |
| Icons | `Icons.*` from section 4 |
| Categories | hardcoded JSON in the app (product.md); each entry maps to one icon from section 4 |

- Cold launch: read the saved theme before `runApp` together with the database open, so there is no flash of the wrong theme.

## 11. Create flow tap count

- Target: 3 taps or fewer (product.md). Typing the title is not a tap.
- Fastest path, both forms: 1. FAB. 2. Menu choice. Type title. 3. Save. **3 taps from Home** (1 tap after the menu choice). Uses the defaults above.
- With a time: plus Time row plus picker OK = 5 or more taps. Reminder adds 1 more. The 3-tap target holds for the default path only.

## Open questions

- **Streak unit for N per period habits.** Proposal: count periods met in a row, shown as "3 weeks". Fixed-day habits count scheduled days done in a row, shown as "12 days". Confirm.
- **Month dates 29, 30, 31.** In months without that date, skip it or use the last day of the month? Affects what shows on Home and the streak.
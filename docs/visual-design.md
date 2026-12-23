# Visual design

Visual design for the Habit Tracker Android app (Flutter). Product rules come from `.serena/memories/product.md` (source of truth). Choices made in chat come from `.serena/memories/decisions.md`. Colors and shapes are copied from the Focus Pomodoro app. Contrast rules come from WCAG 2.2.

Status: Today screen with its item list (display only, no mark done yet), Settings, the create form, the repeat screen and the add sheet are built. Reminders, alarms and the daily overview are built too. Item sheet and habit detail below are planned, with colors mapped to the real tokens.

## 1. Principles

- **Minimal.** One primary action per screen. One flat list per day. No cards (except on Plans and Categories), no shadows.
- **Neutral base, color with a job.** Surfaces and text are stepped neutral shades, like Focus Pomodoro. Color is used only for these (user choice):
  - Violet accent: what is selected and the main action.
  - Status: green for done, red for failed, amber for pending, blue grey for skipped (`done`, `failed`, `pending`, `skipped` and their soft fills in `app_colors.dart`). They show on the status disc, in the entry sheet and on the habit screen. The status disc of the Today list keeps its grey clock for pending.
  - Time on the Today list: amber from 30 minutes before to 30 minutes after it (`dueWindow`), red after that. Only today, and only until the item has a result (`due_color.dart`).
  - Category: a dark icon on a solid tile of its color. The user picks the color.
  - Priority: P1 red, P2 orange, P3 yellow, on the kind chip of the Today list and in the create form. P4 is the default and stays grey.
  - Results: the ring is split by status color, and a running streak is `done` green. A streak of 0 and the best streak stay neutral. The habit score is green from 75%, yellow from 50%, orange from 25% and red below (`scoreColor`).
  - Swipe: red for delete, blue for edit.
- **Plain tracker.** Record what happened. No points, no badges, no coaching copy. (product.md)
- **Neutral streaks.** Habits show a plain streak number. A skip neither adds to nor breaks the streak. No warning color, no guilt copy. (product.md)
- **Offline feel.** Every action is instant and local. No spinners for local reads or writes. Offline is a quiet icon, not an error. (product.md)
- **Fast.** Create in 3 taps or fewer. Cold launch under 1 s: no font fetch, no splash animation, no network on start. (product.md)
- **Delicate.** System font, default weight, 0.5 hairlines, thin outline icons. No Material chips, list tiles or outlined fields on forms.

## 2. Color tokens

- All colors live in `mobile/lib/core/app_colors.dart` (`AppColors`). Widgets read `context.colors.<name>`. No hex and no alpha in widgets.
- Shades match Focus Pomodoro: canvas, surface, elevated, hairline, border, three text steps.
- One accent: `highlight` is violet, light in dark (`#A78BFA`) and deep in light (`#6D28D9`). `onHighlight` is for text and icons on it. `highlightSoft` is the accent at 14% (dark) or 8% (light), for selected chip and cell fills.
- The accent is for: selected bottom tab, habit tab underline, selected segment, selected radio and checkbox, Confirm and TODAY buttons, add button, filled buttons, selected date and time, today outline. Never for plain headings or values. Selection also has a fill, outline or shape, never hue alone.
- Category colors are saved with each category. `CategoryTile` draws the tile, and `ItemIcon` draws it for a category id. The icon on it is a dark shade of the color, or white on a very dark color (`onCategoryColor`). Small text in a category color goes through `AppColors.readable`.
- A past day with no mark is plain pending, with no red time. Disabled uses `muted` for row values and filled buttons, and `faint` for days, arrows, text buttons and status cells.
- Needs-fixing messages (`FieldHint`) use normal `text` color. Skipped and disabled use `muted`.
- Contrast uses the WCAG 2.x relative luminance formula (computed with a script, not from a tool). Text needs 4.5:1, disabled text too (user choice, stricter than WCAG). Non-text UI parts need 3:1.

### Dark

| Token | Hex | Use | Contrast |
|---|---|---|---|
| `background` | `#09090B` | Screen, bottom bar | - |
| `surface` | `#141417` | Bottom sheet, segmented bar track | `text` 17.61 |
| `elevated` | `#1E1E24` | Dialogs, pickers, selected segment | `text` 15.89, `muted` 6.47 |
| `hairline` | `#36363C` | Dividers, disabled button fill | decorative, 1.66 on `background`; `muted` 4.68 on it |
| `border` | `#6F6F78` | Unselected radio and checkbox, drag handle | 4.00 on `background`, 3.70 on `surface`, 3.33 on `elevated` |
| `text` | `#FAFAFA` | Titles, row labels, hints | 19.06 on `background` |
| `muted` | `#A1A1AA` | Values, hints in fields, unselected icons, reason text | 7.76 on `background`, 7.17 on `surface`, 6.47 on `elevated` |
| `faint` | `#8E8E97` | What cannot be tapped or has not come yet: disabled days, arrows and text buttons, the clock of a day ahead | 6.13 on `background`, 5.66 on `surface`, 5.11 on `elevated`, 4.57 on `cell` |
| `cell` | `#27272D` | Soft fill for date cells (strip, month grid, year grid), grey chips and unselected cells | 1.24 on `surface`, 1.34 on `background`; `text` 14.23, `muted` 5.79 on it |
| `highlight` | `#A78BFA` | Accent | 7.31 on `background`, 6.76 on `surface`, 6.09 on `elevated` |
| `onHighlight` | `#09090B` | Text and icon on `highlight` | 7.31 |
| `highlightSoft` | `#A78BFA` at 14% | Selected chip and cell fill | `text` 16.08 on `background`, 12.70 on `elevated` |

### Light

| Token | Hex | Use | Contrast |
|---|---|---|---|
| `background` | `#FFFFFF` | Screen, bottom bar | - |
| `surface` | `#F4F4F5` | Bottom sheet, segmented bar track | `text` 16.12 |
| `elevated` | `#FFFFFF` | Dialogs, pickers, selected segment | `text` 17.72, `muted` 7.73 |
| `hairline` | `#D4D4D8` | Dividers, disabled button fill | decorative, 1.48 on `background`; `muted` 5.23 on it |
| `border` | `#85858E` | Unselected radio and checkbox, drag handle | 3.66 on `background`, 3.33 on `surface` |
| `text` | `#18181B` | Titles, row labels, hints | 17.72 on `background` |
| `muted` | `#52525B` | Values, hints in fields, unselected icons, reason text | 7.73 on `background`, 7.03 on `surface` |
| `faint` | `#65656E` | Same | 5.77 on `background`, 5.25 on `surface`, 4.55 on `cell` |
| `cell` | `#E4E4E7` | Same | 1.15 on `surface`, 1.27 on `background`; `text` 13.96, `muted` 6.09 on it |
| `highlight` | `#6D28D9` | Accent | 7.10 on `background`, 6.46 on `surface` |
| `onHighlight` | `#FAFAFA` | Text and icon on `highlight` | 6.81 |
| `highlightSoft` | `#6D28D9` at 8% | Selected chip and cell fill | `text` 15.56 on `background`, 14.22 on `surface` |

### Categories

The same in both themes. The 20 fixed shades are `categoryPalette` (`core/category_colors.dart`), and the 14 categories of a new database are in `core/default_categories.dart`, both copied from the user's screenshots. `test/categories_test.dart` checks the contrast: 3:1 or more for the icon on its tile, 4.5:1 or more for the text of a chip in a fixed shade.

### Priorities

From `priorityColor` (`core/priorities.dart`). Used for small text, so each is 4.5:1 or more on its own 15% tint on `background`. The lowest is 4.76 (P2, light). Light yellow is a dark mustard, as bright yellow text cannot be read on white.

| Priority | Token | Light | Dark |
|---|---|---|---|
| P1 | `failed` | `#B91C1C` | `#F87171` |
| P2 | `orange` | `#B23A0A` | `#FB923C` |
| P3 | `yellow` | `#7A5F00` | `#FDE047` |
| P4 (default) | `muted` | `#52525B` | `#A1A1AA` |

### Rules and known gaps

- `test/app_colors_test.dart` checks these ratios in both themes. A new shade must pass it.
- Use `muted` for all secondary text. It passes 4.5:1 on every surface in both themes.
- A status color passes 4.5:1 on its own soft fill, on `background` and `surface`.
- Days of other months that can be tapped are `muted`. `faint` is only for what cannot be tapped or has not come yet.
- The accent passes 4.5:1 on every surface in both themes, so it can be used for text and icons.
- Unselected radio and checkbox use `border`, which is 3:1 or more on every surface in both themes.
- Dialogs: Cancel is `muted`, Confirm is `highlight`, so the main choice is the brighter one.
- Dialogs have a 1dp `hairline` outline (`dialog_shape.dart`) because light `elevated` equals `background`.
- Disabled filled button: `hairline` fill, `muted` text. The reason is always shown as a `FieldHint` line.

## 3. Typography

- One family: the Android system font (Roboto). No bundled font, no network fetch.
- Default weight everywhere. No `fontWeight` anywhere (user choice).
- The scale lives in `core/text_styles.dart` (`titleStyle` 22, `headingStyle` 18, `dialogTitleStyle` 16, `rowStyle` 15, `labelStyle` 14, `hintStyle` 13, `captionStyle` 12). Spacing, sizes and durations live in `core/layout.dart`. Theme files (`app_theme.dart`, `picker_theme.dart`) set their own sizes. Only these are used:

| Use | Size (sp) |
|---|---|
| Time in reminder dialog, time picker and alarm screen | 48 |
| Date picker headline | 28 |
| Title field on the create form | 22 |
| App bar title | 17 |
| Dialog title, add sheet option title | 16 |
| Row label and value, input text | 15 |
| Button text | 14 to 15 |
| Add sheet description, `FieldHint`, small label | 13 |
| Picker caption, weekday header | 12 |
| Bottom bar label, text counter | 11 |

- Respect system font scale. Layouts must work at 200% (WCAG 1.4.4). Rows grow; text wraps, never clips.
- Tabular figures (`FontFeature.tabularFigures()`) for times, counts and streaks, so numbers line up. Not added yet.

## 4. Spacing, shape, elevation, icons, touch

- Side padding 16 on every screen (`sidePadding`), 8 around the cards of Plans. Row height 52. Icon to label gap 16.
- Radius (dp): dialogs and pickers 20 and 16, bottom sheet top 20, segmented bar 12, buttons fully rounded, add button circle.
- Elevation: none anywhere. Surfaces are told apart by shade and hairline, not shadow.
- Lines: 0.5dp `hairline` between rows and in dialogs.
- Icons: Material Icons, outlined, 22dp on rows, thin. No emoji as icons.

| Meaning | Icon |
|---|---|
| Create | `Icons.add` |
| Not done | `Icons.schedule` in `muted` on a `cell` disc (faint, no disc fill on a future date) |
| Done | `Icons.check` in `done` (green) on a `doneSoft` disc |
| Failed | `Icons.close` in `failed` (red) on a `failedSoft` disc |
| Skipped | `Icons.remove_circle_outline` (`muted`) |
| Habit | `Icons.loop` |
| Recurring task | `Icons.event_repeat_outlined` |
| Streak | `streakIcon` in `core/app_icons.dart` (`Icons.link`, a chain of days; no flame) |
| Calendar | `calendarIcon` in `core/app_icons.dart` (`Icons.date_range_outlined`) |
| Score on a Plans card | `Icons.check_circle_outline` |
| Reminder: notification / alarm | `Icons.notifications_none` / `Icons.alarm` |
| Offline | `Icons.cloud_off_outlined` |
| Theme: dark / light / system | `Icons.dark_mode`, `Icons.light_mode`, `Icons.computer` |
| Create form rows | `event_outlined`, `event_busy_outlined`, `repeat`, `notifications_outlined`, `layers_outlined`, `flag_outlined`, `category_outlined`, `show_chart`, `track_changes`, `straighten` |

- Touch targets at least 48x48dp, at least 8dp apart. Small icons sit inside larger tap areas.

## 5. Components

Built (files in `mobile/lib/core/widgets/` unless noted):

- **Add button** (Today): flat circle 48dp, `highlight` fill, `onHighlight` plus, no shadow. Opens the add sheet.
- **Add sheet** (`features/today/add_sheet.dart`): bottom sheet on `surface` with drag handle. Three rows: Habit, Recurring task, Task. Each has a title and a one-line description in `muted`. Each opens the create form.
- **Field row** (`field_row.dart`): 52dp, `muted` outline icon, label, value in `muted` ("Not set" when empty), 0.5 `hairline` below. Optional clear cross.
- **Input row** (`features/create/input_row.dart`): field row with a text field on the right.
- **Dropdown** (`dropdown.dart`): a field row that opens a centered dialog with a radio list. Picking closes it. Used for Type, Priority, Category, Tracking.
- **Option row** (`option_row.dart`): radio (circle). Selected: `highlight`. Unselected: `border`.
- **Dialog frame** (`dialog_frame.dart`): `elevated`, 20dp radius, `hairline` outline. Centered title in `text`. Optional Cancel (`muted`) and Confirm (`highlight`) split by a hairline.
- **Field hint** (`field_hint.dart`): one line of 13sp `text`, grows in under a row or above a button. Live region for screen readers.
- **Segmented bar** (`segmented_bar.dart`): 48dp, `surface` track, 12dp radius. One `elevated` indicator with a `highlight` outline slides between segments (250 ms, ease-out). Selected: `highlight` icon and label. Unselected: `muted`. Used for the theme choice.
- **Day chips** (`features/create/day_chips.dart`): `highlightSoft` fill, `text` label, `highlight` cross. A "+" chip in `hairline` adds more.
- **Time picker** (`core/picker_theme.dart`): Material picker on `elevated`. Time hand and AM/PM in `highlight`.
- **Date picker** (`core/date_picker/date_picker_sheet.dart`, `showDatePickerSheet`): the one date picker of the app, used on Home, in the create form (Start, End) and on the Statistics tab, where it picks a month or a year (`DateUnit`). The arrows move a month over the days and a year over the months; over the year grid they are disabled, as it scrolls. Our own bottom sheet, not Material. Days outside the optional first and last date are faint and not tappable; TODAY is disabled when today is outside.
- **Bottom bar**: Material `NavigationBar` on `background` with a 1dp `hairline` on top, no indicator, no ripple. Selected tab: filled icon in `highlight`. Others: outlined icon in `muted`.
- **Filled button**: stadium shape, 44dp, `highlight` fill. One per screen.
- **Date tile** (`date_tile.dart`): rounded tile on `cell`, selected `highlight` fill with `onHighlight` text, today thin `highlight` outline, optional no fill with `faint` text. Shared by the date strip, month grid and year grid. No ripple.
- **Sheet footer** (`sheet_footer.dart`): one or two full-width 56dp actions under a `hairline`. Start is `muted`, the optional end is `highlight`. Used by the date sheet (CLOSE, TODAY) and the yearly date sheet (CLOSE).

Planned:

- **Date strip** (top of Home, horizontal list, 24 years back to 24 ahead of this year, see `core/dates.dart`): rounded pill (16dp radius, 48dp wide) with weekday over date number on `cell`. Selected: `highlight` fill with `onHighlight` text. Today (not selected): `highlight` 1dp outline. No tap ripple. Opens with today in the middle. Title top left is "Today" or the date, and the calendar icon opens a date bottom sheet: month and year centred with arrows at the edges, weekday header, a soft `cell` square per day (neighbouring months have no square, just `muted` numbers), then a hairline and full-width CLOSE (`muted`) and TODAY. Month and year are two buttons: tap the month for the 12 months of that year, tap the year for a year grid. Picking a year opens the month grid; picking a month returns to the days. Months outside the range are faint and not tappable. Calendar icon: `calendarIcon`. Tapping a day closes the sheet and moves to it.
- **Item row** (built, `features/today/item_row.dart`, no card, 0.5 `hairline` between rows starting under the title, side padding 16): left a 40dp category tile (radius 12, `ItemIcon`). Middle: title 15sp, then a wrap of small chips (`MetaChip`: radius 6, 12sp, `muted` on `cell`, or a color on its soft tint): kind with priority ("Habit", "Recurring task | P2", "Task | P1") in the priority color, reminder (bell or alarm icon plus time in the device 12h or 24h format, time only when reminder is none). Right: 40dp status disc (`StatusDisc`, `ItemStatus`): grey clock (pending), faint clock with no fill (future date), green check (done), red cross (failed). Grey minus (skipped). Tapping a row opens the entry sheet (`features/today/entry_sheet.dart`): title, date chip and category tile, then Pending, Done and Fail cells (the chosen one takes its status color), Reminders, note, Skip, Reset entry, Activity and an icon bar to the Calendar, Statistics and Edit tabs of the habit screen. For a one-off task: only Pending and Done, Reminders, note, Activity and an Edit icon that opens the edit form. No "Not done" text. Row semantics are merged, the disc says "Not done", "Upcoming", "Done", "Failed" or "Skipped". Swipe: right deletes, left edits.
- **Priority marker**: "P1", "P2" or "P3" after the kind in the same chip, which takes the priority color. P4 is the default and is not shown (user choice). Sort still uses it. In the create form the value on the Priority row and the flag of each option take the same color.
- **Streak**: `streakIcon` 16dp plus number in `muted`. Semantics "Streak 12". No animation.
- **Daily progress** (built, `features/today/day_progress.dart`): one line under the date strip in 13sp `muted`: "3 of 7 done". No bar, no percent. Skipped items are not counted, nor is a "some days per period" item once its goal is met, except on the days it was done. Hidden on an empty day and on a day ahead.
- **Info banner** (future date): `surface` strip, `Icons.info_outline`, `muted` text. Not dismissible.
- **Empty state**: one line of text plus one text button. No illustration.
- **Snackbar**: `elevated`, floating, text in `text`, "Undo" in `highlight`. 4 s. One at a time.
- **Offline marker**: `Icons.cloud_off_outlined` in the app bar, tooltip "Offline. Changes are saved on this phone."

## 6. Screens

### Home (planned)

- Order of rows: by time, early first. Items without time at the end. Same time, or both without time: P1 first, then title A to Z.
- Done items stay in place (check in `done`, title in `muted`). The list does not jump on tap.

```
+--------------------------------------+
| December 2026     Today  [cal]       |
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
|                                 (+)  |
|--------------------------------------|
|    Today        Plans      Settings  |
+--------------------------------------+
[21] selected  (v) done  (3) progress ring  [ln] streak  [cal] jump to date
```

- Future date: info banner "Future date. You can mark these done on the day." Leading controls disabled. Progress line hidden.
- Past date: same list. Not-done items show "Not done" in the subtitle and stay tappable. Marking done shows snackbar "Marked done for Mon, 14 Dec." with Undo.

### Add sheet

```
+--------------------------------------+
|                 ----                 |
| Habit                                |
| Repeats. Tracks streak and score.    |
| Recurring task                       |
| Repeats. No streak or score.         |
| Task                                 |
| Once, on one date.                   |
+--------------------------------------+
```

### Create form (full screen)

- Route `/new?kind=habit|recurring|oneOff`, outside the tabs. Never a bottom sheet (user choice).
- App bar: close button and "New habit", "New recurring task" or "New task". Save is a filled button pinned at the bottom.
- One-off task: a Date row in place of Repeat, and no Tracking, Start, End or Type.

```
+--------------------------------------+
| [x]  New habit                       |
| Title_                         0/50  |
| [ev]  Start              21 Dec 2026 |
| [ev]  End                    Not set |
| [rep] Repeat                 Every day|
| [bell] Time                  Not set |
| [lay] Type                     Habit |
| [flag] Priority                   P4 |
| [cat] Category                 Other |
| [chart] Tracking             Yes / No|
| [trk] Target                       0 |
| [str] Unit                     e.g. km|
|                                      |
| Could not save. Try again.           |
| [             Save               ]   |
+--------------------------------------+
```

- Defaults: start today, no end, repeat every day, no time or reminder, Type from the add sheet, P4, Other, Yes / No.
- Title max 50 characters. Keyboard opens at once. Save stays disabled until the title has text.
- Target and Unit show only when Tracking is Numeric. Target must be above 0: "Enter a target above 0." (`FieldHint` under the row).
- End date cannot be before start. A start after the end clears the end.
- Time row opens a centered reminder dialog. With no time set, the time picker comes first. The dialog: big time (opens the time picker), then 3 icon cells: none, notification, alarm. Cancel and Confirm.
- A disabled button always has a reason in a `FieldHint` line. Rule text comes from `Recurrence.error`.
- A failed save shows "Could not save. Try again." above Save.

### Repeat screen (full screen, pushed from the Repeat row)

- Five radio options: every day, days of the week, dates of the month, dates of the year, some days per period.
- Days of the week are 7 tiles in a row (`weekday_row.dart`): a tap picks a day or lets it go, with no dialog.
- Dates of the month and of the year show picks as chips with a cross, plus a "+" chip. Month dates open a number grid with "Last". Yearly opens a sheet with the 12 months, then the days of that month (one date per add). It has the look and steps of the date picker, but no year and no weekdays, as the date repeats every year.
- Done returns the rule. Close keeps the old rule. Form data stays intact. Done is disabled with a reason until the rule is valid.

### Settings

```
+--------------------------------------+
| GENERAL                              |
| [cat] Categories                   > |
| NOTIFICATIONS                        |
| [bell] Notification Reminders   (on) |
| [alarm] Alarm Reminders         (on) |
| [zz]  Snooze              10 minutes |
| [sun] Daily Overview       9:00 AM x |
| APPEARANCE                           |
| [ (moon) Dark | (sun) Light | (pc) System ] |
+--------------------------------------+
```

- Theme: `SegmentedBar` with Dark, Light, System. Default System. Applies at once, no Save. Not saved after restart yet. Planned: device local storage, not SQLite, not synced (product.md).
- NOTIFICATIONS section, above the theme: "Notification Reminders" and "Alarm Reminders" have a toggle that shows whether Android lets them through. A tap asks for the permission when it is missing (after two refusals Android does not ask, so its settings page opens), else it opens the Android page of that type (sound, vibration, lock screen). "Snooze" picks 5, 10, 15 or 30 minutes, default 10. "Daily Overview" picks a time, default 9:00. Its cross turns it off ("Not set").

### Categories (from Settings)

- Cards in two columns (one when the text is very large): name on the left, tile on the right. An outlined "Create category" card comes last.
- A tap opens a sheet: name, Icon (its row shows the tile, not the icon name), Color, Delete category, Save. A new category starts with the icon of "Other". "Other" does not react to a tap.
- Icon: a tall sheet with a search field and icons in groups, tinted in the category color. The selected one is a solid tile.
- Color: a dialog with the 20 fixed shades in 4 columns, then Custom: a hex field and sliders for hue, saturation and brightness.
- Delete asks first and says that the habits and tasks move to "Other".

### Item sheet (planned, tap a row)

```
+--------------------------------------+
|              ----                    |
| Morning run                          |
| 05:30, every day, Health             |
| [link] Streak 12                     |  habits only
| [       Mark done        ]           |  filled button ("Undo done" if done)
| Skip                                 |
| View details                         |  habits only
| Edit                        Delete   |
+--------------------------------------+
```

- Future date: "Mark done" and "Skip" disabled, same reason line as the banner. Delete asks once in a dialog: "Delete Morning run? Past records are removed too." Buttons "Cancel", "Delete". Snackbar with Undo after.

### Numeric items

```
Sheet (Today and Plans)                  Dialog
+--------------------------------------+ +---------------------------+
| Drink water                   [tile] | |       Enter number        |
| 12/21/2026                           | | [-]          3        [+] |
|--------------------------------------| |     Target: 8 glasses     |
| [clk] 3 of 8 glasses                 | |   Cancel    |    Save     |
|       ======----------               | +---------------------------+
|--------------------------------------|
| Skip                                 |
| Reset entry                          |
+--------------------------------------+
```

- `AmountPanel` (`core/widgets/amount_panel.dart`) takes the place of the status cells: status icon, number in 22sp, target in `muted`, a 6dp bar in the status color. A tap on it opens `showAmountDialog`, the only way to change the number: type it, or use the minus and plus in `highlight` beside it to change it by 1, never below 0. No Pending, Done or Fail. Skip (`SkipRow`) is a row above Reset entry.
- The Today sheet stays open after Save, so the bar shows the change. The Plans sheet closes. On a day ahead the panel is disabled, with a hint.
- A number below the target looks pending today and failed once the day is past.
- Today row: the number, the target and the unit after the title ("3 of 8 glasses"), 13sp `muted`. Nothing before a number is entered.
- Statistics: `AmountCard` has the total, the daily average next to the target, the average of the month or year before (only when it had scheduled days) and bars. "Some days per period" shows the average with no target. The Days card shows only in Year, as the bars of a month already show each day. A month has a bar per day in its status color, in a row that scrolls. A year has a bar per month. Large values above bars are short: 10K, 1.2M.
- Reminders have no Mark done button.

### Activity sheet (Today sheet, Activity row)

```
+--------------------------------------+
| Drink water                   [tile] |
| 12/21/2026                           |
|--------------------------------------|
| Today                                |
| (v) 6 to 8 glasses                   |
|  |  9:05 AM                          |
| (c) 3 to 6 glasses                   |
|     8:10 AM                          |
| Dec 21, 2026                         |
| (c) 0 to 3 glasses                   |
|     8:42 PM                          |
+--------------------------------------+
```

- The changes of one item on one day, as a timeline with the latest on top (`features/today/activity_sheet.dart`, `ActivityRow`). The date and time are those of the change, so a late mark stands under a later date.
- Each change: `StatusDisc` of the new status, "3 to 6 glasses" or "Pending to Done" in 15sp, the time in 13sp `muted`. A 1dp `border` line joins the changes of the same date.
- Nothing yet: "No activity for this day yet."

### Habit detail (planned)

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

- Three tabs: Calendar, Statistics, Edit. Blocks are full-width bands on `surface` with an 8dp gap (`SectionBand`, `SectionPanel`), not rounded cards.
- Calendar: month grid, a day tile has its status color as soft fill and outline (done green, failed red, pending amber, skipped blue grey, future day faint outline, day off the schedule no tile). A tap on a scheduled day up to today opens the same sheet as on Plans. Then the notes of the month. A tap on the month or the year above the grid opens the date sheet on the months or the years, with the same steps as every other date picker.
- Statistics: a bar at the top (`PeriodBar`) picks Month or Year and which one, and drives every card below. It scrolls with the page, to leave room on small screens. Arrows and picker go back as far as the Home calendar and end at the last day of the item. A month or year with days before the start shows a `muted` note: "Started on Nov 14, 2026. There is nothing to show before that."
  - Cards: ring by status with the score in the middle and a count per status (today only once it has a result), days, the numbers of a numeric item (bars with `fl_chart`), then All time (current streak, best streak, times completed), which does not change with the bar.
  - Days in Month: a row that scrolls and opens on today. Days in Year: a row per month with a small cell per day. Done is filled, the other results are outlined, so done and failed differ in shape too.
- Edit: the same form as the create screen.
- A recurring task has the same three tabs, without the streak and score. Its ring shows the times completed.
- Broken streak, calm: "Current 0 days" next to "Best 30 days". No message, no color change.
- N per period habit: streak counts periods, shown as "3 weeks" (see open questions).

### Plans

- Bottom tab in place of Calendar (user choice). "Plans" title, then three tabs: Habits, Recurring tasks, Single tasks.
- One card per item (`features/plans/plan_card.dart`) on `surface`, `largeRadius`, 12dp apart. This is the only screen with cards (user choice, copied from a screenshot).
- Card: title, repeat rule in a chip in the category color, category tile. Then the days of the month in a row that scrolls sideways (`MonthRow`), each in its status color; it opens with today at the end, or on the first day for another month. A day ahead or off the schedule is faint and cannot be tapped. Then a hairline, the streak and the score of the month, and the Calendar, Statistics and Edit icons.
- Recurring tasks: the same card, with the times completed in the month in place of the streak and score.
- Single tasks (`task_card.dart`): no month and no days. The chip has the date and time, the foot has the status and an Edit icon. A tap on the card opens the sheet with Pending and Done only; a task of a day ahead cannot be marked. Open tasks come first, the oldest on top, then done ones from the latest.
- Habits and Recurring tasks: one month selector on top drives every card and scrolls away with them (`PeriodHeader`, shared with Statistics; no year view). It ends at the current month. Calendar and Statistics open on the same month.
- A tap on a day opens a bottom sheet with Pending, Skip, Done and Fail, the current one selected. A choice closes it.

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

- Lists all of that day's items in Home order, early ones included (product.md). Tap opens the app. Zero items: "Nothing planned today."

### Reminder notification and alarm screen

```
Notification                         Alarm (full screen, lock screen)
+------------------------------+   +------------------------------+
| Habit Tracker          08:00 |   |                              |
| Drink water                  |   |           8:00 AM            |
| 8:00 AM                      |   |         Drink water          |
| Mark done   Snooze           |   |                              |
+------------------------------+   |                              |
                                   |         (  Snooze  )         |
                                   |         (10 minutes)         |
                                   |                              |
                                   | [           Stop           ] |
                                   +------------------------------+
```

- Both show only the title and the time, no category (user choice). The app icon has the violet accent. The time in a notification is always 12-hour.
- Notification: Mark done and Snooze. A numeric item has only Snooze.
- Alarm (user choice, layout copied from a screenshot): the large time with the title in `muted` under it, a round Snooze in solid `highlight` with its length from Settings, and a wide Stop in solid `failed` with `largeRadius`. Only the two buttons have a fill. They use the light theme shades and `onHighlight` text in both themes, as the dark ones look pale on a large shape. Only the circle and Stop react to a tap; the rest stays empty. Red here means stop, not failed: the item stays pending. The screen never scrolls: text is always at 150%, whatever the text size of the phone, and the title is cut after 2 lines (user choice, an exception to the 200% rule in section 3).
- No Mark done on an alarm, as the item is usually not done yet when it rings (user choice). The alarm notification has Snooze and Stop.
- An alarm rings until Snooze or Stop, at most 10 minutes. Full screen only when the phone is locked; in use, Android shows a banner.

## 7. States

| State | Look | Copy |
|---|---|---|
| Loading | Nothing shown. Local SQLite read is fast; no spinner, no skeleton | - |
| Empty (date) | Centered text plus a text button that opens the add sheet | "Nothing on this day." Button: "Add" |
| Empty (first run) | Same layout | "No habits or tasks yet." Button: "Add" |
| Error (local write) | `FieldHint` line above Save | "Could not save. Try again." |
| Error (form field) | `FieldHint` line under the row, Save disabled | Field specific, for example "Enter a target above 0." |
| Offline | App bar icon only. Sync runs later | Tooltip: "Offline. Changes are saved on this phone." |
| Done | `done` check, title `muted`, stays in place | Snackbar "Done." plus Undo |
| Done late (past date) | Same as done | Snackbar "Marked done for Mon, 14 Dec." plus Undo |
| Skipped | `Icons.remove_circle_outline` in `muted`, "Skipped" in subtitle, no strike | Snackbar "Skipped." plus Undo |
| Not done (past date) | Empty check, "Not done" in subtitle, still tappable | - |
| Future (disabled) | Check at reduced opacity, banner with reason | "Future date. You can mark these done on the day." |
| Streak broken | Row streak hidden (0). Detail shows "Current 0 days" | No message |

## 8. Motion

- Two durations and one curve, in `core/layout.dart`: `fadeDuration` (150 ms) for a color or icon that changes in place, `slideDuration` (250 ms) for anything that moves, grows or is replaced, `motionCurve` (ease-out).
- Motion only answers a tap or a change of data. Nothing plays on its own.
- Screens (New, Edit, Habit, Repeat): the standard Android page transition.- Replaced content fades in with `FadeOnChange`: bottom tabs, habit tabs, day list, month grid, date strip on a far jump, headings, row values.
- Sections that open and close use `Reveal` (grows and fades in, shrinks and fades away with its content): `FieldHint`, advanced options, target and unit, repeat details.
- Bottom bar: icon and label fade in the same 250 ms as the screen (`TabDestination`).
- Today list: an added row grows in, a deleted row shrinks away, and the rows below glide (`DayRows`). The empty text fades in while the last row shrinks. A row that changes its place moves at once: it happens behind the edit screen or the sheet. Day chips on the repeat screen grow and shrink sideways (`GrowingChip`).
- Selection colors fade: date tile, option row, status cell, status disc (250 ms, it changes while the sheet closes), month dates, reminder type, segmented bar.
- Theme change: every color blends, `AppColors` is a `ThemeExtension`.
- Also allowed: bottom sheet slide, segmented bar slide, ring fill (200 ms), chart bars, date strip scroll to selected, snackbar slide.
- Not allowed: confetti, bounce, streak count-up, celebration, looping animation on idle screens, splash animation, staggered lists.
- Reduce motion: Flutter shortens every `AnimationController` to 5% on its own when the phone asks for less motion. The segmented bar and the date strip also check `MediaQuery.disableAnimationsOf(context)`.
- Haptics: light click on done. Nothing else.

## 9. Accessibility checklist

- [ ] Text contrast at least 4.5:1, UI parts at least 3:1, both themes (WCAG 1.4.3, 1.4.11). Known gaps in section 2.
- [ ] No info by color alone: done is an icon shape, priority is text, kind is icon plus label, selected date is a fill, today is a ring, selected segment has an outline (WCAG 1.4.1).
- [ ] Touch targets at least 48x48dp, 8dp apart.
- [ ] Every icon button has a tooltip and a `Semantics` label.
- [ ] Screen reader labels: row "Morning run, 05:30, habit, priority 1, streak 12, not done"; future control "Can be marked done on Wed, 23 Dec"; date cell "Monday, 21 December, today, selected".
- [ ] Works at 200% font scale with no clipped text (WCAG 1.4.4).
- [ ] Visible focus on all controls.
- [ ] Every form field has a visible label.
- [ ] Snackbar Undo reachable with TalkBack before it hides.
- [ ] Reduce motion respected.
- [ ] No hardcoded colors in widgets; only `context.colors`.

## 10. Flutter mapping

- `core/app_colors.dart`: `AppColors` (a `ThemeExtension`) with `light` and `dark`, and `context.colors`.
- `core/app_theme.dart`: `appTheme(Brightness)` builds the `ThemeData`. Colors come from `AppColors`, not `fromSeed` output. It sets the color scheme, app bar, input, buttons, floating button, navigation bar, bottom sheet (`surface`, drag handle), dialog (`elevated`) and picker themes.
- `core/picker_theme.dart`: time picker theme.
- `core/date_picker/`: the shared date picker sheet, month header, month grid and year grid.
- `core/dates.dart`: month and weekday names, the Home date range, `today()`, day maths, `dateTitle`.
- `core/dialog_shape.dart`: dialog corner and `hairline` outline, shared by the dialog theme and the pickers.
- `core/theme_mode.dart`: Riverpod `themeModeProvider`, default `ThemeMode.system`, in memory only.
- `main.dart`: `MaterialApp.router` with `theme`, `darkTheme` and `themeMode`.
- `core/notifications/`: planning, scheduling and answering of reminders, alarms and the daily overview.
- Theme storage: `shared_preferences` (device local storage, product.md). It holds the snooze length and the overview time; the theme is not saved yet.

| Token | Flutter |
|---|---|
| Colors | `context.colors.<name>` |
| Type | Size set per use. No `fontWeight` |
| Radius | Component themes in `appTheme`, `dialogShape` for dialogs |
| Icons | `Icons.*` from section 4 |
| Categories | `categoriesProvider` and `categoryProvider` in `core/categories.dart` |

- Cold launch: read the saved theme before `runApp` together with the database open, so there is no flash of the wrong theme (when storage is added).

## 11. Create flow tap count

- Target: 3 taps or fewer (product.md). Typing the title is not a tap.
- Fastest path: 1. Add button. 2. Habit, Recurring task or Task. Type title. 3. Save. **3 taps from Today.** Uses the defaults above.
- With a time: plus Time row plus time picker plus Confirm = 5 or more taps. The 3-tap target holds for the default path only.

## Open questions

- **Streak unit for N per period habits.** Proposal: count periods met in a row, shown as "3 weeks". Fixed-day habits count scheduled days done in a row, shown as "12 days". Confirm.
- **Month dates 29, 30, 31.** In months without that date, skip it or use the last day of the month? Affects what shows on Home and the streak.

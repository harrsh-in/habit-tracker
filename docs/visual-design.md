# Visual design

How the Android app looks and behaves now. Product rules are in `.serena/memories/product.md`. All paths are under `mobile/lib/`.

## 1. Principles

- **Minimal.** One main action per screen, flat lists, no shadows. Cards are only on Plans, Categories and the banner before Pro ends.
- **Neutral base.** Surfaces and text are neutral shades. Color always has a meaning: the accent, a status, a priority or a category.
- **Never color alone.** A status has an icon or a shape, a priority has a text, a selection has a fill or an outline.
- **Delicate.** System font, default weight, 0.5dp hairlines, outlined icons.
- **Plain record.** Numbers and facts only. No points, badges or praise.
- **Instant.** Every read and write is local. Sync runs behind it, and only the account pages, the first download and a logout wait for the server. No spinners, except in the button of an account page.

## 2. Color

- All colors are in `core/app_colors.dart`. Widgets read `context.colors.<name>`. No hex or alpha in a widget.
- Theme: Dark, Light or System (default), chosen in Settings and saved on the phone. A change of theme blends every color.
- Contrast: text 4.5:1 or more, disabled text included. Outlines 3:1 or more. Both themes. `test/app_colors_test.dart` checks it, so a new shade must pass it.

### Accent

One accent, the same in both themes: `highlight` `#1F6FEB`, with `onHighlight` `#FFFFFF` on it. It is for what is selected, progress bars, outlines and the main action. Never for text or thin icons, as no single shade is easy to read in both themes: text buttons, links and the selected bottom tab are in `text`.

Every other color drawn on a surface is a darker shade in light and a lighter shade in dark.

### Surfaces and text

Plain grey, so that blue only means "selected" or "tap here".

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| `background` | `#F3F4F6` | `#18191C` | Screens |
| `surface` | `#FFFFFF` | `#242529` | What lies on a screen: bottom bar, sheets, dialogs, snackbar, cards, bands of the habit screen |
| `subtle` | `#E4E6EA` | `#37393F` | Dividers, day tiles, grey chips, choices not selected, disabled button |
| `border` | `#82868F` | `#858993` | Outlines, empty radio circle, drag handle, timeline |
| `text` | `#17181C` | `#F5F6F8` | Titles, labels, values, icons, text buttons |
| `muted` | `#52555D` | `#C2C5CC` | "Not set", placeholders, Cancel, icons not selected, secondary text |
| `faint` | `#5E626B` | `#ABAEB7` | What cannot be tapped or has not come yet |
| `highlightSoft` | `#DBE8FF` | `#122B52` | Tint of the accent: picked-day chips, swipe to edit, track of the segmented bar, the progress bar and the empty score ring |

### Status

Each color is for text and icons (4.5:1). The solid shade (`doneSolid` and so on) is for shapes with no text: the ring, dots, bars and day outlines (3:1). The opaque soft fill (`doneSoft` and so on) goes behind the text.

| Token | Light: text, solid, soft | Dark: text, solid, soft | Use |
| --- | --- | --- | --- |
| `done` | `#0A7434`, `#149A44`, `#CDF4D8` | `#41DE7E`, `#2CC768`, `#0F5230` | Done, running streak |
| `failed` | `#C8141E`, `#DC2626`, `#FFDFDE` | `#FF8F8A`, `#F04A46`, `#641322` | Failed, delete, Discard, errors, Stop of an alarm, priority P1, time that is past |
| `pending` | `#855200`, `#C27700`, `#FFE8A6` | `#FFC233`, `#FFC233`, `#573D00` | Pending, time that is near, priority P3 |
| `skipped` | `#6A2BC4`, `#7C3AED`, `#EBDFFF` | `#C3A1FF`, `#A488FA`, `#4A2A8C` | Skipped |
| `orange` | `#AB4000`, `#FFE2D1` | `#FF9647`, `#6B2F07` | Priority P2, low score. No solid shade |

- **Status look:** icon, color and fill come from `statusStyle` (`core/status_style.dart`). On the Today list, pending is a grey clock.
- **Priority:** P1 to P3 color the kind chip on the Today list and the value in the form. P4 is the default, shown only in the form, in the normal text color.
- **Due time on Today:** amber from 30 minutes before to 30 minutes after, then red, on past days too. Only while the item is pending. For some days per week, month or year, only today is colored.
- **Habit score:** green from 75%, amber from 50%, orange from 25%, red below.

### Categories

- 20 fixed shades (`core/category_colors.dart`), or any custom color. The same in both themes.
- A category is always a tile: an icon on a solid rounded square. `onCategoryColor` makes the icon white on a dark or medium color, and a dark shade on a light one such as orange or lime.
- Small text in a category color goes through `AppColors.readable`, and the fill of its chip through `readableSoft`.

## 3. Typography

- Android system font, default weight. Only the heading of an account page has a medium weight.
- Sizes are in `core/text_styles.dart`.

| Style | Size (sp) | Use |
| --- | --- | --- |
| `displayStyle` | 48 | Alarm time, time picker, middle of the score ring |
| `timeStyle` | 36 | Time in the reminder dialog |
| `pageTitleStyle` | 28, medium | Heading of an account page |
| `titleStyle` | 22 | Screen titles, title field, numbers in a sheet |
| `headingStyle` | 18 | Item title in a sheet or card, month titles, day in the date strip |
| `appBarTitleStyle` | 17 | App bar title |
| `dialogTitleStyle` | 16 | Dialog titles, options of the add sheet |
| `rowStyle` | 15 | Rows, values, buttons, tabs |
| `labelStyle` | 14 | Text buttons, small labels |
| `spacedLabelStyle` | 14, spaced | Section headers, sheet footer buttons |
| `hintStyle` | 13 | Hints, descriptions, chips, segmented bar |
| `captionStyle` | 12 | Weekday names, chart labels |
| `tinyStyle` | 11 | Bottom bar labels, text counter |

- Text grows with the phone setting, up to 200%. The alarm screen always uses 150% and never scrolls.

## 4. Spacing, shape, icons, touch

- Values are in `core/layout.dart`. Row metrics are in `core/row_metrics.dart`.
- **Side padding:** 16. Cards of Plans and Categories start 8 from the edge.
- **Spacing scale:** 2, 4, 6, 8, 10, 12, 14, 16, 20, 24.
- **Field outline:** 1, and 2 on the one that takes the typing.
- **End of a list:** 80 of room (`addButtonRoom`), so the add button never covers the last row.
- **Rows:** 52 high, more when the text needs a second line, icon 22, 16 between icon and text. Hints and chips under a row start at 52.
- **Corners:** 16 for everything (`corners`, and `topCorners` for what stands on an edge). A shape too small for it, such as a chip, a bar, a category tile of 32 or a day of the year grid, gets fully round ends. The status discs, the add button and Snooze are circles.
- **Main button:** 44 high, as wide as the page, text in `rowStyle`. The same on every screen, account pages too. Only Stop of an alarm is larger.
- **Elevation:** none. Shade and hairlines separate surfaces.
- **Touch:** `tapTargetSize` is 48. Rows, day tiles, icon buttons and the add button are at least that high. Picked-day chips are smaller.
- **No ripple** on any tap. Custom tap areas use `Tappable` (`core/widgets/tappable.dart`).
- **Haptic feedback:** one light vibration for each tap and each swipe that takes a step (`core/haptics.dart`). Settings turns it off, except in the time picker, which vibrates on its own.
- **Icons:** Material, outlined. No drawn icons, no emoji.

| Meaning | Icon |
| --- | --- |
| Add | `add` |
| Pending / upcoming | `schedule` |
| Done / failed / skipped on a disc | `check` / `close` / `remove` |
| Calendar, date picker | `date_range_outlined` (`calendarIcon`) |
| Statistics / edit | `bar_chart` / `edit_outlined` |
| Streak / score | `link` (`streakIcon`) / `check_circle_outline` |
| Reminder: none / notification / alarm | `notifications_off_outlined` / `notifications_outlined` / `alarm` |
| Note / skip / reset / activity | `chat_bubble_outline` / `remove_circle_outline` / `refresh` / `history` |
| Delete | `delete_outline` |
| Only for Pro: a locked item, or one that will lock | `lock_outline` (`lockIcon`) |
| Settings: Nudge Pro / Keep 5 items | `workspace_premium_outlined` / `checklist` |
| Bottom bar: Today / Plans / Settings | `fact_check` / `view_agenda` / `settings`, outlined when not selected |

## 5. Components

In `core/widgets/` unless a path is given.

### Buttons

One widget per kind. A screen never styles its own `FilledButton`, `TextButton` or `IconButton`.

- **Main button** (`main_button.dart`): filled. The security check and Stop of an alarm are the only ones that differ.
- **Try again** (`try_again_button.dart`): the main button after something did not work.
- **Quiet button** (`quiet_button.dart`): no fill, full width, 48 high. The second answer under a main button, and links.
- **Bar button** (`bar_button.dart`): fills its cell of a dialog or a sheet footer, 52 high.
- **Bottom button bar** (`bottom_button_bar.dart`): the main button at the foot of a screen or sheet, with the reason of a failed save above it.
- **Icon button** (`haptic_icon_button.dart`) and **Add button** (`add_button.dart`).
- **Stacked answers** (`dialog_buttons.dart`): under a dialog, in place of its two actions.

### Rows and forms

- **Field row** (`field_row.dart`): icon, label, value on the right, hairline below. A value that does not fit beside its label goes under it, and a long text wraps. Nothing is cut. An empty value shows "Not set" in `muted`. An optional cross clears it.
- **Input row** (`features/create/input_row.dart`): a field row with a text field on the right.
- **Account field** (`features/account/account_field.dart`): 60 high, outlined, with a label that moves up inside it. The outline is in the accent while it has the focus, and red with the reason under it after a try to send. `password_field.dart` adds a button that shows the password.
- **Dropdown** (`dropdown.dart`): a field row that opens a dialog with a radio list. A choice closes it. Used for every single choice in a form.
- **Option row** (`option_row.dart`): radio circle and label, with an optional value on the right, which goes under the label when it does not fit.
- **Field hint** (`field_hint.dart`): one line that says why something is disabled or wrong. Grows in under the row or above the button.
- **Title field** (`title_field.dart`): the large name field of the item form and the category sheet.
- **Delete row** (`delete_row.dart`): red icon and label, last in an edit form.
- **Segmented bar** (`segmented_bar.dart`): equal segments, one sliding indicator in solid accent. In the reminder dialog the icon is over the label.

### Dialogs and sheets

- **Dialog frame** (`dialog_frame.dart`): centered title, content, then Cancel in `muted` and the main action in `text`, split by a hairline. Delete and Discard are red. The questions for usage data, a leaked password and data on the phone have stacked answers in their place.
- **Bottom sheet** (`show_app_sheet.dart`, `sheet_body.dart`): `surface`, drag handle, rounded top corners, over the bottom bar, above the keyboard. Scrolls when it does not fit, such as on a phone held sideways. A footer stays in view.
- **Sheet row** (`sheet_row.dart`): icon and label, with an optional small caption above.
- **Sheet footer** (`sheet_footer.dart`): CLOSE, and an optional second button such as TODAY, split by a hairline.
- **Divided row** (`divided_row.dart`): equal cells split by hairlines: dialog actions, sheet footer, status cells, icons of the entry sheet.
- **Text** (`heading.dart`, `hint_text.dart`): screen headings, and quiet explaining lines in `muted`.
- **Sheet header** (`entry_sheet_header.dart`): item title, date chip and category tile.
- **Snackbar:** floating, `surface`, one at a time. Closes on its own after 4 seconds, also with Undo. The one after a no to usage data stays for 8.

### Items and days

- **Card** (`surface_card.dart`): `surface` with the shared corner. Cards of Plans, a locked item and the banner before Pro ends.

- **Category tile** (`category_tile.dart`): 40 in lists, 32 in app bars and rows.
- **Meta chip** (`meta_chip.dart`): small tag, grey or in one color on its soft tint.
- **Date tile** (`date_tile.dart`): used by the date strip, every date grid and the dates of the month in Repeat. Selected is a solid accent, today has a thin accent outline.
- **Icon disc** (`icon_disc.dart`): the circle of the status disc and the status cells.
- **Status disc** (`features/today/status_disc.dart`): the status of a Today row. There it is a button (`mark_button.dart`), in the activity list it is display only.
- **Status cells** (`status_cells.dart`): the statuses to choose from, side by side. The chosen one takes its color.
- **Amount panel** (`amount_panel.dart`): status icon, number, target and a bar in the accent. A tap opens the number dialog, with minus and plus in steps of 1.
- **Month row** (`month_row.dart`): the days of a month in a row that scrolls sideways. Used by Today, Plans and Statistics.

### Navigation

- **Bottom bar:** Today, Plans, Settings. On `surface`, so it stands apart from the screen. Selected is a filled icon in `text`, the others are in `muted`.
- **Offline line** (`offline_footer.dart`): "No internet. Some features may not work." with a cloud icon, in `muted` under a hairline. Under the bottom bar and at the foot of every account page. Stays until the internet is back.
- **Tab bar:** text tabs with an accent underline. Pages keep their state (`tab_pages.dart`).
- **Add button:** flat accent circle, 48.
- **Arrow header** (`arrow_header.dart`): a title between two arrows. The title opens a picker.
- **Period header** (`period_header.dart`): the arrow header for a month or a year. Used by Today, Plans and Statistics.

### Swipes

One widget for all: `swipe_steps.dart`. Left is next, right is previous. The content follows the finger a little, and hardly moves where there is no step.

| Place | A swipe changes |
| --- | --- |
| Any month or year title between arrows | The month or year |
| Date picker | The month over the days, the year over the months |
| Yearly date | The month |
| Calendar and Statistics tabs | The month or year |
| Plans, below the title | The tab. The days of a card scroll instead |
| Item row on Today | Right deletes, left edits |

### Pickers

- **Date** (`core/date_picker/`): one sheet for every date. Order is year, month, day. Tap the month or the year in the header to change it. Arrows move a month over the days and a year over the months. Days outside the range are faint. A tap on a day closes the sheet.
- **Yearly date** (`features/create/year_date_sheet.dart`): month, then day, with no year.
- **Time:** the Material time picker in the app colors (`core/picker_theme.dart`).

## 6. Screens

### Today

- Title: "Today" or the date, with a calendar button on the right.
- Month selector, the same as on Plans. Another month opens on its first day, the current month on today.
- Date strip: the days of that month as pills with weekday and day. Opens with the selected day in the middle, or as near as the ends of the month allow.
- The month selector, the dates and the items scroll as one page. The title stays.
- Progress line: "3 of 6 done", and "All done for today" in green when nothing is left today. Skipped items and goals already met are left out. Hidden on an empty day and on days ahead.
- Item row: category tile, title, chips for kind with priority and for time, status disc. A late task also has a chip "Due Dec 22", red until it is done. An item with some days per period has a chip "2 of 3 this week", green once the goal is met. A numeric item shows "3 of 8 glasses" after its title.
- Order: late tasks (the oldest on top), then open items, then items with a result or with their goal met. Inside a group: by time, items without time last, then priority, then title.
- A late task is an open single task of an earlier day. It shows only on today, and stays there until the end of the day it is done on.
- A tap on the status disc marks the item done, and a done one pending again. For a numeric item it opens the number dialog. On a day ahead it opens the entry sheet.
- A tap on the rest of the row opens the entry sheet. Swipe right deletes after a question, swipe left edits.
- Add button opens the add sheet: Habit, Recurring task, Task, each with what it does and an example.
- Banner before Pro ends (`features/keep_items/keep_banner.dart`): a card over the month selector with "Nudge Pro ends <date>" ("today" on the last day), "Choose the 5 items to keep" and a cross. A tap opens Keep 5 items. It comes 7 days before, and after the cross again 3 days and 1 day before. Never for a plan that renews, lifetime, or when all items fit.

### Entry sheet

- Pending, Skip, Done and Fail as cells. A numeric item has the amount panel in their place.
- Then "Reminders for all days", note and Activity. A numeric item also has Skip and Reset entry.
- Foot: icons for Calendar, Statistics and Edit.
- A single task has Pending and Done, Reminders, note, Activity and Edit.
- A choice of status closes the sheet. A number or a note keeps it open.
- On a day ahead, Done and Fail are disabled with a hint.

### Activity sheet

- The changes of one item on one day, the latest on top, joined by a line.
- Each has the status disc, what changed ("Pending to Done", "3 to 5 km") and the time. The date of the change is a heading.

### Create and edit form

- Full screen with a close button and a heading such as "New habit".
- Shown: title, Repeat, Time, Tracking. Numeric tracking adds Target and Unit.
- Under "Advanced options", closed at first: Start, End, Type, Priority, Category.
- A single task has Date in place of Repeat, and only Priority and Category under "Advanced options".
- Type and Tracking are fixed once the item is saved.
- Leaving with changes asks "Discard changes?".

### Repeat screen

- Five radio options, with the details of the chosen one under it.
- Days of the week are 7 tiles. Dates of the month and of the year are chips with a cross and a "+" chip. Days per period has a number and a period.
- Done is disabled with a hint until the rule is complete.

### Plans

- Tabs: Habits, Recurring tasks, Single tasks. The add button creates an item of the open tab.
- Card: title, repeat rule in the category color, category tile, days of the month, figures and icons for Calendar, Statistics and Edit.
- Figures: streak and score for a habit, times completed for a recurring task, status for a single task. An item that has not started shows "Starts on Jan 5, 2027" in their place.
- One month selector on top drives every card of the tab. In a month ahead the days take no tap, and a card has only the Edit icon and no figures.
- A tap on a day opens a sheet with the same cells as the entry sheet.
- Single tasks: open ones first, the oldest on top, then done ones from the latest.
- A locked item of a Free user comes after the open ones, as a card with a lock, its title in `muted` and a delete button (`features/plans/locked_card.dart`). A tap opens the paywall.

### Habit screen

- Tabs: Calendar, Statistics, Edit. Blocks are full-width bands on `surface` with a gap of 8.
- **Calendar:** month grid with each day in its status color, then the notes of the month. A tap on a day changes its status.
- **Statistics:** a Month or Year bar and a period selector drive all cards but the last one.
  - Score: a ring by status with the score in the middle, and a count for each status.
  - Days: a sideways timeline for a month, a small cell per day for a year. There a done day is solid, failed and skipped are solid with their icon, and pending is an outline.
  - Amount, for numeric items: total, daily average, average of the period before, bars.
  - All time: current streak, best streak, times completed, and the total of a numeric item.
- **Edit:** the same form as create, with a delete row.
- A recurring task has no streak and no score.
- Without Pro, the Calendar tab and the Year view show one quiet line with the reason and "See Nudge Pro" (`features/habit/pro_lock.dart`). The Month and Year bar stays.

### Settings

- ACCOUNT, the first entry: "Log in", or "Account details" once logged in. Sync has no row: it runs on its own.
- Then "Nudge Pro", for everyone, with the plan as its value: "Free", "Yearly · renews Jan 5, 2027", "Yearly · ends Jan 5, 2027", "Yearly · payment problem" (grace), "Off · payment problem" (on hold), "Paused", "Payment pending" or "Lifetime" (a grant too). A tap opens the paywall. Lifetime beside a running subscription has a line under it that says to cancel it.
- Then "Keep 5 items", while Pro runs, does not renew, and more items are there than fit.
- GENERAL: Categories, and Haptic feedback with a switch.
- NOTIFICATIONS: Notification Reminders and Alarm Reminders with a switch, Snooze, Daily Overview.
- APPEARANCE: segmented bar with Dark, Light, System.
- PRIVACY: "Share usage & crash data" with a switch, and Privacy policy, which opens the browser.
- ABOUT: Send feedback, which opens an email with the version in its subject, and the version.
- Log out is the last row, only when logged in. It sends what is left, then asks, as it deletes the data from the phone. The question says so when some changes could not be sent, and that Nudge Pro is needed to get the data back.

### Account pages

- One frame for all (`features/account/account_page.dart`): back, a big heading, one line on what to do, the fields, and a wide button right under them.
- Settings opens only Log in. From there: "Forgot your password?" under the button, and "Sign up" at the bottom, which leads to the paywall.
- Sign up opens only from the paywall. Under its button: the picked plan with its price, and that the account is deleted if it is not paid within 48 hours.
- Sign up leads to the page for the code, and back from it leads to Log in. The right code logs in and closes everything down to the paywall, where the payment follows. With Pro already, the paywall closes too.
- Reset password asks for the email, then for the code and the new password, and ends on Log in.
- A field shows its problem only after a tap on the button. Under a new password: a strength bar of five parts with its level, and a list of what it must contain, with a cross that turns into a green check. All rules met is "Strong", and 15 or more characters is "Very strong".
- A new password from a data leak is only a warning: a dialog with the filled button "Choose another", and "Use it anyway" as quiet text under it.
- A refusal of the server is a red box above the button. While the server answers, the button shows a turning circle, and back waits.
- The code from the email is six tiles (`code_field.dart`). The last digit sends it, except when a new password is still to be typed.
- Security check: the widget of Turnstile is in the place of the button, as wide as it but 65 high, as Cloudflare sets it. Once it is passed, the lower button takes its place. It comes back after each failed try and after 4.5 minutes, as one check counts for one request. When it cannot load, a red box says so, with a filled "Try again" (`try_again_button.dart`, the same as on the first download).
- Account details: Name opens a dialog, Email opens its own page with a code to the new address, Change password has the current, the new and the confirmed one, and Delete account is last.
- A login to an account with Pro, on a phone with data, asks first: the filled button "Add to account", and "Delete from phone" in red text under it. Closing the question ends the login.
- Delete account: a dialog that says what is erased for good and what stays on the phone, and asks for the password. With a subscription that renews, it also says that the subscription stops, with no refund.

### Paywall

- Opens when a Free user adds an item over the limit, and from "Sign up" on Log in (`features/paywall/`). No account is needed to look.
- A close button, "Nudge Pro" as a heading, and one quiet line with what Pro gives.
- One option row for each plan between hairlines, with the price of Google Play on the right. Yearly is picked, or the plan the user has. The yearly price is never shown as a monthly cost.
- Under the rows, how the picked plan is paid. Then "Continue", and why it is off: a pending payment, the plan the user has, or lifetime.
- "Restore purchases", "Manage or cancel" and "Privacy policy" as quiet buttons.
- With no prices: "Could not get the prices from Google Play." and "Try again".
- A refusal or a failed payment is a snackbar. Once Pro is on, the paywall closes and says so.
- Lifetime bought while a subscription renews: before it closes, a dialog "Cancel your subscription" with "Later" and "Manage or cancel".

### Keep 5 items

- Opens from the banner on Today and from Settings (`features/keep_items/`), only before Pro ends.
- A close button, the heading, a line with the last day of Pro, and how many are chosen.
- Every item that takes a free place, with its category tile and a disc: a check on the accent stays open, a lock will be locked (`keep_row.dart`). A finished single task is not listed.
- The 5 that would stay with no choice are picked at first. With 5 picked, a tap on another does nothing until one is cleared. "Save" at the foot.

### Update the app

- One screen covers the app while the server takes only a newer version (`features/app_update/`). There is no way past it: back, notifications and addresses do not.
- Centered: "Update Nudge", one quiet line that the data stays on the phone, and the main button "Update", which opens Google Play.
- Built from `core/widgets/centered_page.dart` and `core/widgets/cover_gate.dart`, as the first download is.

### First download

- After a login, one screen covers the app until all data of the account has come (`features/download/`). Back, notifications and addresses cannot pass it, and it is there again on the next open while the download is unfinished.
- Centered: a cloud a bit larger than the phone, three dashed lines in the accent running down and a slim phone outline with a speaker slot. Cloud and phone are drawn in the same thin line. No sample items or categories, as nobody knows yet what the account has.
- Under it "Getting your data", one line on what happens, and once a page has come "Everything since <date> is here".
- With no internet or a fault of the server the title is "Could not get your data", the line says why, then a filled button "Try again", "Log out and use offline" as a text button, and "What was on this phone before stays." Log out takes away only what was downloaded.
- The lines stand still on a failure, and when the phone asks for reduced motion.

### Question for usage data

- A dialog on the first open, after the one of Android for notifications: "Help improve Nudge - Habit Tracker?".
- What is sent as three rows with an icon, what is never sent, that Settings can change it, and a link to the policy.
- "Allow" is a filled button in the accent. Under it, "No thanks" is an outlined button of the same size in `text`. Back or a tap outside is a no.
- After a no, a snackbar says that sharing is off and where the switch is. The switch in Settings shows the same one when it is turned off.

### Categories

- Cards in two columns, one with very large text. "Create category" is an outlined card at the end.
- A tap opens a sheet: name, icon, color, delete, Save. "Other" cannot be changed.
- Icon: a tall sheet with search and groups. Color: 20 shades, then Custom with a hex field and three sliders.

### Alarm

- Time and title on top, a round Snooze with its length, a wide red Stop near the foot, with a space of 7% of the screen height under it. Only the two buttons react to a tap.
- Snooze is in the accent and Stop in the solid red.
- Opens over the lock screen, apart from the app and not in the list of recent apps. An answer leads back to the lock screen or to what was open. Back is the same as Stop.

### Notifications

- Reminder: title and time, with Mark done and Snooze. A numeric item has only Snooze.
- Alarm: title and time, with Snooze and Stop. A tap opens the alarm screen and it goes on ringing.
- Daily overview: "Today: 6 items" with a line for each item, or "Nothing planned today."
- The app icon is white on the accent. Times are in the 12-hour format.

## 7. States

| State | Look | Text |
| --- | --- | --- |
| Loading | Empty space, then the content fades in | - |
| Empty list | Centered text with an Add button | "Nothing on this day.", "No habits yet." |
| Read failed | Centered text, the back button stays | "Could not load your data." |
| Save failed in a form | Line above Save | "Could not save. Try again." |
| Save failed elsewhere | Snackbar, or a quiet notification for a notification button | "Could not save. Try again." |
| Not valid | Hint under the field, button disabled | "Enter a target above 0." |
| Deleted | Snackbar with Undo | "Habit deleted" |
| Before the start of an item | Note in `muted` | "Started on Nov 14, 2026. There is nothing to show before that." |

## 8. Motion

- `fadeDuration` (150 ms): a color or icon that changes in place.
- `slideDuration` (250 ms): anything that moves, grows or is replaced.
- `motionCurve`: ease-out.
- Motion only answers a tap or a change of data. Nothing plays on its own, except the animation of the first download.
- Replaced content fades in with `FadeOnChange`. Sections open and close with `Reveal`.
- On Today, an added row grows in and a deleted row shrinks away (`DayRows`). A row that moves does both.
- With reduced motion on the phone, the date strip jumps and the segmented bar switches at once.

## 9. Accessibility

- Every icon button has a tooltip. Custom buttons have a `Semantics` label and role.
- A day that shows its status as a color also says it: "22, Done".
- An item row is read as one sentence, then its status as a button. Screen titles and section headers are headings.
- Hints are live regions, so a screen reader reads them when they appear.
- Layouts work at 200% text size. Text wraps, scrolls or shrinks to fit.

## 10. Where things are

| Thing | File |
| --- | --- |
| Colors | `core/app_colors.dart` |
| App theme, time picker theme | `core/app_theme.dart`, `core/picker_theme.dart` |
| Text sizes | `core/text_styles.dart` |
| Spacing, corners, durations | `core/layout.dart` |
| Status and score colors | `core/status_style.dart` |
| Priority colors | `core/priorities.dart` |
| Category colors and icons | `core/category_colors.dart`, `core/category_icons.dart` |
| Shared icons | `core/app_icons.dart` |
| Dialog outline, hairline | `core/dialog_shape.dart`, `core/widgets/hairline.dart` |
| Dates and their formats | `core/dates.dart` |

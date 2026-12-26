# Product

Nudge - Habit Tracker: your daily routine planner. One app for habits, recurring tasks and single tasks. No clutter. Everything here is decided by the user.

## Free and Pro (version 3.0.0, not released)

- The app gets a paywall through Google Play. Ads for free users come later, so the paywall work has no ads.
- Free: 5 habits, recurring tasks and single tasks in total. No sync, and the Calendar tab of the habit screen and the Year view of Statistics are disabled. Streaks, score and the Month view stay free. Pro: everything in the app.
- Pro is sold monthly, yearly (the default) and as a lifetime purchase: $2.99, $19.99, $49.99; India and other low PPP countries ₹79, ₹499, ₹1299.
- An account is only for Pro. It has 48 hours after sign-up to pay, else it is deleted. No sync and no Pro before the payment.
- Before Pro ends, a banner 7, 3 and 1 days ahead asks which items to keep, up to the free limit. It can be closed and comes back. The choice can be changed only before Pro ends, or a Free user could rotate all items. With no choice, the 5 most active are kept: most days with a result (Done, Failed, Skipped or a number) in the last 30 days, then the latest mark, then the higher priority. The others stay on the server but are disabled: no access, no notification and no alarm.
- A finished (Done) single task never blocks a new item. When the total is above 5, only the extra finished ones are disabled, the oldest first: the latest finished ones fill the free places. A Failed or Skipped one still takes a place. A deleted item is lost and does not count.
- Items that are open stay open: a kept single task that gets Done does not unlock a locked item at once. It locks only when a new item needs its place (user choice).
- Pro access ends at 00:00 after the last paid day, offline too.
- Purchases are checked by our own API, not by RevenueCat. It learns of changes by pulling from Pub/Sub, so it has no public path for Google.
- Disabled items are hidden on Today, Statistics and notifications, and shown in Plans as locked cards that can be deleted. They count toward the 5, and deleting a kept item unlocks the best disabled one.
- Settings has a "Nudge Pro" row for everyone, Free too. It shows the plan and end date and opens the paywall, which changes or cancels it. A grant reads "Lifetime", as the server sends it so (user choice).
- Keep 5 opens from the banner and, so a closed banner loses nothing, from a Settings row. A closed banner returns at 3 and at 1 day (user choice).
- The locked Calendar tab and Year view show the reason and a way to the paywall (user choice).
- A new item over the free limit opens the paywall. Sign up opens only from the paywall. A lapsed user gets no download on a new phone, and a logout warns that Pro is needed to get the data back.
- A refund or revoke locks at once. A lifetime purchase while subscribed warns and links to cancel the subscription.
- Deleting an account, in the app or by email, stops its subscription for good. A block stops the renewal, and only an unblock lets the user turn it on again. No refund on either (user choice).
- The server has no time zone, so it allows sync until 24 h after Google's expiry. The phone locks at local midnight.
- Pro stays in the grace period. It locks on account hold and pause, as Google's docs say, and when expired, never on the first failed renewal.

## Forced update

- The API says the oldest app version it still takes, off until turned on. No PostHog or Firebase for it (user choice). Android only.
- Every user's app asks at its start and on resume, also without an account (user choice). An older one is locked behind an update screen.
- An offline or unanswered check never locks, and the lock is not saved (user choice). Alarms and reminders keep working.
- The setting and the version are in Infisical, so a change needs only a restart of the API (user choice).

## Items

- One `Action` entity with a kind: `habit`, `recurring` or `oneOff`.
- A habit has a streak and a score. A recurring task and a single task are only a record of what happened.
- A single task has one date. It has no repeat, tracking, end, Skip, Fail, Calendar or Statistics.
- A single task that is not done stays on today, on top of the list, with its due date. It leaves on the day after it is done. Its result is always kept on its own date.
- Kind and tracking are fixed once the item is saved.
- Priority P1 (most urgent) to P4 (default) sets the order and a small color.
- Title up to 50 characters, note up to 200, category name up to 30, unit up to 20.
- Delete is soft and asks first, with an Undo.

## Repeat rule

- JSON in `recurrence_rule`: `{type, days?, count?, period?}`.
- `days`: weekdays 1 (Monday) to 7, month dates 1 to 31 or -1 (last day), yearly dates as month*100+day (June 15 is 615).
- Types: every day, days of the week, dates of the month, dates of the year, some days per week, month or year.
- A month without the chosen date is skipped.

## Results

- One result per item per day: Pending, Done, Failed or Skipped.
- Past days can be marked late. Days ahead cannot be marked Done or Failed.
- A past scheduled day with no result shows as pending, but counts as failed for streak and score.
- Results on days that are no longer on the schedule count nowhere.
- Only a numeric item has Reset. For the others Pending does the same, except that it keeps the note.
- Every sheet of a day offers the same choices in the same order: Pending, Skip, Done, Fail (user choice). A numeric item has Skip as a row, as it has no status choices.

## Streak and score

- Streak: done steps in a row. A skip and an open day neither add to it nor break it.
- Score: done / (done + failed) steps of the shown month or year, in percent. Skipped and open steps are left out.
- Plans and Statistics always show the same month, so the two scores match.
- Today counts in Statistics only once it has a result.

## Some days per period

- A step is one whole week, month or year, and the streak counts periods.
- The goal is never more than the days the item is on in that period.
- Today shows how far the goal is, such as "2 of 3 this week".
- A step belongs to the month or year it starts in. There is no score when the period is longer than the shown one.

## Numeric items

- A day has a number, a target and a unit. The only other choices are Skip and Reset.
- At or above the target is Done. Below it is open today, and failed once the day is past.
- The number of a failed or skipped day counts in the totals.
- A target and the number of a day go up to 1 crore (10,000,000).
- A new target judges only today again. Older days keep their result and target.
- The daily average is over all scheduled days so far, empty days included.

## Categories

- 14 default categories. The user can add, change and delete any of them, with no limit.
- "Other" is locked. It takes the items of a deleted category.
- Color: 20 fixed shades or a custom one. Icon: from a fixed set. The icon name is saved, so never rename or remove one.

## Activity

- A log of each change of the status or the number of an item on one day, with the time. Marks from notifications are included. Notes and edits are not.
- The log is only added to. A reset is a change too, and the log of a deleted item stays.
- Opened only from the Today sheet.

## Dates

- One range for the whole app: 24 years back to 24 years ahead of the current year.

## Targets

- Cold launch under 1 second. Create an item in 3 taps or fewer.

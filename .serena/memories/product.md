# Product

Nudge - Habit Tracker: your daily routine planner. One app for habits, recurring tasks and single tasks. No paywall, no clutter. Everything here is decided by the user.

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

# Notifications

Decided by the user, or forced by Android. Code: `mobile/lib/core/notifications/`.

## Behaviour

- The question for permission comes on the first open, before the separate one for usage data, and again when the user picks a reminder or an overview time without it.
- One Android channel each for reminders, alarms and the overview. Sound and vibration are on the Android pages.
- In Settings a switch shows whether Android lets a type through. A tap asks again, or opens the Android settings after two refusals.
- Reminder: title and time, with Mark done and Snooze. A numeric item has only Snooze.
- Alarm: title and time, with Snooze and Stop. Stop ends the sound and the item stays pending. It stops on its own after 10 minutes.
- The alarm screen is apart from the app, like in the clock apps of Google and Fossify (user choice): Stop, Snooze and back never open the app, but lead back to the lock screen or to what was open. Back is the same as Stop.
- The alarm screen never scrolls. Text is always at 150%, and a long title is cut after 2 lines. Stop has clear space under it, away from the gesture bar (user choice).
- Snooze is 5, 10 (default), 15 or 30 minutes.
- A reminder follows the clock of the phone: one for 10:00 made in India rings at 10:00 in the USA. A change of the time zone plans everything again, also with the app closed.
- Daily overview at 9:00 by default. It lists every item of the day, done ones too. The user can change the time or turn it off.
- Some days per period: a reminder every day until the goal of the period is met.
- A button that cannot save shows a quiet "Could not save. Try again." in its place.

## Constraints

- Exact times use `USE_EXACT_ALARM`, which Google Play allows for alarm and calendar apps after a declaration.
- On Android 12 the user can turn exact alarms off for the app. Reminders are then planned without an exact time, so they can come some minutes late, but they do come.
- Only the next 30 days, at most 200 notifications, are planned, as some Samsung phones refuse more than 500. Opening the app or using a button plans further, and so does the daily background task of a logged-in user.
- A notification button runs in another Flutter engine. It opens the database a second time (hence `busy_timeout`) and tells the open app to read again.
- Times in a notification are always 12-hour, as that engine does not know the setting of the phone.
- Only the alarm screen may show over the lock screen (`AlarmActivity.kt`), never the app itself.
- `flutter_local_notifications` cannot open a separate screen, and its author closed a pull request for it (number 2674). So the app uses its own copy in `mobile/third_party/`. Go back to the original once it can.
- The plugin keeps the titles and times of planned items unencrypted in the private storage of the app. So the store texts and the README never say that the data is encrypted, and the privacy policy explains it (user decision).

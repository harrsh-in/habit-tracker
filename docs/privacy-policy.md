# Privacy policy of Nudge - Habit Tracker

Version 2, 25 December 2026

This policy is for the Android app Nudge - Habit Tracker (`com.harrsh.nudge`). The app is made by Harsh Patel, who is responsible for the data described here.

Contact: [dev@harrsh.com](mailto:dev@harrsh.com)

## Short version

- Without an account, your habits, tasks, notes, categories and results stay on your phone.
- With an account, our server keeps a copy of them, so that you have them on another phone too.
- The app sends usage data only if you tap "Allow". Before that, and after "No thanks", it sends nothing.
- You can change your answer at any time in Settings > Privacy > Share usage & crash data.
- An account is optional. If you make one, our server also keeps your name, email and password. The password is kept only in a form that cannot be read back.
- Deleting your account erases it from our server for good. It is not hidden or kept as "deleted".
- There are no ads and no ad tracking. Your data is not sold.

## What stays on your phone

Your habits, tasks, notes and categories, and every result you mark. Without an account there is no copy of them anywhere else, and uninstalling the app deletes them. With an account, our server has a copy too, as described below.

It is kept in an encrypted database. To show reminders and the daily overview on time, the app also keeps the titles and times of planned items outside that database. This copy is not encrypted by the app, but it is in the private storage of the app, which Android does not let other apps read.

## If you make an account

The app works the same without one. With one, our server keeps:

| What | Why |
| --- | --- |
| Your name and email | To know the account, and to send you codes |
| Your habits, tasks, notes and categories, every result you mark with its time, and what you deleted from them, marked as deleted | To have the same data on each phone you log in on, and to bring it back on a new phone |
| Your password, only as a hash, which cannot be turned back into the password, and whether it was checked for data leaks | To check it when you log in, and to keep the account safe |
| For each login: a random token, its start and end, the IP address, and the name of the software that connected | To keep you logged in, and to stop misuse |

The app sends a change to our server shortly after you make it, over an encrypted connection. It is not end-to-end encrypted, so our server can read it.

What you write in a habit or a note is up to you. It can say something about your health or your beliefs, for example. Do not make an account if you do not want such data on our server.

When you log in, the app asks whether the data that is already on the phone is added to the account or deleted from the phone. A new account gets it without a question. When you log out, the app deletes your habits, tasks, notes and categories from the phone, and the account keeps them. When a login ends in another way, such as after a password reset, they stay on the phone.

The app keeps your name, your email and the token in the encrypted storage of your phone (the Android Keystore).

These companies help to run it:

- Resend sends the emails with the codes. It gets your email address and the text of the email.
- Cloudflare Turnstile checks that no bot uses the forms. It runs when you open a page to log in, sign up, reset your password, enter a code or change your email. It gets your IP address and technical data about your phone. See [Cloudflare's privacy policy for Turnstile](https://www.cloudflare.com/turnstile-privacy-policy/).
- Have I Been Pwned tells our server whether a new password is known from a data leak. It gets only the first 5 characters of a hash of the password, from which nobody can work out the password. It gets nothing about you or your phone. See [its privacy policy](https://haveibeenpwned.com/Privacy).

The legal basis is the contract with you, as an account cannot work without this data (Article 6(1)(b) of the GDPR). For the IP address and the check against bots it is our interest in keeping the server safe (Article 6(1)(f)).

Our server keeps your habits, tasks, notes, categories and results for as long as you have the account, also the ones you deleted, so that your other phones delete them too. Deleting the account erases all of it.

A login ends when you log out, or on its own when it was not used for 30 days. A code works for 5 minutes.

### How to delete your account

Open Settings > Account details > Delete account and enter your password. You do not have to give a reason. If you no longer have the app, write from the email address of the account to the contact above.

- This is a hard delete. Your name, email, password hash, all logins, and the copy of your habits, tasks, notes and categories are erased from our database at once. Nothing stays there marked as deleted.
- It cannot be undone, and nobody can bring the account back. You can make a new one with the same email.
- What is on your phones stays there, until you delete it or uninstall the app.
- Uninstalling the app does not delete the account. Delete it first.

## What is sent if you allow it

The app uses three services of Google Firebase. They are off until you allow them.

| Service | What it gets | Why |
| --- | --- | --- |
| Google Analytics for Firebase | Screens you open, and features you use: for example that an item was added, changed, deleted or marked, its type, repeat type, priority and kind of reminder, that a form was closed without saving, the tab or month you moved to, that an account was made, used, or deleted, changes of the theme, snooze length and overview time, and that you opened this policy | To see which parts of the app are used |
| Firebase Crashlytics | Where in the code the app failed, the type of the error, and the state of the phone at that time | To find and fix problems |
| Firebase Performance Monitoring | Start time of the app, use of memory and processor | To keep the app fast |

Together with this, the services get:

- Phone model, Android version, app version, language and where the app was installed from.
- Your IP address, from which Google works out your country or region.
- Random IDs made for this install of the app. They do not hold your name or email address, and the app does not use the advertising ID of your phone.

Never sent to Google: titles, notes, units, numbers you enter, and names of categories.

## Legal basis of the usage data

Your consent (Article 6(1)(a) of the GDPR). It also covers the random IDs that the services keep on your phone. You do not have to give it, and the app works the same without it. You can take it back at any time, which does not change what was lawful before. Your answer, its time and the version of this policy are kept on your phone.

## Who gets the usage data

Google, which runs Firebase and Google Analytics and works on the data for the maker of the app (as a data processor). Nobody else gets it. Google can store it on servers outside your country, also outside the European Union, for example in the United States. Google LLC is certified under the EU-U.S. Data Privacy Framework, its UK extension and the Swiss-U.S. framework. See [Privacy and security in Firebase](https://firebase.google.com/support/privacy) and [Google's privacy policy](https://policies.google.com/privacy).

## How long the usage data is kept

- Crashlytics: 90 days.
- Performance Monitoring: 30 days for events with an IP address, 60 days for the rest.
- Analytics: up to 14 months.

## How to stop the usage data

- Turn off Settings > Privacy > Share usage & crash data. Usage data stops at once. The crash service turns off fully the next time the app starts.
- Uninstalling the app also removes the random IDs from your phone.

## Your rights

You can ask to see, correct or delete your data, to limit its use, or to get a copy. Write to the contact above. The usage data has no name on it, so it can be impossible to find which part is yours. In the European Union you can also complain to the data protection authority of your country.

No decision about you is made by a computer from this data, and no profile of you is made.

## Children

The app is for people aged 16 and older. If you are younger, tap "No thanks" and do not make an account, or ask a parent to decide.

## Changes

A new version of this policy appears on this page with a new date. If it covers something new, the app stops sending data and asks you again.

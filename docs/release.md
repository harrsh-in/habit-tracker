# Release on Google Play

Do part 1 once. Do part 2 for every release. Run commands from `mobile/` unless a step says otherwise.

## Facts

| Thing               | Value                                                                                                                                                                 |
| ------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Application id      | `com.harrsh.nudge` (can never change after the first upload)                                                                                                          |
| Version             | `version` in `mobile/pubspec.yaml`, as `name+number` (`1.0.0+1`)                                                                                                      |
| Android versions    | 7.0 (API 24) and newer, target API 36                                                                                                                                 |
| Bundle              | `mobile/build/app/outputs/bundle/release/app-release.aab`                                                                                                             |
| Dart symbols        | `mobile/build/app/outputs/symbols`                                                                                                                                    |
| Database schema     | Version 1 (`mobile/drift_schemas/`)                                                                                                                                   |
| Internet permission | Yes, for Nudge Pro, its account and PostHog. Nothing goes to PostHog before the user allows it                                                                        |
| API address         | `https://api-nudge.harrsh.com` in every bundle, with no flag. Only `scripts/dev.sh`, `scripts/seed.sh` and `scripts/e2e.sh` build an app for the API on this computer |

## 1. Once, before the first release

### App icon

- [x] Replace the default Flutter icon. The source is `web/public/icon.svg`. Android 8 and newer use `drawable/ic_launcher_foreground.xml`, older ones use `ic_launcher.png` in each `mipmap-*` folder, all in `android/app/src/main/res/`.

### Upload key

- [x] Make the key and answer its questions:

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -storetype JKS -keysize 2048 -validity 10000 -alias upload
```

- [x] Save the file and its password in a password manager. Never put them in git.
- [x] Create `android/key.properties`. Git already ignores it. Use the full path of the key, not `~`:

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=/Users/<name>/upload-keystore.jks
```

- [x] Change `android/app/build.gradle.kts` in three places. A computer without the key file still builds with the debug key.

First line of the file:

```kotlin
import java.util.Properties
```

Above `android {`:

```kotlin
// The upload key of Google Play. The file is not in git, so a computer without it signs with the debug key.
val keyFile = rootProject.file("key.properties")
val keyProperties = Properties().apply { if (keyFile.exists()) keyFile.inputStream().use { load(it) } }
```

In place of the whole `buildTypes` block:

```kotlin
    signingConfigs {
        if (keyFile.exists()) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (keyFile.exists()) "release" else "debug")
        }
    }
```

- Google signs the final app with its own key (Play App Signing). If the upload key is lost, ask for a reset in Play Console.

### PostHog

Usage data and crash reports go to PostHog project 418116, on servers in the European Union. The address is fixed in `lib/core/usage_data/collection.dart`. A build without the project token works, but sends nothing. A debug build never sends anything.

- [ ] Copy `.env.example` to `.env` and fill in the project token from [Settings > Project](https://eu.posthog.com/settings/project). Git ignores the file. Another computer needs its own copy.
- [x] Install the [hog CLI](https://posthog.com/docs/cli) and run `hog auth login` in `mobile/`. It sends the code names of each release, so crash reports can be read.
- [ ] Keep these settings of the project, as the privacy policy depends on them:

| What                                                                                          | Setting                                                          |
| --------------------------------------------------------------------------------------------- | ---------------------------------------------------------------- |
| Discard client IP data                                                                        | On                                                               |
| Session replay, autocapture, web vitals, heatmaps, surveys, console logs, network performance | Off                                                              |
| Events retention                                                                              | 1 year. If the plan or the period changes, change the policy too |
| Logs retention                                                                                | 14 days, the default                                             |

- [x] Sign the [data processing agreement](https://posthog.com/dpa), as the policy says that there is one. Signed on 25 December 2026. Keep the PDF outside the repository.
- [ ] The agreement names the person, not an app or a PostHog organization. Ask privacy@posthog.com to confirm that it also covers the organization of this app.
- [ ] Check that nothing is sent before consent. Repeat it after an update of `posthog_flutter`. Install a release build with the token on a phone without the app, open it and do not answer the question. Activity in PostHog must stay empty. Then tap Allow and open a few screens: now it must show them, which can take a few minutes.

### Privacy policy

The policy is `web/public/privacy.html`. A deploy of the server publishes it ([api-release.md](api-release.md)).

- [ ] Send a test mail to the contact address in the policy. It must reach you.
- [ ] Read the whole text. It was checked against Article 13 of the GDPR, but not by a lawyer.
- [ ] Open <https://nudge.harrsh.com/privacy>. The app links to this address (`mobile/lib/core/privacy_policy.dart`).
- [ ] On GitHub: Settings > Pages > Unpublish site. Version 1.0.0 links to a page there that no longer has a source.

### Play Console

- [ ] Create the app: name "Nudge - Habit Tracker", type App.
- [ ] Privacy policy: add the link `https://nudge.harrsh.com/privacy`.
- [ ] Fill every form on the App content page (Monitor and improve > App content):

| Form               | Answer                                                                                                    |
| ------------------ | --------------------------------------------------------------------------------------------------------- |
| Data safety        | See the table below                                                                                       |
| Advertising ID     | Not used                                                                                                  |
| Full-screen intent | Alarm app: alarm reminders open over the lock screen                                                      |
| Exact alarm        | Reminders and alarms ring at the minute the user picks                                                    |
| Ads                | None                                                                                                      |
| App access         | Part of the app needs a login: give Google the reviewer account ([below](#app-access))                    |
| Target audience    | 16 and older. The age from which a person can consent alone is 13 to 16 in the European Union, by country |

- [ ] Data safety. Also check what [Play Integrity](https://developer.android.com/google/play/integrity/terms) says it collects, and add it. Data is collected, encrypted in transit, and not shared, as PostHog, Resend and Cloudflare work on it as service providers. Every type is optional. The purpose is Analytics, Account management for the name, the email and the user ID, and App functionality for the habits, notes and purchases. Users can ask to delete their data: in the app, and at `https://nudge.harrsh.com/delete-account`, the link for this form:

| Data type                    | Why                                                                    |
| ---------------------------- | ---------------------------------------------------------------------- |
| App interactions             | PostHog: screens and features                                          |
| Crash logs                   | PostHog                                                                |
| Diagnostics                  | PostHog: log, start time, state of the phone                           |
| Device or other IDs          | Random ID of the install, made by PostHog                              |
| Approximate location         | Country and city, worked out from the IP address                       |
| Name, email address          | The account                                                            |
| User IDs                     | The ID of the account on the server                                    |
| Purchase history             | Nudge Pro: purchase token, plan, status and end date, on the server    |
| Other user-generated content | Habits, tasks, notes, categories and results of a user with an account |
| Health info                  | Decide with Google's definition: a habit or a note can be about health |

- [ ] Store listing:

| Asset             | Rule                                                                                                                                |
| ----------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| App icon          | PNG, 512 x 512, up to 1024 KB. Ready in `docs/play-store/icon.png`                                                                  |
| Feature graphic   | PNG with no transparency or JPEG, 1024 x 500. Ready in `docs/play-store/feature-graphic.jpg`                                        |
| Phone screenshots | 2 to 8, each side 320 to 3840 px. Use 4 or more at 1080 x 1920 or larger. Ready in `docs/play-store/screenshots/`, 6 at 2160 x 3840 |
| Short description | Up to 80 characters. All texts are ready in `docs/play-store/listing.md`                                                            |

- [ ] Before the next release, tell the testers of 1.0.0 to uninstall it first. The tables changed with no migration, so an update over it does not work. Their data is lost, which is fine (user choice).
- [ ] A personal developer account made after 13 November 2023 needs a closed test first: 12 testers or more, for 14 days in a row.

### Play Integrity

It proves that a sign-up, login or code request comes from the app from Google Play. It is off until these steps are done.

- [x] Play Console: link a Google Cloud project and turn on the Play Integrity API ([setup](https://developer.android.com/google/play/integrity/setup)).
- [x] Put the number of that project in `playCloudProjectProvider` (`mobile/lib/core/account/play_integrity.dart`). It is not a secret.
- [ ] Set up the server: [api-release.md](api-release.md#play-integrity).

Google allows 10,000 checks a day. Ask for more in Play Console before the app needs it.

### Selling Nudge Pro

Money and tax, in this order:

- [ ] Choose the address first: a developer account that sells shows the legal name and the full address on Google Play.
- [ ] Payments profile in Play Console: legal name, address and bank. The country cannot change later.
- [ ] BillDesk verification, needed to sell outside India.
- [ ] GST: ask a CA. Developers in India decide on a GSTIN and pay the tax, and the price includes it.
- [ ] Join the 15% service fee tier.

Products. Play Console offers them only after a bundle with the billing library is on a track, so upload one to Internal testing first (part 2):

| Product ID     | Type          | Base plans          |
| -------------- | ------------- | ------------------- |
| `pro`          | Subscription  | `monthly`, `yearly` |
| `pro_lifetime` | One-time item | -                   |

The IDs must be exactly these (`lib/core/pro/store.dart`). Make both base plans auto-renewing, not prepaid. Add no offer, as the app shows none.

| Price level | Monthly | Yearly | Lifetime | Countries                                                                                                            |
| ----------- | ------- | ------ | -------- | -------------------------------------------------------------------------------------------------------------------- |
| Standard    | $2.99   | $19.99 | $49.99   | All others                                                                                                           |
| India       | ₹79     | ₹499   | ₹1299    | India, Pakistan, Bangladesh, Sri Lanka, Nepal, Indonesia, Vietnam, Philippines, Egypt, Nigeria, Kenya, in that value |

- [ ] Create the products and set the prices of each country. Check which countries show their local currency.
- [ ] Set the grace period and the account hold.
- [ ] Set up the server and the real-time notifications: [api-release.md](api-release.md#purchases-and-their-notifications).

### App access

- [ ] Make the reviewer account with "Make the reviewer account" in `scripts/manage.sh`. It is verified and has Pro. Enter its email and password under "App access", with the steps: Settings > Log in.
- A reviewer on a phone that fails Play Integrity cannot log in.

### Texts for the permission forms

The exact alarm form can also ask for a video, as Google's general permission form does. A YouTube link is preferred.

- **Exact alarm:**

> Nudge is a habit and task planner with a built-in alarm. The user picks a time for each habit or task and chooses a notification or an alarm. The alarm must ring at the minute the user picked, also when the phone is asleep. It has Snooze and Stop buttons. A late alarm would miss its purpose, such as taking medicine at 8:00. Exact alarms are used only for times the user sets and for the daily overview, which the user can turn off.

- **Full-screen intent:**

> When the user chooses "Alarm" for a habit or task, it rings and opens a full screen over the lock screen with Snooze and Stop, like an alarm clock. Normal reminders and the daily overview never use it. There are no ads or promotions on this screen.

- [ ] Record the video, about 30 seconds: add a habit, set an alarm 2 minutes ahead, lock the phone, let it ring, press Snooze, then Stop on the next ring.

### If Google refuses a permission

- **Exact alarm** (`USE_EXACT_ALARM`): change to `SCHEDULE_EXACT_ALARM` for all Android versions and add a step that asks the user for it.
- **Full-screen intent:** the user has to allow it in the Android settings. Without it, an alarm shows as a normal notification.

## 2. Every release

### Prepare

- [ ] All work is committed on `master`, and `git status` is clean.
- [ ] Raise `version` in `pubspec.yaml`. The number after `+` must be higher than in every earlier upload.
- [ ] Did a table change? Follow "Database (Drift)" in `mobile/CLAUDE.md`. A released schema version never changes.
- [ ] Does the app collect something new? Change `web/public/privacy.html`, the consent dialog and the Data safety form, and raise the version in the policy and `policyVersion` in `lib/core/usage_data/consent.dart` to the same number. Deploy the server, and check the page before the upload.
- [ ] `dart pub outdated`: look for packages with security fixes.
- [ ] Write the release notes in a new file, `docs/play-store/release-notes/<version>.md`, with the same layout as the one before. Take the commit from the file of the last published version and look at what changed since. Say only what is new for the user. The first release has no earlier commit.

```bash
git log --oneline <commit>..HEAD
git diff <commit> -- lib
```

- [ ] Compare every line of the short and the full description in `docs/play-store/listing.md` with the app, also when they did not change. Correct what is no longer true and add what is new.
- [ ] Did the look change? Draw the screenshots again: `flutter test tool/play_store_images.dart`.

### Check

- [ ] From the root: `bash scripts/check.sh`. Every step must pass.
- [ ] From the root, with a phone connected and the API running (`cd api && pnpm dev`): `bash scripts/e2e.sh`. It removes the app and its data from that phone.
- [ ] From the root, with a phone connected: `bash scripts/dev.sh`, then the phone test below.
- [ ] To force old apps to update later, the name before `+` in `version` must go up with each release, as only it is compared ([api-release.md](api-release.md#force-an-app-update)).

### Build

- [ ] Build the bundle. It also sends the Kotlin code names to PostHog, and stops if `hog` is not logged in:

```bash
flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols --dart-define-from-file=.env
```

- [ ] Check who signed it. The owner must be your key, not `CN=Android Debug`:

```bash
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

- [ ] Send the Dart symbols to PostHog, so its crash reports can be read:

```bash
hog error-tracking upload build/app/outputs/symbols
```

- [ ] Copy `build/app/outputs/symbols` to a safe place, in a folder named after the version. The next build overwrites it, and a crash report cannot be read without it.

### Upload

- [ ] Upload the bundle to Internal testing and add the release notes.
- [ ] Install it from Google Play on a real phone. From the second release on, install it over the older version and check that all data is still there.
- [ ] Repeat the phone test.
- [ ] Do the [purchase test](#purchase-test), after the first release only when the store, the paywall or Pro changed.
- [ ] Move the same release to Production. The first release goes to all users at once, as Google Play allows no partial rollout for it. From the second release on, start with a small part of the users, then raise it.
- [ ] Tag the commit the bundle was built from: `git tag v1.0.0 <commit> && git push origin v1.0.0`.
- [ ] Make the GitHub release of that tag, with what is new since the release before it, and no files.
- [ ] Write that commit and the date in `docs/play-store/release-notes/<version>.md`.

An app installed from this computer has another signature than the one from Google Play. It must be uninstalled first, and that deletes all its data for good.

### Phone test

| Step                                                                                                                   | Expected                                                                                                |
| ---------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| Open the app for the first time                                                                                        | It asks for notifications, then for usage data, then shows Today                                        |
| Press back on the question for usage data, close and open the app                                                      | It does not ask again, and the switch in Settings > Privacy is off                                      |
| Turn the switch on, close and open the app                                                                             | The switch is still on                                                                                  |
| Add a habit with a time and an alarm 2 minutes ahead, then lock the phone                                              | The alarm opens over the lock screen and rings                                                          |
| Press Snooze, then Stop on the next ring                                                                               | It rings again after the snooze, then stops. Each time the lock screen is back, and the app is not open |
| Let an alarm ring while another app is open, tap it, press Stop                                                        | It rings until Stop, then the other app is back                                                         |
| Set two alarms for the same minute, lock the phone, press Stop on each                                                 | The second one shows after the first is stopped                                                         |
| Set a notification reminder, press "Mark done" on it with the app closed                                               | The habit is Done on Today                                                                              |
| Restart the phone with a reminder ahead                                                                                | The reminder still comes                                                                                |
| Set a reminder a few minutes ahead of the time in another time zone, close the app, change the phone to that time zone | The reminder comes at its time there                                                                    |
| Mark days in Plans, then open Statistics                                                                               | Score and streak are the same on both                                                                   |
| Delete a habit, press Undo                                                                                             | The habit is back                                                                                       |
| Change the theme, close and open the app                                                                               | The theme is kept, with no flash of the other one                                                       |
| Settings > Log in > Sign up, pick a plan, Continue, Sign up, enter the code, pay with a test card                      | The payment sheet opens. Then Pro is on and Settings starts with "Account details", also after restart  |
| Change the name, the email and the password in Account details                                                         | Each is kept. The email changes only with the code sent to the new one                                  |
| Add a habit while logged in, then log in on a second phone                                                             | The habit is on both. A result marked on one shows on the other after it is opened again                |
| Log out                                                                                                                | It asks first. Then Today and Plans are empty                                                           |
| Turn the internet off, mark a habit, log out                                                                           | The question says that the last changes are lost. Tap Cancel                                            |
| Add a habit while logged out, then log in to an account with Pro                                                       | It asks: "Add to account" keeps the habit, "Delete from phone" removes it                               |
| Use "Forgot password?" and log in with the new password                                                                | It works, and the old password does not                                                                 |
| Delete the account, then try to log in                                                                                 | "Wrong email or password." The habits are still there                                                   |
| Set the largest text size in Android                                                                                   | No text is cut on Today, Plans, the form, the paywall and "Keep 5 items"                                |
| With `scripts/dev.sh` and a local API started with a higher `MIN_ANDROID_VERSION` and the gate on, return to the app   | "Update Nudge" covers it, back does not close it, "Update" opens Google Play. Gate off: it opens again  |

### Purchase test

It needs the products in Play Console, the server with its notifications ([api-release.md](api-release.md#purchases-and-their-notifications)) and the app from Internal testing. Add the Google accounts of the testers under Play Console > Settings > License testing, and to Internal testing.

A test period is short: monthly 5 minutes, yearly 30, grace 5, account hold 10. A test purchase that the server does not acknowledge is refunded after 3 minutes.

Without Pro:

| Step                                                              | Expected                                                             |
| ----------------------------------------------------------------- | -------------------------------------------------------------------- |
| Add a sixth item                                                  | The paywall, with the prices of Google Play and "Yearly" picked      |
| Turn the internet off, open Settings > Nudge Pro                  | "Could not get the prices from Google Play." and "Try again"         |
| Open the Calendar tab of a habit, and the Year view of Statistics | The reason and "See Nudge Pro", which opens the paywall              |
| Sign up from the paywall, then close the payment sheet            | No Pro and no sync. The account stays, and is deleted after 48 hours |

Buying:

| Step                                                     | Expected                                                                       |
| -------------------------------------------------------- | ------------------------------------------------------------------------------ |
| Buy monthly, yearly and lifetime with "always approves"  | Pro and sync. Each order is acknowledged                                       |
| Buy with "always declines"                               | No Pro, the account stays                                                      |
| Buy with the slow card that approves, then that declines | "Pending" first, then Pro or nothing                                           |
| Change monthly to yearly, and back                       | To yearly: the full price is charged at once. To monthly: charged at renewal   |
| Buy lifetime while a subscription renews                 | "Cancel your subscription", and a line under Settings > Nudge Pro until you do |
| Reinstall, log in, Restore purchases                     | Pro is back on the same account, and refused on another one                    |
| Play Billing Lab: grace period, account hold, recover    | Pro, then locked, then Pro                                                     |
| Refund in Play Console                                   | Locked when the app is next opened                                             |

When Pro ends. It ends at midnight after the last paid day, so these take until the next day:

| Step                                                                  | Expected                                                                            |
| --------------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| Have more than 5 items, then cancel in Google Play                    | A banner on Today, and "Keep 5 items" in Settings                                   |
| Choose 5 items and save, then wait until after midnight               | Exactly those are open. The others are locked cards in Plans and are gone elsewhere |
| Leave the app closed past midnight, with a reminder of a locked item  | It does not ring                                                                    |
| Press a button of a notification of a locked item that is still shown | Nothing happens                                                                     |
| Delete a kept item                                                    | One locked item opens                                                               |
| Go offline before the end date and stay offline                       | Lifetime stays. A renewing plan gets 3 more days, then locks                        |
| Log out                                                               | It says that Nudge Pro is needed to get the data back                               |
| Log in on a second phone                                              | Nothing is downloaded                                                               |

Stopping the renewal. Each case needs an account with a running test subscription:

| Step                                            | Expected                                                                         |
| ----------------------------------------------- | -------------------------------------------------------------------------------- |
| Delete the account in the app                   | The question says it stops. Google Play shows it canceled, with no way to resume |
| "Delete a user" in `scripts/manage.sh`          | The same in Google Play, and the account is gone                                 |
| "Block a user"                                  | Google Play shows it canceled, with a way to resume                              |
| While blocked, resume it in Google Play         | It is canceled again within minutes                                              |
| "Unblock a user", then resume it in Google Play | It renews                                                                        |

## 3. After the release

- [ ] Look at Error tracking in PostHog. It has only users who allowed it.
- [ ] Look at crashes and "not responding" reports in Play Console > Android vitals for the first days.
- [ ] Read an obfuscated Dart crash with the saved symbols of that version:

```bash
flutter symbolize -i crash.txt -d <saved folder>/app.android-arm64.symbols
```

- A bad release cannot be taken back from phones. Stop the rollout, fix it, raise the version and upload again.

## Known risks

- A pending purchase that never reaches the server, on an account that is then deleted: the server does not acknowledge it, and Google refunds it.
- A phone clock set back stretches Pro while offline. Accepted.

## Sources

- [Sign and build, Flutter](https://docs.flutter.dev/deployment/android)
- [Obfuscate, Flutter](https://docs.flutter.dev/deployment/obfuscate)
- [Full-screen intent, Google](https://support.google.com/googleplay/android-developer/answer/13392821)
- [Exact alarm, Google](https://support.google.com/googleplay/android-developer/answer/16558241)
- [Permission forms, Google](https://support.google.com/googleplay/android-developer/answer/9214102)
- [Target API level, Google](https://support.google.com/googleplay/android-developer/answer/11926878)
- [Roll out a release, Google](https://support.google.com/googleplay/android-developer/answer/9859348)
- [Closed test for new accounts, Google](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Store listing assets, Google](https://support.google.com/googleplay/android-developer/answer/9866151)
- [Play Billing setup](https://developer.android.com/google/play/billing/getting-ready) and [testing](https://developer.android.com/google/play/billing/test), Google
- [License testing, Google](https://support.google.com/googleplay/android-developer/answer/6062777)
- [Data safety, Google](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Article 13](https://gdpr-info.eu/art-13-gdpr/) and [Article 8](https://gdpr-info.eu/art-8-gdpr/) of the GDPR
- [GDPR](https://posthog.com/docs/privacy/gdpr-compliance) and [events retention](https://posthog.com/docs/data/events-retention) in PostHog
- [Dart symbols](https://posthog.com/docs/error-tracking/installation/flutter) and [Kotlin code names](https://posthog.com/docs/error-tracking/upload-mappings/android) in PostHog
- [Play App Signing, Google](https://support.google.com/googleplay/android-developer/answer/9842756)

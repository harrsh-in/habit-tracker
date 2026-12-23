# Release on Google Play

Do part 1 once. Do part 2 for every release. Run commands from `mobile/` unless a step says otherwise.

## Facts

| Thing | Value |
|---|---|
| Application id | `com.harrsh.habittracker` (can never change after the first upload) |
| Version | `version` in `mobile/pubspec.yaml`, as `name+number` (`1.0.0+1`) |
| Android versions | 7.0 (API 24) and newer, target API 36 |
| Bundle | `mobile/build/app/outputs/bundle/release/app-release.aab` |
| Dart symbols | `mobile/build/app/outputs/symbols` |
| Database schema | Version 1 (`mobile/drift_schemas/`) |
| Internet permission | None in the release build |

## 1. Once, before the first release

### App icon

- [ ] Replace the default Flutter icon: `ic_launcher.png` in each `android/app/src/main/res/mipmap-*` folder.

### Upload key

- [ ] Make the key and answer its questions:

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -storetype JKS -keysize 2048 -validity 10000 -alias upload
```

- [ ] Save the file and its password in a password manager. Never put them in git.
- [ ] Create `android/key.properties`. Git already ignores it. Use the full path of the key, not `~`:

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=/Users/<name>/upload-keystore.jks
```

- [ ] Change `android/app/build.gradle.kts` in three places. A computer without the key file still builds with the debug key.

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

### Play Console

- [ ] Create the app: name "Habit Tracker", type App.
- [ ] Privacy policy: put it on a public web page and add the link. It is needed even when no data is collected.
- [ ] Fill every form on the App content page (Monitor and improve > App content):

| Form | Answer |
|---|---|
| Data safety | No data collected or shared. Everything stays on the phone and the app has no internet permission |
| Full-screen intent | Alarm app: alarm reminders open over the lock screen |
| Exact alarm | Reminders and alarms ring at the minute the user picks |
| Ads | None |
| App access | Everything is open, there is no login |

- [ ] Store listing:

| Asset | Rule |
|---|---|
| App icon | PNG, 512 x 512, up to 1024 KB |
| Feature graphic | PNG with no transparency or JPEG, 1024 x 500 |
| Phone screenshots | 2 to 8, each side 320 to 3840 px. Use 4 or more at 1080 x 1920 |
| Short description | Up to 80 characters |

- [ ] A personal developer account made after 13 November 2023 needs a closed test first: 12 testers or more, for 14 days in a row.

### If Google refuses a permission

- **Exact alarm** (`USE_EXACT_ALARM`): change to `SCHEDULE_EXACT_ALARM` for all Android versions and add a step that asks the user for it.
- **Full-screen intent:** the user has to allow it in the Android settings. Without it, an alarm shows as a normal notification.

## 2. Every release

### Prepare

- [ ] All work is committed on `master`, and `git status` is clean.
- [ ] Raise `version` in `pubspec.yaml`. The number after `+` must be higher than in every earlier upload.
- [ ] Did a table change? Follow "Database (Drift)" in `mobile/CLAUDE.md`. A released schema version never changes.
- [ ] `dart pub outdated`: look for packages with security fixes.

### Check

- [ ] From the root: `bash scripts/check.sh`. Every step must pass.
- [ ] From the root, with a phone connected: `bash scripts/dev.sh`, then the phone test below.

### Build

- [ ] Build the bundle:

```bash
flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols
```

- [ ] Check who signed it. The owner must be your key, not `CN=Android Debug`:

```bash
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

- [ ] Copy `build/app/outputs/symbols` to a safe place, in a folder named after the version. The next build overwrites it, and a crash report cannot be read without it.

### Upload

- [ ] Upload the bundle to Internal testing and add the release notes.
- [ ] Install it from Google Play on a real phone. From the second release on, install it over the older version and check that all data is still there.
- [ ] Repeat the phone test.
- [ ] Move the same release to Production. Start with a small part of the users, then raise it.
- [ ] Tag the commit: `git tag v1.0.0 && git push origin v1.0.0`.

An app installed from this computer has another signature than the one from Google Play. It must be uninstalled first, and that deletes all its data for good.

### Phone test

| Step | Expected |
|---|---|
| Open the app for the first time | It asks for notifications, then shows Today |
| Add a habit with a time and an alarm 2 minutes ahead, then lock the phone | The alarm opens over the lock screen and rings |
| Press Snooze, then Stop on the next ring | It rings again after the snooze, then stops |
| Set a notification reminder, press "Mark done" on it with the app closed | The habit is Done on Today |
| Restart the phone with a reminder ahead | The reminder still comes |
| Mark days in Plans, then open Statistics | Score and streak are the same on both |
| Delete a habit, press Undo | The habit is back |
| Change the theme, close and open the app | The theme is kept, with no flash of the other one |
| Set the largest text size in Android | No text is cut on Today, Plans and the form |

## 3. After the release

- [ ] Look at crashes and "not responding" reports in Play Console > Android vitals for the first days.
- [ ] Read an obfuscated Dart crash with the saved symbols of that version:

```bash
flutter symbolize -i crash.txt -d <saved folder>/app.android-arm64.symbols
```

- A bad release cannot be taken back from phones. Stop the rollout, fix it, raise the version and upload again.

## Sources

- [Sign and build, Flutter](https://docs.flutter.dev/deployment/android)
- [Obfuscate, Flutter](https://docs.flutter.dev/deployment/obfuscate)
- [Full-screen intent, Google](https://support.google.com/googleplay/android-developer/answer/13392821)
- [Exact alarm, Google](https://support.google.com/googleplay/android-developer/answer/16558241)
- [Target API level, Google](https://support.google.com/googleplay/android-developer/answer/11926878)
- [Closed test for new accounts, Google](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Store listing assets, Google](https://support.google.com/googleplay/android-developer/answer/9866151)
- [Data safety, Google](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Play App Signing, Google](https://support.google.com/googleplay/android-developer/answer/9842756)

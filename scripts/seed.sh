#!/usr/bin/env bash
# WARNING: removes all data of the app on the connected phone for good (habits, tasks, marks, categories, settings), without asking.
# Then adds the test habits, tasks and recurring tasks of mobile/tool/seed.dart, with their marks and activity.
# The database is encrypted with a key only the app can read, so a seed build of the app writes the data. The normal release build is then put back.
# More than one phone connected: set ANDROID_SERIAL=<serial>.
set -euo pipefail

cd "$(dirname "$0")/../mobile"

app_id=com.harrsh.habittracker
adb="$(command -v adb || echo "${ANDROID_HOME:-$HOME/Library/Android/sdk}/platform-tools/adb")"
built_apk=build/app/outputs/flutter-apk/app-release.apk
apks="$(mktemp -d)"
trap 'rm -rf "$apks"' EXIT

"$adb" get-state >/dev/null

# Both builds are ready before the phone is touched.
build() {
  flutter build apk --release --target-platform android-arm64 -t "$1"
  cp "$built_apk" "$2"
}
build tool/seed.dart "$apks/seed.apk"
build lib/main.dart "$apks/app.apk"

open_app() {
  "$adb" shell am start -W -n "$app_id/com.harrsh.habit_tracker.MainActivity" >/dev/null
}

# "install -r" fails on a signature mismatch, it never uninstalls. It keeps the data, so the seed build clears it and the app build after it finds the test data.
"$adb" install -r "$apks/seed.apk"
"$adb" shell pm clear "$app_id"
open_app
result=""
for _ in $(seq 30); do
  pid="$("$adb" shell pidof "$app_id" | tr -d '\r' || true)"
  if [ -n "$pid" ]; then
    result="$("$adb" logcat -d --pid="$pid" | awk '/Seed (done|failed)/ { sub(/.*Seed/, "Seed"); print }')"
  fi
  [ -n "$result" ] && break
  sleep 1
done

"$adb" install -r "$apks/app.apk"
open_app
echo "${result:-Seed failed: no answer from the app in 30 seconds}"
[[ "$result" == "Seed done"* ]]

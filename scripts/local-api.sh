# Not a command: dev.sh and seed.sh load it, so the app they put on the phone uses the API on this computer (`cd api && pnpm dev`).
# A bundle for Google Play is built without the define, so it uses the real server (mobile/lib/core/api_url.dart).
# More than one phone connected: set ANDROID_SERIAL=<serial>.
adb="$(command -v adb || echo "${ANDROID_HOME:-$HOME/Library/Android/sdk}/platform-tools/adb")"
api_define=--dart-define=API_URL=http://localhost:8000

# Makes localhost on the phone lead to this computer, until the phone is disconnected.
reach_local_api() {
  "$adb" reverse tcp:8000 tcp:8000 >/dev/null
}

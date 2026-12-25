#!/usr/bin/env bash
# Tests login and sync from end to end: the real app on the connected phone, with the API and its databases on this computer (`cd api && pnpm dev`).
# WARNING: removes the app and all its data from the phone, without asking. The normal release build is then put back.
# It makes an account for the test and deletes it. It never runs on an emulator (user rule). The test build ignores real taps, so the app looks frozen until the end.
set -euo pipefail

cd "$(dirname "$0")/../mobile"
source ../scripts/local-api.sh

serial="$("$adb" get-serialno)"
if [[ "$serial" == emulator-* ]]; then
  echo "Connect a real phone. This test does not run on an emulator."
  exit 1
fi
if ! curl -sf http://localhost:8000/live >/dev/null; then
  echo "The API does not answer. Start it with: cd api && pnpm dev"
  exit 1
fi
reach_local_api

E2E_EMAIL="e2e-$(date +%s)@example.com"
E2E_PASSWORD="Aa1!$(openssl rand -hex 12)"
export E2E_EMAIL E2E_PASSWORD
test_account() { (cd ../api && pnpm --silent run test-account "$1"); }

apks="$(mktemp -d)"
# Runs after a failure too, so the phone always gets its app back and no account is left.
clean_up() {
  test_account delete || echo "The test account $E2E_EMAIL was not deleted."
  "$adb" uninstall "$app_id" >/dev/null 2>&1 || true
  "$adb" install "$apks/app.apk"
  rm -rf "$apks"
}

# Ready before the app on the phone is touched.
build_app lib/main.dart "$apks/app.apk"
trap clean_up EXIT
test_account create

flutter test integration_test/sync_test.dart -d "$serial" "$api_define" \
  --dart-define=E2E_EMAIL="$E2E_EMAIL" --dart-define=E2E_PASSWORD="$E2E_PASSWORD"

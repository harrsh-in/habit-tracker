#!/usr/bin/env bash
# Runs the Flutter app as a release build, because debug builds lag. Release has no hot reload.
# Pass --hot as the first argument for a debug build with hot reload.
# The app uses the API on this computer. Only the account pages need it. Start it with `cd api && pnpm dev`.
set -u

mode=--release
if [ "${1:-}" = "--hot" ]; then
  mode=--debug
  shift
fi

cd "$(dirname "$0")/../mobile" || exit
source ../scripts/local-api.sh
reach_local_api || echo "The phone cannot reach the local API, so the account pages will not work."
# The PostHog token, see mobile/.env.example.
[ -f .env ] && set -- --dart-define-from-file=.env "$@"
flutter run "$mode" "$api_define" "$@"

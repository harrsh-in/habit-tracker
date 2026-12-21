#!/usr/bin/env bash
# Starts the API in the background and the Flutter app in the foreground.
# Stops the API it started when Flutter exits or on Ctrl+C.
set -u

cd "$(dirname "$0")/.."

(cd api && pnpm dev) &
api_pid=$!
trap 'kill "$api_pid" 2>/dev/null' EXIT INT TERM

cd mobile && flutter run "$@"

#!/usr/bin/env bash
# Runs the Flutter app with hot reload. Phase 1 is offline only, so no API is started.
set -u

cd "$(dirname "$0")/../mobile" && flutter run "$@"

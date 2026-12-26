#!/usr/bin/env bash
# Runs a command against the local Docker services. The secrets hold the host names of the server, which do not exist on this computer.
set -eu

export DATABASE_URL="${DATABASE_URL/@postgres:/@127.0.0.1:}"
export REDIS_URL="${REDIS_URL/@redis:/@127.0.0.1:}"

# The test keys of Cloudflare, because the real widget does not allow localhost. The token to send is XXXX.DUMMY.TOKEN.XXXX.
export TURNSTILE_SITE_KEY=1x00000000000000000000AA
export TURNSTILE_SECRET_KEY=1x0000000000000000000000000000000AA

# A build put on a phone from this computer is not from Google Play, so the check would refuse it.
export PLAY_INTEGRITY_MODE=off

exec "$@"

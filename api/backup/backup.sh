#!/bin/sh
# Makes one encrypted backup of the database and deletes the old ones. The address and the password of the storage come from RESTIC_REPOSITORY and RESTIC_PASSWORD.
set -eu

# The first backup makes the storage ready.
restic cat config > /dev/null 2>&1 || restic init

# Without compression, so that restic finds what did not change. It compresses on its own.
restic backup --host nudge --stdin-filename nudge.dump --stdin-from-command -- pg_dump --format=custom --compress=0

# The privacy policy (web/public/privacy.html) names these 30 days.
restic forget --keep-within 30d --prune

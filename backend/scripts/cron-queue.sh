#!/bin/sh
# Finite CLI invocation for shared hosting; never start a persistent worker here.
set -eu
cd "$(dirname "$0")/.."
: "${PORTFOLIO_PHP:=php}"
command -v timeout >/dev/null
command -v flock >/dev/null
exec 9>storage/framework/cron-queue.lock
# Only contention is a successful skip; surface unsupported/failed locking.
flock -n -E 75 9 || {
    lock_status=$?
    if [ "$lock_status" -eq 75 ]; then
        exit 0
    fi
    exit "$lock_status"
}
# max-time is checked between jobs; timeout supplies a hard process deadline.
# A killed reserved job becomes eligible again after DB_QUEUE_RETRY_AFTER=120.
exec timeout --signal=TERM --kill-after=5 105 "$PORTFOLIO_PHP" artisan queue:work database --stop-when-empty --max-time=40 --max-jobs=10 --sleep=1 --tries=3 --timeout=60 --memory=256 --no-interaction

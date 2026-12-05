#!/usr/bin/env bash
# Restore the real dongle-fix hooks after the wake-only test.
set -eu

SLEEP_HOOK=/usr/lib/systemd/system-sleep/dongle-power.sh
SHUTDOWN_HOOK=/usr/lib/systemd/system-shutdown/dongle-off.sh

[ -e "$SLEEP_HOOK.orig" ]        && mv "$SLEEP_HOOK.orig" "$SLEEP_HOOK"
[ -e "$SHUTDOWN_HOOK.disabled" ] && mv "$SHUTDOWN_HOOK.disabled" "$SHUTDOWN_HOOK"
chmod +x "$SLEEP_HOOK" "$SHUTDOWN_HOOK" 2>/dev/null || true

echo "=== restored sleep hook ==="; cat "$SLEEP_HOOK"
echo "=== shutdown hooks ==="; ls -la /usr/lib/systemd/system-shutdown/ | grep dongle

#!/usr/bin/env bash
# TEST: strip the dongle fix down to wake-disable only (no VBUS power cut).
# Backs up the real hooks so revert.sh can restore them.
set -eu

SLEEP_HOOK=/usr/lib/systemd/system-sleep/dongle-power.sh
SHUTDOWN_HOOK=/usr/lib/systemd/system-shutdown/dongle-off.sh

# Back up originals once
[ -e "$SLEEP_HOOK.orig" ]    || cp "$SLEEP_HOOK" "$SLEEP_HOOK.orig"
[ -e "$SHUTDOWN_HOOK" ]      && mv "$SHUTDOWN_HOOK" "$SHUTDOWN_HOOK.disabled"

# Wake-only sleep hook: disarm xHCI wake, NO uhubctl power cut
cat > "$SLEEP_HOOK" <<'EOF'
#!/bin/sh
# TEST VARIANT: wake-disable only, no uhubctl power cut.
case "$1" in
  pre)  echo disabled > /sys/bus/pci/devices/0000:00:14.0/power/wakeup ;;
  post) echo enabled  > /sys/bus/pci/devices/0000:00:14.0/power/wakeup ;;
esac
EOF
chmod +x "$SLEEP_HOOK"

echo "=== active sleep hook ==="; cat "$SLEEP_HOOK"
echo "=== shutdown hooks ==="; ls -la /usr/lib/systemd/system-shutdown/ | grep dongle || echo "(none active)"
echo
echo "Now:  systemctl suspend   (leave it a while, wake with the POWER BUTTON, then test the dongle)"

#!/bin/sh
# Wrapper script called by Discovery UI to trigger OTA update
# Automatically determines inactive slot and calls SWUpdate correctly
set -e

SWU_URL="$1"

if [ -z "$SWU_URL" ]; then
    echo "Usage: discovery-update.sh <url-or-path-to-swu>"
    exit 1
fi

# Read current active slot from U-Boot env
CURRENT=$(fw_printenv slot 2>/dev/null | cut -d= -f2)

if [ -z "$CURRENT" ]; then
    echo "ERROR: Cannot read current slot from U-Boot env."
    echo "Device may not have been initialized correctly."
    exit 1
fi

echo "discovery-update: current active slot is: ${CURRENT}"

# Determine which collection to install into
if [ "$CURRENT" = "a" ]; then
    SELECTION="stable,slot-b"
    TARGET="slot B (/dev/mmcblk1p2)"
else
    SELECTION="stable,slot-a"
    TARGET="slot A (/dev/mmcblk1p1)"
fi

echo "discovery-update: will write update to ${TARGET}"
echo "discovery-update: starting SWUpdate with selection: ${SELECTION}"

# Stop SWUpdate daemon and socket before running manually
systemctl stop swupdate.service swupdate.socket 2>/dev/null || true

# Trigger SWUpdate
# -u = URL (works for both http/https URLs and local file paths)
# -e = software collection selection
# Check if URL or local file
if echo "$SWU_URL" | grep -q "^http"; then
    swupdate -d "-u $SWU_URL" -e "$SELECTION"
else
    swupdate -i "$SWU_URL" -e "$SELECTION"
fi

echo "discovery-update: update complete. Reboot to apply."

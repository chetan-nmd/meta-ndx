#!/bin/sh
# Wrapper script called by Discovery UI to trigger OTA update
# Determines the inactive slot and calls SWUpdate correctly.
#
# The active slot is derived from what is actually mounted on /, NOT from
# the U-Boot env. The env records the NEXT boot slot, so after an install
# that has not yet been rebooted into, env and reality disagree — and
# trusting the env there means writing over the running root filesystem.

set -e

SWU_URL="$1"
if [ -z "$SWU_URL" ]; then
    echo "Usage: discovery-update.sh <url-or-path-to-swu>"
    exit 1
fi

# --- Determine the running slot from reality -------------------------
# On this platform /proc/mounts may report /dev/root for / even though
# the actual root device was passed explicitly on the kernel command line.
# Resolve through multiple sources and fail closed if still ambiguous.

ROOT_DEV=""

# First try findmnt, which may resolve the actual backing device.
if command -v findmnt >/dev/null 2>&1; then
    ROOT_DEV=$(findmnt -n -o SOURCE / 2>/dev/null | sed 's/\[.*\]//')
fi

# Fallback to /proc/mounts.
case "$ROOT_DEV" in
    ""|/dev/root)
        ROOT_DEV=$(awk '$2 == "/" {print $1; exit}' /proc/mounts)
        ;;
esac

# On your hardware /proc/mounts reports /dev/root, so fall back to
# the explicit root= argument written by boot.scr.
case "$ROOT_DEV" in
    ""|/dev/root)
        for w in $(cat /proc/cmdline); do
            case "$w" in
                root=*)
                    ROOT_DEV="${w#root=}"
                    ;;
            esac
        done
        ;;
esac

case "$ROOT_DEV" in
    /dev/mmcblk1p1) CURRENT=a ;;
    /dev/mmcblk1p2) CURRENT=b ;;
    *)
        echo "ERROR: unexpected root device: ${ROOT_DEV}"
        echo "Expected /dev/mmcblk1p1 (slot A) or /dev/mmcblk1p2 (slot B)."
        exit 1
        ;;
esac

echo "discovery-update: running from ${ROOT_DEV} (slot ${CURRENT})"

# --- Pick the target slot --------------------------------------------
if [ "$CURRENT" = "a" ]; then
    SELECTION="stable,slot-b"
    TARGET_DEV="/dev/mmcblk1p2"
    TARGET="slot B"
else
    SELECTION="stable,slot-a"
    TARGET_DEV="/dev/mmcblk1p1"
    TARGET="slot A"
fi

# --- Hard guard: never write over the running root -------------------
if [ "$TARGET_DEV" = "$ROOT_DEV" ]; then
    echo "ERROR: refusing to overwrite the running root filesystem (${ROOT_DEV})"
    exit 1
fi

echo "discovery-update: will write update to ${TARGET} (${TARGET_DEV})"

# --- Note an un-rebooted previous update ------------------------------
PENDING=$(fw_printenv -n update_pending 2>/dev/null || echo 0)
if [ "$PENDING" = "1" ]; then
    echo "discovery-update: NOTE - a previous update is staged and not yet booted."
    echo "discovery-update: it will be replaced by this one."
fi

# --- Unmount the target if udev auto-mounted it -----------------------
# SWUpdate raw-writes a whole filesystem image; doing that under a live
# mount leaves the kernel with stale cached metadata and corrupts the
# freshly written slot on writeback.
if grep -q "^${TARGET_DEV} " /proc/mounts; then
    echo "discovery-update: unmounting ${TARGET_DEV}"
    umount "${TARGET_DEV}" || {
        echo "ERROR: ${TARGET_DEV} is mounted and could not be unmounted."
        exit 1
    }
fi

echo "discovery-update: starting SWUpdate with selection: ${SELECTION}"

# Stop SWUpdate daemon and socket before running manually
systemctl stop swupdate.service swupdate.socket 2>/dev/null || true

# Trigger SWUpdate
# -d = URL download mode, -i = local file, -e = software collection selection
if echo "$SWU_URL" | grep -q "^http"; then
    swupdate -d "-u $SWU_URL" -e "$SELECTION"
else
    swupdate -i "$SWU_URL" -e "$SELECTION"
fi

echo "discovery-update: update complete. Reboot to apply."

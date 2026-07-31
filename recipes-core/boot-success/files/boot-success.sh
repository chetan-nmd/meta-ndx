#!/bin/sh
set -e

# Reached multi-user.target: kernel booted, rootfs mounted, services
# started. That is the success criterion for this slot.
#
# Deliberately does NOT consider application health. A slot that
# boots Linux is a good slot. Application correctness is established
# by validation before the .swu is released, not by rollback.

BOOT_COUNT=$(fw_printenv -n boot_count 2>/dev/null || echo "")
PENDING=$(fw_printenv -n update_pending 2>/dev/null || echo "0")
SLOT=$(fw_printenv -n slot 2>/dev/null || echo "unknown")

if [ -z "$BOOT_COUNT" ]; then
    echo "boot-success: boot_count not set in U-Boot env, skipping."
    exit 0
fi

if [ "$PENDING" = "1" ]; then
    echo "boot-success: slot ${SLOT} booted after update. Confirming."
    fw_setenv boot_count 0
    fw_setenv update_pending 0

    VERIFY=$(fw_printenv -n update_pending 2>/dev/null || echo "?")
    if [ "$VERIFY" != "0" ]; then
        echo "boot-success: WARNING - failed to clear update_pending"
    fi
    exit 0
fi

# Normal operation: boot.cmd never increments, so this is a safety
# net for a stale non-zero value only.
if [ "$BOOT_COUNT" != "0" ]; then
    echo "boot-success: clearing stale boot_count ${BOOT_COUNT}."
    fw_setenv boot_count 0
fi

echo "boot-success: slot=${SLOT}, rollback disarmed."

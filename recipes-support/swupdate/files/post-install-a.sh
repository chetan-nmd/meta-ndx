#!/bin/sh
# Runs after rootfs written to slot A
# Tells U-Boot to try slot A on next boot
set -e

echo "post-install-a: rootfs written to slot A successfully."
echo "post-install-a: updating U-Boot env to boot slot A..."

fw_setenv slot a
fw_setenv mmcpart 1
fw_setenv boot_count 0
fw_setenv update_pending 1

echo "post-install-a: done. Device will boot slot A after reboot."

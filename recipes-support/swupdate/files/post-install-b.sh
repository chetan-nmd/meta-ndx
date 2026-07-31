#!/bin/sh
# Runs after rootfs written to slot B
# Tells U-Boot to try slot B on next boot
set -e

echo "post-install-b: rootfs written to slot B successfully."
echo "post-install-b: updating U-Boot env to boot slot B..."

fw_setenv slot b
fw_setenv mmcpart 2
fw_setenv boot_count 0
fw_setenv update_pending 1

echo "post-install-b: done. Device will boot slot B after reboot."

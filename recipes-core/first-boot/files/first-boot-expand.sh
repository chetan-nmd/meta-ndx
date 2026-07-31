#!/bin/sh
set -e

STAMP="/data/novel/.first_boot_complete"
DATA_PART="/dev/mmcblk1p3"
DISK="/dev/mmcblk1"
MOUNT="/data/novel"
TMPFS_MOUNT="/data/novel/secure/tmp"

# Verify /data/novel is mounted
if ! mountpoint -q "$MOUNT"; then
    echo "first-boot-expand: ERROR - $MOUNT is not mounted, aborting."
    exit 1
fi

# If stamp exists, already ran
if [ -f "$STAMP" ]; then
    echo "first-boot-expand: already expanded, skipping."
    exit 0
fi

echo "first-boot-expand: first boot detected, expanding /data/novel..."

if [ ! -b "$DATA_PART" ]; then
    echo "first-boot-expand: ERROR - $DATA_PART not found, aborting."
    exit 1
fi

# Unmount child tmpfs first if mounted
if mountpoint -q "$TMPFS_MOUNT"; then
    echo "first-boot-expand: unmounting child tmpfs..."
    umount "$TMPFS_MOUNT"
fi

# Unmount /data/novel so parted can resize without complaint
echo "first-boot-expand: unmounting /data/novel..."
umount "$MOUNT"

# Expand partition 3 to fill remaining space
echo "first-boot-expand: resizing partition..."
parted -s "$DISK" resizepart 3 100%

# Force kernel to re-read partition table
partprobe "$DISK"
sleep 2

# Resize filesystem to fill expanded partition
echo "first-boot-expand: resizing filesystem..."
resize2fs "$DATA_PART"

# Remount /data/novel
echo "first-boot-expand: remounting /data/novel..."
mount "$DATA_PART" "$MOUNT"


# Recreate and remount tmpfs
echo "first-boot-expand: remounting tmpfs..."
mkdir -p "$TMPFS_MOUNT"
chmod 0700 "$TMPFS_MOUNT"
mount -t tmpfs -o size=64M,mode=0700,nodev,nosuid,noexec tmpfs "$TMPFS_MOUNT"


# Create stamp file
touch "$STAMP"

echo "first-boot-expand: expansion complete."

#!/bin/sh
# Re-apply the persisted timezone at boot.
#
# /etc/localtime lives on the rootfs and is replaced by every .swu,
# so the authoritative timezone is stored on /data/novel.
# Every failure path exits 0 - a bad timezone file must not block boot.

set -e

TZFILE=/data/novel/config/timezone

if [ ! -f "$TZFILE" ]; then
    echo "restore-timezone: no persisted timezone, using image default."
    exit 0
fi

TZ=$(cat "$TZFILE")

if [ -z "$TZ" ]; then
    echo "restore-timezone: persisted timezone is empty, skipping."
    exit 0
fi

if [ ! -f "/usr/share/zoneinfo/$TZ" ]; then
    echo "restore-timezone: unknown zone '$TZ', skipping."
    exit 0
fi

CURRENT=$(readlink -f /etc/localtime 2>/dev/null || echo "")
if [ "$CURRENT" = "/usr/share/zoneinfo/$TZ" ]; then
    echo "restore-timezone: already $TZ."
    exit 0
fi

ln -sf "/usr/share/zoneinfo/$TZ" /etc/localtime
echo "$TZ" > /etc/timezone
echo "restore-timezone: applied $TZ"

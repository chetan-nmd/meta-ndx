#!/bin/sh
# Persist the current timezone to /data/novel.
#
# Backstop for anyone using 'timedatectl set-timezone' directly
# instead of the 'set-timezone' wrapper. Run periodically by
# save-timezone.timer. Exits quietly when nothing has changed.

set -e

TZ=$(readlink /etc/localtime 2>/dev/null | sed 's|.*/zoneinfo/||')
[ -n "$TZ" ] || exit 0
[ -f "/usr/share/zoneinfo/$TZ" ] || exit 0

mkdir -p /data/novel/config
CURRENT=$(cat /data/novel/config/timezone 2>/dev/null || echo "")
[ "$CURRENT" = "$TZ" ] && exit 0

echo "$TZ" > /data/novel/config/timezone
sync
echo "save-timezone: persisted $TZ"

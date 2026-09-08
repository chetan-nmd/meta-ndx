#!/bin/bash
#
# discovery-config-backup — preserve per-instrument config across a SWU update
#
# R&D ONLY. Absent from production images (NDX_RD_TOOLS=0), because a
# production instrument must always run the assay recipe shipped in the
# image — a local override could silently keep a superseded recipe alive.
#
# Usage:
#   discovery-config-backup backup             save current config
#   discovery-config-backup restore            restore the newest save
#   discovery-config-backup restore <stamp>    restore a specific save
#   discovery-config-backup list               show available saves
#
# Storage defaults to /data/novel, which survives a .swu (separate
# partition), so this works during an unattended OTA with no USB present.
# Override for an off-device copy:
#   NDX_BACKUP_ROOT=/run/media/MYSTICK/backup_artifacts discovery-config-backup backup
#
# BACKUP captures non-default settings*.yml, all *.csv, and baseline*.yml.
# WheelPositionCorrectionFlag.txt is intentionally NOT handled.
#
# RESTORE deliberately puts back only a subset:
#   *default*.csv   -> /opt/discovery/config   (board data is carried in the
#                      default-named CSVs; the image's copies are overwritten)
#   baseline*.yml   -> /opt/manufacturing_sw/config
# Saved but NOT restored, on purpose:
#   settings_*_<SN>.yml and non-default CSVs — the application regenerates
#     these on first run after an update.
#   settings*default*.yml / recipe_options.yml / about.yml / version.yml /
#     ar0521_v1_5.ko — always the new image's versions.

set -euo pipefail
shopt -s nullglob

# ---------------------------------------------------------------- constants
BACKUP_ROOT="${NDX_BACKUP_ROOT:-/data/novel/config/preserved}"
DISCOVERY_CFG="/opt/discovery/config"
MFG_CFG="/opt/manufacturing_sw/config"
SERIAL_FILE="/sys/devices/soc0/serial_number"
OVERRIDE_MARKER="/data/novel/config/recipe-overridden"

die()  { echo "ERROR: $*" >&2; exit 1; }
info() { echo "[*] $*"; }

usage() {
    echo "Usage: $(basename "$0") backup"             >&2
    echo "       $(basename "$0") restore [timestamp]" >&2
    echo "       $(basename "$0") list"                >&2
    exit 1
}

# ---------------------------------------------------------------- pre-checks
[[ $# -ge 1 ]] || usage
MODE="$1"

# Writing into an unmounted /data/novel would land on the rootfs, which the
# next .swu wipes — exactly the data loss this tool exists to prevent.
if [[ "$BACKUP_ROOT" == /data/novel/* ]]; then
    mountpoint -q /data/novel || die "/data/novel is not mounted"
fi

[[ -r "$SERIAL_FILE" ]] || die "Cannot read board serial from $SERIAL_FILE"
BOARD_SN="$(tr -d '[:space:]\0' < "$SERIAL_FILE")"
[[ -n "$BOARD_SN" ]] || die "Board serial number is empty"

BOARD_DIR="$BACKUP_ROOT/board-$BOARD_SN"

# Collect settings*.yml from a dir, excluding settings*default*.yml.
# Result returned in global array SETTINGS.
collect_settings() {
    local dir="$1" f
    SETTINGS=()
    for f in "$dir"/settings*.yml; do
        case "$(basename "$f")" in
            settings*default*.yml) continue ;;
        esac
        SETTINGS+=("$f")
    done
}

# ---------------------------------------------------------------- backup
do_backup() {
    local ts dest
    ts="$(date -u +%Y%m%d_%H%M%S)"
    dest="$BOARD_DIR/$ts"

    # --- collect and validate everything BEFORE writing anything
    collect_settings "$DISCOVERY_CFG"
    local csvs=("$DISCOVERY_CFG"/*.csv)
    local baselines=("$MFG_CFG"/baseline*.yml)

    [[ ${#csvs[@]}      -gt 0 ]] || die "No *.csv found in $DISCOVERY_CFG"
    [[ ${#baselines[@]} -gt 0 ]] || die "No baseline*.yml found in $MFG_CFG"

    if [[ ${#SETTINGS[@]} -eq 0 ]]; then
        info "note: no non-default settings*.yml in $DISCOVERY_CFG"
        info "      (not restored anyway - the application regenerates them)"
    fi

    info "Board SN:  $BOARD_SN"
    info "Saving to: $dest"
    mkdir -p "$dest"

    if [[ ${#SETTINGS[@]} -gt 0 ]]; then
        cp -v "${SETTINGS[@]}" "$dest/"
    fi
    cp -v "${csvs[@]}"      "$dest/"
    cp -v "${baselines[@]}" "$dest/"

    sync
    # Marker consumed by ndx-config-restore.service on the next boot, so an
    # unattended OTA restores what it saved. R&D only — this whole tool is
    # absent from production images.
    touch /data/novel/config/restore-pending
    sync
    # Per-instrument Override_Policy and any values it pins. R&D only.
    if [ -x /usr/sbin/ndx-override-policy ]; then
        info "Saving override policy"
        /usr/sbin/ndx-override-policy save "$dest" || die "override policy save failed"
    fi
    echo "Save complete: $dest"
}

# ---------------------------------------------------------------- list
do_list() {
    if [[ ! -d "$BOARD_DIR" ]]; then
        echo "No saves for board $BOARD_SN"
        return 0
    fi
    echo "Saves for board $BOARD_SN (newest last):"
    find "$BOARD_DIR" -mindepth 1 -maxdepth 1 -type d -printf '  %f\n' | sort
}

# ---------------------------------------------------------------- restore
do_restore() {
    local want="${1:-}"

    # Nothing ever saved is not an error - normal on a freshly flashed board.
    if [[ ! -d "$BOARD_DIR" ]]; then
        info "No saved config for board $BOARD_SN - nothing to restore."
        return 0
    fi

    local src
    if [[ -n "$want" ]]; then
        src="$BOARD_DIR/$want"
        [[ -d "$src" ]] || die "No save named '$want' for this board"
    else
        # timestamps are YYYYMMDD_HHMMSS, so lexical sort is chronological
        src="$(find "$BOARD_DIR" -mindepth 1 -maxdepth 1 -type d | sort | tail -1)"
        [[ -n "$src" ]] || { info "No saves under $BOARD_DIR - nothing to restore."; return 0; }
    fi
    info "Restoring from: $src"

    # --- validate everything BEFORE overwriting anything on device
    local default_csvs=("$src"/*default*.csv)
    local baselines=("$src"/baseline*.yml)

    [[ ${#default_csvs[@]} -gt 0 ]] || die "No *default*.csv in save $src"
    [[ ${#baselines[@]}    -gt 0 ]] || die "No baseline*.yml in save $src"
    [[ -d "$DISCOVERY_CFG" ]]       || die "$DISCOVERY_CFG does not exist on device"
    [[ -d "$MFG_CFG" ]]             || die "$MFG_CFG does not exist on device"

    # 1. replace baseline*.yml in manufacturing_sw config
    info "Replacing baseline*.yml in $MFG_CFG"
    rm -fv "$MFG_CFG"/baseline*.yml
    cp -v "${baselines[@]}" "$MFG_CFG/"

    # 2. restore *default*.csv only (board data carried in default-named CSVs)
    info "Restoring *default*.csv to $DISCOVERY_CFG"
    cp -v "${default_csvs[@]}" "$DISCOVERY_CFG/"

    # 3. normalize permissions to match the image's scheme
    chmod 0644 "$DISCOVERY_CFG"/*default*.csv
    chmod 0644 "$MFG_CFG"/baseline*.yml

    # 4. reapply the per-instrument Override_Policy to the new default files
    if [ -x /usr/sbin/ndx-override-policy ]; then
        info "Restoring override policy"
        /usr/sbin/ndx-override-policy restore "$src" || die "override policy restore failed"
    fi

    # 5. mark that this instrument is NOT running the shipped recipe
    mkdir -p "$(dirname "$OVERRIDE_MARKER")"
    printf '%s  restored from %s\n' \
        "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$(basename "$src")" \
        >> "$OVERRIDE_MARKER"

    sync
    echo
    echo "Restore complete."
    echo "Note: settings_*_<SN>.yml and non-default CSVs were NOT restored;"
    echo "the application will regenerate them on first run."
}

# ---------------------------------------------------------------- dispatch
case "$MODE" in
    backup)  do_backup ;;
    restore) shift; do_restore "${1:-}" ;;
    list)    do_list ;;
    *)       usage ;;
esac

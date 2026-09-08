#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()   { echo -e "${GREEN}[$(date '+%H:%M:%S')] $1${NC}"; }
warn()  { echo -e "${YELLOW}[$(date '+%H:%M:%S')] WARNING: $1${NC}"; }
error() { echo -e "${RED}[$(date '+%H:%M:%S')] ERROR: $1${NC}"; exit 1; }

SERIAL=$(cat /sys/devices/soc0/serial_number)
[ -z "$SERIAL" ] && error "Could not read board serial number"
log "Board serial: $SERIAL"

# ============================================================
# STEP 1 — Rename baseline calibration settings to board serial
# ============================================================
log "STEP 1: Renaming baseline calibration settings file..."

OLD_CAL=$(ls /opt/manufacturing_sw/config/baseline_calibration_settings_*.yml 2>/dev/null | head -1)
[ -z "$OLD_CAL" ] && error "No baseline calibration settings file found in /opt/manufacturing_sw/config/"

NEW_CAL="/opt/manufacturing_sw/config/baseline_calibration_settings_${SERIAL}.yml"

if [ "$OLD_CAL" != "$NEW_CAL" ]; then
    cp "$OLD_CAL" "${NEW_CAL}.tmp"
    sync
    [ ! -s "${NEW_CAL}.tmp" ] && error "Temp calibration file empty after copy"
    mv "${NEW_CAL}.tmp" "$NEW_CAL"
    sync
    rm "$OLD_CAL"
    sync
    log "Calibration settings renamed to: $NEW_CAL"
else
    log "Calibration settings file already correct: $NEW_CAL"
fi

[ ! -s "$NEW_CAL" ] && error "Calibration settings file missing or empty after rename"
log "Calibration settings file verified ✓"

# ============================================================
# STEP 2 — Connect to WiFi
# ============================================================
# ============================================================
# STEP 2 — Connect to WiFi
# ============================================================
log "STEP 2: Connecting to WiFi..."

WIFI_LIST=/tmp/wifi_list.txt
WIFI_SEEN=/tmp/wifi_seen.txt

scan_wifi() {
    echo ""
    echo "Scanning for networks..."
    nmcli dev wifi rescan >/dev/null 2>&1 || true
    sleep 3

    : > "$WIFI_LIST"
    : > "$WIFI_SEEN"

    # SIGNAL first so the first colon always delimits cleanly,
    # even for SSIDs containing spaces or escaped colons.
    nmcli -t -f SIGNAL,SSID dev wifi list 2>/dev/null \
        | sort -t: -k1 -rn \
        | while IFS= read -r line; do
            sig="${line%%:*}"
            ssid="${line#*:}"
            ssid=$(printf '%s' "$ssid" | sed 's/\\:/:/g')
            [ -z "$ssid" ] && continue
            [ "$ssid" = "--" ] && continue
            grep -Fxq "$ssid" "$WIFI_SEEN" 2>/dev/null && continue
            printf '%s\n' "$ssid" >> "$WIFI_SEEN"
            printf '%s\t%s\n' "$ssid" "$sig" >> "$WIFI_LIST"
          done || true
}

show_wifi() {
    echo ""
    echo "  Available networks:"
    echo "  ---------------------------------------------"
    N=0
    while IFS="$(printf '\t')" read -r ssid sig; do
        N=$((N + 1))
        printf "   %2d) %-32s  signal %s%%\n" "$N" "$ssid" "$sig"
    done < "$WIFI_LIST"
    echo "  ---------------------------------------------"
    echo "   r) rescan     m) enter SSID manually"
    echo ""
}

CURRENT_SSID=$(nmcli -t -f ACTIVE,SSID dev wifi list 2>/dev/null \
                 | grep '^yes:' | cut -d: -f2- | head -1 || true)

if [ -n "$CURRENT_SSID" ]; then
    echo ""
    echo "Currently connected to: $CURRENT_SSID"
    printf "Keep this connection? [Y/n]: "
    read KEEP
    case "$KEEP" in
        [Nn]*) CURRENT_SSID="" ;;
        *)     log "Keeping existing WiFi connection ✓" ;;
    esac
fi

if [ -z "$CURRENT_SSID" ]; then
    scan_wifi
    [ ! -s "$WIFI_LIST" ] && error "No WiFi networks found"

    while true; do
        show_wifi
        printf "Select network: "
        read CHOICE

        case "$CHOICE" in
            r|R)
                scan_wifi
                continue
                ;;
            m|M)
                printf "Enter SSID: "
                read SELECTED_SSID
                [ -z "$SELECTED_SSID" ] && continue
                ;;
            ''|*[!0-9]*)
                echo "Enter a number, or r / m."
                continue
                ;;
            *)
                MAX=$(wc -l < "$WIFI_LIST")
                if [ "$CHOICE" -lt 1 ] || [ "$CHOICE" -gt "$MAX" ]; then
                    echo "Out of range."
                    continue
                fi
                SELECTED_SSID=$(sed -n "${CHOICE}p" "$WIFI_LIST" | cut -f1)
                ;;
        esac

        echo ""
        echo "Network: $SELECTED_SSID"
        printf "Password: "
        read WIFI_PASSWORD
        [ -z "$WIFI_PASSWORD" ] && { echo "Password cannot be empty."; continue; }

        echo ""
        echo "Connecting to '$SELECTED_SSID'..."
        if nmcli dev wifi connect "$SELECTED_SSID" password "$WIFI_PASSWORD"; then
            sleep 3
            if nmcli -t -f STATE general | grep -q "^connected"; then
                log "WiFi connected to '$SELECTED_SSID' ✓"
                break
            fi
        fi

        echo ""
        warn "Connection failed. Check the password and try again."
    done
fi

log "WiFi connected ✓"

# ============================================================
# STEP 2b — hawkBit device token
# ============================================================
log "STEP 2b: hawkBit registration token..."

TOKEN_FILE=/data/novel/config/hawkbit-token

if [ -s "$TOKEN_FILE" ]; then
    log "Token already present — skipping ✓"
else
    echo ""
    echo "Create this device in hawkBit with controllerId:"
    echo "    $SERIAL"
    echo "then paste the securityToken it returns."
    echo ""
    printf "hawkBit token: "
    read HAWKBIT_TOKEN
    [ -z "$HAWKBIT_TOKEN" ] && error "Token cannot be empty"

    mkdir -p /data/novel/config
    printf '%s' "$HAWKBIT_TOKEN" > "$TOKEN_FILE"
    chmod 600 "$TOKEN_FILE"
    sync
    log "Token stored ✓"
fi

# ============================================================
# STEP 3 — Sync time via NTP and save to RTC
# ============================================================
log "STEP 3: Syncing time..."

pkill ntpd || true
sleep 2

ntpd -gq || error "NTP sync failed"
log "NTP sync complete"

hwclock -w || error "Failed to write RTC"
log "RTC updated: $(hwclock -r)"

timedatectl set-timezone America/New_York
mkdir -p /data/novel/config
echo "America/New_York" > /data/novel/config/timezone
sync
log "Timezone set to America/New_York and persisted ✓"

# ============================================================
# STEP 4 — Generate CAAM keys (skip if already exist)
# ============================================================
log "STEP 4: Checking CAAM keys..."

mkdir -p /data/novel/secure/keys

KEYS_EXIST=1
for KEY in db_kek hmac_kek file_kek rpmb_kek; do
    if [ ! -s "/data/novel/secure/keys/${KEY}.bb" ]; then
        KEYS_EXIST=0
        break
    fi
done

if [ "$KEYS_EXIST" = "1" ]; then
    log "Keys already exist in /data/novel/secure/keys/ — skipping generation ✓"
else
    caam-keygen create db_kek   ccm -s 32 || error "Failed to create db_kek"
    caam-keygen create hmac_kek ccm -s 32 || error "Failed to create hmac_kek"
    caam-keygen create file_kek ccm -s 32 || error "Failed to create file_kek"
    caam-keygen create rpmb_kek ccm -s 32 || error "Failed to create rpmb_kek"

    log "Copying keys to /data/novel/secure/keys/ with verification..."

    for KEY in db_kek hmac_kek file_kek rpmb_kek; do
        SRC="/data/caam/${KEY}.bb"
        DST="/data/novel/secure/keys/${KEY}.bb"

        [ ! -f "$SRC" ] && error "Source key file missing: $SRC"
        [ ! -s "$SRC" ] && error "Source key file empty: $SRC"

        cp "$SRC" "$DST"
        sync

        SRC_MD5=$(md5sum "$SRC" | cut -d' ' -f1)
        DST_MD5=$(md5sum "$DST" | cut -d' ' -f1)
        [ "$SRC_MD5" != "$DST_MD5" ] && \
            error "Checksum mismatch for ${KEY}.bb — copy corrupted"

        log "  ${KEY}.bb copied and verified ✓"
    done

    sync
    log "All keys on disk and verified ✓"
fi

# ============================================================
# STEP 5 — HMAC key provisioning (skip if already done)
# ============================================================
log "STEP 5: HMAC key provisioning..."

cd /opt/discovery/src/caam_crypto

if [ -f "/data/novel/secure/keys/hmac_key.enc" ]; then
    log "HMAC key already provisioned — skipping ✓"
else
    python3 hmac_key_provision.py || error "hmac_key_provision.py failed"
    sync
fi
log "HMAC provisioning complete ✓"

# ============================================================
# STEP 6 — RPMB provisioning (skip if already done)
# ============================================================
log "STEP 6: RPMB provisioning..."

if [ -f "/data/novel/secure/keys/rpmb_seed.enc" ]; then
    log "RPMB already provisioned — skipping ✓"
else
    log ">>> Type PROVISION when prompted <<<"
    python3 provision_rpmb.py || error "provision_rpmb.py failed"
    sync
fi
log "RPMB provisioning complete ✓"

# ============================================================
# STEP 7 — Audit log provisioning (skip if already done)
# ============================================================
log "STEP 7: Audit log provisioning..."

if [ -f "/data/novel/db/audit/audit.db" ]; then
    log "Audit DB already provisioned — skipping ✓"
else
    SOFTWARE_VERSION=$(grep "Software Version:" /opt/discovery/config/version.yml | \
        awk '{print $NF}')
    [ -z "$SOFTWARE_VERSION" ] && \
        error "Could not read Software Version from version.yml"
    log "Software version: $SOFTWARE_VERSION"

    python3 provision_audit.py --software "$SOFTWARE_VERSION" || \
        error "provision_audit.py failed"
    sync
fi
log "Audit provisioning complete ✓"

# ============================================================
# STEP 8 — Final flush and verification
# ============================================================
log "STEP 8: Final flush and verification..."

sync

for KEY in db_kek hmac_kek file_kek rpmb_kek; do
    DST="/data/novel/secure/keys/${KEY}.bb"
    [ ! -f "$DST" ] && error "Key file missing: $DST"
    [ ! -s "$DST" ] && error "Key file empty: $DST"
done

log "All key files verified intact ✓"

# ============================================================
# STEP 9 — Remove originals from /data/caam/ ONLY after verification
# ============================================================
log "STEP 9: Cleaning up /data/caam/..."

rm -f /data/caam/db_kek
rm -f /data/caam/file_kek
rm -f /data/caam/hmac_kek
rm -f /data/caam/rpmb_kek
sync

log "Cleanup complete ✓"

SD_CID=$(cat /sys/block/mmcblk1/device/cid 2>/dev/null || echo "unknown")

# ============================================================
# DONE
# ============================================================
echo ""
echo -e "${GREEN}================================================${NC}"
echo -e "${GREEN}  PROVISIONING COMPLETE                         ${NC}"
echo -e "${GREEN}  Board serial : $SERIAL                        ${NC}"
echo -e "${GREEN}  SD card ID   : $SD_CID                        ${NC}"
echo -e "${GREEN}  Keys location: /data/novel/secure/keys/       ${NC}"
echo -e "${GREEN}================================================${NC}"
echo ""

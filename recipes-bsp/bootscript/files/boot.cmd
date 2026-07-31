# Discovery Device A/B Boot Script
# U-Boot loads this from /boot/boot.scr on current active slot
#
# Slot A = mmcblk1p1 = mmcpart 1
# Slot B = mmcblk1p2 = mmcpart 2
#
# U-Boot env variables we use:
#   slot           : current slot (a or b)
#   boot_count     : trial boots since the last update was applied
#   bootlimit      : max trials before rollback
#   update_pending : 1 = update applied, not yet confirmed by Linux
#                    0 = normal operation, rollback DISARMED
#
# Rollback exists ONLY to recover from an image that will not boot
# Linux. Application health is established by validation before the
# .swu is released, never by runtime rollback.

# -- Step 1: Initialize on first boot ------------------------------
if test -z "${slot}"; then
    echo "First boot detected. Initializing A/B slot environment."
    setenv slot a
    setenv mmcpart 1
    setenv boot_count 0
    setenv bootlimit 3
    setenv update_pending 0
    saveenv
fi

# -- Step 1b: Repair deleted variables -----------------------------
# 'fw_setenv VAR' with no value DELETES the variable. An empty
# bootlimit makes the comparison in Step 3 malformed.
if test -z "${bootlimit}";      then setenv bootlimit 3;      fi
if test -z "${boot_count}";     then setenv boot_count 0;     fi
if test -z "${update_pending}"; then setenv update_pending 0; fi

# -- Step 1c: Select kernel image by SOM revision ------------------
# Must run BEFORE Step 3 so the slot-validity check knows which
# file to look for.
if test ${som_rev} -lt 2; then
    setenv image Image_1x.gz
else
    setenv image Image.gz
fi

# -- Step 2 & 3: Trial-boot accounting and rollback -----------------
# Active only while an update is unconfirmed. In normal operation
# nothing is counted and the environment is never written.
if test "${update_pending}" = "1"; then

    setexpr boot_count ${boot_count} + 1
    echo "TRIAL BOOT  slot=${slot}  count=${boot_count}  limit=${bootlimit}"

    if test ${boot_count} -gt ${bootlimit}; then
        echo "Update on slot ${slot} failed to boot. Evaluating rollback."

        if test "${slot}" = "a"; then
            setenv try_slot b
            setenv try_part 2
        else
            setenv try_slot a
            setenv try_part 1
        fi

        if test -e mmc ${mmcdev}:${try_part} ${bootdir}/${image}; then
            echo "Rolling back to slot ${try_slot}."
            setenv slot ${try_slot}
            setenv mmcpart ${try_part}
            setenv boot_count 0
            setenv update_pending 0
        else
            echo "Slot ${try_slot} has no ${bootdir}/${image}. Staying on slot ${slot}."
            setenv boot_count 0
        fi
    fi

    saveenv

else
    echo "Slot: ${slot}  (confirmed - rollback disarmed)"
fi

# -- Step 4: Set correct partition ---------------------------------
if test "${slot}" = "a"; then
    setenv mmcpart 1
else
    setenv mmcpart 2
fi

# -- Step 5: Set root partition in kernel args ---------------------
setenv mmcargs "setenv bootargs ${mcore_clk} console=${console} \
    root=/dev/mmcblk${mmcblk}p${mmcpart} \
    rootwait rw ${cma_size} cma_name=linux,cma logo.nologo"

# -- Step 6: Load and boot kernel from correct slot ----------------
echo "Booting slot ${slot} from mmcblk${mmcblk}p${mmcpart} (${image})..."
if run loadimage; then
    run mmcboot
else
    echo "ERROR: Failed to load kernel from slot ${slot}"
    run netboot
fi

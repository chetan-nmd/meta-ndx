FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:append = " \
    file://0001-hab-debug.patch \
    file://0002-spl-hab-debug.patch \
"

#do_configure:append() {
#    # Check if the config already exists to prevent duplicate lines
#    if ! grep -q "CONFIG_FIT_EXTERNAL_OFFSET=0x3000" ${B}/.config; then
#        echo "CONFIG_FIT_EXTERNAL_OFFSET=0x3000" >> ${B}/.config
#    fi
#}

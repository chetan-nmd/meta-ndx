FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:append = " \
    file://0001-hab-debug.patch \
    file://0002-spl-hab-debug.patch \
    file://0001-987f2c8-imx8mp-var-dart-refactor-env-setup-v2.patch \
    file://0002-ed7bc08-imx8mp-var-dart-add-mxl8611x-phy.patch \
    file://0003-aa25ddc-add-dart-v2-device-trees.patch \
    file://0004-393a028-set-dtb-based-on-som-revision.patch \
    file://0005-ca1dfc1-set-pmic-sw-en-for-dart-v2.patch \
    file://0006-6c692da-update-reset-delay-100ms.patch \
"

#do_configure:append() {
#    # Check if the config already exists to prevent duplicate lines
#    if ! grep -q "CONFIG_FIT_EXTERNAL_OFFSET=0x3000" ${B}/.config; then
#        echo "CONFIG_FIT_EXTERNAL_OFFSET=0x3000" >> ${B}/.config
#    fi
#}

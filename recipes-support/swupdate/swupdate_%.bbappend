FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append = " \
    file://defconfig-fragment \
    file://ndx-swupdate.cfg \
    file://discovery-update.sh \
"

# Merge our config fragment into upstream defconfig
do_merge_fragment() {
    cat ${WORKDIR}/defconfig-fragment >> ${WORKDIR}/defconfig
}
addtask merge_fragment after do_unpack before do_configure

do_install:append() {
    # Hardware revision file SWUpdate checks
    echo "imx8mp-var-dart 1.0" > ${D}${sysconfdir}/hwrevision

    # Software versions file
    echo "rootfs ${NDX_IMAGE_VERSION}" > ${D}${sysconfdir}/sw-versions

    # Update wrapper script
    install -d ${D}${sbindir}
    install -m 0755 ${WORKDIR}/discovery-update.sh \
        ${D}${sbindir}/discovery-update.sh
}

# meta-variscite-sdk-imx/dynamic-layers/swupdate also installs a file named
# swupdate.cfg in its own do_install:append. Ours is renamed to avoid the
# WORKDIR collision, and runs as a postfunc so it lands after every :append.
ndx_install_swupdate_cfg() {
    install -d ${D}${sysconfdir}
    install -m 0644 ${WORKDIR}/ndx-swupdate.cfg \
        ${D}${sysconfdir}/swupdate.cfg
}
do_install[postfuncs] += "ndx_install_swupdate_cfg"

FILES:${PN}:append = " \
    ${sysconfdir}/swupdate.cfg \
    ${sysconfdir}/hwrevision \
    ${sysconfdir}/sw-versions \
    ${sbindir}/discovery-update.sh \
"

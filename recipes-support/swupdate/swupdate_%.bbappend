FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append = " \
    file://defconfig-fragment \
    file://swupdate.cfg \
    file://discovery-update.sh \
"

# Merge our config fragment into upstream defconfig
do_merge_fragment() {
    cat ${WORKDIR}/defconfig-fragment >> ${WORKDIR}/defconfig
}
addtask merge_fragment after do_unpack before do_configure

do_install:append() {
    # Runtime config
    install -d ${D}${sysconfdir}
    install -m 0644 ${WORKDIR}/swupdate.cfg \
        ${D}${sysconfdir}/swupdate.cfg

    # Hardware revision file SWUpdate checks
    echo "imx8mp-var-dart 1.0" > ${D}${sysconfdir}/hwrevision

    # Software versions file
    echo "rootfs 1.0.0" > ${D}${sysconfdir}/sw-versions

    # Update wrapper script
    install -d ${D}${sbindir}
    install -m 0755 ${WORKDIR}/discovery-update.sh \
        ${D}${sbindir}/discovery-update.sh
}

FILES:${PN}:append = " \
    ${sysconfdir}/swupdate.cfg \
    ${sysconfdir}/hwrevision \
    ${sysconfdir}/sw-versions \
    ${sbindir}/discovery-update.sh \
"

DESCRIPTION = "Discovery device provisioning script"
LICENSE = "CLOSED"

SRC_URI = "file://provisioning_script.sh"

S = "${WORKDIR}"

RDEPENDS:${PN} = " \
    bash \
    networkmanager \
    ntp \
    util-linux-hwclock \
"

do_install() {
    install -d ${D}${sbindir}
    install -m 0755 ${WORKDIR}/provisioning_script.sh \
        ${D}${sbindir}/provision_device
}

FILES:${PN} = "${sbindir}/provision_device"

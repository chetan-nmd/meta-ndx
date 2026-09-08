DESCRIPTION = "hawkBit connection settings for the OTA update agent"
LICENSE = "CLOSED"

SRC_URI = "file://ndx-update.conf"

S = "${WORKDIR}"

do_install() {
    install -d ${D}${sysconfdir}
    install -m 0644 ${WORKDIR}/ndx-update.conf ${D}${sysconfdir}/ndx-update.conf
}

FILES:${PN} = "${sysconfdir}/ndx-update.conf"

DESCRIPTION = "R&D config backup/restore around SWU updates (temporary)"
LICENSE = "CLOSED"

SRC_URI = "file://discovery-config-backup.sh"

S = "${WORKDIR}"

RDEPENDS:${PN} = " \
    bash \
    util-linux-mountpoint \
"

do_install() {
    install -d ${D}${sbindir}
    install -m 0755 ${WORKDIR}/discovery-config-backup.sh \
        ${D}${sbindir}/discovery-config-backup
}

FILES:${PN} = "${sbindir}/discovery-config-backup"

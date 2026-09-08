DESCRIPTION = "R&D config backup/restore around SWU updates (temporary)"
LICENSE = "CLOSED"

SRC_URI = " \
    file://discovery-config-backup.sh \
    file://ndx-config-restore \
    file://ndx-config-restore.service \
    file://ndx-override-policy \
"

S = "${WORKDIR}"

inherit systemd

SYSTEMD_SERVICE:${PN} = "ndx-config-restore.service"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

RDEPENDS:${PN} = " \
    bash \
    util-linux-mountpoint \
    python3-core \
    python3-pyyaml \
"

do_install() {
    install -d ${D}${sbindir}
    install -m 0755 ${WORKDIR}/discovery-config-backup.sh \
        ${D}${sbindir}/discovery-config-backup
    install -m 0755 ${WORKDIR}/ndx-config-restore \
        ${D}${sbindir}/ndx-config-restore

    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${WORKDIR}/ndx-config-restore.service \
        ${D}${systemd_system_unitdir}/ndx-config-restore.service
    install -m 0755 ${WORKDIR}/ndx-override-policy ${D}${sbindir}/ndx-override-policy
}

FILES:${PN} = " \
    ${sbindir}/discovery-config-backup \
    ${sbindir}/ndx-config-restore \
    ${systemd_system_unitdir}/ndx-config-restore.service \
    ${sbindir}/ndx-override-policy \
"

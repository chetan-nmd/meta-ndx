DESCRIPTION = "tmpfs mount for /data/novel/secure/tmp"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = " \
    file://data-novel-secure-tmp.mount \
    file://data-novel-secure-tmp.conf \
"

inherit systemd

SYSTEMD_SERVICE:${PN} = "data-novel-secure-tmp.mount"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

do_install() {
    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${WORKDIR}/data-novel-secure-tmp.mount \
        ${D}${systemd_system_unitdir}/data-novel-secure-tmp.mount

    install -d ${D}${sysconfdir}/tmpfiles.d
    install -m 0644 ${WORKDIR}/data-novel-secure-tmp.conf \
        ${D}${sysconfdir}/tmpfiles.d/data-novel-secure-tmp.conf
}

FILES:${PN} = " \
    ${systemd_system_unitdir}/data-novel-secure-tmp.mount \
    ${sysconfdir}/tmpfiles.d/data-novel-secure-tmp.conf \
"

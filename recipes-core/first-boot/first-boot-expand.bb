DESCRIPTION = "Expand /data/novel partition to full SD card size on first boot"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = " \
    file://first-boot-expand.sh \
    file://first-boot-expand.service \
"

inherit systemd

SYSTEMD_SERVICE:${PN} = "first-boot-expand.service"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

RDEPENDS:${PN} = "parted e2fsprogs util-linux"

do_install() {
    install -d ${D}${sbindir}
    install -m 0755 ${WORKDIR}/first-boot-expand.sh \
        ${D}${sbindir}/first-boot-expand.sh

    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${WORKDIR}/first-boot-expand.service \
        ${D}${systemd_system_unitdir}/first-boot-expand.service
}

FILES:${PN} = " \
    ${sbindir}/first-boot-expand.sh \
    ${systemd_system_unitdir}/first-boot-expand.service \
"

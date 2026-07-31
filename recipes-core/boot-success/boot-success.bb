DESCRIPTION = "Mark A/B slot as successfully booted after Discovery app starts"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = " \
    file://boot-success.service \
    file://boot-success.sh \
"

inherit systemd

SYSTEMD_SERVICE:${PN} = "boot-success.service"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

# fw_setenv comes from libubootenv
RDEPENDS:${PN} = "libubootenv"

do_install() {
    install -d ${D}${sbindir}
    install -m 0755 ${WORKDIR}/boot-success.sh ${D}${sbindir}/boot-success.sh

    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${WORKDIR}/boot-success.service \
        ${D}${systemd_system_unitdir}/boot-success.service
}

FILES:${PN} = " \
    ${sbindir}/boot-success.sh \
    ${systemd_system_unitdir}/boot-success.service \
"

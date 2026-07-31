DESCRIPTION = "A/B boot script for Discovery device"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://boot.cmd"

DEPENDS = "u-boot-mkimage-native"

S = "${WORKDIR}"

do_compile() {
    mkimage -C none -A arm64 -T script -d ${WORKDIR}/boot.cmd ${WORKDIR}/boot.scr
}

do_install() {
    install -d ${D}/boot
    install -m 0644 ${WORKDIR}/boot.scr ${D}/boot/boot.scr
    install -m 0644 ${WORKDIR}/boot.cmd ${D}/boot/boot.cmd
}

FILES:${PN} = "/boot/boot.scr /boot/boot.cmd"

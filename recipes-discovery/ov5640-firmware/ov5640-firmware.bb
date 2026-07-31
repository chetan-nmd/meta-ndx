DESCRIPTION = "OV5640 autofocus firmware binary for Discovery device"
LICENSE = "CLOSED"

SRC_URI = "file://ov5640_af.bin"

S = "${WORKDIR}"

do_install() {
    install -d ${D}/lib/firmware
    install -m 0644 ${WORKDIR}/ov5640_af.bin \
        ${D}/lib/firmware/ov5640_af.bin
}

FILES:${PN} = "/lib/firmware/ov5640_af.bin"

INHIBIT_PACKAGE_STRIP = "1"
INHIBIT_PACKAGE_DEBUG_SPLIT = "1"

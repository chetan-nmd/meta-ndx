DESCRIPTION = "CAAM cryptography binary for Discovery device"
LICENSE = "CLOSED"

SRC_URI = "file://caam-crypt"

S = "${WORKDIR}"

RDEPENDS:${PN} = "bash"

do_install() {
    install -d ${D}${bindir}
    install -m 0755 ${WORKDIR}/caam-crypt ${D}${bindir}/caam-crypt
}

FILES:${PN} = "${bindir}/caam-crypt"
INSANE_SKIP:${PN} = "ldflags"

INHIBIT_PACKAGE_STRIP = "1"
INHIBIT_PACKAGE_DEBUG_SPLIT = "1"

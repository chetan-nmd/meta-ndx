DESCRIPTION = "Discovery device environment configuration"
LICENSE = "CLOSED"

SRC_URI = "file://discovery.env"

S = "${WORKDIR}"

do_install() {
    install -d ${D}/etc
    install -m 0644 ${WORKDIR}/discovery.env \
        ${D}/etc/discovery.env
}

FILES:${PN} = "/etc/discovery.env"

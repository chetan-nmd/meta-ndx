DESCRIPTION = "Public key for verifying signed .swu images"
LICENSE = "CLOSED"

SRC_URI = "file://swu-pub.pem"

S = "${WORKDIR}"

do_install() {
    install -d ${D}${sysconfdir}/swupdate
    install -m 0644 ${WORKDIR}/swu-pub.pem \
        ${D}${sysconfdir}/swupdate/swu-pub.pem
}

FILES:${PN} = "${sysconfdir}/swupdate/swu-pub.pem"

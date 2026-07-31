DESCRIPTION = "Discovery device systemd services"
LICENSE = "CLOSED"

SRC_URI = " \
    file://camera-gpio.service \
    file://camera-driver.service \
    file://background-upload.service \
    file://background-upload-testreport.service \
    file://background-upload-for-non-bmp.service \
    file://optimize-system.service \
"

inherit systemd

SYSTEMD_SERVICE:${PN} = " \
    camera-gpio.service \
    camera-driver.service \
    background-upload.service \
    background-upload-testreport.service \
    background-upload-for-non-bmp.service \
    optimize-system.service \
"

SYSTEMD_AUTO_ENABLE:${PN} = "enable"

do_install() {
    install -d ${D}${systemd_system_unitdir}

    install -m 0644 ${WORKDIR}/camera-gpio.service \
        ${D}${systemd_system_unitdir}/camera-gpio.service
    install -m 0644 ${WORKDIR}/camera-driver.service \
        ${D}${systemd_system_unitdir}/camera-driver.service
    install -m 0644 ${WORKDIR}/background-upload.service \
        ${D}${systemd_system_unitdir}/background-upload.service
    install -m 0644 ${WORKDIR}/background-upload-testreport.service \
        ${D}${systemd_system_unitdir}/background-upload-testreport.service
    install -m 0644 ${WORKDIR}/background-upload-for-non-bmp.service \
        ${D}${systemd_system_unitdir}/background-upload-for-non-bmp.service
    install -m 0644 ${WORKDIR}/optimize-system.service \
        ${D}${systemd_system_unitdir}/optimize-system.service
}

FILES:${PN} = "${systemd_system_unitdir}/*.service"

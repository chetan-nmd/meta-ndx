DESCRIPTION = "Persist WiFi profiles and timezone across A/B rootfs updates"
LICENSE = "CLOSED"

SRC_URI = " \
    file://persistent-state.conf \
    file://10-persist-keyfile.conf \
    file://restore-timezone.sh \
    file://restore-timezone.service \
    file://save-timezone.sh \
    file://save-timezone.service \
    file://save-timezone.timer \
    file://set-timezone \
"

S = "${WORKDIR}"

inherit systemd

SYSTEMD_SERVICE:${PN} = "restore-timezone.service save-timezone.timer"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

do_install() {
    install -d ${D}${sysconfdir}/tmpfiles.d
    install -m 0644 ${WORKDIR}/persistent-state.conf \
        ${D}${sysconfdir}/tmpfiles.d/persistent-state.conf

    install -d ${D}${sysconfdir}/NetworkManager/conf.d
    install -m 0644 ${WORKDIR}/10-persist-keyfile.conf \
        ${D}${sysconfdir}/NetworkManager/conf.d/10-persist-keyfile.conf

    install -d ${D}${sbindir}
    install -m 0755 ${WORKDIR}/restore-timezone.sh ${D}${sbindir}/restore-timezone.sh
    install -m 0755 ${WORKDIR}/save-timezone.sh    ${D}${sbindir}/save-timezone.sh
    install -m 0755 ${WORKDIR}/set-timezone        ${D}${sbindir}/set-timezone

    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${WORKDIR}/restore-timezone.service \
        ${D}${systemd_system_unitdir}/restore-timezone.service
    install -m 0644 ${WORKDIR}/save-timezone.service \
        ${D}${systemd_system_unitdir}/save-timezone.service
    install -m 0644 ${WORKDIR}/save-timezone.timer \
        ${D}${systemd_system_unitdir}/save-timezone.timer
}

FILES:${PN} = " \
    ${sysconfdir}/tmpfiles.d/persistent-state.conf \
    ${sysconfdir}/NetworkManager/conf.d/10-persist-keyfile.conf \
    ${sbindir}/restore-timezone.sh \
    ${sbindir}/save-timezone.sh \
    ${sbindir}/set-timezone \
    ${systemd_system_unitdir}/restore-timezone.service \
    ${systemd_system_unitdir}/save-timezone.service \
    ${systemd_system_unitdir}/save-timezone.timer \
"

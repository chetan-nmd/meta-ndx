DESCRIPTION = "Discovery Device Software - Novel Microdevices"
LICENSE = "CLOSED"

PV = "1.2.1-rc.5"
# Pinned to tag 1.2.1-rc.5 commit  <-- set PV + SRCREV to your new release tag/commit
SRCREV = "78a7b65d7e119f66cbcdd15e95bb7dd8f523de2e"
SRC_URI = "git://github.com/Novel-MDX/discovery-device-software.git;branch=dev;protocol=https;lfs=0"

SRC_URI += "file://discovery.service"
SRC_URI += "file://discovery-logging-override.conf"

S = "${WORKDIR}/git"

inherit systemd

SYSTEMD_SERVICE:${PN} = "discovery.service"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

RDEPENDS:${PN} = "bash"

do_install() {
    install -d ${D}/opt/discovery

    cp -r ${S}/src        ${D}/opt/discovery/
    cp -r ${S}/config     ${D}/opt/discovery/
    cp -r ${S}/images     ${D}/opt/discovery/
    cp -r ${S}/scripts    ${D}/opt/discovery/

    # install -m 0644 ${S}/WheelPositionCorrectionFlag.txt \
    #    ${D}/opt/discovery/

    # Guard: abort the build if PV drifted from the source's git tag, so a stale
    # PV can never ship. --abbrev=0 = nearest tag only (won't trip on test builds
    # a few commits past the tag, as long as PV matches that tag).
    TAG=$(cd ${S} && git describe --tags --abbrev=0 2>/dev/null || echo "")
    if [ -n "${TAG}" ] && [ "${TAG}" != "${PV}" ]; then
        bbfatal "PV (${PV}) does not match the source's git tag (${TAG}). Set PV = \"${TAG}\" (and confirm SRCREV) before building."
    fi

    # App version -> config/version.yml, read at runtime by src/helpers/version.py.
    # Derived from the pinned git tag (falls back to PV if git is unavailable).
    # about.yml no longer carries versions; firmware version is read live from
    # the board at startup, never stamped here.
    VERSION=$(cd ${S} && git describe --tags --always --dirty 2>/dev/null || echo "${PV}")
    printf 'Software Version: %s\n' "${VERSION}" > ${D}/opt/discovery/config/version.yml

    # src/ — read only
    find ${D}/opt/discovery/src -name "*.py" \
        -exec chmod 0644 {} \;

    # config/ — read+write
    find ${D}/opt/discovery/config -type f \
        -exec chmod 0644 {} \;
    find ${D}/opt/discovery/config -type d \
        -exec chmod 0755 {} \;

    # scripts/ — executable
    find ${D}/opt/discovery/scripts -name "*.sh" \
        -exec chmod 0755 {} \;

    # images/ — read only
    find ${D}/opt/discovery/images -type f \
        -exec chmod 0644 {} \;

    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${WORKDIR}/discovery.service \
        ${D}${systemd_system_unitdir}/discovery.service
    
    install -d ${D}${sysconfdir}/systemd/system/discovery.service.d
    install -m 0644 ${WORKDIR}/discovery-logging-override.conf \
        ${D}${sysconfdir}/systemd/system/discovery.service.d/override.conf
    install -d ${D}${sysconfdir}/tmpfiles.d
    echo "d /data/novel/logs 0755 root root -" \
        > ${D}${sysconfdir}/tmpfiles.d/discovery-logs.conf
}

FILES:${PN} = " \
    /opt/discovery \
    ${systemd_system_unitdir}/discovery.service \
    ${sysconfdir}/systemd/system/discovery.service.d \
    ${sysconfdir}/tmpfiles.d/discovery-logs.conf \
"

INHIBIT_PACKAGE_STRIP = "1"
INHIBIT_PACKAGE_DEBUG_SPLIT = "1"

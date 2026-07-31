DESCRIPTION = "Custom v4l2 Python library for Discovery device"
LICENSE = "GPL-2.0-or-later | BSD-3-Clause"
LIC_FILES_CHKSUM = "file://v4l2.py;beginline=1;endline=42;md5=518cbe42d2c94a3c88444cffd48f855a"

SRC_URI = "file://v4l2.py"

S = "${WORKDIR}"

do_install() {
    install -d ${D}/usr/lib/python3.11/site-packages
    install -m 0644 ${WORKDIR}/v4l2.py \
        ${D}/usr/lib/python3.11/site-packages/v4l2.py
}

FILES:${PN} = "/usr/lib/python3.11/site-packages/v4l2.py"

INHIBIT_PACKAGE_STRIP = "1"
INHIBIT_PACKAGE_DEBUG_SPLIT = "1"

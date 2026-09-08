DESCRIPTION = "Manufacturing Software Application"
LICENSE = "CLOSED"

SRC_URI = "git://github.com/Novel-MDX/manufacturing_sw.git;branch=dev;protocol=https;lfs=0"
SRCREV = "0213bacd811ab3113bebd1a6ec66be6ec801f8e4"
PV = "v1.3.0"

SRC_URI += "file://manufacturing_sw.sh"

S = "${WORKDIR}/git"

RDEPENDS:${PN} = "bash"

do_install() {
    install -d ${D}/opt/manufacturing_sw
    cp -r ${S}/. ${D}/opt/manufacturing_sw/

    # Remove .git directory
    rm -rf ${D}/opt/manufacturing_sw/.git

    # Create version marker file
    cat > ${D}/opt/manufacturing_sw/VERSION <<EOF
Version: ${PV}
Commit: ${SRCREV}
EOF

    # Set permissions
    find ${D}/opt/manufacturing_sw -name "*.py" -exec chmod 0644 {} \;
    find ${D}/opt/manufacturing_sw -name "*.sh" -exec chmod 0755 {} \;

    # Install manufacturing_sw.sh to /home/root/
    install -d ${D}/home/root
    install -m 0755 ${WORKDIR}/manufacturing_sw.sh ${D}/home/root/manufacturing_sw.sh
}

FILES:${PN} = " \
    /opt/manufacturing_sw \
    /home/root/manufacturing_sw.sh \
"

INHIBIT_PACKAGE_STRIP = "1"
INHIBIT_PACKAGE_DEBUG_SPLIT = "1"

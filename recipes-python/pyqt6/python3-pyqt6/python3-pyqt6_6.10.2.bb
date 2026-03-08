require python3-pyqt6_6.6.1.bb

LICENSE = "CLOSED"

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Kill the PyPI fetch inherited from the base recipe / pypi.bbclass
SRC_URI:remove = "${PYPI_SRC_URI}"
SRC_URI:remove = "https://files.pythonhosted.org/packages/source/P/PyQt6/PyQt6-${PV}.tar.gz;downloadfilename=PyQt6-${PV}.tar.gz"

# Use ONLY your commercial sdist + license file
SRC_URI = "file://pyqt6_commercial-${PV}.tar.gz;name=sdist \
           file://pyqt-commercial.sip;name=lic \
"

SRC_URI[sdist.sha256sum] = "9913d89757fd11e0b88769b7b4d23075ac3f6fd176be5b29c6d61e3554ec4b68"
SRC_URI[lic.sha256sum]   = "7373fa5b937fbc81ade48c19d78584cc3494a57b385473d14833af1c82070730"

S = "${WORKDIR}/pyqt6_commercial-${PV}"

do_configure:prepend() {
    # Ensure the commercial license file is where sip expects it
    install -d ${S}/sip
    install -m 0644 ${WORKDIR}/pyqt-commercial.sip ${S}/sip/pyqt-commercial.sip

    # Make pyproject.toml acceptable to older sip-build
    # 1) project.license must be a table (not a string)
    if grep -qE '^[[:space:]]*license[[:space:]]*=[[:space:]]*"' ${S}/pyproject.toml; then
        sed -i -E 's|^[[:space:]]*license[[:space:]]*=[[:space:]]*".*"|license = { file = "LICENSE" }|' ${S}/pyproject.toml
    fi

    # 2) project.license-files is not supported by sip 6.8.6 -> remove it
    # handles both single-line and multi-line array forms
    sed -i -E \
        -e '/^[[:space:]]*license-files[[:space:]]*=[[:space:]]*\[/,/^[[:space:]]*\][[:space:]]*$/d' \
        -e '/^[[:space:]]*license-files[[:space:]]*=/d' \
        ${S}/pyproject.toml
}



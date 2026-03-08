SUMMARY = "The PEP 517 compliant PyQt build system"
HOMEPAGE = "https://pypi.org/project/PyQt-builder/"
LICENSE = "BSD-2-Clause"
LIC_FILES_CHKSUM = "file://LICENSE;md5=236276327275fdb261636fb40b18d88d"

inherit native python3native

# Fetch BOTH:
#  - sdist: so LICENSE exists in ${S} for LIC_FILES_CHKSUM
#  - wheel: so we can install without building (no setuptools-scm drama)
SRC_URI = "\
    https://files.pythonhosted.org/packages/source/p/pyqt-builder/pyqt_builder-${PV}.tar.gz;name=sdist \
    https://files.pythonhosted.org/packages/36/02/9671bb3cd635ae3b710c0f96c2c8e4bba85802dfd114f0bd88dc12196730/pyqt_builder-${PV}-py3-none-any.whl;name=wheel \
"

SRC_URI[sdist.sha256sum] = "79540e001c476bc050180db00fffcb1e9fa74544d95c148e48ad6117e49d6ea2"
SRC_URI[wheel.sha256sum] = "a1150ef6bb0fc2677ec78470a47d915ceeea7d1e77ea33d86f3408ed48bd78d1"

S = "${WORKDIR}/pyqt_builder-${PV}"

DEPENDS += "python3-pip-native"

do_configure[noexec] = "1"
do_compile[noexec] = "1"

do_install() {
    export PIP_NO_INDEX=1
    export PIP_DISABLE_PIP_VERSION_CHECK=1
    ${PYTHON} -m pip install --no-deps --prefix=${D}${prefix} \
        ${WORKDIR}/pyqt_builder-${PV}-py3-none-any.whl
}
